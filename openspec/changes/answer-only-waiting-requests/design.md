# Design

## Context

See `proposal.md` for why. The facts that shape the approach, all read and none run, at
Stratta `5ea3831` and Jido Harness `891e09b`:

- Two paths give an answer. `thread.approve` in `core/lib/stratta/api.ex` finds the
  request in the thread's timeline, refuses one that is not `pending`, and then calls
  `Stratta.ThreadServer.respond_approval/3`. The app's `"approval"` event in
  `gui/lib/stratta_web/live/app_live.ex` calls `respond_approval/3` directly and
  discards what it returns.
- `respond_approval/3` hands the answer to `Jido.Harness.Session.respond_approval/3`
  and marks the timeline item only when that returns `:ok`. It does not look at the
  item's status.
- Harness's session worker keeps a map of waiting requests and returns
  `{:error, :not_found}` for an id that is not in it
  (`lib/jido_harness/session/worker.ex`). A thread with no session returns
  `{:error, :no_session}`.
- `core/` has no `mix.lock`, so its tests fetch Harness's `main` as it is that day.

## Goals / Non-Goals

**Goals:**

- The rule is tested on both paths, and each test has been seen to fail or its control
  has been seen to fail (`AGENTS.md`, the evidence rules).
- The rule is enforced in Stratta's own code, in one place.

**Non-Goals:**

- Who may answer. That is the grant, in the delegated-authority plan.
- More than two answers. That is the choice-requests plan.
- Showing a refused answer in the app.
- Changing any message `thread.approve` gives today.

## Decisions

1. **Characterise before changing.** The first tests are written against the code as it
   is and their results recorded in `md/tested/`. The issue says the app's path can
   change the status of a request that is no longer waiting; the reading above says
   Harness refuses first. Only a run settles which, and the two results lead to
   different evidence:
   - A test fails: that is the failing-first test of the fix.
   - Every test passes: the rule holds because of Harness. The tests are then detectors,
     and each needs a control. The control is a stand-in for the session that accepts
     every answer; with it, the tests must fail before the check is moved and pass
     after.
2. **The check goes in the thread's process.** `respond_approval/3` looks the request up
   in the thread's timeline and refuses unless its status is `pending`, before the
   session is called. Both paths meet there. The alternative, a check in each front
   end, is one check per client and is how the gap arose. The alternative of leaving it
   to Harness makes a rule of Stratta's depend on a library's internals, on a branch
   that is not pinned.
3. **`thread.approve` keeps finding and naming the request.** It resolves a label such
   as `2a`, refuses when several are waiting and none is named, and words the refusal
   for a person. Its own look at the status stays, because it is what produces the
   message "2a was already approved." The thread's process is the check that cannot be
   skipped; the operation's is the one that explains.
4. **What the thread's process returns when it refuses.** `{:error, :not_pending}` for a
   request that is in the thread and not waiting, and `{:error, :not_found}` for one
   that is not in the thread. These are new values on an internal function, not on the
   socket.

## Risks / Trade-offs

- [The timeline and Harness disagree about whether a request is waiting, for example
  after the timeline marks a request expired and before Harness drops it] → the
  thread's process refuses on the timeline's word, which is what the operator sees. A
  test covers an answer that arrives after the turn has ended.
- [A control that replaces the session is a stand-in, and a stand-in can be wrong] →
  keep it to one function that returns `:ok`, and say in the test report that the
  control exercises Stratta's check and not Harness.
- [The tutorial quotes `respond_approval`] → `check_excerpts.py` fails if a quoted
  excerpt changes; update the section in the same commit.

## Open Questions

- Should the app show a refused answer? Today it shows nothing. This does not change
  the requirement or the tasks, and is the operator's to decide later.
