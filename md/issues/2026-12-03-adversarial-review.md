# An adversarial review: restart, answers, shipping, the terminal and four plan claims

| | |
|---|---|
| What was checked | The code of `core/`, `gui/` and `tui/`, the plans and the documents |
| Commit | Reviewed at `f102429` on 2026-11-27. Every item below rechecked at `3c752b5` on 2026-12-03 |
| How | Each item says **run** or **read**. Run: Erlang/OTP 28.1 built from source, Elixir 1.19.0, dependencies from git checkouts at the versions in `gui/mix.lock` (Jido Harness `891e09b`), Linux, as a user with no git identity of its own. Scratch tests against the demo agent; they are not in the repository. The app was not run, no real agent was run, and nothing was run on macOS |
| Rechecked | 2026-12-03 at `3c752b5`: the suite in `core/` passes (23 tests). One finding from the review is fixed and left out here, item ids repeating after a restart (fixed in `998ad88`): a thread continued across a restart now keeps its first request approved and its ids distinct |
| Reported | [The audit](../audits/2026-11-27-adversarial-review.md) lists every item checked and its result; no tracker entry. The work is [the review-fixes plan](../plans/2026-12-03-review-fixes/review-fixes.md) |

Items 1 to 9 are defects in the code. Items 10 to 14 are claims in plans or documents that
the code or another document here contradicts.

## 1. A restarted thread does not resume the agent's conversation (run)

- **Location.** `core/lib/stratta/thread_server.ex`, `start_session/4`, the line that puts
  `provider_session_id` on the thread.
