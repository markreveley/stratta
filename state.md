---
type: handoff
updated: 2026-12-12
---

# State

> What is true now, and nothing else: no history (git has it) and no next steps (`next.md`). `/end` rewrites this file (repo-template R30).

## Now

- Nothing in `next.md` is built. One thing outside it is: a timeline item's id is counted
  per thread and carried across a restart of the daemon, with two tests
  ([`md/plans/2026-11-26-event-log/event-log.md`](md/plans/2026-11-26-event-log/event-log.md), Phase 1). Its two
  tests pass in CI with the rest of the suite.
- CI runs the gate on every push to any branch, weekly, and by hand:
  `.github/workflows/ci.yml`, explained in [`md/docs/ci.md`](md/docs/ci.md). In each of
  `core/`, `gui/` and `tui/`: two compiles with warnings as errors, the format check,
  the tests. On `main` it passes on the versions Stratta requires (it ran Elixir 1.19.7
  with Erlang/OTP 28.5.0.9): no warning, formatted, and 23, 3 and 22 tests with no
  failure. The same jobs on Elixir 1.20.5 report and do not fail the run; there every
  test passes and `core/` and `gui/` fail their compiles on one warning each. Its
  control has been run: with one fault of each kind seeded into each app, all twelve
  checks fail ([the report](md/tested/2026-11-28-0057-ci-control.md)). A failed run does
  not stop a push to `main`. The suite has not been run on macOS.
- `md/glossary/` holds the terms Stratta defines; today one, `verification`: when
  verification is solved for a class of changes, and the five conditions it needs.
  `AGENTS.md`'s reading list points to it. Nothing checks it. The archive repo keeps where
  it came from; nothing here names its source.
- Open from CI's first runs ([the issue](md/issues/2026-11-28-ci-first-run.md)): `core/`
  has no lock file, so core's tests run against a newer Jido Harness (`f810a4c`) than
  the one the app and the terminal client run core against (`891e09b`); and Elixir 1.20
  reports three warnings that 1.19 does not.
- Open against the decision plans ([the issue](md/issues/2026-11-30-waiting-time-and-what-is-measured.md)):
  waiting time cannot tell the operator deciding from the operator being away, and no
  plan says what the decision measures are for. The decision-records and
  decision-telemetry plans link to it at the top. What the measures are for is the
  operator's to decide.
- The rest of the newest work is plans and documents only:
  `md/docs/design-commitments.md`, `md/docs/operator.md`, the plans `composed-surfaces`,
  `choice-requests` and `per-request-context`, and a `kind` and a *Why this exists*
  section in every plan; the `habitat-and-stratta` analysis,
  an analysis of Replit's Agent Habitat architecture against this repository, and the
  plan [`adversarial-boundaries`](md/plans/2026-11-26-adversarial-boundaries/adversarial-boundaries.md) that follows from it;
  and the plans [`event-log`](md/plans/2026-11-26-event-log/event-log.md) and [`graphs`](md/plans/2026-11-26-graphs/graphs.md), with
  sentences in seven other plans that point at them.
- Open from an adversarial review ([the issue](md/issues/2026-12-03-adversarial-review.md)),
  run against the demo agent at `3c752b5` except where it says read: a restarted thread
  does not resume the agent's conversation; stopping a thread's process neither ends its
  session nor saves its last items; `thread.approve` approves any decision but `deny`;
  parallel creates share a slot; a push from a thread with no worktree can commit the
  operator's files or report a push that did not happen; removing a project deletes
  worktrees, though the app says no files are deleted; agent text reaches the terminal
  with its escape sequences. The audit is
  [`md/audits/2026-11-27-adversarial-review.md`](md/audits/2026-11-27-adversarial-review.md). The fixes are
  [the review-fixes plan](md/plans/2026-12-03-review-fixes/review-fixes.md): step 16, and the
  operator's choices in step 17.
- Proposed, nothing built:
  [the verification-gaps plan](md/plans/2026-12-03-verification-gaps/verification-gaps.md),
  five things on verification no other plan covers: a report of weakened checks, races,
  where a requirement came from, a check that every spec scenario has a test, and how
  much verification a change gets. Step 18 holds the two parts that need nothing; two
  phases are the operator's questions. Its analysis, `stratta-verification-process`, is
  in the archive repo.
