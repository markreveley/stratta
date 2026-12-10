---
type: plan
kind: experiment
---

# What the method leaves open: races, weakened checks, traces and tiers

> Status: proposed · 2026-12-03

## Summary

Stratta is built by PropertyDamage's method
([ARCHITECTURE D1](../../governance/ARCHITECTURE.md#d1-the-method-is-propertydamages-whole)),
and the steps in `next.md` put it in place. Five things that bear on trusting code
nobody reads are in no plan and no step:

1. Nothing tells the operator when a change weakens a check: a test deleted or made to
   assert less, a skip tag, a gate command loosened.
2. Nothing tests races. ARCHITECTURE D4 says so, and a review has since run one.
3. Nothing records where a requirement came from, so a scenario an agent wrote and the
   operator never read is tested as if he had asked for it.
4. Nothing checks mechanically that every scenario in a spec has a test, and every test
   that names a scenario names one that exists.
5. Nothing says how much verification a change gets. A change to a README and a change
   to the path that answers requests go through the same steps.

Each phase below takes one of them. None adds any part of the method that
[ARCHITECTURE D6](../../governance/ARCHITECTURE.md#d6-what-the-method-lacks-is-added-only-on-evidence)
defers until evidence calls for it: held-back checks, seeded bugs as a routine, a check of
the front ends, review rules read from the base branch. Where a phase is near one of
those, it says so, and it starts by gathering evidence rather than by building.

## Why this exists

Kind: **experiment** for the plan, and per phase as each says. The question: do these
five gaps cost anything in practice? Each phase is built to answer that either way.

The evidence, from this repository at `7410542`, read and not run here:

- **Races.** ARCHITECTURE D4: "Races between a thread's process, the socket and
  subscribers are tested by neither library chosen here." The adversarial review ran
  eight `threads.create` calls in parallel for one new folder and got eight threads in
  two slots and six project records
  ([the issue](../../issues/2026-12-03-adversarial-review.md), item 4). Step 16 fixes
  that one race with its own test. Nothing looks for the others.
- **Weakened checks.** None seen in this repository; no one has looked. Outside it,
  coding agents have been measured passing tests they could not pass honestly by
  deleting or special-casing them (ImpossibleBench, ICLR 2026). CI does not stop a push
  to `main` ([`md/docs/ci.md`](../../docs/ci.md)), so a weakened check lands and only a
  reader would notice.
- **Where a requirement came from.** `state.md`: the operator approved the rule of the
  first change, `answer-only-waiting-requests`, and has not read its scenarios. Step 5
  asks him to read them first. Nothing marks, for a later spec, which scenarios he has
  read.
- **Traces.** That change's `tasks.md`, item 1.3, checks by hand that the test report
  names a result for each scenario. Its review brief, item 2, asks the second reader to
  find a scenario no test exercises. Both are the same check made by reading. A naming
  check exists only inside the model-layer proposal, which waits on step 12.
- **Tiers.** None of the plans, ARCHITECTURE or `AGENTS.md` scales verification by what a
  change touches. Step 11 decides how a second reader sees "each change".

The analysis this plan comes from is `stratta-verification-process` in the archive repo.
It first read the repository at `f102429`, before the method was chosen, and was updated
against `7410542`. Every order, size and threshold below is the drafting agent's
suggestion ([design commitments](../../docs/design-commitments.md), 4).

## Phases

The phases are independent. Step 18 of `next.md` holds the two that need nothing.
The others are listed with what they wait on.

### Phase 1: a report of weakened checks (experiment; small; needs nothing)

1. **Look back first.** Over this repository's history on `main`, list every commit
   that weakened a check, and whether its message said so. A weakening is one of these:
   - a test deleted or renamed;
   - an assertion removed, or replaced by one that accepts more;
   - `@tag :skip`, `@moduletag :skip` or an exclusion added to `test_helper.exs`;
   - one of the gate's four commands changed or removed;
   - a CI job made advisory (`continue-on-error`), dropped, or limited to fewer branches;
   - `.formatter.exs` loosened;
   - a property's run count lowered.

   Write the list into this plan's Findings. If it is empty, and nothing in steps 5 and
   14 adds to it, that is evidence the report is not needed yet. Say so, and stop
   here unless the operator says otherwise.
2. **The report.** If the look-back finds any, or the operator wants it anyway: a
   script, `bin/weakened_checks.sh BASE HEAD`, that lists every weakening of those kinds
   between two commits. CI runs it as a job that reports and never fails the run. A
   change to the workflow, so `md/docs/ci.md` changes in the same commit, and the
   control follows: a branch that seeds one weakening of each kind, on which the report
   must name all of them, written up in `md/tested/`.
3. **A question for the operator, not built here:** whether a Claude Code `Stop` hook
   should run the gate before a session on his Mac may end. It would hold Claude
   sessions only, not Codex. It would also slow down every session in this repository,
   cloud sessions included, which run Mix only from checkouts.

Near D6's "checks held back from the coding session", and not the same thing: this
reports changes to checks everyone can see, and holds nothing back.

### Phase 2: races (need, then experiment; small to medium)

1. **The list (need; needs nothing).** Read the code on `main` and list every place where
   two callers can change the same state with no single process between them. Mark each
   read or run. The candidates, read at `7410542` and not yet checked:
   - `Stratta.Threads` reading and writing `state.json` from the caller's process;
     item 4 of the review is one case;
   - a thread's process started on first touch by two callers at once;
   - two clients answering one request at once, through the socket and the app, which
     reach the thread's process by different paths
     ([ARCHITECTURE section 4](../../governance/ARCHITECTURE.md#4-boundaries-and-invariants),
     rule 5);
   - an agent's answer event arriving while an operator's answer is in flight
     ([the issue](../../issues/2026-11-29-approval-resolution-can-overwrite-final-status.md));
   - a subscriber joining while a snapshot is being pushed.
2. **Concurrent-caller tests (need; needs the list).** For each, an ExUnit test that
   runs many callers at once with `Task.async_stream`, repeats a fixed number of times,
   and checks the invariant from ARCHITECTURE section 4 that the race would break. It
   uses StreamData where arguments vary and adds no dependency. Each test that fails is
   an issue in `md/issues/` and comes in as the failing-first test of its fix. Step 16's
   test of item 4 is the pattern, so start after step 16 has landed.
3. **A scheduler that picks the interleaving (experiment; after 2).** Lockstep (0.1.0
   on Hex when the analysis read it) controls which process runs next from a seed. eta
   does the same for Erlang, with Elixir support on its main branch only, as of
   27 November. On a branch with step 16's slot fix reverted, which is the control: does
   the tool find the race from a seed every time, in how many runs, and is its trace
   readable? Answer yes or no in Findings. PropEr's parallel state machine is the other
   route, and ARCHITECTURE D4 set it aside for its GPL licence; reopening that is the
   operator's.

### Phase 3: where each requirement came from (exploration; small; the operator's to decide)

A question for the operator, best decided with step 13 (who accepts a change to a
requirement). Should each requirement and scenario in `openspec/` say where it came
from, and whether the operator has read it? For example: `operator` (he said it),
`code` (a fact in the code when it was written) or `agent` (an agent proposed it, not
yet read).

If yes: a rule in `openspec/config.yaml` under `rules`, for specs, that asks for the
line; a line in each review brief asking the second reader to check it; and, if Phase 4
is built, its script reports scenarios still marked `agent`. Nothing else changes.

### Phase 4: every scenario has a test, and every named scenario exists (need; small; after step 5)

1. A convention: a test that checks a scenario names it in a tag,
   `@tag scenario: "<capability>/<scenario title>"`, so that
   `mix test --only scenario:...` runs exactly its tests.
2. A script, `bin/check_scenarios.py` (Python standard library, like the tutorial's
   checks), that fails in two cases: a scenario under `openspec/specs/` that no tag names,
   or a tag that names no scenario. It covers changes in `openspec/changes/` too, and
   reports there without failing. It is a candidate for the fourth CI job that step 8
   already plans, with its control: a branch that removes one tag and renames one
   scenario, on which it fails both.
3. If step 12 adopts the model layer, the proposal's naming check, which also names the
   model rule and the Lean declaration, replaces this one. This phase is what works
   without it.

Needs step 5, so that one spec and its tests exist to try it on.

### Phase 5: how much verification a change gets (exploration; the operator's to decide)

A question for the operator, best decided with steps 11 and 13. The analysis proposes
three tiers, set when the change is specified; a reviewer can raise a tier, never lower
it:

- **Words:** plans, documents, the tutorial. The tutorial's checks and one reader, who
  could be from another maker, since the study the analysis cites found cross-model
  review strongest on documents.
- **Ordinary code:** the gate, a spec change where behaviour changes, and the second
  reader of step 11.
- **Authority and boundaries:** anything that answers a request (the socket, the API,
  the app), grants, decision records, git commit and push, the store, and a thread's
  process starting and stopping. Ordinary code's checks, plus:
  - PropertyDamage's model where step 6 says it fits;
  - Phase 2's concurrent tests;
  - adversarial-boundaries Phase 0, if step 39 adds it;
  - a second reader from another maker.

The operator decides whether to have tiers at all and where the lines go. If he does,
they go into `AGENTS.md` and each review brief.

## What it waits on

- Phase 1, item 2: the look-back's result, or the operator.
- Phase 2, items 2 and 3: step 16.
- Phase 3: the operator, with step 13.
- Phase 4: step 5.
- Phase 5: the operator, with steps 11 and 13.
- One more question for the operator, which no phase builds. D6 adds a part of the method
  when evidence calls for it. The adversarial review's item 7 is a defect in a front end
  (agent text reaches the terminal with its escape sequences) that the gate passed.
  Does that count as the evidence D6 names for "a check of the front ends"?

## Not in scope

- The parts D6 defers: held-back checks, seeded bugs as a routine, a front-end check,
  review rules read from the base branch.
- Security against an agent that misbehaves on purpose. That is the
  adversarial-boundaries plan, step 39.
- A second reader for every change. That is step 11.

## Findings

None yet.
