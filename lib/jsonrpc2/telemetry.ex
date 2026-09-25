defmodule JSONRPC2.Telemetry do
  @moduledoc """
  Telemetry integration.

  Every function takes the event NAMESPACE as its first argument — the atom an emitted event name
  begins with, as in `[namespace, event, :start]`.

  It is an argument rather than a constant because a `:telemetry` handler subscribes to an event
  NAME and to nothing else. Two services emitting the same name cannot be told apart by a
  handler, whatever it inspects, because both events are delivered to every handler attached to
  that name. A host running more than one service therefore has to be able to give each service
  its own namespace, or it cannot report on them separately — only on all of them at once, with
  a guess about which is which.

  A caller that needs no separation passes `:jsonrpc2` and gets the names this library has always
  emitted.
  """

  def start(namespace, event, meta \\ %{}, extra_measurements \\ %{}) do
    start_time = System.monotonic_time()

    :telemetry.execute(
      [namespace, event, :start],
      Map.merge(extra_measurements, %{system_time: System.system_time()}),
      meta
    )

    start_time
  end

  def stop(namespace, event, start_time, meta \\ %{}, extra_measurements \\ %{}) do
    end_time = System.monotonic_time()
    measurements = Map.merge(extra_measurements, %{duration: end_time - start_time})

    :telemetry.execute(
      [namespace, event, :stop],
      measurements,
      meta
    )
  end

  def exception(namespace, event, start_time, kind, reason, stack, meta \\ %{}, extra_measurements \\ %{}) do
    end_time = System.monotonic_time()
    measurements = Map.merge(extra_measurements, %{duration: end_time - start_time})

    meta =
      meta
      |> Map.put(:kind, kind)
      |> Map.put(:reason, reason)
      |> Map.put(:stacktrace, stack)

    :telemetry.execute([namespace, event, :exception], measurements, meta)
  end

  def span(namespace, event, start_metadata, fun) do
    :telemetry.span(
      [namespace, event],
      start_metadata,
      fun
    )
  end
end
