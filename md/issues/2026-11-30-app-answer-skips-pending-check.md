# The app's answer path skips the check that a request is still waiting

| | |
|---|---|
| What was checked | Where an answer to a permission request is checked, on each of the two paths in |
| Commit | `c302bf5` |
| How | Read `core/lib/stratta/api.ex` (`thread.approve`), `core/lib/stratta/thread_server.ex` (`respond_approval` and its `handle_call`), `core/lib/stratta/timeline.ex` (`resolve_approval`) `gui/lib/stratta_web/live/app_live.ex` (the `"approval"` event) and `gui/lib/stratta_web/components.ex` (the approval item's buttons). Nothing was run. `Jido.Harness`'s `Session.respond_approval` was not read |
| Reported | The thread filed in direction at `2026/11/2026-11-30/outputs/stratta-test-libraries/`, while writing ARCHITECTURE section 4 |

## Finding

- **Location:** the checks are in `Stratta.API`'s `thread.approve`; the app's `handle_event("approval", ...)` in `app_live.ex` calls `ThreadServer.respond_approval/3` directly.
- **Expected:** an answer goes only to a request that is still waiting, whichever way it comes in (ARCHITECTURE, section 4, rule 5).
- **Observed:** `thread.approve` finds the request in the thread and refuses one that is not `pending`. The app passes the `request_id` its page sends straight to `ThreadServer.respond_approval/3`, which hands it to the session and, if the session accepts it, marks the item with `Timeline.resolve_approval/3`. Neither of those checks the item's status. The app's page shows the buttons only on a waiting request (`components.ex`, around line 118), so the check is in the page, not the core: a page drawn before the request expired still sends the answer.
- **Why it matters:** the one rule about answers that exists today lives on one of the two paths. A rule added later on the operations, such as the grant in [the delegated-authority plan](../plans/2026-11-25-delegated-authority/delegated-authority.md), would miss the app the same way. Both paths meet at `ThreadServer.respond_approval/3`.
- **What would settle it:** a test that answers an expired or already answered request through `ThreadServer.respond_approval/3` and shows the item's status changing, then the check moved into the thread's process so both paths keep it. Whether `Session.respond_approval` refuses such an answer on its own is part of the question.
- **Read since, at Stratta `5ea3831` and Jido Harness `891e09b`, not run:** Harness's session worker keeps its own map of waiting requests and returns `{:error, :not_found}` for an id that is not in it (`lib/jido_harness/session/worker.ex`), and `ThreadServer` marks the item only on `:ok`. So the status probably does not change on the app's path today. The rule is then kept by Harness and not by Stratta, the app discards the refusal, and no test covers it.
- **Status:** Open; read, not run. To be settled by the OpenSpec change [`answer-only-waiting-requests`](../../openspec/changes/answer-only-waiting-requests/proposal.md), step 5 of `next.md`.
