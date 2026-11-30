# An approval resolution can overwrite an already final status

| | |
|---|---|
| What was checked | The spike’s “answer is final” rule against the timeline event reducer |
| Commit | `d69b11f7f6a65cb916241e48880358f5b1abeee5` |
| How | Read `md/analysis/2026-11-27-verification-design/spike/timeline_props_test.exs` and `core/lib/stratta/timeline.ex`; no duplicate-event test was run |
| Rechecked | 2026-11-29, read on Mark’s Mac |
| Reported | [Independent proposal review](../../../direction/2026/11/2026-11-29-stratta-beatcode-proposal-verification/outputs/stratta-beatcode-proposal-review/review.md) |

## Finding

- **Location:** `core/lib/stratta/timeline.ex`, the `reduce/3` clause for `:approval_resolved` (around line 254).
- **Expected:** Once a request is approved or denied, later events should not change its status, as the spike’s `answer_is_final` property states.
- **Observed:** The reducer derives `approved` or `denied` from each incoming event and merges that status into the indexed approval without checking that its old status is still `pending`. A later opposite resolution for the same request therefore changes the stored status.
- **Why it matters:** The code does not enforce finality for arbitrary repeated resolution events. Whether such duplicates are valid inputs from the production harness has not been established in this review, so this finding is conditional on that event being in the accepted input domain.
- **What would settle it:** Confirm and document the event contract. If duplicate resolutions are valid or can reach this reducer, add a test and preserve the first final status (or report the duplicate as invalid). If the harness guarantees at most one resolution, record that guarantee and test it at the boundary.
- **Status:** Open; input-domain condition not checked.
