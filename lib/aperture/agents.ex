defmodule Aperture.Agents do
  @moduledoc """
  The standing agents.

  Each agent has a definition in `agents/<name>.json`: display name, role,
  prompt file, and a default harness (`claude` or `codex`) and model. The
  operator's own choice of harness and model per agent is saved in
  `data/agents.json` and wins over the defaults, so switching an agent never
  means editing code or definitions.
  """

  defmodule Agent do
    @moduledoc false
    defstruct [:name, :display, :role, :prompt_path, :harness, :model, mcp: %{}]

    @type t :: %__MODULE__{
            name: String.t(),
            display: String.t(),
            role: String.t(),
            prompt_path: Path.t(),
            harness: String.t(),
            model: String.t(),
            mcp: %{
              String.t() => %{
                command: String.t(),
                args: [String.t()],
                env: %{String.t() => String.t()}
              }
            }
          }
  end

  @harnesses ~w(claude codex)

  @spec harnesses() :: [String.t()]
  def harnesses, do: @harnesses

  @doc "Known models per harness, from config `:models` (for the launcher's picker)."
  @spec models() :: %{String.t() => [String.t()]}
  def models do
    configured = Application.get_env(:aperture, :models, %{})
    Map.new(@harnesses, &{&1, Map.get(configured, &1, [])})
  end

  @spec list() :: [Agent.t()]
  def list do
    overrides = read_overrides()

    agents_dir()
    |> Path.join("*.json")
    |> Path.wildcard()
    |> Enum.sort()
    |> Enum.flat_map(&load(&1, overrides))
  end

  @spec get(String.t()) :: Agent.t() | nil
  def get(name), do: Enum.find(list(), &(&1.name == name))

  @doc "Save the operator's harness and/or model for `name`."
  @spec set(String.t(), keyword()) :: {:ok, Agent.t()} | {:error, term()}
  def set(name, opts) do
    harness = Keyword.get(opts, :harness)
    model = Keyword.get(opts, :model)

    cond do
      get(name) == nil -> {:error, :unknown_agent}
      harness != nil and harness not in @harnesses -> {:error, :invalid_harness}
      model != nil and not valid_model?(model) -> {:error, :invalid_model}
      true -> save(name, harness, model)
    end
  end

  defp save(name, harness, model) do
    overrides = read_overrides()

    entry =
      overrides
      |> Map.get(name, %{})
      |> put_if("harness", harness)
      |> put_if("model", model)

    path = overrides_path()
    File.mkdir_p!(Path.dirname(path))
    tmp = path <> ".tmp"
    File.write!(tmp, JSON.encode!(Map.put(overrides, name, entry)))
    File.rename!(tmp, path)
    {:ok, get(name)}
  end

  defp put_if(map, _key, nil), do: map
  defp put_if(map, key, value), do: Map.put(map, key, value)

  defp valid_model?(model),
    do: is_binary(model) and model =~ ~r/^[A-Za-z0-9][A-Za-z0-9._:\/\[\]-]{0,63}$/

  defp load(path, overrides) do
    with {:ok, body} <- File.read(path),
         {:ok, %{"name" => name} = d} <- JSON.decode(body),
         true <- name == Path.basename(path, ".json") and Aperture.Router.valid_name?(name) do
      o = Map.get(overrides, name, %{})

      [
        %Agent{
          name: name,
          display: d["display"] || name,
          role: d["role"] || "",
          prompt_path: Path.expand(d["prompt"] || "prompts/#{name}.md", root()),
          harness: pick(o["harness"], d["harness"], &(&1 in @harnesses), "claude"),
          model: pick(o["model"], d["model"], &valid_model?/1, nil),
          mcp: mcp_servers(d["mcp"])
        }
      ]
    else
      _ -> []
    end
  end

  defp mcp_servers(map) when is_map(map) do
    for {name, %{"command" => cmd} = spec} <- map,
        name =~ ~r/^[A-Za-z0-9_-]{1,64}$/ and name != "aperture",
        is_binary(cmd) and cmd != "",
        into: %{} do
      args = for a <- List.wrap(spec["args"]), is_binary(a), do: expand(a)

      env =
        for {k, v} <- Map.get(spec, "env") || %{},
            k =~ ~r/^[A-Za-z_][A-Za-z0-9_]*$/,
            is_binary(v),
            into: %{},
            do: {k, expand(v)}

      {name, %{command: expand(cmd), args: args, env: env}}
    end
  end

  defp mcp_servers(_), do: %{}

  defp expand("~/" <> rest), do: Path.join(System.user_home!(), rest)
  defp expand(value), do: value

  defp pick(override, default, valid?, fallback) do
    cond do
      override != nil and valid?.(override) -> override
      default != nil and valid?.(default) -> default
      true -> fallback
    end
  end

  defp read_overrides do
    with {:ok, body} <- File.read(overrides_path()),
         {:ok, map} when is_map(map) <- JSON.decode(body) do
      map
    else
      _ -> %{}
    end
  end

  defp root, do: Application.fetch_env!(:aperture, :root)
  defp agents_dir, do: Application.fetch_env!(:aperture, :agents_dir)
  defp overrides_path, do: Application.fetch_env!(:aperture, :agent_overrides)
end
