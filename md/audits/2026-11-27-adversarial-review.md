# An adversarial review of the code, the plans and the documents

| | |
|---|---|
| Scope | All code in `core/`, `gui/` and `tui/`; `README.md`, `state.md`, `next.md`, the operator notes, the design commitments, the guide to the app and the terminal; the plans for authority, decision records, policy, telemetry, composed surfaces, pane threads, adversarial boundaries, thread environments, remote access and the agent approver, read in full. `gui-first` and the *What exists today* sections of `choice-requests`, `per-request-context`, `slash-commands`, `composer-editing` and `behaviour-shaped-ui`, read in part |
| Commit | `f102429`, checked 2026-11-27. Rechecked at `3c752b5` on 2026-12-03 |
| Ran it | Claude Fable 5.2, at the operator's request; rechecked by Claude Opus 5.5 |
| Method | Built and run where possible, read otherwise; each item says which. Erlang/OTP 28.1 built from source, Elixir 1.19.0, dependencies from git checkouts at the versions in `gui/mix.lock` (Jido Harness `891e09b`), Linux, as a user with no git identity. Scratch tests against the demo agent, not kept in the repository. The question asked of each item: does the code or document do what this repository says it does |

The findings are filed together in
[`md/issues/2026-12-03-adversarial-review.md`](../issues/2026-12-03-adversarial-review.md),
cited below as *issue, item N*. The fixes are
[the review-fixes plan](../plans/2026-12-03-review-fixes/review-fixes.md).

## The suites

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| `core/` compiles with no warning | run | held | not rerun |
| `core/` tests | run | held: 21 tests, no failure | held: 23 tests, no failure |
| `tui/` tests | run | 1 failure of 22 on a machine with no git identity | fixed in `986d034`, before this audit's recheck |
| `core/`'s flow test run alone, with no git identity | run | failed; it passed in the suite only because another test set the identity | fixed in `986d034` |

## Threads across a stop and a restart

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| A thread continued after a restart keeps its history | run | did not hold: a request stored as approved came back denied, its edit failed, and every item id appeared twice | fixed in `998ad88` |
| A restarted thread resumes the agent's conversation | run | did not hold: the provider's session id is never stored | did not hold. Issue, item 1 |
| Deleting a thread ends its agent session | run | did not hold: the session and the agent's process were still running | did not hold. Issue, item 2 |
| Stopping the server saves items inside the save delay | run | did not hold | did not hold. Issue, item 2 |
| A crashed thread process takes its session with it | read | did not hold | did not hold. Issue, item 2 |
| A thread can be read while its agent starts | run, with a 12 s start | did not hold: `thread.get` failed at 10.3 s | did not hold. Issue, item 8 |

## Answering requests

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| A failure never approves | run | did not hold: `"decision": "reject"` approved and the agent wrote its file | did not hold. Issue, item 3 |
| A request's label is never reused, and a used label is refused | run | held | not rerun |
| Labels carry across a restart (`a`, then `b`) | run | held | held |
| A request left unanswered is shown for what happened | read | did not hold: after ten minutes it is denied and shown as denied | did not hold. Issue, item 9 |

## Slots, projects and shipping

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| Each thread gets its own slot | run, eight parallel creates | did not hold: eight threads in one slot, eight projects for one folder | did not hold: two slots, six projects. Issue, item 4 |
| A commit takes only the thread's work | run, thread without a worktree | did not hold: it took the operator's untracked file | did not hold. Issue, item 5 |
| Push reports what it did | run, after the folder changed branch | did not hold: "up-to-date" reported as pushed, the commit not on the remote | did not hold. Issue, item 5 |
| Removing a project deletes no files, as the app and the guide say | run | did not hold: the worktree and uncommitted work were deleted | did not hold. Issue, item 6 |

## The terminal client

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| Agent text drawn in the terminal has its control sequences removed | run, every item kind and the dashboard | did not hold for eight paths; held for plans, turn ends, tool output and diff bodies | did not hold. Issue, item 7 |
| The title given to the opener is cleaned like the one given to the status hook | read | did not hold | did not hold. Issue, item 7 |
| An arrow key split across two reads is read as one key | run | did not hold: read as `esc`, which stops the turn | did not hold. Issue, item 9 |
| `y` and `n` answer only a request the operator has read | read | did not hold | did not hold. Issue, item 9 |

## The app and the data directory

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| Agent text in the app is escaped, links limited to `http` and `https` | read | held | not rechecked |
| The development app refuses a WebSocket from another origin | read | did not hold: `check_origin: false` | did not hold. Issue, item 9 |
| Transcripts are readable only by the operator | run | did not hold: files `rw-rw-r--` | did not hold. Issue, item 9 |
| The store writes each file whole | run | held: temporary file, then rename | not rerun |
| `core/` is tested against the same Harness as the app | read | did not hold: no lock file | did not hold; already [the CI issue](../issues/2026-11-28-ci-first-run.md), item 2 |

## Plans and documents

| item | how | result at `f102429` | at `3c752b5` |
|---|---|---|---|
| The grant planned for step 29 is unforgeable by an agent | read | did not hold: an agent running as the operator can read a 0600 file | did not hold. Issue, item 10 |
| Each slot of the planned decision record can be filled | read | did not hold for who answered, requests across a restart, and requests nobody answered | did not hold. Issue, item 11 |
| The app-first plan states what the app can do without a login | read | did not hold | did not hold. Issue, item 12 |
| The README names every agent the pinned Harness supports | read | did not hold: Oh My Pi missing | did not hold. Issue, item 13 |
| The choice-requests plan lists every request status | read | did not hold: `expired` missing | did not hold. Issue, item 14 |
| What `state.md`, the adversarial-boundaries plan and the Habitat analysis say of today's code | read, each statement against the code | held | not rechecked |
| Step 38's prediction that `terminate/2` does not run | run | held: both cases fail | held |

## Fixes that followed

| fix | commit |
|---|---|
| Item ids counted per thread and carried across a restart | `998ad88` |
| Each test's repository carries its own git identity | `986d034` |

Both were made for their own reasons, not in answer to this audit. Everything else is
open in the issue and planned in the review-fixes plan.

## Not checked

- The app was not built or run: Hex was unreachable and it needs thirteen more packages.
- No real agent was run; every run used the demo agent. Items 1 and 8 may look different
  with Claude Code or Codex.
- Nothing was run on macOS.
- The plans `claim-graph`, `context-queries`, `code-mode-orchestrator` and
  `terminal-hyperlinks` were not read. Nor was anything added after `3c752b5`.
- Whether a browser today lets a page re-pointed at `127.0.0.1` reach the development
  app.
