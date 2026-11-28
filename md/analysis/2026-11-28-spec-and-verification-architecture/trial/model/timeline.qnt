// -*- mode: Bluespec; -*-
//
// A model of one thread's timeline in Stratta.
//
// Written from the fourteen rules of the spike in
// md/analysis/2026-11-27-verification-design/spike/timeline_props_test.exs and from
// what core/lib/stratta/timeline.ex does at 903a073. The operations are the spike's,
// less three that change no rule here (command output, plan, usage).
//
// One switch, asCode, selects between two models:
//   true   what the code does today, including the three rules it breaks;
//   false  what the fourteen rules ask for.
// For the two rules that wait on the operator (what a turn's end does to an open tool
// call), the second model closes the tool call as "interrupted". That is this trial's
// stand-in, not a decision.
module timeline {
  pure val asCode = true

  type Item = {
    id: int,           // the number in the item's id, "i<n>"
    kind: str,         // user, assistant, thinking, tool, approval, turn_end, notice
    turn: int,         // the turn it belongs to, 0 for none
    status: str,       // a status, a user message's mode, or a notice's level; "" for none
    label: int,        // a request's label as a number (a = 0), -1 for other kinds
    key: int,          // a request's or a tool call's own number, 0 for other kinds
    chunks: List[int], // the pieces of streamed text, one number per piece
  }

  pure val KINDS = Set("user", "assistant", "thinking", "tool", "approval", "turn_end", "notice")

  // What the thread holds.
  var items: List[Item]
  // The turn in progress, 0 for none, and the turns queued behind it.
  var turn: int
  var queue: List[int]
  // The last number given to a turn, a tool call or a request.
  var fresh: int
  // What the rules need to remember: the items before the last step, the last step's
  // name, whether a turn was open or queued before it, the text sent per turn and
  // kind, the tool calls made, the messages sent and the turns ended.
  var before: List[Item]
  var last: str
  var wasOpen: bool
  var sent: (int, str) -> List[int]
  var toolsMade: List[int]
  var users: int
  var ended: List[int]

  pure def mk(id: int, kind: str, turn: int, status: str): Item =
    { id: id, kind: kind, turn: turn, status: status, label: -1, key: 0, chunks: [] }

  pure def setStatus(l: List[Item], p: Item => bool, s: str): List[Item] =
    l.foldl([], (acc, i) => acc.append(if (p(i)) i.with("status", s) else i))

  pure def isOpen(i: Item): bool =
    (i.kind == "approval" and i.status == "pending") or
    (i.kind == "tool" and (i.status == "pending" or i.status == "in_progress"))

  val nextId = items.length() + 1
  val approvals = items.select(i => i.kind == "approval")
  val openNow = turn != 0 or queue.length() > 0

  def sentFor(t: int, k: str): List[int] =
    if (sent.keys().contains((t, k))) sent.get((t, k)) else []

  action init = all {
    items' = [],
    turn' = 0,
    queue' = [],
    fresh' = 0,
    before' = [],
    last' = "init",
    wasOpen' = false,
    sent' = Map(),
    toolsMade' = [],
    users' = 0,
    ended' = [],
  }

  // The operator sends a message. It starts a turn, or queues behind the one running.
  action UserMsg = all {
    items' = items.append(mk(nextId, "user", fresh + 1, if (turn == 0) "sent" else "queued")),
    turn' = if (turn == 0) fresh + 1 else turn,
    queue' = if (turn == 0) queue else queue.append(fresh + 1),
    fresh' = fresh + 1,
    users' = users + 1,
    before' = items,
    last' = "UserMsg",
    wasOpen' = openNow,
    sent' = sent,
    toolsMade' = toolsMade,
    ended' = ended,
  }

  // The agent streams a piece of its reply or of its thinking.
  action Delta = {
    nondet kind = Set("assistant", "thinking").oneOf()
    nondet chunk = 0.to(9).oneOf()
    val n = items.length()
    val joins = if (n == 0) false else (items[n - 1].kind == kind and items[n - 1].turn == turn)
    all {
      turn != 0,
      items' = if (joins) items.replaceAt(n - 1, items[n - 1].with("chunks", items[n - 1].chunks.append(chunk)))
               else items.append(mk(nextId, kind, turn, "").with("chunks", [chunk])),
      sent' = sent.put((turn, kind), sentFor(turn, kind).append(chunk)),
      turn' = turn,
      queue' = queue,
      fresh' = fresh,
      before' = items,
      last' = "Delta",
      wasOpen' = openNow,
      toolsMade' = toolsMade,
      users' = users,
      ended' = ended,
    }
  }

