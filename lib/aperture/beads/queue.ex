defmodule Aperture.Beads.Queue do
  @moduledoc """
  One bd subprocess at a time, including polls and recovery reads.
  Queue expiry means *not started*, never an indeterminate write. A caller
  that has gone away is not allowed to start a queued mutation later.
  """
  use GenServer
  require Logger

  def start_link(_), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)
  def run(op, fun), do: GenServer.call(__MODULE__, {op, fun, now()}, :infinity)
  defp now, do: System.monotonic_time(:millisecond)

  @impl true
  def init(_), do: {:ok, nil}

  @impl true
  def handle_call({_op, _fun, _queued}, _from, port) when not is_nil(port),
    do:
      {:reply, {:error, "bd queue blocked: previous CLI exit unconfirmed; command not started"},
       port}

  def handle_call({op, fun, queued}, {caller, _} = _from, nil) do
    wait = now() - queued
    limit = Application.get_env(:aperture, :bd_queue_timeout_ms, 30_000)
    Logger.info("bd queue op=#{op} queue_ms=#{wait}")

    cond do
      not Process.alive?(caller) ->
        {:reply, {:error, "bd caller disconnected; command not started"}, nil}

      wait > limit ->
        {:reply, {:error, "bd queue wait exceeded; command not started"}, nil}

      true ->
        {reply, blocked_port} = fun.()
        {:reply, reply, blocked_port}
    end
  end

  @impl true
  def handle_info({port, {:exit_status, _}}, port), do: {:noreply, nil}
  def handle_info(_msg, state), do: {:noreply, state}
end
