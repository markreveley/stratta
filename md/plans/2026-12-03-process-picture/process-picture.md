---
type: plan
kind: exploration
---

# A picture of the running daemon

> Status: proposed · 2026-12-03

## Summary

Stratta's runtime is already a graph: a supervision tree, one process per thread, a
permission request that is a message waiting on a person, and PubSub topics that fan out
to every front end. This plan draws it, generated from the running system and never by
hand, at the level the operator thinks at (threads, requests, who is waiting on whom)
rather than process ids.

It is a picture to explain, not a canvas to build with. Three phases, cheapest first:
the tutorial's figure of one permission request regenerated from a traced test; a live
view of the daemon; and each counterexample from a property test of the daemon drawn as a
message sequence chart. A canvas for arranging threads into work waits on the
[graphs](../2026-11-26-graphs/graphs.md) plan, and the rules it would keep are written
down here so they are not lost.

## Why this exists

Kind: **exploration**.

The operator asked on 2026-12-03 whether a visual analogue of the BEAM could make Stratta
a compelling interface, to architect with or to explain. Nothing in the use of Stratta
has called for it. Two facts make it cheap to try and worth trying:

- The tutorial's section 3 follows one permission request in nine messages, and its
  figure (`fig-request`) is drawn by hand. Nothing checks that it still matches the code.
- The operator does not read the code, and the verification definition's fifth condition
  ([`md/glossary/verification.md`](../../glossary/verification.md)) asks for evidence
  whose cost to check does not grow with the change. A counterexample drawn as a sequence
  of messages between threads, requests and front ends is a candidate.

Others draw the BEAM already. Erlang's Observer shows an application's supervisor tree and
traces messages; Phoenix LiveDashboard shows applications as supervision trees; Livebook's
`Kino.Process` draws supervision trees (`sup_tree/2`) and sequence diagrams of process
messages (`seq_trace/3`) as Mermaid. All of them work at the level of process ids. What
none draws is the domain: "thread 2, waiting on you for 2a".

## What exists

Read from the code at `606b80d`, not run:

| part | where | in the picture |
|---|---|---|
| The tree | `Stratta.Application`: `Stratta.Supervisor`, one-for-one, over PubSub, the store, the thread registry, `Stratta.ThreadSupervisor`, the task supervisor and the socket | the frame |
| A thread | `Stratta.ThreadServer`, one per open thread, under `Stratta.ThreadSupervisor`, found by id; owns the Harness session and a task that reads its events | a node, named by slot and agent |
| A thread's state | a snapshot broadcast on `"thread:<id>"` | the node's state |
| The list | `"threads"`: a status per thread from each ThreadServer, and `:threads_changed` from `Stratta.Threads` | which nodes exist |
| A workspace's current thread | `"current"`, from `Stratta.Threads` | a mark on a node |
| Front ends | each socket client joins the topics it watches; the app's pages subscribe in the node | the watchers of a node |
| A request | an item in the timeline, answered through `Stratta.API` (`thread.approve`, `thread.deny`) | a message parked on the operator |
| Property tests | none: `core/test/` holds example tests | waited on by Phase 2 |

## Phases

### Phase 0: one request, from a trace (spike)

In a test in `core/` with the demo agent, trace the messages of one permission request
between Stratta's named processes and the session, from the agent's event to the answer,
with Erlang's tracing. Keep only messages that cross a process this plan names. Write
them as a Mermaid sequence diagram, with each message labelled by the domain event it
carries (an event, a snapshot, a status, an operation, an answer) from a small map kept
beside the test.

- **Compare** the result with the tutorial's figure in section 3, step by step.
- **Control:** remove one broadcast in a seeded copy and show that the diagram changes
  and the comparison fails; add a message with no label and show that the test fails.
- **Gate:** can the nine steps be generated without editing the output by hand? If yes,
  the figure can be generated from the test, and the tutorial gains a check. If not,
  write down what the trace could not show, and stop here.

### Phase 1: the daemon, live

A view in the composed-surfaces sense ([composed-surfaces](../2026-11-26-composed-surfaces/composed-surfaces.md),
after its Phase 1): threads by slot, each with its agent, its state (working, waiting on
the operator, idle, stopped) and the front ends watching it; each open request drawn as a
message parked on the operator, with how long it has waited once the decision-records
work records it. It reads what the daemon already publishes, through `Stratta.API` or the
socket, and does not trace a live daemon. If it needs a new operation, that is a change to
a contract `tui/` and other clients read, and is checked as one.

A restarted thread is drawn with what did not come back: a ThreadServer restarted by its
supervisor is alive, and the audit of the adversarial review found that it does not resume
the agent's conversation. Liveness is not drawn as health.

### Phase 2: counterexamples as charts

Once a property test runs against the daemon ([ARCHITECTURE](../../governance/ARCHITECTURE.md)
D4, and the PropertyDamage step in `next.md`), draw each shrunk counterexample as a message
sequence over the nodes of Phase 1, generated by the same code as Phase 0. The question:
can the operator say what went wrong from the chart alone? Try it on the first real
counterexample, and on one seeded on purpose.

### Not scheduled: a canvas

A surface on which the operator arranges threads into a piece of work is the work graph of
the graphs plan, and waits on it. If it is built, it keeps four rules:

- The arrangement is stored as canonical text: stable order and ids, no positions in its
  meaning, so a change is small and merges.
- It is reviewed as a visual diff of that text.
- Layout carries no meaning: moving a box changes nothing the daemon does.
- A line is followed on a fact the daemon records (a turn ended, a check passed, a request
  was answered), never on a model's reading of a sentence. Agents judge inside a thread;
  the daemon chooses the next one.

## What this does not do

- It adds no interface the operator works in: answering, sending and shipping stay where
  they are.
- It does not trace a running daemon outside tests.
- It does not draw process ids where a thread, a request or a front end can be named.

## Findings

None yet.
