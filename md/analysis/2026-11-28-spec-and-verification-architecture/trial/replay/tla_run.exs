traces_wanted = String.to_integer(System.get_env("TRACES_WANTED", "20"))
max_len = String.to_integer(System.get_env("MAX_LENGTH", "8"))
{us, {:ok, %{traces: traces}}} =
  :timer.tc(fn ->
    TlaConnect.Apalache.generate_traces(%{
      spec: System.fetch_env!("TLA_SPEC"),
      inv: "TraceShort",
      max_length: max_len,
      max_traces: traces_wanted,
      view: "TraceView",
      mode: :check,
      apalache_bin: System.fetch_env!("APALACHE")
    })
  end)

IO.puts("Apalache wrote #{length(traces)} traces in #{div(us, 1000)} ms")
IO.puts("steps taken: " <> inspect(traces |> Enum.flat_map(& &1.states) |> Enum.frequencies_by(& &1.values["last"])))
stats = TlaConnect.Replay.replay_traces(Trial.TlaTimelineDriver, traces)
IO.puts("replayed: " <> inspect(stats))
