defmodule Aperture.Web.DashboardLive do
  @moduledoc """
  The launcher page (`GET /`): every agent with harness, model and live state,
  the teams, and the operator's chat with each agent.

  Live state is `Aperture.UI.snapshot/0`, re-read every second and assigned
  only when it changed (like the old SSE feed). Edits in progress (a harness
  or model picked but not applied) live in `drafts`, so a refresh never
  undoes them.

  Destructive buttons (Stop, Dissolve) need a second click within 3s.
  """
  use Phoenix.LiveView

  alias Aperture.{Agents, Launcher, Teams, Tmux}

  @tick_ms 1_000
  @arm_ms 3_000
  @toast_ms 2_600
  @other "__other__"

  # -- lifecycle ----------------------------------------------------------------

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: :timer.send_interval(@tick_ms, :tick)

    {:ok,
     socket
     |> assign(drafts: %{}, armed: MapSet.new(), dissolving: MapSet.new(), toast: nil)
     |> load()}
  end

  defp load(socket) do
    snap = Aperture.UI.snapshot()

    if socket.assigns[:snap] == snap do
      socket
    else
      unread = Enum.sum(Enum.map(snap.agents, & &1.unread))

      assign(socket,
        snap: snap,
        page_title: if(unread > 0, do: "(#{unread}) Aperture", else: "Aperture")
      )
    end
  end

  @impl true
  def handle_info(:tick, socket), do: {:noreply, load(socket)}

  def handle_info({:disarm, key}, socket),
    do: {:noreply, update(socket, :armed, &MapSet.delete(&1, key))}

  def handle_info({:clear_toast, ref}, socket) do
    case socket.assigns.toast do
      %{ref: ^ref} -> {:noreply, assign(socket, toast: nil)}
      _ -> {:noreply, socket}
    end
  end

  # -- agent controls -------------------------------------------------------------

  @impl true
  def handle_event("focus", %{"agent" => name}, socket) do
    session = Application.fetch_env!(:aperture, :tmux_session)

    with %{} <- Agents.get(name), :ok <- Tmux.select_window(session, name) do
      {:noreply, socket |> toast("tmux → #{name}") |> load()}
    else
      _ -> {:noreply, toast(socket, "#{name} has no window", :error)}
    end
  end

  def handle_event("config_change", %{"agent" => name} = params, socket) do
    case agent(socket, name) do
      nil ->
        {:noreply, socket}

      a ->
        old = draft(socket, a)
        harness = params["harness"] || old.harness

        draft =
          cond do
            harness != old.harness ->
              %{harness: harness, model: first_model(socket, a, harness), custom: false}

            params["model"] == @other ->
              %{old | custom: true, model: ""}

            old.custom ->
              %{old | model: String.trim(params["custom"] || "")}

            true ->
              %{old | model: params["model"] || old.model}
          end

        {:noreply, put_draft(socket, a, draft)}
    end
  end

  def handle_event("custom_escape", %{"agent" => name}, socket) do
    case agent(socket, name) do
      nil ->
        {:noreply, socket}

      a ->
        {:noreply,
         put_draft(socket, a, %{draft(socket, a) | custom: false, model: a.model || ""})}
    end
  end

  def handle_event("apply", %{"agent" => name}, socket) do
    with %{} = a <- agent(socket, name),
         d = draft(socket, a),
         true <- dirty?(a, d),
         {:ok, saved} <- Agents.set(name, harness: d.harness, model: d.model) do
      Task.start(fn -> Launcher.restart_agent(name) end)

      {:noreply,
       socket
       |> update(:drafts, &Map.delete(&1, name))
       |> toast("Restarting #{a.display} on #{saved.harness} · #{saved.model}")}
    else
      {:error, reason} -> {:noreply, toast(socket, to_string(reason), :error)}
      _ -> {:noreply, socket}
    end
  end

  def handle_event("restart", %{"agent" => name}, socket),
    do: lifecycle(socket, name, &Launcher.restart_agent/1, "Restarting")

  def handle_event("power", %{"agent" => name}, socket) do
    key = {:stop, name}

    case agent(socket, name) do
      nil ->
        {:noreply, socket}

      %{state: :offline} ->
        lifecycle(socket, name, &Launcher.start_agent/1, "Starting")

      _ ->
        if MapSet.member?(socket.assigns.armed, key) do
          socket = update(socket, :armed, &MapSet.delete(&1, key))
          lifecycle(socket, name, &Launcher.stop_agent/1, "Stopping")
        else
          {:noreply, arm(socket, key)}
        end
    end
  end

  # -- teams ----------------------------------------------------------------------

  def handle_event("dissolve", %{"team" => team}, socket) do
    key = {:dissolve, team}

    cond do
      MapSet.member?(socket.assigns.dissolving, team) ->
        {:noreply, socket}

      MapSet.member?(socket.assigns.armed, key) ->
        {:noreply,
         socket
         |> update(:armed, &MapSet.delete(&1, key))
         |> update(:dissolving, &MapSet.put(&1, team))
         |> start_async({:dissolve, team}, fn -> Teams.dissolve("operator", team) end)}

      true ->
        {:noreply, arm(socket, key)}
    end
  end

  @impl true
  def handle_async({:dissolve, team}, result, socket) do
    socket = update(socket, :dissolving, &MapSet.delete(&1, team))

    socket =
      case result do
        {:ok, {:ok, %{"members" => members}}} ->
          kept =
            for m <- members,
                String.starts_with?(m["worktree"] || "", "kept"),
                do: String.replace(m["worktree"], "kept (uncommitted changes): ", "")

          if kept == [],
            do: toast(socket, "Team #{team} dissolved; branches kept"),
            else:
              toast(
                socket,
                "Team #{team} dissolved. Kept: #{Enum.join(kept, ", ")}",
                :info,
                9_000
              )

        {:ok, {:error, _kind, msg}} ->
          toast(socket, msg, :error)

        {:exit, reason} ->
          toast(socket, "dissolve failed: #{inspect(reason)}", :error)
      end

    {:noreply, load(socket)}
  end

  # -- helpers ----------------------------------------------------------------------

  # launches and kills take seconds (tmux, Codex app-server): run them aside
  # and let the next ticks show the result
  defp lifecycle(socket, name, fun, verb) do
    case agent(socket, name) do
      nil ->
        {:noreply, toast(socket, "unknown agent", :error)}

      a ->
        Task.start(fn -> fun.(name) end)
        {:noreply, toast(socket, "#{verb} #{a.display}")}
    end
  end

  defp arm(socket, key) do
    Process.send_after(self(), {:disarm, key}, @arm_ms)
    update(socket, :armed, &MapSet.put(&1, key))
  end

  defp toast(socket, text, kind \\ :info, ms \\ @toast_ms) do
    ref = make_ref()
    Process.send_after(self(), {:clear_toast, ref}, ms)
    assign(socket, toast: %{text: text, kind: kind, ref: ref})
  end

  defp agent(socket, name), do: Enum.find(socket.assigns.snap.agents, &(&1.name == name))

  defp draft(%Phoenix.LiveView.Socket{} = socket, a), do: draft(socket.assigns.drafts, a)

  defp draft(drafts, a),
    do: Map.get(drafts, a.name, %{harness: a.harness, model: a.model || "", custom: false})

  defp put_draft(socket, a, d) do
    if dirty?(a, d) or d.custom,
      do: update(socket, :drafts, &Map.put(&1, a.name, d)),
      else: update(socket, :drafts, &Map.delete(&1, a.name))
  end

  # an empty "Other…" field is not a model to apply
  defp dirty?(a, d),
    do:
      not (d.custom and d.model == "") and (d.harness != a.harness or d.model != (a.model || ""))

  defp first_model(socket, a, harness) do
    if harness == a.harness,
      do: a.model || "",
      else: List.first(model_list(socket.assigns.snap.models, a, harness)) || ""
  end

  # a harness's known models, plus the agent's current model if it isn't one of
  # them (only on its own harness); "" stands for the harness default
  defp model_list(models, a, harness) do
    list = Map.get(models, harness, [])

    cond do
      harness != a.harness -> list
      is_nil(a.model) -> ["" | list]
      a.model in list -> list
      true -> [a.model | list]
    end
  end

  # -- render -----------------------------------------------------------------------

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        coordinators: Enum.filter(assigns.snap.agents, &is_nil(&1.team)),
        members: Enum.group_by(Enum.filter(assigns.snap.agents, & &1.team), & &1.team)
      )

    ~H"""
    <header>
      <h1>Aperture</h1>
      <span class="live"><span class="on-text">live</span><span class="off-text">connecting…</span></span>
      <span class="hint">click an agent to jump to it in <code>tmux attach -t aperture-v4</code></span>
    </header>
    <main>
      <section>
        <h2>Agents</h2>
        <div class="agents" id="agents">
          <.card
            :for={a <- @coordinators}
            a={a}
            draft={draft(@drafts, a)}
            snap={@snap}
            armed={MapSet.member?(@armed, {:stop, a.name})}
          />
        </div>
        <section :for={t <- @snap.teams} class="team" id={"team-#{t.name}"}>
          <div class="team-head">
            <h2>Team {t.name}</h2>
            <span class="project" title={"#{t.project} · lead #{t.lead}"}>{t.project}</span>
            <button
              class={["danger", MapSet.member?(@armed, {:dissolve, t.name}) && "armed"]}
              phx-click="dissolve"
              phx-value-team={t.name}
              disabled={MapSet.member?(@dissolving, t.name)}
              title="Stop the members; clean worktrees are removed, branches kept"
            >
              {dissolve_label(@armed, @dissolving, t.name)}
            </button>
          </div>
          <div class="agents">
            <.card
              :for={a <- Map.get(@members, t.name, [])}
              a={a}
              draft={draft(@drafts, a)}
              snap={@snap}
              armed={MapSet.member?(@armed, {:stop, a.name})}
            />
          </div>
        </section>
      </section>
    </main>
    <div :if={@toast} class={["toast", "show", @toast.kind == :error && "error"]} id="toast">
      {@toast.text}
    </div>
    """
  end

  defp dissolve_label(armed, dissolving, team) do
    cond do
      MapSet.member?(dissolving, team) -> "Dissolving…"
      MapSet.member?(armed, {:dissolve, team}) -> "Confirm dissolve"
      true -> "Dissolve"
    end
  end

  attr(:a, :map, required: true)
  attr(:draft, :map, required: true)
  attr(:snap, :map, required: true)
  attr(:armed, :boolean, default: false)

  defp card(assigns) do
    a = assigns.a
    d = assigns.draft

    assigns =
      assign(assigns,
        models: model_list(assigns.snap.models, a, d.harness),
        dirty: dirty?(a, d),
        offline: a.state == :offline
      )

    ~H"""
    <div class={["card", @a.focused && "focused"]} id={"agent-#{@a.name}"} data-agent={@a.name}>
      <div class="top">
        <div class="who" title="Switch tmux to this agent" phx-click="focus" phx-value-agent={@a.name}>
          <span class={["dot", @a.state]}></span>
          <div>
            <span class="name">{@a.display}</span>
            <span class="state">{@a.state} · {@a.harness} · {@a.model || "default"}</span>
          </div>
        </div>
        <span
          :if={@a.unread > 0}
          class="badge"
          title={"#{@a.unread} unread message#{if @a.unread == 1, do: "", else: "s"} for you"}
        >
          {@a.unread}
        </span>
      </div>
      <p class="role">{@a.role}</p>
      <form
        id={"cfg-#{@a.name}"}
        class="cfg"
        phx-change="config_change"
        phx-submit="apply"
      >
        <input type="hidden" name="agent" value={@a.name} />
        <div class="fields">
          <label for={"harness-#{@a.name}"}>Harness</label>
          <select id={"harness-#{@a.name}"} name="harness" aria-label="harness">
            <option :for={h <- @snap.harnesses} value={h} selected={h == @draft.harness}>{h}</option>
          </select>
          <label for={"model-#{@a.name}"}>Model</label>
          <div>
            <input
              :if={@draft.custom}
              id={"custom-#{@a.name}"}
              name="custom"
              value={@draft.model}
              aria-label="custom model id"
              placeholder="model id (Esc: list)"
              phx-keydown="custom_escape"
              phx-key="Escape"
              phx-value-agent={@a.name}
              phx-mounted={Phoenix.LiveView.JS.focus()}
              autocomplete="off"
            />
            <select :if={!@draft.custom} id={"model-#{@a.name}"} name="model" aria-label="model">
              <option :for={m <- @models} value={m} selected={m == @draft.model}>{if m == "", do: "default", else: m}</option>
              <option value={other()}>Other…</option>
            </select>
          </div>
        </div>
        <div class="actions">
          <button
            type="submit"
            class="primary"
            disabled={!@dirty}
            title="Save and restart on this harness/model"
          >
            Apply
          </button>
          <span class="spacer"></span>
          <button
            type="button"
            phx-click="restart"
            phx-value-agent={@a.name}
            title="Kill and relaunch this agent"
          >
            Restart
          </button>
          <button
            type="button"
            class={[!@offline && "danger", @armed && "armed"]}
            phx-click="power"
            phx-value-agent={@a.name}
            title={if @offline, do: "Launch this agent", else: "Stop this agent (kills its session)"}
          >
            {cond do
              @offline -> "Start"
              @armed -> "Confirm stop"
              true -> "Stop"
            end}
          </button>
        </div>
      </form>
    </div>
    """
  end

  defp other, do: @other
end