  // The agent sends its whole reply. It is kept only if nothing of it was streamed.
  action Final = {
    nondet chunk = 0.to(9).oneOf()
    val has = items.select(i => i.kind == "assistant" and i.turn == turn).length() > 0
    all {
      turn != 0,
      items' = if (has) items else items.append(mk(nextId, "assistant", turn, "").with("chunks", [chunk])),
      sent' = if (has) sent else sent.put((turn, "assistant"), [chunk]),
      turn' = turn,
      queue' = queue,
      fresh' = fresh,
      before' = items,
      last' = "Final",
      wasOpen' = openNow,
      toolsMade' = toolsMade,
      users' = users,
      ended' = ended,
    }
  }

  // The agent starts a tool call.
  action ToolCall = all {
    turn != 0,
    items' = items.append(mk(nextId, "tool", turn, "pending").with("key", fresh + 1)),
    fresh' = fresh + 1,
    toolsMade' = toolsMade.append(fresh + 1),
    turn' = turn,
    queue' = queue,
    before' = items,
    last' = "ToolCall",
    wasOpen' = openNow,
    sent' = sent,
    users' = users,
    ended' = ended,
  }

  // The agent reports on one of this turn's tool calls.
  action ToolResult = {
    val mine = items.select(i => i.kind == "tool" and i.turn == turn)
    nondet k = mine.indices().oneOf()
    nondet status = Set("completed", "failed", "in_progress").oneOf()
    all {
      turn != 0,
      mine.length() > 0,
      items' = setStatus(items, i => i.kind == "tool" and i.key == mine[k].key, status),
      turn' = turn,
      queue' = queue,
      fresh' = fresh,
      before' = items,
      last' = "ToolResult",
      wasOpen' = openNow,
      sent' = sent,
      toolsMade' = toolsMade,
      users' = users,
      ended' = ended,
    }
  }

  // The agent asks permission. The request gets the thread's next label.
  action ApprovalReq = all {
    turn != 0,
    items' = items.append(mk(nextId, "approval", turn, "pending").with("key", fresh + 1).with("label", approvals.length())),
    fresh' = fresh + 1,
    turn' = turn,
    queue' = queue,
    before' = items,
    last' = "ApprovalReq",
    wasOpen' = openNow,
    sent' = sent,
    toolsMade' = toolsMade,
    users' = users,
    ended' = ended,
  }

  // The operator answers one of the requests that wait.
  action Answer = {
    val waiting = items.select(i => i.kind == "approval" and i.status == "pending")
    nondet k = waiting.indices().oneOf()
    nondet decision = Set("approved", "denied").oneOf()
    all {
      turn != 0,
      waiting.length() > 0,
      items' = setStatus(items, i => i.kind == "approval" and i.key == waiting[k].key, decision),
      turn' = turn,
      queue' = queue,
      fresh' = fresh,
      before' = items,
      last' = "Answer",
      wasOpen' = openNow,
      sent' = sent,
      toolsMade' = toolsMade,
      users' = users,
      ended' = ended,
    }
  }

  // The turn ends. Its unanswered requests expire, and the next queued turn starts.
  action TurnEnd = {
    nondet how = Set("completed", "failed", "interrupted").oneOf()
    val expired = setStatus(items, i => i.kind == "approval" and i.status == "pending" and i.turn == turn, "expired")
    val closed = if (asCode) expired
                 else setStatus(expired, i => i.kind == "tool" and i.turn == turn and isOpen(i), "interrupted")
    all {
      turn != 0,
      items' = closed.append(mk(closed.length() + 1, "turn_end", turn, how)),
      turn' = if (queue.length() > 0) queue.head() else 0,
      queue' = if (queue.length() > 0) queue.tail() else queue,
      ended' = ended.append(turn),
      fresh' = fresh,
      before' = items,
      last' = "TurnEnd",
      wasOpen' = openNow,
      sent' = sent,
      toolsMade' = toolsMade,
      users' = users,
    }
  }

  // Stratta adds a notice of its own.
  action Notice = all {
    items' = items.append(mk(nextId, "notice", 0, "info")),
    turn' = turn,
    queue' = queue,
    fresh' = fresh,
    before' = items,
    last' = "Notice",
    wasOpen' = openNow,
    sent' = sent,
    toolsMade' = toolsMade,
    users' = users,
    ended' = ended,
  }

