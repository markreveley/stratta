# Stratta: working rules

Rules for any agent (Claude Code, Codex, Gemini and others) and for people. The rules every repo shares are in [repo-template's README](https://github.com/markreveley/repo-template#the-rules); this file adds the repo's own. `CLAUDE.md` imports this file and adds nothing. It holds only the rules in force, with their reasons: no state, no next steps and no history (repo-template R32).

## Read first

1. `README.md`: what the repo is and the table of what is where.
2. `state.md` (what is true now) and `next.md` (what to do next, in order): where the last thread stopped. `/start` reads them; `/end` rewrites them. What to work on comes from `next.md`, not from reading other documents. Change `next.md` with `/update-next` (repo-template R30).
3. [`md/docs/design-commitments.md`](md/docs/design-commitments.md) before writing or changing a plan or the code, and before reading a limit in a plan as a decision. [`md/governance/ARCHITECTURE.md`](md/governance/ARCHITECTURE.md) before changing how the parts fit or choosing a method, tool or library: its section 5 holds every decision the operator has accepted. [`md/glossary/verification.md`](md/glossary/verification.md) before writing or judging a check, a test plan or any claim that something is verified: it says when verification is solved, and the five conditions it needs.
4. [`md/docs/operator.md`](md/docs/operator.md): notes for the person driving the agents. It says what a premise nobody stated looks like in a plan.
5. The tutorial, [`md/docs/tutorial/`](md/docs/tutorial/README.md): how the system works, from the process up. Each step in `next.md` links to the sections to read before working on it. Read those before starting the step.

## Where things are

- `core/`: the daemon. Threads, the timeline of events, git and worktrees, providers, storage, and the local control socket. No interface.
- `gui/`: the app, a Phoenix LiveView front end. It runs the core in the same node.
- `tui/`: `stratta`, the terminal client. It talks to the daemon over the socket.
- `openspec/`: what Stratta must do, as specs, and each change to it. It is OpenSpec's folder and sits at the root as that tool ships it, the one exception to documents living under `md/`. The tool's skills are in `.agents/skills/`.
- `.github/workflows/ci.yml`: the checks that run on every push. `bin/`: scripts; today one, the control for those checks.
- `md/`: every other document about the repo. `md/README.md` lists the folders; each folder's README says what is in it here and links to repo-template's rules for it.
- `LOCAL.md` (git-ignored): names of private projects, local paths, and anything else that stays on one machine. This repo is public; name no private project in any tracked file.

## Working

- Commit and push straight to `main`, without asking (repo-template R29).
- Archive repo: `markreveley/direction` (repo-template R39). No tracked file here links there (repo-template R40): the archive repo lists the analysis, thread and claims behind each decision and plan here, and the agent that writes one adds its entry there (repo-template R41).
- Before changing a contract, check who reads it. `Stratta.API`'s operations and the socket's JSON frames are read by `tui/` and by any other client. The files under `~/.stratta` are read by every later version of the daemon, so a stored timeline has to keep loading.
- The gate, in each of `core/`, `gui/` and `tui/`: `mix compile --warnings-as-errors`, `MIX_ENV=test mix compile --warnings-as-errors`, `mix format --check-formatted` and `mix test`. CI runs the same four on every push to any branch ([`md/docs/ci.md`](md/docs/ci.md) says what it runs and why). Run the gate before pushing where the machine can; a session that cannot, pushes and lets CI run it. Either way, read the run for the commit you pushed, and fix a red run before anything else: a push to `main` is not stopped by one. Never pipe a gate command: a pipe hides its exit code, so a failure reads as a pass.
- A change to `.github/workflows/ci.yml` changes `md/docs/ci.md` in the same commit, and is followed by the control: `bin/ci_control.sh seed` on a branch, whose run must fail every check, written up in `md/tested/`.
- Threads are archived to direction with `/archive-thread`, not kept in this repo (repo-template R21).
- An analysis (findings and recommendations) is written in direction, not in this repo, and names the commit it read here (repo-template R34). Plans, issues, audits and test reports stay here.

## This repo's own rules

- The method is PropertyDamage's ([the plan](md/plans/2026-11-28-adopt-propertydamage-method/adopt-propertydamage-method.md)). Its evidence rules hold from now: a fix, or a claim that behaviour changed, ships with a test shown failing against the code before the change; anything that detects ships with a control that proves it can fail, a seeded bug or a removed rule; a module nothing exercises is driven end to end before it is trusted. A check that cannot fail is the commonest way agent-written tests go wrong.
- No comments in the code of `core/`, `gui/` and `tui/`. One that is absolutely necessary is disclosed to the operator and listed in [`md/docs/code-comments.md`](md/docs/code-comments.md), which holds the text of every comment removed. `@moduledoc` and `@doc` are documentation, not comments, and stay (design commitments, 5).
- Say what was run and what was only read, with the commit and the versions. The operator does not read the code, so a sentence that sounds checked and was not is the costliest kind of mistake here.
- A plan keeps `type: plan` and its `kind` (need, experiment or exploration) in its frontmatter, and has a section *Why this exists* that gives the evidence. A step in `next.md` carries its kind beside whose it is. The labels exist because a plan can run ahead of use and describe an idea as a need (design commitments, 3).
- A threshold, a stopping rule, an order or a "should not" in a plan is its drafter's suggestion, not a decision. If one is in the way, say so and ask; neither enforce it nor ignore it (design commitments, 4).
- The tutorial is kept true. A change to code it quotes or describes updates the section in the same commit, and a new step in `next.md` links to the sections it needs. Before pushing, run `python3 md/docs/tutorial/scripts/check_excerpts.py` and `python3 md/docs/tutorial/scripts/check_next.py`. After editing its `source/`, rebuild with `scripts/build.py` and run `scripts/check_site.py`; never edit the built pages. The tutorial is how the operator understands the system without reading the code, so a stale section misleads the reader it is for.
- A finding against the code or a document is an issue in `md/issues/`, with the commit it was seen at and whether it was run or read. A question for the operator is an `(operator)` step in `next.md`, written so that he can decide without reading the code. The analysis it needs is linked from this repo's Next cell in the archive repo's repo manifest, which `/update-next` writes, not from `next.md`: links run from the archive to this repo, never back.

## Exceptions to repo-template

None.
