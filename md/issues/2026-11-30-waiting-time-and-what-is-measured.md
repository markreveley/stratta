# Waiting time cannot tell deciding from being away, and no plan says what the decision measures are for

| | |
|---|---|
| What was checked | What the plans for decision records and decision measures say waiting time shows, and what any plan says the measures are meant to improve |
| Commit | `b59df68`; the lines quoted are unchanged at `03f05fe` |
| How | Read, not run: [`decision-telemetry.md`](../plans/2026-11-25-decision-telemetry/decision-telemetry.md), [`decision-records.md`](../plans/2026-11-25-decision-records/decision-records.md), [`agent-approver.md`](../plans/2026-11-25-agent-approver/agent-approver.md), [`choice-requests.md`](../plans/2026-11-26-choice-requests/choice-requests.md). None of it is built, so there was nothing to run |
| Rechecked | not yet |
| Reported | here only; no tracker entry. Raised by the operator on 30 November 2026 in a thread about a claims layer over direction ([session](https://claude.ai/code/session_019EzEoJRDnk3WDvCWpprEzk)) |

## 1. Waiting time is read as what answering costs, and an absence counts the same as a hard decision

- **Location.** `decision-telemetry.md`, *Why this exists*: "Waiting time per request, split into the agent's part and the operator's, is the useful number: one piece of evidence on what answering requests costs." It is the one measure that plan labels a **need**. `decision-records.md`, *Why this exists*, gives the same reason for recording the two times. The measure is repeated in `next.md` (the decision-records and decision-telemetry steps) and in the tutorial's section on measures.
- **Expected.** A measure labelled a need shows what it is used to show.
- **Observed.** The record holds two times, when a request arrived and when it was answered, and the measure is the gap. Nothing separates the time the operator spent deciding from the time the operator was not there. The operator's example: "What happens if I just stop working for 12 hours? The Strata could mark a 12-hour delay on a permission request as being some sort of inefficiency, when it might be just that I left." The plan says how the gap is split between the agent and the operator, and does not say how either part is found.
- **What the plan already says.** It hedges the reading: the wait "is not a claim that the time is wasted". The two times are harmless facts. The weak step is from the gap to "what answering requests costs".
- **Measures named in the thread, none decided.** The number of exchanges between a proposal and its ruling, which is the operator's suggestion ("how much back and forth discussion needs to be had before a decision can be made") and does not change when the operator is away. The time from when a front end first showed the request to the answer, which needs the front end to report that. How often a kind of request is approved unchanged.
- **Status.** Open.

## 2. No plan says what the measures are for, and the plans that would use them lean toward answering less

- **Location.** `decision-telemetry.md`, *Why these measures*: "None is a target, and what would count as good or bad for any of them has not been decided." `decision-records.md`: "Policy, the reviewer and much of the authority work assume that answering requests is a burden." `agent-approver.md`: "No request in attended use has been a burden to answer."
- **Expected.** A statement of what Stratta is trying to improve by measuring decisions, so that a measure can be judged against it.
- **Observed.** The plans the measures feed (rules that answer, an agent that approves, delegated authority) all reduce how often the operator answers. No plan names the operator's understanding of what was approved as something to protect, and no plan has a measure for, or a guard against, approval without reading. The nearest is *automatic share*: of the requests a rule answered, "how many of those the operator later marked as wrong".
- **The operator's statement, 30 November 2026.** Stratta is an observability and development framework, and its visibility should help eliminate rubber-stamping. A kind of request that is always answered yes could be answered by a rule, but if the operator was rubber-stamping, the rule encodes a flawed system: "it would imply that there needs to be some sort of improvement to the system."
- **A mechanism the operator already has.** Restate to ratify, in [rtr](https://github.com/markreveley/rtr) (matter `m0017`, read at `9d86309`): no ratification without a restatement in the operator's own words. That matter claims evidence of comprehension that raises the cost and visibility of rubber-stamping, not proof. [`choice-requests.md`](../plans/2026-11-26-choice-requests/choice-requests.md) already lets a request allow a free-text answer beside its options, which is where a restatement would arrive.
- **Why it matters.** Without a stated aim, waiting time and automatic share will be read as "lower is better", and the rules and the approver will be built toward that.
- **Status.** Open. What the measures are for is the operator's to decide.