- **Expected.** The README lists picking a thread up later. A provider that can load a
  session (the demo agent's adapter says it can) is given the id it had before.
- **Observed.** The id is read once, when the session is ready, before the harness has
  learnt it. After one turn the harness held `demo-777c8f74ac38`; the thread, in memory
  and on disk, held `nil`. After the thread's process was stopped and a message sent, a
  new provider session was used (`demo-d5ace30b77f8`) and no notice said so.
- **Why it matters.** The transcript then shows a history the agent no longer has. Only
  the demo agent was run; the code path is the same for every provider.

## 2. Stopping a thread's process neither ends its session nor saves its last items (run)

- **Location.** `thread_server.ex`: `terminate/2`, and `init/1`, which does not trap
  exits. The same finding as [the terminate issue](2026-11-27-thread-server-terminate.md),
  now run, and step 28 of `next.md`.
- **Observed.** 1.5 s after `Threads.delete_thread/1` the harness session was still
  `:idle` and three `demo_acp.py` processes were running. A notice added inside the
  400 ms save delay was not on disk after the supervisor stopped the server.
- **Also read, not run.** A thread process that crashes restarts (`restart: :transient`)
  with no session id, shows the thread as not running, and the old session carries on.
- **What would fix it, read not run.** `Jido.Harness.Session.start/3` takes `owner:` and
  closes the session when that process exits, a kill included. Stratta does not pass it.
  Trapping exits would make `terminate/2` save on an orderly stop. Neither saves the
  last 400 ms when the virtual machine is killed.

## 3. An answer whose decision is not exactly `deny` approves (run)

- **Location.** `core/lib/stratta/api.ex`, `thread.approve`:
  `decision = if args["decision"] == "deny", do: :deny, else: :approve`.
- **Observed.** `thread.approve` with `"decision": "reject"` returned
  `"decision": "approve"`, and the demo agent wrote its file.
- **Why it matters.** The rule that a failure never approves is stated in the plans. A
  client in a second language (step 16) and options on a request (step 21) make a
  mistyped or unknown value more likely. The app sends only `approve` or `deny`.

## 4. Threads created at the same moment share a slot, and one folder becomes several projects (run)

- **Location.** `core/lib/stratta/threads.ex`, `next_slot/0` and `add_project/1`. Each
  reads `state.json`, then writes it, from the caller's process, with nothing between.
- **Observed.** Eight `threads.create` calls in parallel for one new folder: eight
  threads in two slots, and six project records for the folder.
- **Why it matters.** `2a` then names whichever of two threads the list returns first.

## 5. Push from a thread with no worktree commits the operator's files and can report a push that did not happen (run)

- **Location.** `threads.ex`, `commit/2` and `push/1`; `core/lib/stratta/git.ex`,
  `git add -A` and `git push -u origin BRANCH`. A thread's `branch` is fixed when the
  thread is created.
- **Observed.** A thread made with `worktree: false` in a folder on `main`: the commit
  took in an untracked file of the operator's that the agent never touched, and the push
  moved `origin/main`. After the operator switched the folder to another branch and the
  thread committed again, push answered `Everything up-to-date` and was reported as
  done; the new commit was not on the remote.
- **Read, not run.** `ship` runs the same push, then asks `gh` for a pull request whose
  head is the base branch.

## 6. Removing a project deletes its threads' worktrees, uncommitted work included (run)

- **Location.** `threads.ex`, `remove_project/1` through `delete_thread/1`;
  `git.ex`, `git worktree remove --force`. The wording is in
  `gui/lib/stratta_web/live/app_live.ex` (the confirm dialog) and
  `md/docs/app-and-terminal.md` line 73.
- **Observed.** After `remove_project/1` the thread's worktree and an uncommitted file in
  it were gone. Both the dialog and the guide say "Files are not deleted".

## 7. Text from an agent reaches the operator's terminal with its escape sequences (run)

- **Location.** `tui/lib/stratta/tui/render.ex`: `fit/2` replaces C0 controls; `wrap/2`
  and `ansi/2` pass text through. `tui/lib/stratta/tui/open.ex` gives the opener a
  title that is not cleaned; `status.ex` cleans the title it gives the status hook.
- **Observed.** A string holding a clipboard write (OSC 52), a clear-screen and a title
  change came through unchanged in assistant text, thinking, notices, the user's text,
  tool titles, request titles, diff paths, and thread and request titles in the
  dashboard. Plans, turn ends, tool output and diff bodies were clean.
- **Why it matters.** It needs no hostile agent: one that quotes escape codes garbles
  the screen. It answers a question the adversarial-boundaries plan leaves open, whether
  every path that draws agent text cleans it. Not every path does.

## 8. A thread cannot be read while a slow agent starts (run)

- **Location.** `thread_server.ex`, `await_ready`, which sleeps inside the thread's
  process for up to 15 s, while `Stratta.API`'s calls to that process give up at 10 s.
- **Observed.** With the agent's start delayed 12 s, `thread.get` failed after 10.3 s
  with "The daemon took too long to answer."
- **Read, not run.** `await_ready` gives up on a session that is still starting without
  closing it. In the app the same wait is an uncaught exit inside the LiveView. How long
  real agents take to start was not measured.

## 9. Five smaller defects in the terminal client, the daemon and the app

- **A split arrow key stops the agent (run).** `tui/lib/stratta/tui/keys.ex`: `"\e"`
  then `"[A"` in two reads parse as `:esc`, then the characters `[` and `A`. In the viewer
  `esc` stops a running turn. Most likely over SSH.
- **`y` and `n` answer a request on one keypress (read).** `viewer.ex` takes the key
  whenever the composer is empty. A request that arrives as the operator starts a word
  that begins with `y` or `n` is answered before it is read.
- **A request left for ten minutes is denied, and is shown as if the operator denied it
  (read).** `build_request/2` sets `approval_timeout_ms` to ten minutes; the harness then
  answers deny with the reason `timeout`, and the timeline shows "denied".
- **The data directory is readable by other accounts (run).** Only the socket is set to
  0600. `Stratta.Store` creates the directory and files with the default permissions;
  in the run they were `rw-rw-r--`.
- **The development app accepts a WebSocket from any origin (read).**
  `gui/config/dev.exs` sets `check_origin: false`, and the README's way to start the
  app runs that configuration. Nothing checks the Host header either. Whether a browser
  today lets a page re-pointed at `127.0.0.1` reach it was not tested.

## 10. The grant in step 19 is called unforgeable, and the agent can read it (read)

- **Location.** [`delegated-authority.md`](../plans/2026-11-25-delegated-authority/delegated-authority.md),
  *The order of work*, item 1: "An unforgeable local grant. A secret in the data
  directory, mode 0600 ... Closes the documented hole". Step 19 of `next.md` repeats it
  and ends when step 15's two reproductions are refused.
- **Contradicted by.** The hole is a process running as the operator, and such a process
  can read a file of the operator's with mode 0600. The adversarial-boundaries plan
  already lists `read-secret`, reading the grant secret, as a behaviour to test.
- **Why it matters.** Step 19's exit test can pass while one `cat` reopens the hole. What
  Phase 1 delivers is narrower: it stops accidents and other accounts. How to word that
  is the operator's.

## 11. The decision record has three slots nothing fills today (read)

- **Location.** [`decision-records.md`](../plans/2026-11-25-decision-records/decision-records.md),
  *Design* and Phase 1.
- **Who answered.** The plan has the client "identified the way the socket already
  identifies callers". The socket identifies no caller.
- **A request answered after a restart.** Phase 1's tests include one. A request does not
  survive a restart: `Timeline.close_dangling/1` marks it `expired` and the session is
  gone.
- **Requests nobody answered.** The record is written when a request is answered. One
  that times out (item 9) is stored as a denial, and one that expires with its turn has
  no record, so waiting time leaves out the longest waits.

## 12. The app-first plan understates what the app can do without a login (read)

- **Location.** [`gui-first.md`](../plans/2026-11-25-gui-first/gui-first.md), Design 7:
  a shell in a web page "raises the cost of the missing login from 'someone can read my
  threads' to 'someone can run commands as me'".
- **Contradicted by.** The app already starts any installed agent, in any folder, in any
  approval mode, with any prompt, and answers its requests. Item 9's origin check bears
  on that today.

## 13. The README names eleven agents; the pinned Harness has twelve (read)

- **Location.** `README.md`, first paragraph. Harness at `891e09b` also has an adapter
  for Oh My Pi (`omp.ex`).

## 14. The choice-requests plan gives three request statuses; the code has four (read)

- **Location.** [`choice-requests.md`](../plans/2026-11-26-choice-requests/choice-requests.md),
  *What exists today*: `pending`, then `approved` or `denied`. `timeline.ex` also sets
  `expired`. The section is dated to `412ac68`, before the restart handling was read.
