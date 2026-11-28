defmodule Trial.TimelineDriver do
  @moduledoc """
  Replays one step of the Quint model `timeline.qnt` against the real
  `Stratta.Timeline`, playing the parts of the thread server and of the agent,
  as the spike in md/analysis/2026-11-27-verification-design/spike/ does.

  After every step it also checks the spike's rule that reloading the stored
  items gives the same timeline, and that every item has an id of the right form
  and a time, which the model does not hold.
  """

  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  import QuintConnect.Step.Switch

  alias Jido.Harness.Event
  alias Stratta.Timeline

  @impl QuintConnect.Driver
  def config, do: %QuintConnect.Config{state_path: ["items"]}

  @impl QuintConnect.Driver
  def init(_opts), do: {:ok, fresh()}

  defp fresh, do: %{tl: Timeline.new(), turn: nil, queue: [], fresh: 0, seq: 0}

  @impl QuintConnect.Driver
  def step(s, step) do
    result =
      quint_switch step do
        init ->
          {:ok, fresh()}

        "UserMsg" ->
          t = s.fresh + 1

          if s.turn == nil do
            {:ok, %{s | tl: Timeline.add_user(s.tl, turn_id(t), "m", %{"mode" => "sent"}), turn: t, fresh: t}}
          else
            {:ok,
             %{s | tl: Timeline.add_user(s.tl, turn_id(t), "m", %{"mode" => "queued"}), queue: s.queue ++ [t], fresh: t}}
          end

        "Delta", [kind, chunk] ->
          type = if kind == "assistant", do: :output_text_delta, else: :thinking_delta
          {:ok, event(s, type, %{"text" => Integer.to_string(chunk)})}

        "Final", [chunk] ->
          sofar =
            for %{"kind" => "assistant", "turn_id" => t, "text" => text} <- s.tl.items,
                t == turn_id(s.turn),
                into: "",
                do: text

          {:ok, event(s, :output_text_final, %{"text" => if(sofar == "", do: Integer.to_string(chunk), else: sofar)})}

        "ToolCall" ->
          id = s.fresh + 1

          payload = %{
            "toolCallId" => "tc_#{id}",
            "title" => "Edit",
            "kind" => "edit",
            "status" => "pending",
            "content" => []
          }

          {:ok, %{event(s, :tool_call, payload) | fresh: id}}

        "ToolResult", [k, status] ->
          mine = for %{"kind" => "tool", "turn_id" => t} = i <- s.tl.items, t == turn_id(s.turn), do: i
          tool = Enum.at(mine, k)
          {:ok, event(s, :tool_result, %{"toolCallId" => tool["tool_call_id"], "status" => status})}

        "ApprovalReq" ->
          r = s.fresh + 1
          payload = %{"tool_call" => %{"title" => "Edit", "kind" => "edit"}, "options" => []}
          {:ok, %{event(s, :approval_requested, payload, "req_#{r}") | fresh: r}}

        "Answer", [k, decision] ->
          request = s.tl |> Timeline.pending_approvals() |> Enum.at(k) |> Map.fetch!("request_id")
          tl = Timeline.resolve_approval(s.tl, request, decision)
          word = if decision == "approved", do: "approve", else: "deny"
          {:ok, event(%{s | tl: tl}, :approval_resolved, %{"decision" => word}, request)}

        "TurnEnd", [how] ->
          s = event(s, String.to_existing_atom("turn_" <> how), %{})
          {next, queue} = List.pop_at(s.queue, 0)
          {:ok, %{s | turn: next, queue: queue}}

        "Notice" ->
          {:ok, %{s | tl: Timeline.add_notice(s.tl, :info, "note")}}

        "Restart" ->
          tl = s.tl.items |> roundtrip() |> Timeline.new() |> Timeline.close_dangling()
          {:ok, %{s | tl: tl, turn: nil, queue: [], seq: 0}}
      end

    with {:ok, s} <- result, :ok <- reload_is_identity(s.tl), :ok <- item_shape(s.tl) do
      {:ok, s}
    end
  end

  @impl QuintConnect.State
  def from_implementation(s), do: {:ok, Enum.map(s.tl.items, &project/1)}

  defp event(s, type, payload, request_id \\ nil) do
    seq = s.seq + 1

    e =
      Event.new!(
        type: type,
        provider: :demo,
        payload: payload,
        turn_id: turn_id(s.turn),
        sequence: seq,
        request_id: request_id,
        timestamp: "2026-01-01T00:00:00Z"
      )

    %{s | tl: Timeline.apply_event(s.tl, e), seq: seq}
  end

  defp turn_id(nil), do: nil
  defp turn_id(n), do: "turn_#{n}"

  defp roundtrip(items), do: items |> Jason.encode!() |> Jason.decode!()

  defp reload_is_identity(tl) do
    r = tl.items |> roundtrip() |> Timeline.new()

    if r.items == tl.items and r.tools == tl.tools and r.approvals == tl.approvals and
         r.approval_seq == tl.approval_seq and r.item_seq == tl.item_seq,
       do: :ok,
       else: {:error, {:reload_differs, %{stored: tl.items, reloaded: r.items}}}
  end

  defp item_shape(tl) do
    bad = Enum.reject(tl.items, fn i -> is_binary(i["id"]) and Regex.match?(~r/^i[1-9]\d*$/, i["id"]) and is_binary(i["at"]) end)
    if bad == [], do: :ok, else: {:error, {:item_shape, bad}}
  end

  defp project(i) do
    kind = i["kind"]

    %{
      "id" => number(i["id"], "i"),
      "kind" => kind,
      "turn" => number(i["turn_id"], "turn_"),
      "status" => status(kind, i),
      "label" => if(kind == "approval", do: label_index(i["label"]), else: -1),
      "key" =>
        case kind do
          "approval" -> number(i["request_id"], "req_")
          "tool" -> number(i["tool_call_id"], "tc_")
          _ -> 0
        end,
      "chunks" =>
        if(kind in ["assistant", "thinking"],
          do: i["text"] |> String.graphemes() |> Enum.map(&String.to_integer/1),
          else: []
        )
    }
  end

  defp status("user", i), do: i["mode"] || ""
  defp status("notice", i), do: i["level"] || ""
  defp status(kind, _i) when kind in ["assistant", "thinking"], do: ""
  defp status(_kind, i), do: i["status"] || ""

  defp number(nil, _prefix), do: 0

  defp number(text, prefix) do
    ^prefix <> digits = text
    String.to_integer(digits)
  end

  defp label_index(label),
    do: (label |> String.to_charlist() |> Enum.reduce(0, fn c, acc -> acc * 26 + (c - ?a + 1) end)) - 1
end
