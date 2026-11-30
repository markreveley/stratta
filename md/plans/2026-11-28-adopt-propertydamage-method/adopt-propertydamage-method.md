---
type: plan
kind: need
---

# Adopt PropertyDamage's method

> Status: accepted · 2026-11-30 · from [borrowing its method whole](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-borrowing-property-damage/borrowing-property-damage.md) and [the wider comparison](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-methods-compared/methods-compared.md)

## Summary

The operator has decided that Stratta is built by the method PropertyDamage's repository
uses: behaviour specified in OpenSpec, a gate of commands every change must pass,
evidence rules, a second reader on each change, a pinned toolchain, and its library for
testing the daemon with generated sequences. This plan puts that in place in an order
that does first what needs no particular machine.

It replaces [the verification plan](../2026-11-27-verification/verification.md), which is
dropped.

## Why this exists

Kind: **need**. Facts in the repository at `644cb13`: nothing runs the tests
automatically; seeded bugs in the timeline pass every test about a third of the time; six
findings are open against the timeline
([the issues](../../issues/README.md)).

The method is the operator's decision, made on 28 November 2026 on three analyses. It was
not chosen from use: Stratta has not been used for real work, and PropertyDamage's
library has not been run here.

The order of the phases is the drafting agent's.

## Decisions

Accepted decisions are in [`ARCHITECTURE.md`](../../governance/ARCHITECTURE.md#5-decisions)
(repo-template R27). D5 stays here because it is proposed. D3 and D6 stay until the
operator says whether each is his decision: the record does not show who made them.

- **D1.** Moved to [ARCHITECTURE D1](../../governance/ARCHITECTURE.md#d1-the-method-is-propertydamages-whole).
- **D2.** Moved to [ARCHITECTURE D2](../../governance/ARCHITECTURE.md#d2-openspec-sits-at-the-root-as-the-tool-ships).
- **D3. What plans and steps are for.** A plan in `md/plans/` and a step in `next.md` say
  what is next and why. An OpenSpec change is how one step's behaviour is specified and
  carried out. `state.md` and `next.md` stay the handoff.
- **D4.** Moved to [ARCHITECTURE D3](../../governance/ARCHITECTURE.md#d3-the-method-and-the-library-are-separate-commitments).
  Which library tests what is [ARCHITECTURE D4](../../governance/ARCHITECTURE.md#d4-generated-tests-streamdata-for-the-pure-modules-propertydamage-tried-on-the-daemon-from-a-pinned-commit).
- **D5. The second reader.** Proposed, and the operator's to decide:
  [a second reader](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-28-spec-systems-openspec-lean/outputs/stratta-second-reader/second-reader.md).
- **D6. What the method lacks is added only on evidence**: checks held back from the
  coding session, seeded bugs in the code, a check of the front ends, review rules read
  from the base branch.

## Phases

### Phase 1: the gate

The evidence rules and the rule against piping a gate command are in `AGENTS.md` as of
this plan.

1. Done. A CI workflow runs, in each of the three apps, on the versions Stratta
   requires: two compiles with warnings as errors, the format check, the tests.
   [`md/docs/ci.md`](../../docs/ci.md) says what it runs and the reason for each choice;
   its control showed every check can fail; and its first run was the suite's first on
   those versions ([the report](../../tested/2026-11-28-0046-ci-first-run.md),
   [what it found](../../issues/2026-11-28-ci-first-run.md)).
2. `.tool-versions` with one exact Elixir and Erlang/OTP, once the operator has said
   what his machine runs.
3. `mix credo --strict` in the gate, after one run of it has been read.
4. From the first run: a `core/mix.lock`, so the three apps are tested against one
   version of Harness.
5. The tutorial's checks and the layout check as a fourth job. Proposed by the drafting
   agent; today agents run them by hand.

### Phase 2: the first spec

`openspec/specs/timeline/spec.md`, written from the fourteen rules the spike used
([its scripts](https://github.com/markreveley/direction/tree/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-verification-design/spike/)) and the operator's
answers on open tool calls and on events the fold cannot read. Then each open item in
[the fold issue](../../issues/2026-11-27-timeline-fold.md) is fixed as an OpenSpec
change, with its test shown failing first.

### Phase 3: the library

On the operator's machine, with him present: PropertyDamage through its interview skill
on the smallest subsystem with a rule he fears breaking, from the commit
[ARCHITECTURE D4](../../governance/ARCHITECTURE.md#d4-generated-tests-streamdata-for-the-pure-modules-propertydamage-tried-on-the-daemon-from-a-pinned-commit)
pins. It is a step in `next.md` and says yes or no.

### Phase 4: the second reader

Whatever D5 becomes.

### Phase 5: the other specs

One per domain, written when a step first touches that domain, not all at once.

## What would reopen this

From the comparison: the library is abandoned or keeps breaking its interface;
OpenSpec's ceremony costs one operator more than it returns; a defect met in use is of a
kind none of this could catch.
