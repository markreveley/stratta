---
type: plan
kind: need
---

# Fixes from the adversarial review

> Status: proposed · 2026-12-03

## Summary

Fix the defects that [the review's issue](../../issues/2026-12-03-adversarial-review.md)
reproduced ([the audit](../../audits/2026-11-27-adversarial-review.md) lists everything
checked, what held and what did not), in three groups: those with one right answer, done now; those that need a
choice from the operator first; and those that need a measurement from real use. Then
correct four plans where the issue shows a claim the code does not support.

Each fix ships with a test shown failing against the code before the change, as
`AGENTS.md` requires. The review's scratch tests are where most of them start.

## Why this exists

Kind: **need**. Every code item was run against the demo agent at `3c752b5` except where
the issue says read. Three of them sit under work that `next.md` schedules:

- Step 22's decision record reads the stored timeline and the thread's session. Items 1
  and 2 are defects in both.
- Step 26's protocol and step 31's options add clients and answer values that item 3
  turns into approvals.
- Step 38 is item 2, unrun. This plan's Phase 1 runs it and fixes it.

The order of the phases and the split between them are the drafting agent's. Which
fixes count as having one right answer is a judgment the operator can overrule.

## Phases

### Phase 1: fixes with one right answer (medium, needs nothing)

One commit each, each with its failing test first, the gate run, CI read.

1. **A stopped thread ends its session and saves (item 2, and step 38).** The two tests
   step 38 names, and one for a thread process that crashes. Start the session with
   `owner:` set to the thread's process; trap exits so that `terminate/2` saves. Check
   what Harness does on `owner:` exit before relying on it: read at `891e09b`, not run.
2. **A restarted thread resumes (item 1).** Record `provider_session_id` when the
   harness learns it, not only at ready. The test stops the thread's process after one
   turn and asserts that the next turn uses the same provider session. Run against the
   demo agent; whether Claude Code and Codex resume the same way is for step 3's machine.
3. **An unknown decision is refused (item 3).** `thread.approve` accepts `approve` and
   `deny` and refuses anything else, with the caller told why. Step 5's OpenSpec change
   moves the waiting-request check into `ThreadServer.respond_approval/3`; if it has
   landed, put this check beside it, so the app's path has it too.
4. **Slots and projects are created one at a time (item 4).** Serialise `next_slot/0`
   and `add_project/1` through one process. The test is the review's: eight parallel
   creates, eight slots, one project.
5. **Agent text is cleaned on every path the terminal draws (item 7).** One cleaning
   function in `Stratta.TUI.Render`, the one `Status.clean/2` already is, applied
   wherever agent text is drawn, and to the title given to the opener. The test is the
   review's string through every item kind and the dashboard. Step 30's hyperlinks
   follow this and use the same function.
6. **The data directory is private, and the development app checks origin (item 9).**
   Create `~/.stratta` with mode 0700 and its files with 0600, and tighten an existing
   directory on start. Drop `check_origin: false` from `gui/config/dev.exs`, so that the
   default (the endpoint's own host) applies. The second is read, not run: start the app
   and check that the page still connects before pushing.

Done when all six are on `main` with their tests, CI is green, step 38 is marked done,
and the issue's items 1 to 4, 7 and the two halves of 9 are marked fixed.

### Phase 2: decisions for the operator, then their fixes (small each)

Each needs a choice before code. They are step 17 of `next.md`, worded so that the
operator can answer without the code:

- **Push from a thread with no worktree (item 5).** Refuse to push or ship such a
  thread; or push whatever branch the folder is on; or commit only the files the agent
  changed. Until it is decided, the fix that needs no decision is to report a push that
  moved nothing as nothing pushed.
- **Removing a project with uncommitted work in a worktree (item 6).** Refuse; ask with
  the list of files; or keep the worktrees and only forget them. Until it is decided,
  correct the dialog and the guide, which say no files are deleted.
- **`y` and `n` on one keypress (item 9).** Keep; require a second key; or answer only
  after the request has been on screen for a moment.
- **A request nobody answers (items 9 and 11).** Keep the ten-minute limit and show it
  as "timed out", not "denied"; raise or remove it. This bears on what waiting time
  means, which [the waiting-time issue](../../issues/2026-11-30-waiting-time-and-what-is-measured.md)
  leaves to him.

### Phase 3: fixes that need a measurement first

- **A slow agent start (item 8).** How long Claude Code and Codex take to be ready, from
  step 3's runs. If any takes more than a few seconds, move the wait out of the thread's
  process, so that reads answer while it starts, and close a session that is given up on.
- **A split escape key (item 9).** Whether it happens over SSH, from step 37 or the VM in
  step 19. If it does, wait a short time for the rest of a sequence before reading `esc`.

### Phase 4: correct four plans (small, documents only)

A dated section, *Corrections from the review, 2026-12-03*, in each plan, keeping its
text and saying what the issue found:

- `delegated-authority.md` and step 29 of `next.md`: what a secret in the data
  directory stops and what it does not (item 10). The wording of the step's exit test
  is the operator's.
- `decision-records.md`: the three slots of item 11, and Phase 1's restart test, which
  cannot pass as written.
- `gui-first.md`: Design 7's sentence (item 12).
- `choice-requests.md`: the fourth status (item 14).

And without a section: the README's list of agents (item 13).

## Not in scope

- What the agent may do as the operator's user, beyond what the items show. That is the
  adversarial-boundaries plan, step 39.
- The lock file for `core/`, which step 8 already has.

## Findings

*Empty until Phase 1 runs.*
