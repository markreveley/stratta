# The replay report calls a seven-field projection the whole thread

| | |
|---|---|
| What was checked | The replay coverage claim in the architecture proposal and the Quint driver’s state adapter |
| Commit | `d69b11f7f6a65cb916241e48880358f5b1abeee5` |
| How | Read `md/analysis/2026-11-28-spec-and-verification-architecture/spec-and-verification-architecture.md` §4.5 and `md/analysis/2026-11-28-spec-and-verification-architecture/trial/replay/timeline_driver.ex`; not rerun |
| Rechecked | 2026-11-29, read on Mark’s Mac |
| Reported | [Independent proposal review](../../../direction/2026/11/2026-11-29-stratta-beatcode-proposal-verification/outputs/stratta-beatcode-proposal-review/review.md) |

## Finding

- **Location:** Proposal §4.5 says the replay’s gain comes from “comparing the whole thread after every step.”
- **Expected:** The description should name the state actually compared, or the adapter should compare the whole claimed state.
- **Observed:** `Trial.TimelineDriver.project/1` returns only `id`, `kind`, `turn`, `status`, `label`, `key`, and `chunks` for each item. It does not include all item fields or compare the driver’s queue, turn, sequence counters, tool map, approval map, or other internal timeline state. The model also restricts the generated event domain.
- **Why it matters:** The 47/81 mutation result describes this selected projection and these traces. It does not show that the replay checks the whole thread or every relevant mutation.
- **What would settle it:** Narrow the claim to the projected fields and publish the projection alongside the result, or extend the projection to the intended state and rerun the same mutants and controls.
- **Status:** Open. S4/S5 were not independently rerun in the 2026-11-29 review because the connector checkouts and trace artifacts were not retained and GitHub DNS failed.