- Proposed, nothing built:
  [the pstack-borrowings plan](md/plans/2026-12-03-pstack-borrowings/pstack-borrowings.md),
  what to take from pstack's agent skills: a table pairing each rule with what enforces
  it and a check for comments, a skill that drives a daemon with the demo agent, and a
  rerun of each finding before it is acted on. Step 4. No rule in `AGENTS.md` or the
  design commitments beyond the gate has a check in CI; the comments rule among them.
  Its analysis, `stratta-pstack`, is in the archive repo.
- Proposed, nothing built:
  [the nix plan](md/plans/2026-12-04-nix/nix.md): a `flake.nix` that pins the tools the
  gate needs, used on the operator's Mac, in CI and in the Mjolnir VM, gated on whether
  Nixpkgs carries Elixir 1.20 on Erlang/OTP 29; then three explorations (the VM built from
  it, NixOS's test driver for runs across machines, a thread's agent in the project's Nix
  shell). Phase 0 is step 2. Its analysis, `stratta-nix`, is in the archive repo.
- A thread whose timeline was damaged by repeated ids before that change keeps the
  damage. Loading it gives every item its own id and repairs nothing else.
- The operator's working assumption: agents are adversarial, and every concern should be
  accounted for in every plane of Stratta. He holds it as possibly wrong or contrived.
  It is quoted in the Habitat analysis and in the adversarial-boundaries plan, and the
  order of `next.md` does not depend on it.
- Nothing has been run against the direction. Unverified, and all part of step 21: that
  a LiveView page behaves inside terminal-browser; how Rex shows Stratta's OSC 7501
  reports; that terminal-browser's `--split` works inside Rex.
- Read and not run: terminal-browser and PixelGUI (source at `690f59f`); Rex and QIP
  (their sites and third-party write-ups only); Claude Code's print mode (from memory);
  Replit's Agent Habitat white paper and its advisory on managed cloud environments
  (through a summarising tool, not in full); Jido's flows, durable runs, topology and
  blackboard (`14424fe`); Reactor (`7b4134c`), Runic (`0c15a9c`) and Journey
  (`fe8e90d`).
- Read from the code at `419ebb9` and not run, listed in the adversarial-boundaries
  plan under *What exists today*: a request is drawn from the agent's own title and
  diff; the socket and the app answer any caller; the daemon runs the repository's git
  hooks when it commits and pushes.
- A real agent has run in Stratta: `~/.stratta` on the operator's Mac holds two Claude
  threads with replies, and the operator ran them. Codex and Antigravity have not been
  run in Stratta. Claude Code, Codex and Antigravity are signed in on that Mac, by the
  operator's account; not checked here.