  // The daemon restarts: the stored items are loaded with no live session.
  action Restart = {
    val unfinished = items.select(i => i.kind == "user" and
      items.select(e => e.kind == "turn_end" and e.turn == i.turn).length() == 0).length() > 0
    val anyPending = items.select(i => i.status == "pending").length() > 0
    val marked = setStatus(setStatus(items, i => i.kind == "approval" and i.status == "pending", "expired"),
                           i => i.kind == "tool" and isOpen(i), "interrupted")
    val codeResult = if (not(unfinished) and not(anyPending)) items
                     else marked.append(mk(marked.length() + 1, "notice", 0, "warn"))
    val ruleResult = if (openNow) marked.append(mk(marked.length() + 1, "notice", 0, "warn")) else marked
    all {
      items' = if (asCode) codeResult else ruleResult,
      turn' = 0,
      queue' = [],
      fresh' = fresh,
      before' = items,
      last' = "Restart",
      wasOpen' = openNow,
      sent' = sent,
      toolsMade' = toolsMade,
      users' = users,
      ended' = ended,
    }
  }

  action step = any {
    UserMsg,
    Delta,
    Final,
    ToolCall,
    ToolResult,
    ApprovalReq,
    Answer,
    TurnEnd,
    Notice,
    Restart,
  }

  // The same steps without a restart or a notice, for simulations that stay inside turns.
  action stepInTurns = any {
    UserMsg,
    Delta,
    Final,
    ToolCall,
    ToolResult,
    ApprovalReq,
    Answer,
    TurnEnd,
  }

  // The rules. Thirteen of the spike's fourteen; the fourteenth, that reloading the
  // stored items gives the same timeline, is about the code's storage format and is
  // checked by the driver that replays this model against the code.

  // 1. Every item has its own id.
  val idsUnique = items.indices().forall(i => items[i].id == i + 1)

  // 2. Items are only ever added at the end: no id or kind of an earlier item changes.
  val appendOnly = before.indices().forall(i =>
    i < items.length() and items[i].id == before[i].id and items[i].kind == before[i].kind)

  // 3. Every item has an id and a known kind.
  val itemShape = items.indices().forall(i => items[i].id >= 1 and KINDS.contains(items[i].kind))

  // 4. A request's label is never reused.
  val labelsNeverReused = approvals.indices().forall(i => approvals[i].label == i)

  // 5. Once a request is answered or expired, its status never changes.
  val answerIsFinal = before.indices().forall(i =>
    (before[i].kind == "approval" and before[i].status != "pending") implies items[i].status == before[i].status)

  // 6. A request waits only while its own turn is in progress.
  val pendingIsWhatWaits = items.indices().forall(i =>
    (items[i].kind == "approval" and items[i].status == "pending") implies (turn != 0 and items[i].turn == turn))

  // 7. A turn's end expires its unanswered requests.
  val turnEndExpires = ended.indices().forall(e => items.indices().forall(i =>
    not(items[i].kind == "approval" and items[i].turn == ended[e] and items[i].status == "pending")))

  // 8. A turn's end leaves none of its tool calls open.
  val turnEndClosesTools = ended.indices().forall(e => items.indices().forall(i =>
    not(items[i].kind == "tool" and items[i].turn == ended[e] and isOpen(items[i]))))

  // 9. A restart warns only if a turn was unfinished.
  val restartNoticeOnlyIfUnfinished = (last == "Restart" and not(wasOpen)) implies
    items.indices().forall(i => i >= before.length() implies not(items[i].kind == "notice" and items[i].status == "warn"))

  // 10. A restart leaves no request waiting and no tool call open.
  val restartLeavesNothingOpen = last == "Restart" implies items.indices().forall(i => not(isOpen(items[i])))

  // 12. The streamed text of each turn is kept whole and in order.
  val textConserved = sent.keys().forall(k =>
    items.foldl([], (acc, i) => if (i.turn == k._1 and i.kind == k._2) acc.concat(i.chunks) else acc) == sent.get(k))

  // 13. Each tool call has exactly one item.
  val oneItemPerTool = items.select(i => i.kind == "tool").foldl([], (acc, i) => acc.append(i.key)) == toolsMade

  // 14. No message and no turn end is lost.
  val nothingLost = and {
    items.select(i => i.kind == "user").length() == users,
    items.select(i => i.kind == "turn_end").foldl([], (acc, i) => acc.append(i.turn)) == ended,
  }

  // The rules the code keeps today, and all thirteen.
  val heldByCode = and {
    idsUnique, appendOnly, itemShape, labelsNeverReused, answerIsFinal, pendingIsWhatWaits,
    turnEndExpires, textConserved, oneItemPerTool, nothingLost,
  }
  val allRules = and { heldByCode, turnEndClosesTools, restartNoticeOnlyIfUnfinished, restartLeavesNothingOpen }

  // A bound for checkers that explore every state.
  val small = items.length() <= 6 and fresh <= 4
}
