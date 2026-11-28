defmodule Trial.TimelineMBTTest do
  use QuintConnect.Case, spec: System.fetch_env!("TIMELINE_QNT")

  @traces (case System.get_env("TRACES") do
             nil -> []
             dir -> [trace_paths: dir |> Path.join("*.itf.json") |> Path.wildcard() |> Enum.sort()]
           end)

  quint_run(
    "the timeline does what the model does",
    [
      driver: Trial.TimelineDriver,
      max_samples: String.to_integer(System.get_env("SAMPLES", "200")),
      max_steps: String.to_integer(System.get_env("STEPS", "30")),
      seed: System.get_env("SEED", "0x1"),
      backend: "typescript"
    ] ++ @traces
  )
end
