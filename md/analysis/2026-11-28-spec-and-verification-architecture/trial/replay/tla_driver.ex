defmodule Trial.TlaTimelineDriver do
  @moduledoc """
  The same replay as `Trial.TimelineDriver`, through tla_connect's driver contract. The
  step's name and picks are read from two variables the model keeps, `last` and `picked`,
  because a trace Apalache writes does not name the step taken.
  """
  @behaviour TlaConnect.Driver

  @impl true
  def init do
    {:ok, s} = Trial.TimelineDriver.init([])
    s
  end

  @impl true
  def step(s, %{state: values}) do
    Trial.TimelineDriver.step(s, %QuintConnect.Step{action_taken: values["last"], nondet_picks: values["picked"]})
  end

  @impl true
  def extract_state(s) do
    {:ok, items} = Trial.TimelineDriver.from_implementation(s)
    %{"items" => items}
  end
end