- The first OpenSpec change is drafted and nothing of it is built:
  [`openspec/changes/answer-only-waiting-requests/`](openspec/changes/answer-only-waiting-requests/proposal.md),
  with a proposal, a spec of one requirement and five scenarios, a design, tasks and a
  brief for the second reader. `openspec validate --strict` passes on it, run with
  OpenSpec 2.3.0. The operator approved the rule; he has not read the scenarios. What it
  rests on was read and not run: at Jido Harness `891e09b` the session refuses an answer
  to a request it does not hold as waiting, so the app's path probably keeps the rule
  today because of Harness and not because of Stratta
  ([ARCHITECTURE D9](md/governance/ARCHITECTURE.md#d9-the-first-spec-is-one-rule-about-answers-built-with-stratta-and-read-by-a-second-agent-the-operator-drives)).
- Stratta is to require Elixir 1.20 on Erlang/OTP 29, by the operator's decision
  ([ARCHITECTURE D8](md/governance/ARCHITECTURE.md#d8-stratta-requires-elixir-120-on-erlangotp-29)).
  Not in place: the code, CI, the README and the tutorial still say 1.19 and 28, until
  step 1.
- Stratta inside a Mjolnir VM is planned and nothing of it is built: there is no VM and no
  snapshot. The operator chose the route
  ([ARCHITECTURE D7](md/governance/ARCHITECTURE.md#d7-the-first-thread-in-a-vm-is-a-whole-stratta-inside-it));
  the phases in [the plan](md/plans/2026-12-02-stratta-in-a-mjolnir-vm/stratta-in-a-mjolnir-vm.md) are the drafting agent's.
  Steps 19 and 20. The facts it rests on are in its *What is known*.
- The tutorial on this repository is in `md/docs/tutorial/`: eight parts, 41 sections, a
  glossary and seven labs. Each step in `next.md` links to the sections to read first,
  and the tutorial keeps no table of steps. Run against the current code and
  passing: its excerpt check (nine excerpts, one of them from the workflow file), its
  site check and `check_next.py`. Its restart check last ran on Elixir 1.14.0, before
  the comments were removed from the code. Part 8 describes the gate and CI. Of the
  method it describes nothing else, and Parts 1 to 7 do not describe the fourteen newest
  steps or the three newest plans. It holds no step numbers: its source names a step by a key and the number
  is looked up in `next.md` when the pages are built, so after a step is added or moved
  it needs `make_diagrams.py` and `build.py` run again, and `check_next.py` says so.
  Its open items are steps 41 and 42.
- The method for building Stratta is PropertyDamage's, whole, by the operator's decision
  ([the plan](md/plans/2026-11-28-adopt-propertydamage-method/adopt-propertydamage-method.md),
  accepted; the analyses behind it are
  borrowing (`stratta-borrowing-property-damage`)
  and the comparison (`stratta-methods-compared`)).
  In place: its evidence rules and the gate, in `AGENTS.md`; CI, which runs the gate;
  OpenSpec 2.2.0 initialised at the root, with its project context written and no spec
  yet. Not in place: a pinned toolchain, credo, the timeline's spec, the library, a
  second reader. The earlier verification plan is dropped. A cloud session lists
  OpenSpec's seven skills, which are in `.agents/skills/` with links from
  `.claude/skills/` and are byte for byte what OpenSpec 2.2.0 writes.
- A spike on the timeline, before the method was chosen.
  Run, on `timeline.ex` by itself, on Elixir 1.14.0 and on Elixir 1.19.7 with
  Erlang/OTP 28.5.0.9, with the same results: fourteen rules as generated tests,
  of which eleven hold and three fail; a stream of malformed events, on which the fold
  raises at three lines; and 85 seeded bugs, of which the existing tests and the
  generated ones together catch 52 of the 81 that compile. The findings are the two
  timeline issues and the ThreadServer issue in [`md/issues/`](md/issues/README.md),
  all open except the item that nothing ran the tests. The scripts are in
  the `stratta-verification-design` analysis; `run.sh` runs them. None of it
  has been run in a daemon.
- A spec and verification architecture is proposed, and none of it is adopted
  (the analysis, `stratta-spec-and-verification-architecture`):
  requirements in OpenSpec, as decided; a model in Quint where order matters; Lean as
  the proof checker behind that model; tests on the real program. Run, on `timeline.ex`
  by itself on Elixir 1.19.7 with Erlang/OTP 28.5.0.9: a Quint model of the timeline
  with thirteen of the spike's rules, simulated and model-checked with TLC, Apalache and
  Veil; its traces replayed against the code through `quint_connect` and `tla_connect`,
  with no mismatch, and with one when the model is what the rules ask for; of the 81
  seeded bugs, the replay catches 47, and the replay, the spike's tests and the existing
  tests together 58; one rule of a smaller model proved in Lean; and a script that
  checks the names a requirement gives for its model rule, its Lean declaration and its
  test. Not run: any of it against the daemon or under Mix. The files are in the
  analysis's `trial/`. No Veil commit builds on Lean 4.34.1; Veil and Quint's Lean
  backend build on 4.35.0.
- PropertyDamage has been read and not run
  (the analysis, `stratta-property-damage`). Its docs
  on HexDocs describe two features its `main` has removed. Its repository runs the
  OpenSpec tool, pins Elixir 1.20.1 on Erlang/OTP 27.3.4, and ships a skill that
  interviews the user and generates a model.
- Decisions that wait on the operator: steps 9 to 11, each with an analysis written to be
  decided without the code; steps 12 and 13, which rest on the architecture proposal;
  steps 14 and 15; step 17, the review's four choices; and steps 39 and 40.
- There are five design commitments. The fifth is no comments in the code. The code of
  the three apps has none: 169 comment lines were removed and their text is in
  [`md/docs/code-comments.md`](md/docs/code-comments.md). Its 87 documentation attributes
  stay, by the operator's decision.
- The layout is repo-template's, synced at the commit in
  [`md/docs/repo-template-sync.md`](md/docs/repo-template-sync.md), and its check
  passes. `openspec/` at the root is the one declared exception to it. The design commitments
  are in `md/docs/`; whether they become a governing document is step 40. The licence is
  Apache 2.0, in `LICENSE`, by the operator's decision; no file carries a copyright
  notice with a name.
- git: everything is committed and pushed on `main`. Two branches on the remote are
  controls, hold seeded faults, show a failed run on purpose and are never merged:
  `control/ci-faults` and `control/git-identity`. Their results are written up, so they
  can be deleted. The other branches, `graphs-and-event-log` and `claude/composed-surfaces`
  among them, hold nothing that is not on `main`.

### The direction, and how to read `next.md`

Steps 1 to 15 are about how Stratta is specified and verified and sit ahead of the rest
by the operator's direction: the versions, the gate on his machine, the first spec built
with Stratta and read by a second agent, then the rest of the method, with the operator's
decisions on it together in steps 9 to 15. Steps 16 and 17 fix what the adversarial review
found, ahead of every step that reads the code they change, and step 18, which follows
them, finishes the method's list. Step 5 runs every
link of the method once, thin, each with a done state agreed before it starts
([ARCHITECTURE D10](md/governance/ARCHITECTURE.md#d10-the-whole-method-runs-once-thin-on-the-first-change-before-mjolnir)).
Until they are in place the terminal client in an ordinary terminal is the only front end
the work needs. Steps 19 and 20 put Stratta in a Mjolnir VM, an exploration that comes
after them and needs step 5, also by his direction. For the others, the order of `next.md` is the dependency graph: each step comes after everything it needs and nowhere
later. Where two steps do not constrain each other, the operator's direction decides. The
direction: the operator's host terminal, Rex first, is the environment, and Stratta is a
guest in it ([`md/plans/2026-11-26-composed-surfaces/composed-surfaces.md`](md/plans/2026-11-26-composed-surfaces/composed-surfaces.md)). An agent's own
interface runs in a pane, and views that the operator or an agent opens sit beside it.
The app is taken apart into views, each a page that draws one thing, shown in a pane by
terminal-browser and bound to the daemon's state. The app as the place the operator
lives (its command bar, file editor, shell and list of hosts) waits, and is listed below.

Each step carries its kind, as [design commitments](md/docs/design-commitments.md) defines
them: a **need** is something observed in use or a fact in the code; an **experiment** is
a question to look into; an **exploration** is built because the operator wants to try
the idea. The label describes a step and does not rank it. The order, the phases and any
limit in the plans are suggestions drafted by agents; the operator decides
([operator.md](md/docs/operator.md)). Nothing here has been used in real work yet, so after
steps 1 to 23 it is worth the operator looking over the rest of the list again.

### Not scheduled

Not scheduled, by the operator's decision: the reviewer agent, all of
[`md/plans/2026-11-25-agent-approver/agent-approver.md`](md/plans/2026-11-25-agent-approver/agent-approver.md). The operator finds requests from
coding agents appropriate and informative. It may return if unattended work changes
that. It would need steps 24, 32 and 36.

Follow-up, not scheduled: the app as an environment. [`md/plans/2026-11-25-gui-first/gui-first.md`](md/plans/2026-11-25-gui-first/gui-first.md)
Phases 1 to 6 (notifications and following, the command language and the command bar, the
files panel and the Markdown editor, the login and the shell in a web page, remote hosts,
scripts), Phase 3 of the slash-commands plan (suggestions in the app's composer), and
Phases 2 and 3 of the behaviour-shaped-UI plan (the palette, which that plan builds on
the app-first plan's command language). They return once the host-terminal direction has
been used (what counts as used is the operator's to say), and the first reason to return is to test that direction against a front end
that hosts everything itself. Three parts of the app-first plan are not waiting: its
Design 1, everything the app does going through `Stratta.API`, is what step 26's protocol
document assumes of every client; its protocol version is built in step 26; and its login
is the grant in step 29. Also unscheduled, until a reason is met in use: Phases 5 and 6
of the composed-surfaces plan, a view that is not a page and the spike on a guest inside
the viewer.

Not scheduled, an exploration the operator asked to have written down:
[`md/plans/2026-12-03-process-picture/process-picture.md`](md/plans/2026-12-03-process-picture/process-picture.md),
a picture of the running daemon at the level of threads and requests, generated and never
drawn by hand. Its Phase 0 needs nothing: regenerate the tutorial's figure of one
permission request from a traced test in `core/`. Phase 1 waits on Phase 1 of the
composed-surfaces plan, Phase 2 on the first property test of the daemon, and its canvas
on the graphs plan. The tutorial's section 38 lists it. Whether Phase 0 enters `next.md`
is the operator's to say.

Not scheduled: [`md/plans/2026-11-25-thread-environments/thread-environments.md`](md/plans/2026-11-25-thread-environments/thread-environments.md), because
nothing in the graph depends on it. It never blocks anything, so it can run whenever it is
wanted, starting with its Phase 0 spike on how an agent CLI's own login reaches a fresh
environment and its Phase 1, which extracts the behaviour and changes nothing visible.
The Habitat analysis argues that under the adversarial assumption most boundaries cannot
hold unless a thread runs somewhere the daemon does not, which would put this plan in
front of others. That is an argument, not a decision.

Not scheduled, waiting on the operator: [`md/plans/2026-11-26-adversarial-boundaries/adversarial-boundaries.md`](md/plans/2026-11-26-adversarial-boundaries/adversarial-boundaries.md).
Whether it enters `next.md`, and where, is step 39, the operator's. Its Phase 0 needs nothing: a
scripted agent that misbehaves on purpose, and tests that record which boundaries hold
today, with no fixes. It includes step 25's two reproductions and reuses them if step 25
is done first. Its Phase 4 spike belongs in the same sitting as Phase 0 of the
thread-environments plan.

Every other phase of every plan, each waiting on a finding or a decision that does not
exist yet: Phases 1 to 4 of the code-mode plan, which wait for an orchestrating model;
Phases 2 and 4 of the pane-threads plan, its Phase 3 being superseded by step 24; Phase 4 of
the policy plan, the assessment of letting a Jido runtime own the thread; Phases 3 and 4 of
the telemetry plan, which need their measures defined tightly enough to test; Phases 4 and
5 of the behaviour-shaped-UI plan; Phase 4 of the claim-graph plan and Phases 4 and 5 of
the context-queries plan, which wait on step 34's result; Phases 3 and 4 of the
delegated-authority plan, the external verifier and signed answers; Phase 4 of the choice-requests plan, the declared space, which waits
on step 35; Phases 1 to 3 of the remote-access plan, which wait on step 37; Phases 2 to 4
of the event-log plan, the file of events, which wait on what step 22's Phase 0 says an
evidence id should point at; and Phases 1 to 3 of the graphs plan (a thread's outcome
and a check, a first graph of two threads written by hand, and the choice of how graphs
are run), which wait on its Phase 0 in step 24 and on the operator.

## Environment facts

- Stratta's code and CI ask for Elixir 1.19 and Erlang/OTP 28 until step 1 changes them
  to Elixir 1.20 and Erlang/OTP 29.
- The operator's Mac has Elixir 1.20.5 on Erlang/OTP 29, Claude Code 2.1.334,
  `claude-agent-acp`, `stratta` at `~/.local/bin/stratta`, and Mjolnir's `mj` 0.1.0 at
  `~/.local/bin/mj`, signed in. In this repository use `mj` directly: the Mjolnir tools
  for Claude Code are set up for the Mjolnir folder only.
- CI's required jobs ask for Elixir `1.19` and Erlang/OTP `28` and get the newest patch
  release of each. No exact pair is pinned.
- A cloud session can run Elixir 1.19.7 on Erlang/OTP 28.5.0.9. OTP builds in about five
  minutes from `otp_src_28.5.0.9.tar.gz` on its GitHub release page
  (`apt-get install libncurses-dev libssl-dev`, then `./configure --prefix=DIR`,
  `make -j2`, `make install`), and Elixir's `elixir-otp-28.zip`, from its GitHub release,
  unpacks beside it. It cannot reach the Hex registry, so Mix cannot fetch there. The
  suites of `core/` and `tui/` run there from git checkouts of their dependencies, through
  `STRATTA_VENDOR_DEPS` (README, *Building offline*): Hex from
  `mix archive.install github hexpm/hex branch latest`, rebar3 from its GitHub release
  with `mix local.rebar rebar3 PATH`, and checkouts at the versions in `gui/mix.lock`:
  `agentjido/jido_harness`, `trust-arbor/arbor_acp` (tag `arbor_acp-v1.0.0-rc.5`),
  `trust-arbor/arbor_rpc` (tag `v1.0.0-rc.4`), `zoi`, `decimal`, `jason`, `telemetry`
  and `phoenix_pubsub`. They were run as a user other than root. `gui/` needs thirteen
  more packages and was not tried. It can push and then read CI's
  result: GitHub's API answers there, logs included, at
  `https://api.github.com/repos/markreveley/stratta/actions/runs`, which `gh api` reaches
  there; `gh` commands that are not plain REST calls, such as `gh pr list`, do not work
  there. `core/lib/stratta/timeline.ex` loads by
  itself there beside a stand-in for `Jido.Harness.Event`; the tutorial's
  `md/docs/tutorial/scripts/check_timeline_ids.sh` does that across two lifetimes of the
  virtual machine.
  It can clone public repositories from GitHub, so StreamData and Jason compile there
  from their checkouts with `elixirc`, and the spike's `run.sh` runs generated tests and
  the existing `timeline_test.exs` against `timeline.ex` with no Mix.
- To rebuild the tutorial after editing `md/docs/tutorial/source/`: `pip install markdown`,
  then `python3 scripts/build.py` and `python3 scripts/check_site.py` from its folder.
  Its README lists the other scripts.
- A step in `next.md` is cited by number in about 25 files (`state.md`, plans, issues,
  the audit, ARCHITECTURE, the OpenSpec change). Moving a step means renumbering every
  citation in the same commit. Not every "step N" is a step of `next.md`:
  `md/docs/app-and-terminal.md`, the delegated-authority plan and the tutorial's Biscuit
  passage number steps of their own. The tutorial finds a step by its opening words, kept
  in `md/docs/tutorial/source/steps.txt`, so a change to a step's first words changes
  that file too; `check_next.py` fails until it matches.
- OpenSpec is a Node program: `npm install -g @fission-ai/openspec` works in a cloud
  session. Its folder is `openspec/` at the root.
- Quint is a Node program too: `npm install @informalsystems/quint`. In a cloud session
  give `quint run` the option `--backend typescript`, because its default simulator is
  fetched from an address that is refused there. `quint verify` fetches Apalache from
  GitHub, which works. Its Veil backend needs Lean 4.35.0, which `elan` cannot fetch
  there: put the `bin` folder of Lean's GitHub release archive on `PATH`, with any
  executable named `elan` beside it, then run `quint veil install` (about twenty
  minutes, 2 GB under `~/.quint/veil`).
- Elixir 1.20 needs Erlang/OTP 27 or later. Harness's CI tests Elixir 1.19 on OTP 28 and
  Elixir 1.20 on OTP 29. PropertyDamage's `main` needs Elixir 1.17 or later.
- The app listens on `127.0.0.1:4001` (`PORT` overrides). The socket is
  `~/.stratta/stratta.sock` (`STRATTA_SOCKET` overrides).
- The opener and the status hook are `STRATTA_OPENER` and `STRATTA_STATUS_HOOK`: shell
  commands of the operator's, which is where anything specific to Rex belongs.
- terminal-browser needs a terminal with the kitty graphics protocol, and sends usage
  telemetry unless `terminal-browser config set telemetry.usage off` is run.
- Rex is in a closed beta; its macOS app is the only desktop client so far.
