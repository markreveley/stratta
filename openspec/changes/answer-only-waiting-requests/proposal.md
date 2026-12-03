# Proposal

## Why

Stratta holds a permission request until someone answers it. The rule that an answer
goes only to a request that is still waiting is written once, in `Stratta.API`'s
`thread.approve`. The app does not go through that operation: it calls the thread's
process directly, so the app's answers skip Stratta's own check
([the issue](../../../md/issues/2026-11-30-app-answer-skips-pending-check.md),
[ARCHITECTURE section 4, rule 5](../../../md/governance/ARCHITECTURE.md#4-boundaries-and-invariants)).

What happens today on that path, read and not run, at Stratta `5ea3831` and Jido Harness
`891e09b`: Harness keeps its own list of waiting requests and answers
`{:error, :not_found}` for one that is not in it, and the app discards that result. So
the rule probably holds today, because of a library and not because of Stratta, and
nothing tests it. `core/` has no lock file, so its tests run against whatever Harness's
`main` is that day.

This is also the first change made through OpenSpec here, chosen by the operator on
2026-12-02 as the spike for the method: one rule, small enough to follow from the
requirement to the test.

## What Changes

- A first spec, `permission-requests`, with one requirement: an answer reaches only a
  request that is waiting, whichever way the answer comes in.
- Tests that give an answer to a request that has been answered, to one that expired
  and to one that never existed, through the thread's process (the path the app uses)
  and through `thread.approve`. They are run against the code as it is first, and what
  they show is written down before anything is changed.
- The check moves into the thread's process, the one place both paths meet, so that the
  rule is Stratta's own and no longer depends on what Harness refuses.
- Nothing changes for an answer to a waiting request. The messages `thread.approve`
  gives when it refuses stay as they are.

## Capabilities

### New Capabilities

- `permission-requests`: how a permission request an agent makes is held and answered.
  This change gives it its first requirement; the grant, the choice of options and the
  decision record would add theirs later.

### Modified Capabilities

None. There is no spec yet.

## Impact

- `core/lib/stratta/thread_server.ex`: the answer path, `respond_approval/3`.
- `core/lib/stratta/api.ex`: `thread.approve` keeps naming the request and wording the
  refusal; whether it keeps its own copy of the waiting check is in `design.md`.
- `core/test/`: new tests.
- `gui/` and `tui/`: no change to what they send. The app still discards the result of
  an answer; whether a refused answer should be shown in the app is an open question in
  `design.md` and is not part of this change.
- No change to the socket's frames or to the files under `~/.stratta`.
- The tutorial describes the answer path; a section that quotes changed code is updated
  in the same commit (`AGENTS.md`).
