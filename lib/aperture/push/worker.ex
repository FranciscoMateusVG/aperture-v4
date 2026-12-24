defmodule Aperture.Push.Worker do
  @moduledoc "One sender drains due jobs on startup and after commits, outside the chat path."
  use GenServer
  alias Aperture.{Store, Push.Sender}

  def start_link(opts), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @impl true
  def init(opts) do
    send(self(), :drain)
    {:ok, %{timer: nil, transport: Keyword.get(opts, :transport, &Sender.post/1)}}
  end

  @impl true
  def handle_cast(:wake, state) do
    if state.timer, do: Process.cancel_timer(state.timer)
    drain(state)
  end

  @impl true
  def handle_info(:drain, state), do: drain(state)

  defp drain(state) do
    case Store.push({:next, System.system_time(:second)}) do
      :idle ->
        {:noreply, %{state | timer: nil}}

      :error ->
        schedule(state, 5)

      {:wait, seconds} ->
        schedule(state, seconds)

      job ->
        result = Sender.deliver(job, state.transport)

        case Store.push({:finish, job, result, System.system_time(:second)}) do
          :ok -> schedule(state, 0)
          :error -> schedule(state, 5)
        end
    end
  end

  defp schedule(state, seconds) do
    {:noreply, %{state | timer: Process.send_after(self(), :drain, seconds * 1000)}}
  end
end
