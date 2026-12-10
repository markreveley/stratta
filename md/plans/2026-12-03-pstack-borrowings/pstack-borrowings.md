---
type: plan
kind: need
---

# What to take from pstack: rules paired with checks, a skill that drives Stratta, and findings that are rerun

> Status: proposed · 2026-12-03

## Summary

[pstack](https://github.com/cursor/plugins/tree/main/pstack) is a set of agent skills
from Cursor's plugin repository. It is one engineer's way of working: about sixty skills,
a router over 22 playbooks, and 24 one-line principles. Most of what it asks for,
Stratta's rules already ask for: a failing test before the fix, a judge from another
maker, no comments in the code, a handoff between sessions. What it adds is
mechanism. Several of its skills turn rules that Stratta keeps as prose into checks
and harnesses an agent can rerun.

This plan takes the parts that fit and leaves the parts that conflict with Stratta's
design commitments:

1. A table that pairs each rule this repository keeps with what enforces it, and a
   check for the first rule that has none: no comments in the code.
2. A project skill, `verify-stratta`, that starts a daemon from an empty data folder,
   drives it with the demo agent through `stratta`, keeps the evidence, and comes with a
   map of the features it can drive.
3. One step added to step 5's review loop: each finding is rerun before it is acted on.
4. Three questions for the operator: a scale for how sure a claim is; a fixed form for
   `(operator)` steps; and, if step 12 adopts a model, a record of which code it covers.
5. A note for the graphs plan, whose Phase 2 already runs one prompt on two agents:
   what pstack's bake-off and adversarial review would add there.

## Why this exists

Kind: **need** for Phases 1 to 3, from facts in the code. Phases 4 to 6 are the
operator's questions; he has left them in this plan, and none is a step. Phase 7 is a
note for another plan. Read from this repository at `9ffeace` and
from cursor/plugins at `4d76584`. None of pstack's skills was run.

- **Rules with nothing to enforce them.** `AGENTS.md` and
  [design commitment 5](../../docs/design-commitments.md#5-no-comments-in-the-code) say
  the code carries no comments. `.github/workflows/ci.yml` runs two compiles, the format
  check and the tests, and nothing that looks for a comment. The same is true of the
  tutorial's checks and of `mix credo`, which step 8 already plans to add. Nobody has
  listed which rules have a check and which rely on an agent reading `AGENTS.md`. pstack's
  `correct` skill keeps exactly that table, with the rule "prove each check fails on a
  real past mistake". This repository has the real past mistake for the comments rule:
  the 169 comments that commit `1c021fb` removed are still in its parent.
- **No scripted way to drive Stratta.** The adversarial review
  ([the audit](../../audits/2026-11-27-adversarial-review.md)) drove the daemon with the
  demo agent by hand. Step 16's fixes, step 5's spike and any later review need the same
  driving again. pstack's `create-verification-skill` writes a project skill that launches
  the real app from an empty state, checks it is worth driving, drives each mapped feature
  as a user would, keeps the evidence and cleans up only what it started. Stratta can
  give a daemon its own data folder: `Stratta.Store` and the terminal client both read
  `STRATTA_DATA_DIR` (read, not run), so a driven daemon need not touch `~/.stratta`.
- **Findings acted on without a rerun.** Step 5's `review-brief.md` already asks the
  second reader for a failing test or an exact input and its output. pstack's
  `interrogate` adds one step after that: whoever acts on a finding reruns its command
  first, keeps it only if the failure shows, and counts what was dropped and why. Group 3
  of that change's `tasks.md` settles each finding and does not say to rerun it.
- **Two labels for how a claim was checked.** `AGENTS.md` asks every claim to say
  whether it was run or read. pstack's `blast-radius` uses five steps: said, pointed at a
  line, showed the bad case cannot happen, ran it, reproduced it in the running app.
  Whether the finer scale is worth having is the operator's question.

The analysis this plan comes from is `stratta-pstack` in the archive repo. Every order,
size and threshold below is the drafting agent's suggestion
([design commitments](../../docs/design-commitments.md), 4).

## Phases

### Phase 1: the rule table, and a check for comments (need; small; needs nothing)

1. **The table.** List every rule in `AGENTS.md` and `md/docs/design-commitments.md`
   with what enforces it: a CI job, a script someone must run, a test, a reviewer, or
   nothing. Mark each read or run. It goes in `md/docs/rules-and-checks.md`, and one line
   in `AGENTS.md` points to it, as the operator chose. pstack keeps its table inside the
   instruction file, so that every session loads it. Here, which rules lack a check is
   state that changes as checks land, and `AGENTS.md` holds only the rules in force
   (repo-template R32); the pointer line is enough for an agent to find the table.
2. **Sort the rules with no check.** For each, say the highest level that could enforce
   it, in pstack's order: the architecture makes the mistake impossible; a type or a
   compile error; a check whose error names what to do instead; a test; prose, for
   judgment calls only. A rule that needs judgment stays prose, and the table says so.
3. **The first check: no comments.** A script, `bin/check_no_comments.exs`, that reads
   every `.ex`, `.exs` and `.heex` file under `core/`, `gui/` and `tui/` with
   `Code.string_to_quoted_with_comments/2` and fails on any comment that
   `md/docs/code-comments.md` does not list. CI runs it as a fifth step of the gate, or a
   job of its own. A change to the workflow, so `md/docs/ci.md` changes in the same
   commit, and the control follows: run against `1c021fb`'s parent, it must fail on the
   comments that commit removed; on a branch with one comment seeded into each app, it
   must fail on all three. The control is written up in `md/tested/`.
4. **What it leaves.** Each other rule with no check is a line in the table and, if a
   check is worth building, a step. The tutorial's checks and credo are already step 8.

### Phase 2: `verify-stratta` (need; medium; needs a session that runs Mix)

A project skill in `.agents/skills/verify-stratta/`, linked from `.claude/skills/` as
the OpenSpec skills are. Written for an agent that reads it cold, with this repository's
real commands and no placeholders:

- **Launch:** build the daemon and the terminal client, then start the daemon headless
  with `STRATTA_DATA_DIR` set to a new scratch folder, and say what shows it is ready.
- **Doctor:** one read-only check that the instance is the one this session started:
  its socket is in the scratch folder and `ping` answers through it.
- **Drive:** each feature through `stratta`, in a scratch git repository, with the demo
  agent. Wait on what the client reports, not on fixed sleeps.
- **Evidence:** the terminal transcripts, the socket's answers, and the thread's stored
  file before and after, copied out of the scratch folder before cleanup.
- **Cleanup:** stop only the daemon this session started, delete the scratch folders,
  and keep the evidence.
- **The feature map:** `features/README.md` and one file per feature, each saying how to
  reach it, how to drive it and what end state proves it. To start: a new thread;
  approving and denying a request; the diff; ship to a local bare repository standing in
  for the remote; hand-off to another agent; a restart of the daemon followed by the
  thread resuming.

Done when the skill has been followed once end to end, driving one mapped feature, and
the evidence is still there after cleanup. Its control: the same feature driven on a
branch where a fix from step 16 is reverted must fail. Until step 16 lands, use the
defect as it stands and expect the failure. After this, the adversarial review's
reproductions become the skill's journeys, and a later review reruns them.

### Phase 3: rerun each finding before acting on it (need; small; before step 5)

In group 3 of `openspec/changes/answer-only-waiting-requests/tasks.md`: before a finding
is settled, rerun its command or test on the change's branch. Keep it only if the failure
shows and breaks the spec. Write in the report how many findings were dropped and why. The
change goes through `/openspec-update-change`, and `openspec validate --strict` is run
again. If step 11 picks a second reader, the same rule goes into what it decides.

### Phase 4: a scale for how sure a claim is (the operator's question)

Should a claim in `state.md`, an issue or a report say how far it was checked, on five
steps instead of "run" or "read"?

1. Said, with nothing behind it.
2. Pointed at: a file and line, or the dependency's own source.
3. Reasoned: the bad case followed step by step and shown not to happen.
4. Run: a script or test that calls the real code and fails if the claim is wrong.
5. Reproduced in the running app.

If yes, it is a term for `md/glossary/`, and the rule in `AGENTS.md` names it. If no,
nothing changes.

### Phase 5: a coverage record for a model (the operator's question; waits on step 12)

If step 12 adopts a model layer, or step 6 adopts PropertyDamage, the skill that reruns
the model records which files and functions each property covers, and the commit at which
someone last confirmed the model matches them. A later agent compares that commit with the
covered files' history and sees when the model may have drifted. pstack's
`create-formal-verification-skill` and `maintain-formal-verification-skill` do this.
Nothing to build until a model exists.

### Phase 6: one form for questions to the operator (the operator's question)

Should every `(operator)` step give, in this order: the decision; the agent's pick; the
evidence for the pick; the risk; and, for a choice between options, what each option gains
and costs? pstack's `ketchup` uses this form so that a call can be made from the reply
alone. Steps 9, 10 and 17 give the options; only step 11 says which one its analysis
recommends. If yes, one line in `AGENTS.md` under
*This repo's own rules*.

### Phase 7: a note for the graphs plan's Phase 2 (nothing to build here)

Running one prompt on several agents is already planned.
[The graphs plan](../2026-11-26-graphs/graphs.md), Phase 2, runs one prompt on two agents
in separate worktrees, waits for both, runs the project's check in each and reports which
passed. [The code-mode plan](../2026-11-25-code-mode-orchestrator/code-mode-orchestrator.md)
describes a model doing the same and comparing the diffs. pstack's versions of the idea
would add three things, for whoever does that phase to weigh:

- **A rubric written before the runs** (`arena`), so that runs that all pass the check
  can still be compared on something fixed in advance.
- **A judge from another maker than the author** (`arena`), scoring each run against the
  rubric beside the operator, and a base picked with the best parts of the others grafted
  in by hand. The graphs plan reports pass or fail only.
- **The reverse shape** (`interrogate`): one diff given to several agents to break,
  keeping only findings a rerun shows. That is step 5's second reader with more than one
  reader.

## What it waits on

- Phase 1: nothing.
- Phase 2: a session that can run Mix and start the daemon. Its control uses step 16.
- Phase 3: nothing; best before step 5.
- Phases 4 and 6: the operator.
- Phase 5: steps 12 and 6.
- Phase 7: nothing; it bears on the graphs plan's Phase 2.

## Not in scope

These parts of pstack conflict with this repository's rules and are not taken:

- **"Never block on the human" and its autonomy rules.** Design commitment 4 says plans
  propose and the operator decides, and answering requests is what Stratta is for.
- **"I don't believe in planning."** Design commitment 3 already says what a plan must
  show to earn its place.
- **Migrating callers and deleting the old API in one wave.** It is fine inside the
  code. The files under `~/.stratta` must keep loading in every later version of the
  daemon, and the socket's frames are read by other clients.
- **Installing pstack as a plugin.** It brings about 640 files, a routing skill that
  assumes Cursor, and rules above that conflict. The parts here are written as this
  repository's own.
- **Its model routing.** The rule under it, a judge from another maker, is condition 2
  of [verification](../../glossary/verification.md) already.

## Findings

None yet.
