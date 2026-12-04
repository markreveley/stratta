---
type: handoff
updated: 2026-12-04
---

# Next

> The ordered list of what's next, and nothing else. What is true now is in `state.md`. The first open step is mirrored in the archive repo's repo manifest: change this file with `/update-next`, or run it after a hand edit (repo-template R30). A step names an analysis in the archive repo at most in words, never by link (repo-template R40).

1. **(agent; need)** Make Stratta require Elixir 1.20 on Erlang/OTP 29
   ([ARCHITECTURE D8](md/governance/ARCHITECTURE.md#d8-stratta-requires-elixir-120-on-erlangotp-29)).
   Four parts, in one push where the machine can run Mix and otherwise the first three:
   - Remove the three things Elixir 1.20 reports and 1.19 does not
     ([the issue](md/issues/2026-11-28-ci-first-run.md), item 3): the unused
     `require Logger`, the clause of `busy?/1` that is never used (read why it was
     written first), and the `&&` in a test's clean-up that does nothing.
   - In each `mix.exs`, ask for `~> 1.20`. In the README, state.md's Environment facts
     and the tutorial's section on the gate, say 1.20 and OTP 29.
   - In `.github/workflows/ci.yml`, one required job for each app on Elixir 1.20 with
     Erlang/OTP 29, and no job on 1.19. `md/docs/ci.md` changes in the same commit, and
     the control follows (`bin/ci_control.sh seed` on a branch, written up in
     `md/tested/`). CI has run 1.20 only on OTP 28; this is its first run on 29.
   - `.tool-versions` with the exact pair, which needs the patch versions from the
     operator's machine (`elixir --version`).
   Done when CI's run for the push is green on 1.20 and 29 and its control fails every
   check.
   Read first, in the tutorial: [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
2. **(agent, blocked on operator; experiment)** Find out whether Nix is worth using on
   the operator's Mac to give it the tools the gate needs: Phase 0 of
   [the nix plan](md/plans/2026-12-04-nix/nix.md). A research spike, in a session on
   the operator's Mac. He has agreed to Nix being installed there for it; whether it
   stays depends on the answer. Write down how it was installed, so it can be removed.
   - Find the Nixpkgs packages for Erlang/OTP 29 and Elixir 1.20 and the exact versions
     they give, and compare them with the pair step 1 writes into `.tool-versions`.
   - On a branch, write a first `flake.nix` with a development shell holding those two,
     git, a C compiler toolchain, `make`, Python 3 and `gh`, and lock it.
   - In that shell, in each of `core/`, `gui/` and `tui/`: `mix deps.get` and the gate's
     four commands, none of them piped. Best done in the same sitting as step 3, which
     runs the same gate on the Mac without Nix, so the two can be compared.
   Done when a report in `md/tested/` gives the versions, whether they match step 1's
   pair, the gate's outcome in the shell, what was awkward, yes or no to the plan's
   Phase 1, and a recommendation on the plan's question 1. "No, `.tool-versions` alone
   stays the pin" is a possible answer. Needs step 1.
   Read first, in the tutorial: [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
3. **(operator; need)** Run the gate on your own machine and say what
   happened. After step 1, in each of `core/`, `gui/` and `tui/`: `mix deps.get`, then
   the four commands in `AGENTS.md` under Working, none of them piped. CI runs them on
   Linux; they have not been run on a Mac. Say which Elixir and Erlang/OTP the machine
   has (`elixir --version`). Then start the daemon without the app
   (`cd core && mix run --no-halt`) and, from Ghostty, run one thread with Claude Code
   and one with Codex in a scratch repository (`stratta new --attach -a claude "..."`,
   and `stratta agents` for the other's name). Say for each whether it streamed, whether
   a request could be approved with `stratta approve`, and whether ctrl-c and ctrl-s
   behave in `stratta attach`. Step 4 needs both agents to have run. Nothing here needs
   Rex, terminal-browser or the app.
   Read first, in the tutorial: [Terminals: escape sequences, raw mode and pseudo-terminals](md/docs/tutorial/source/tutorial.md#20-terminals-escape-sequences-raw-mode-and-pseudo-terminals); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
4. **(agent, blocked on operator; need)** The first change made through
   OpenSpec, built with Stratta: an answer reaches only a request that is still
   waiting. The change is drafted in
   [`openspec/changes/answer-only-waiting-requests/`](openspec/changes/answer-only-waiting-requests/proposal.md):
   read its `proposal.md`, then the spec, `design.md` and `tasks.md`. The operator reads
   the spec first and says whether its scenarios are what he means. Then, on his
   machine, with the daemon running and the operator answering every request himself:
   - One Stratta thread, on its own branch and worktree, in which Claude Code does
     groups 1 and 2 of `tasks.md` (`/openspec-apply-change`).
   - A second Stratta thread with Codex, started fresh and not by a hand-off, given
     `review-brief.md` from the change's folder, the spec and the diff. It tries to
     break the change and writes what it finds in `md/audits/`. Whether a new thread
     can be started on the first thread's branch has not been checked; if it cannot,
     the second thread reads the diff from `stratta diff`.
   - Group 3 of `tasks.md`: each finding settled, the gate, the push, CI's run read.
   No agent answers a request, so the hole in step 16 is not in play.
   This run carries the whole method, thin ([ARCHITECTURE D10](md/governance/ARCHITECTURE.md#d10-the-whole-method-runs-once-thin-on-the-first-change-before-mjolnir)).
   Before it starts, the operator agrees a done state for each link, which the drafting
   agent proposes: the decision behind the change, written down where the operator
   keeps his decisions; the spec; the two agents' roles (who builds, who reads, who
   settles a finding); how much one commit holds; the second model's reading; and what
   verifies the result beyond the gate. Done when the change is archived, every link's
   done state is met or its miss is written down, and a report in `md/tested/` says what
   the run showed about the method: what OpenSpec added, what the second agent found
   that the gate did not, what was awkward in Stratta, and which link is weakest. That
   report is evidence for step 9. Needs step 3.
   Read first, in the tutorial: [Stratta.API: a closed set of named operations](md/docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations); [Authority: from reaching the socket to holding a grant](md/docs/tutorial/source/tutorial.md#29-authority-from-reaching-the-socket-to-holding-a-grant); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
5. **(agent, blocked on operator; experiment)** Try PropertyDamage on the daemon and say
   whether to use it. Background:
   the `property-damage` analysis,
   section 8. It needs a session on a machine with the versions Stratta requires and
   access to Hex, the suite from step 3 passing there, and the operator present: the
   library ships a skill, `pd-model-interview`, that interviews him about how one
   subsystem should behave, writes `model_spec.md` as the source of truth and generates
   the model from it. Take the library as a git dependency and the skill from the same
   commit, both pinned as
   [ARCHITECTURE D4](md/governance/ARCHITECTURE.md#d4-generated-tests-streamdata-for-the-pure-modules-propertydamage-tried-on-the-daemon-from-a-pinned-commit)
   says (its `main` at `7bfa10a`): no Hex release ships the skill. Use it on the smallest
   subsystem with a rule he fears breaking.
   Through `Stratta.API`, with the demo agent. It answers four things: whether an adapter
   inside the daemon's node works with events that arrive later; whether a failure
   shrinks to something readable; whether the coverage reports a rule that never fired;
   how long 100 sequences take against a real Harness session. Write the answers as a new
   analysis, and say yes or no. "No, use StreamData with the spike's pattern" is a
   possible answer. It also settles step 29. The operator placed it first among the steps on verification. A figure to
   compare it with: of 81 bugs seeded into the timeline, the spike's generated tests
   catch 37 and a replay of a Quint model catches 47
   (the architecture proposal (`stratta-spec-and-verification-architecture`),
   section 4.5). Step 36 bears on what that replay compares.
   Read first, in the tutorial: [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [Stratta.API: a closed set of named operations](md/docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations).
6. **(agent; need)** What is left of Phase 1 of
   [`md/plans/2026-11-28-adopt-propertydamage-method/adopt-propertydamage-method.md`](md/plans/2026-11-28-adopt-propertydamage-method/adopt-propertydamage-method.md),
   then Phase 2. Phase 1 is the gate, and CI runs it on every push
   ([`md/docs/ci.md`](md/docs/ci.md)). Left, each a change to the workflow and so
   followed by its control: a `core/mix.lock`, so that the three apps are tested against
   one version of Harness
   ([the issue](md/issues/2026-11-28-ci-first-run.md), item 2); the tutorial's checks and the layout check as a fourth
   job; `mix credo --strict`, after one run of it has been read; and `.tool-versions`,
   which is part of step 1. Phase 2 is the timeline's spec in
   `openspec/specs/timeline/spec.md`, the second spec after step 4's, from the fourteen rules of the spike in
   the `stratta-verification-design` analysis; two of its requirements wait on
   steps 7 and 8. With it, StreamData becomes a test dependency of `core/` and the
   spike's properties that pass come into the suite; each one that fails comes in as the
   failing-first test of its fix
   ([ARCHITECTURE D4](md/governance/ARCHITECTURE.md#d4-generated-tests-streamdata-for-the-pure-modules-propertydamage-tried-on-the-daemon-from-a-pinned-commit)). The lock file and credo change `mix.lock` files, which a cloud session
   cannot write because it cannot run Mix. It can do the rest: push, and read the run.
   Step 36 bears on the spike's rules: do it before Phase 2.
   Read first, in the tutorial: [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
7. **(operator; need)** Decide what a thread shows for a tool call that never finished.
   the `open-tool-calls` analysis
   gives the background and three options: leave the item as the agent left it; close it
   when the turn ends and record that Stratta closed it; or store it as it is and work
   out the display. Items 1 to 4 of the fold issue wait on this.
   Read first, in the tutorial: [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart).
8. **(operator; need)** Decide whether the code that folds events may ever raise.
   the `malformed-events` analysis
   gives the background and three options: leave it, so a malformed event ends the
   thread's session; make the fold accept anything and put a notice in the thread; or
   catch the error where events arrive. Item 5 of the fold issue waits on this.
   Read first, in the tutorial: [Links, monitors and letting it crash](md/docs/tutorial/source/tutorial.md#7-links-monitors-and-letting-it-crash); [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [ACP: what an agent speaks in protocol mode](md/docs/tutorial/source/tutorial.md#18-acp-what-an-agent-speaks-in-protocol-mode).
9. **(operator; need)** Decide how a second reader sees each change.
   the `second-reader` analysis
   says it can be automatic with nobody in the loop, and what is known about which
   model. The choices: keep pushing to `main` and review after the push; pull requests
   where CI must pass and an automated reviewer advises, which the analysis recommends;
   the same with the reviewer required; or either with a second reviewer from another
   maker. Anything but the first is an exception to pushing straight to `main`, and
   needs you to add a secret for the reviewer's model in the repository's settings.
   CI exists now and does not block: a push to `main` lands, and the run reports a
   minute later.
   Read first, in the tutorial: [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
10. **(agent; exploration)** Phase 1 of
   [`md/plans/2026-12-02-stratta-in-a-mjolnir-vm/stratta-in-a-mjolnir-vm.md`](md/plans/2026-12-02-stratta-in-a-mjolnir-vm/stratta-in-a-mjolnir-vm.md):
   build a Mjolnir VM that runs all of Stratta, test it with the demo agent, and save it
   as a snapshot. Read the plan's *What you need* and *Safety rules* first. Its Phase 1
   gives the order and most of the commands; none has been run. Ask the operator for a yes
   before starting the first VM, because the server is shared. Save the snapshot before
   any login. Needs a session on the operator's Mac, where `mj` is signed in. Done when a
   second VM, started from the snapshot, runs a demo thread. Step 11 needs this. Needs
   step 4: Mjolnir comes after the method's first run ([ARCHITECTURE D10](md/governance/ARCHITECTURE.md#d10-the-whole-method-runs-once-thin-on-the-first-change-before-mjolnir)). It also
   gives a machine with the versions Stratta requires.
   Read first, in the tutorial: [Files, shells, hosts and environments](md/docs/tutorial/source/tutorial.md#35-files-shells-hosts-and-environments).
11. **(operator; exploration)** Phase 2 of the same plan: start a VM from the snapshot,
   sign in to Claude inside it, open the app through an SSH tunnel and do one real task.
   The plan gives the commands. Write what happened in its Findings, then say which comes
   next: go on to its Phase 3 (a thread in a VM with one command), change something, or
   stop. Needs step 10.
   Read first, in the tutorial: [Files, shells, hosts and environments](md/docs/tutorial/source/tutorial.md#35-files-shells-hosts-and-environments).
12. **(agent, blocked on operator; experiment)** Phase 0 of
   [`md/plans/2026-11-25-pane-threads-via-hooks/pane-threads-via-hooks.md`](md/plans/2026-11-25-pane-threads-via-hooks/pane-threads-via-hooks.md): the spike that
   answers whether Claude Code still shows its own permission dialog while a
   `PermissionRequest` hook holds the request, and the six smaller questions listed
   there. It needs a session on a machine with Claude Code 2.1.295 or later, signed in.
   Write the findings into the plan's last section. In the same session, do Phase 4 of
   the slash-commands plan (what real agents advertise) Phase 0 of
   [`md/plans/2026-11-26-choice-requests/choice-requests.md`](md/plans/2026-11-26-choice-requests/choice-requests.md) (what options real agents put
   on a request), and Phase 0b of the composed-surfaces plan: a spike on the two other
   ways to draw a view, QIP components and a PixelGUI program, each asked the same five
   questions and judged against a page. The
   spike's reading and building need nothing and can start at once; only the look at
   pixels in a real pane needs the operator's terminal. Its finding should be in before
   step 18 if possible, because it bears on what views are made of. Second because a pane thread is how an agent's own interface becomes a
   pane, and its answer is go or no-go for step 19. Nothing below waits for it except
   step 19.
   In the same sitting, on the operator's host terminal, Phase 0 of the composed-surfaces
   plan, which has no code: how Rex shows a thread's status while `stratta attach` or
   `stratta watch` is open, including whether the per-thread records from the dashboard
   appear as separate entries; then the app in a terminal-browser pane
   (`terminal-browser open localhost:4001 --split right`), beside the viewer: whether the
   thread page streams and whether the diff panel draws. Write what you saw into that
   plan's Findings.
   Read first, in the tutorial: [Terminals: escape sequences, raw mode and pseudo-terminals](md/docs/tutorial/source/tutorial.md#20-terminals-escape-sequences-raw-mode-and-pseudo-terminals); [ACP: what an agent speaks in protocol mode](md/docs/tutorial/source/tutorial.md#18-acp-what-an-agent-speaks-in-protocol-mode); [Hooks: the agent's own interface, reporting in](md/docs/tutorial/source/tutorial.md#19-hooks-the-agents-own-interface-reporting-in).
13. **(agent; need)** Phases 0 to 2 of [`md/plans/2026-11-25-decision-records/decision-records.md`](md/plans/2026-11-25-decision-records/decision-records.md):
   the hand-written record from a recorded thread that decides whether the evidence slot is
   derivable, and whether an evidence id points at a timeline item or at an entry in a
   file of events ([`md/plans/2026-11-26-event-log/event-log.md`](md/plans/2026-11-26-event-log/event-log.md), Phases 2 to 4), then
   `Stratta.Decision`, its store, both times and `stratta decisions`, then
   the evidence — the ids of the timeline events between the start of the turn and the
   request. The root of the graph: steps 14, 15, 19, 20, 22 and 24 all read this record, and
   Phase 2 in particular is where step 24's claims get their grounds, so it is not
   optional to that track. Worth having alone, because "why was `2a` approved, and how
   long did it wait?" cannot be answered today.
   Open against this plan: [waiting time cannot tell deciding from being away](md/issues/2026-11-30-waiting-time-and-what-is-measured.md). Read it before starting.
   Read first, in the tutorial: [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [A decision as a record](md/docs/tutorial/source/tutorial.md#26-a-decision-as-a-record).
14. **(agent; need)** Phases 1 and 2 of
   [`md/plans/2026-11-25-decision-telemetry/decision-telemetry.md`](md/plans/2026-11-25-decision-telemetry/decision-telemetry.md): threads, turns and tool
   calls as OpenTelemetry spans with the OTLP exporter off by default, then the decision
   span and waiting time split into the agent's part and the operator's. Phase 1 needs
   nothing; Phase 2 needs step 13. Small, and it is what makes step 13 pay immediately. It
   is also the data the first graphical view in step 26 is most likely to draw.
   Open against this plan: [waiting time cannot tell deciding from being away, and no plan says what the measures are for](md/issues/2026-11-30-waiting-time-and-what-is-measured.md). The operator decides what the measures are for before Phase 2.
   Step 37 asks whether these spans name the function that handled them. Best decided before Phase 1.
    Read first, in the tutorial: [Traces and measures](md/docs/tutorial/source/tutorial.md#27-traces-and-measures).
15. **(agent; exploration)** Phase 0 then Phase 1 of
   [`md/plans/2026-11-25-policy-as-actions/policy-as-actions.md`](md/plans/2026-11-25-policy-as-actions/policy-as-actions.md): the go/no-go on taking
   `jido` as a dependency, then the rule set, the three shipped rules, and every automatic
   answer naming the rule that fired. Phase 0 needs nothing; Phase 1 needs step 13, so that
   an automatic answer is recorded with its rule. This is the README's first next step and
   it supersedes Phase 3 of the pane-threads plan. Phase 2 (the same rules as Jido actions
   and a skill) only if Phase 0 says yes; Phase 3 ("always allow this", which appends a rule
   and says which one it appended) follows Phase 1 whenever it is wanted. Two facts for
   Phase 0, read from the Jido repository at `14424fe` and not yet from a build: its `main`
   is `3.0.0-beta.3`, a beta that merges four packages into one, so its required
   dependencies include an HTTP client and a language-model client that rules would never
   call; and what the plan calls a skill is a `Jido.Plugin` there (in that version a skill
   is a loader for `SKILL.md` files), so Phase 2's wording changes with it. A third, from
   the same reading: that version also has flows (graphs of calls to actions, declared
   as data, with waits that hold no process), durable runs of flows described as needing
   no AgentServer, agent topology and a blackboard. With Phase 0's build, do the spike in
   Phase 0 of [`md/plans/2026-11-26-graphs/graphs.md`](md/plans/2026-11-26-graphs/graphs.md): one flow whose actions call
   `Stratta.API`, run under `Jido.Durable` with the file adapter. Its finding goes into
   that plan and does not bear on the go/no-go.
    Read first, in the tutorial: [Jido in one section: values, signals and turns](md/docs/tutorial/source/tutorial.md#22-jido-in-one-section-values-signals-and-turns); [Plugins, which the plans call skills](md/docs/tutorial/source/tutorial.md#23-plugins-which-the-plans-call-skills); [Who owns the session: Route A and Route B](md/docs/tutorial/source/tutorial.md#24-who-owns-the-session-route-a-and-route-b); [Flows, waits and a blackboard: the rest of Jido](md/docs/tutorial/source/tutorial.md#25-flows-waits-and-a-blackboard-the-rest-of-jido); [Policy: rules that answer](md/docs/tutorial/source/tutorial.md#28-policy-rules-that-answer); [Two graphs: what a thread leaves behind, and work across threads](md/docs/tutorial/source/tutorial.md#34-two-graphs-what-a-thread-leaves-behind-and-work-across-threads).
16. **(agent; need)** Phase 0 of
   [`md/plans/2026-11-25-delegated-authority/delegated-authority.md`](md/plans/2026-11-25-delegated-authority/delegated-authority.md): reproduce, as a test,
   an agent-run shell command approving another thread's pending request. With it, Phase 3
   of the composed-surfaces plan: the same answer given through the app, which has no
   login, by a process that is not the operator's browser. Needs nothing. Both belong in
   the suite before step 20 claims to have closed them.
    Read first, in the tutorial: [The control socket](md/docs/tutorial/source/tutorial.md#15-the-control-socket); [Authority: from reaching the socket to holding a grant](md/docs/tutorial/source/tutorial.md#29-authority-from-reaching-the-socket-to-holding-a-grant).
17. **(agent; exploration)** Phase 0 of [`md/plans/2026-11-25-code-mode-orchestrator/code-mode-orchestrator.md`](md/plans/2026-11-25-code-mode-orchestrator/code-mode-orchestrator.md):
   describe every `Stratta.API` operation (arguments, result, one line, read-only or not),
   add `stratta ops`, and a test that fails when an operation has no spec. Then Phase 2 of
   the composed-surfaces plan: `md/docs/socket-protocol.md`, a protocol version in `ping`,
   and a client in a second language that lists threads and follows one. Needs nothing.
   The specs are most of the protocol document, which is why the two sit together; step
   24 needs the protocol, and so does anything remote.
   Step 37 bears on this step: its analysis lists the operations and their callers from
   the source by rule, and found things the specs and the protocol document will meet.
    Read first, in the tutorial: [The control socket](md/docs/tutorial/source/tutorial.md#15-the-control-socket); [Stratta.API: a closed set of named operations](md/docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations); [One registry, three renderers](md/docs/tutorial/source/tutorial.md#31-one-registry-three-renderers).
18. **(agent; exploration)** Phase 1 of the composed-surfaces plan: the app taken apart. A page layout
   with nothing around it and the first three views cut out of the app as shared
   components (`timeline`, `diff`, `requests`), with the whole-app page rebuilt on them
   and its tests unchanged. `stratta open --view NAME`, `STRATTA_VIEW` and `STRATTA_URL`
   for the opener, `app.url`, and `stratta views`, the list an agent reads to learn what
   it can put in front of the operator. Two example openers, and one example status hook
   that opens a diff view while a thread waits and closes it when the thread resumes.
   Needs nothing; after step 17 so that the new operations arrive with specs. From here
   on, a step that adds something to look at adds it as a view: the decisions list
   (step 13, added here if it has landed), the grants that are live (step 20), the claims
   of a thread (step 24).
    Read first, in the tutorial: [PubSub: topics and subscribers](md/docs/tutorial/source/tutorial.md#13-pubsub-topics-and-subscribers); [Snapshots, and pushing no faster than a client reads](md/docs/tutorial/source/tutorial.md#14-snapshots-and-pushing-no-faster-than-a-client-reads); [Terminals: escape sequences, raw mode and pseudo-terminals](md/docs/tutorial/source/tutorial.md#20-terminals-escape-sequences-raw-mode-and-pseudo-terminals).
19. **(agent; experiment)** Phase 1 of the pane-threads plan: requests only (`stratta run`,
   `stratta hook`, `Stratta.PaneThread`), including the check that stops an agent from
   approving its own requests. Needs step 12's findings. Then Phase 3 of the
   decision-records plan, so that a request raised through a hook produces the same record
   as a headless one and there is only ever one record type; that half needs step 13.
    Read first, in the tutorial: [Hooks: the agent's own interface, reporting in](md/docs/tutorial/source/tutorial.md#19-hooks-the-agents-own-interface-reporting-in); [Behaviours: a contract a module signs](md/docs/tutorial/source/tutorial.md#21-behaviours-a-contract-a-module-signs).
20. **(agent; need)** Phase 1 of the delegated-authority plan: the behaviour, the unforgeable
    local grant, a grant on every answering path, the grant id in the decision record, and
    step 16's two reproductions now refused. Needs steps 13 and 16. After step 19 where
    possible, so that the hook's path is one of the answering paths it covers from the
    start.
    Read first, in the tutorial: [Behaviours: a contract a module signs](md/docs/tutorial/source/tutorial.md#21-behaviours-a-contract-a-module-signs); [Authority: from reaching the socket to holding a grant](md/docs/tutorial/source/tutorial.md#29-authority-from-reaching-the-socket-to-holding-a-grant).
21. **(agent; need)** The terminal client as a place to work. Phases 1 and 2 of
    [`md/plans/2026-11-25-slash-commands/slash-commands.md`](md/plans/2026-11-25-slash-commands/slash-commands.md): keep the list of slash commands
    an agent advertises, add `stratta commands`, and suggest them in the viewer's
    composer. Then [`md/plans/2026-11-25-terminal-hyperlinks/terminal-hyperlinks.md`](md/plans/2026-11-25-terminal-hyperlinks/terminal-hyperlinks.md): one
    OSC 8 link primitive in `Stratta.TUI.Render`, then the links Stratta generates itself
    (PR URLs, diff file paths, and a thread's page in the app through step 18's
    `app.url`); the width-accounting tests in Phase 1 are the part that matters. Then
    [`md/plans/2026-11-25-composer-editing/composer-editing.md`](md/plans/2026-11-25-composer-editing/composer-editing.md): a wrapped, cursor-editable
    composer in the viewer, replacing the append-only single line. The first two need
    nothing; the third follows the first, because both want the composer's arrow keys and
    the second one in should follow the first one's precedence rule.
    Read first, in the tutorial: [ACP: what an agent speaks in protocol mode](md/docs/tutorial/source/tutorial.md#18-acp-what-an-agent-speaks-in-protocol-mode); [Terminals: escape sequences, raw mode and pseudo-terminals](md/docs/tutorial/source/tutorial.md#20-terminals-escape-sequences-raw-mode-and-pseudo-terminals).
22. **(agent; exploration)** Phase 1 of the choice-requests plan: a request carries a kind and a list
    of options, an answer names one, and the decision record carries them. Needs step 13,
    and reads step 12's findings on what real agents send if they exist by then. Phase 2
    (references: pointing at a hunk, a file or a region from a view) needs step 18 and
    follows whenever it is wanted.
    Read first, in the tutorial: [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [A decision as a record](md/docs/tutorial/source/tutorial.md#26-a-decision-as-a-record).
23. **(agent; need)** Phase 1 of [`md/plans/2026-11-25-behaviour-shaped-ui/behaviour-shaped-ui.md`](md/plans/2026-11-25-behaviour-shaped-ui/behaviour-shaped-ui.md):
    a parent thread id on the thread record, threads nested in the dashboard, and the
    status rolled up from children. Needs nothing. The
    whole-app page's sidebar gets the same nesting from the shared component. The parent
    link is also the first line in a graph of work across threads
    ([`md/plans/2026-11-26-graphs/graphs.md`](md/plans/2026-11-26-graphs/graphs.md), Design 4). Whether it should come sooner than
    its number is the operator's to decide.
    Read first, in the tutorial: [One registry, three renderers](md/docs/tutorial/source/tutorial.md#31-one-registry-three-renderers); [Two graphs: what a thread leaves behind, and work across threads](md/docs/tutorial/source/tutorial.md#34-two-graphs-what-a-thread-leaves-behind-and-work-across-threads).
24. **(agent; experiment)** Phase 0 of [`md/plans/2026-11-25-claim-graph/claim-graph.md`](md/plans/2026-11-25-claim-graph/claim-graph.md): generate claim
    nodes from two or three real threads with structure only and no sentence from any model,
    and check them against artifact-dag's node format and its validator.
    Needs step 13. If the structure alone turns out to be of little interest, that is worth
    knowing before going on, and the operator decides what follows. Then Phases 1 to 3:
    thread-local claims, ancestry, the claims view, and promotion one claim at a time.
    Read first, in the tutorial: [A decision as a record](md/docs/tutorial/source/tutorial.md#26-a-decision-as-a-record); [Claims, and context as a recorded query](md/docs/tutorial/source/tutorial.md#33-claims-and-context-as-a-recorded-query).
25. **(agent; experiment)** Phases 1 to 3 of
    [`md/plans/2026-11-25-context-queries/context-queries.md`](md/plans/2026-11-25-context-queries/context-queries.md): record what today's hand-off
    seed carries, then build a seed from claims under a size budget with the query
    recorded, then run the comparison through the evals harness in artifact-dag.
    Phase 1 needs nothing; Phases 2 and 3 need step 24. The question it asks: does a hand-off seeded with
    claims do better than one seeded with the transcript at equal size? Write up what is
    found, whichever way it goes. Beside it, as an experiment and
    not a feature, [`md/plans/2026-11-26-per-request-context/per-request-context.md`](md/plans/2026-11-26-per-request-context/per-request-context.md): a
    fresh run of the agent for each request, started from text Stratta assembles and
    records. Its Phase 1 (the mode and the assembler, against the demo agent) needs
    nothing; Phase 0 belongs to step 12's session on a machine with the agents installed;
    Phase 2 tries it against a session on real work; Phase 3 shares this step's
    claims arm. What follows from it, including whether Stratta should ever own an
    agent's loop, is the operator's to decide from what is found.
    Read first, in the tutorial: [Claims, and context as a recorded query](md/docs/tutorial/source/tutorial.md#33-claims-and-context-as-a-recorded-query).
26. **(agent; exploration)** Phase 4 of the composed-surfaces plan: the first new view, `timing`,
    waiting time per request split into the agent's part and the operator's, as a page.
    Needs steps 14 and 18. Note every change it needed outside its own module. Then Phase 3 of the choice-requests plan (a view that draws a
    request's options and sends back the one picked), which needs step 22.
    Read first, in the tutorial: [PubSub: topics and subscribers](md/docs/tutorial/source/tutorial.md#13-pubsub-topics-and-subscribers); [Traces and measures](md/docs/tutorial/source/tutorial.md#27-traces-and-measures).
27. **(agent; exploration)** Phase 2 of the delegated-authority plan, for views: grants that name
    what they may answer (tools, thread, folder, expiry), hand-down that can only weaken,
    and each view holding a grant cut to its job, as the composed-surfaces plan's Design
    7 says. Most views can look; `requests` can answer; a view opened by an agent can
    only look. `stratta grants` lists views among the holders. Needs steps 18 and 20 and
    can start as soon as both have landed. Whether it should come sooner than its
    number is the operator's to decide.
    Read first, in the tutorial: [Authority: from reaching the socket to holding a grant](md/docs/tutorial/source/tutorial.md#29-authority-from-reaching-the-socket-to-holding-a-grant).
28. **(agent, blocked on operator; exploration)** Phase 0 of
    [`md/plans/2026-11-25-remote-access/remote-access.md`](md/plans/2026-11-25-remote-access/remote-access.md), the terminal half: the client
    against a socket forwarded over SSH, and a view page reached through a forwarded
    port, which are the two paths the app-first plan's Design 8 names as never tried.
    Needs two machines; the VM from step 10 can be the second.
    Read first, in the tutorial: [Stratta.API: a closed set of named operations](md/docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations); [Files, shells, hosts and environments](md/docs/tutorial/source/tutorial.md#35-files-shells-hosts-and-environments).
29. **(agent; need)** Test whether `Stratta.ThreadServer.terminate/2` runs when it is needed. It
    saves the timeline and closes the agent's session, but the process does not trap exits,
    and both `Threads.delete_thread/1` and a daemon shutdown stop it through its supervisor.
    By OTP's rule a GenServer that does not trap exits is then killed without `terminate/2`
    being called. This was read from the code, not run. Two tests settle it: delete a thread
    that has a live demo-agent session and assert that the session ends; stop the daemon
    inside the save debounce after an event and assert that the item is on disk. If either
    fails, the likely fix is to trap exits in `init/1` and handle the exit messages that
    follow. Needs nothing and can be done at any time; it is last only because nothing
    waits on it. Phase 3 of the event-log plan would cover the second case by another
    route, events written as they arrive, and the tests are worth having either way. The
    finding is filed in
    [`md/issues/2026-11-27-thread-server-terminate.md`](md/issues/2026-11-27-thread-server-terminate.md).
    Both cases were run at `3c752b5` and both fail; step 38 does this step.
    Read first, in the tutorial: [Links, monitors and letting it crash](md/docs/tutorial/source/tutorial.md#7-links-monitors-and-letting-it-crash).
30. **(operator; experiment)** Decide whether
    [`md/plans/2026-11-26-adversarial-boundaries/adversarial-boundaries.md`](md/plans/2026-11-26-adversarial-boundaries/adversarial-boundaries.md) enters this list,
    and where. It tests your working assumption that agents are adversarial, and
    the analysis (`stratta-habitat-and-stratta`) is its background. The options: leave it
    out; add only its Phase 0, a scripted agent that misbehaves on purpose and tests that
    record which boundaries hold, with no fixes, which needs nothing and shares step 16's
    two reproductions; or add it together with Phase 0 of the thread-environments plan,
    because the analysis argues that most boundaries need a thread to run somewhere the
    daemon does not. It is numbered last so that no other step's number changes. Nothing
    waits on it.
    Read first, in the tutorial: [Authority: from reaching the socket to holding a grant](md/docs/tutorial/source/tutorial.md#29-authority-from-reaching-the-socket-to-holding-a-grant).
31. **(operator; need)** Decide whether the design commitments become a governing
    document. They are in
    [`md/docs/design-commitments.md`](md/docs/design-commitments.md), unchanged.
    repo-template puts a rule the repo lives by in `md/governance/`, which holds only
    five named files. The choices: leave them in `md/docs/`; rewrite them as
    `md/governance/POLICY.md`, numbered P1 to P4 with what checks each, and repoint the
    plans that cite them; or split them, since commitments 1 and 2 read as design and 3
    and 4 as rules. Numbered last so that no other step's number changes. Nothing waits
    on it.
32. **(agent, blocked on operator; need)** Run the tutorial's labs and its restart check on
    the versions Stratta requires: `sh md/docs/tutorial/scripts/run_labs.sh` and
    `sh md/docs/tutorial/scripts/check_timeline_ids.sh`, and commit the new transcripts.
    Both have only run on Elixir 1.14.0 with Erlang/OTP 25. Watch for new compiler
    warnings in the exercise files, and run `solutions/02_supervision.exs` a few dozen
    times: one early run did not report a clean pass and its output was lost, and 200
    later runs never repeated it. Numbered after the others so that no step's number
    changes.
33. **(agent; need)** The tutorial's open items, most useful first. Each says what was not
    done.
    - Part 8 describes the gate and CI and nothing else of the method Stratta is now
      built by. It wants a section on what a spec is when the timeline's spec exists, one
      on what a counterexample looks like when generated tests have produced one, and one
      on the second reader when that is decided. Parts 1 to 7 do not describe the plan to
      adopt the method, the adversarial-boundaries plan, or steps 1 and 4 to 8; section 36
      names them.
    - No terminal output from Stratta appears in it. Section 3's walk through a
      permission request would be stronger with a recorded demo-agent thread beside it:
      the socket frames of `stratta approve 2a`, and the thread's file before and after.
      Needs a machine that runs Stratta.
    - The method table in section 18 rests on a retrieval tool's answer about one page
      of the Agent Client Protocol and on search excerpts. Read the protocol's overview,
      prompt-turn and tool-call pages for version 1 directly.
    - The hooks reference was read to the first 100,000 of about 283,000 characters.
      The fields of a permission request and the name of the "do not ask again" key were
      not reached. Confirm them when step 12's spike runs.
    - Sections 22 to 25 describe Jido at `14424fe`, a beta. Re-check them when step 15
      builds against Jido, and put the findings of that step's durable-flow spike into
      sections 25 and 34.
    - There is no lab for sections 22 to 25. A useful one: the three shipped rules as
      actions in one agent, with Lab 7's policy tests passing against it unchanged.
    - The seven diagrams scroll sideways on a narrow screen, and section 34 has no
      picture of its two graphs.
34. **(operator; exploration)** Decide whether Stratta gets a model layer, and in which
    tool.
    the `spec-and-verification-architecture` analysis
    proposes four layers: requirements in OpenSpec, as decided; a model in Quint for a
    subsystem where order matters; Lean as the proof checker behind that model; and tests
    on the real program. Its section 5.1 gives the choices: Quint, tried on one
    subsystem, which the analysis recommends; no model layer, which is what is adopted
    now; TLA+; or Veil written by hand. If Quint, say which subsystem: the timeline,
    which the trial modelled, or requests and answers across clients, where two things
    can happen in either order. It does not replace step 5, whose result it is meant to
    be compared with. Numbered after the others so that no step's number changes. Nothing
    waits on it.
    Read first, in the tutorial: [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
35. **(operator; exploration)** Decide who accepts a change to a requirement. Section 5.2
    of the same analysis gives four choices: nobody, as now; the operator, for a change
    under `openspec/specs/` only, which the analysis recommends; the operator, for every
    change, as in beatcode-lean; or nobody, with CI listing each requirement changed
    since he last accepted it. Anything but the first is an exception to pushing straight
    to `main`, or a new check. Best decided together with step 9, the second reader.
    Nothing waits on it.
    Read first, in the tutorial: [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
36. **(agent; need)** Check the audit of the proposal review, and do the work it leaves.
    The audit is in the archive repo, listed under stratta in its root `MANIFEST.md`
    (the `stratta-beatcode-proposal-review-audit` output folder). It found the review's main
    findings mostly right, with a handful of factual errors and some things missed, and
    reran the proposals' checks on Linux: nearly all reproduced, but `tla_connect`'s
    control did not fail, and one of the spike's failing rules fails only in some runs.
    Nobody has checked the audit, so check each finding against its source before acting
    on it, on a model other than the audit's (Claude Opus 5.5); it suggests Claude Fable
    5.2 at high effort. All of the work is in reach of a cloud session with push access
    to both repos:
    - In the archive repo: parts A and B of `review-fix-brief.md`, beside the audit. They
      correct the review and the two proposals where they are wrong, each correction to a
      past day with its correction line, and mark with challenge lines what reading
      cannot settle.
    - Here: the two issues from the review,
      `md/issues/2026-11-29-timeline-replay-projection.md` and
      `md/issues/2026-11-29-approval-resolution-can-overwrite-final-status.md`, take what
      the audit reran (S4 reproduced; S5's control did not fail in two tries) and what its
      section 6 read in Jido.Harness about when a pending approval is denied. Their
      "Reported" lines link into the archive repo by a path that leaves this repo: remove
      the links, since links run from the archive to this repo.
    - Here: where the audit corrects a fact a step rests on, correct the step. Step 5's
      replay that catches 47 compares seven fields of each item, not the whole thread. In
      step 6's Phase 2, the spike's `restart_leaves_nothing_open` failed in 5 of 7 runs of
      1,000, so a failing-first test drawn from it can pass by chance.
    - Add `(operator)` steps for what the brief leaves the operator: the two readings it
      marks with challenge lines (whether attempt 4's five findings were false positives;
      whether the shared comparison page's acceptance sentence is wrong as a whole or only
      in its second clause), and whether the review keeps the file name `review.md`, which
      the archive gives its weekly reviews.
    Best done before step 6's Phase 2 and before steps 34 and 35 are decided, since it
    bears on all three. Numbered after the others so that no step's number changes.
    Read first, in the tutorial: [The life of one permission request](md/docs/tutorial/source/tutorial.md#3-the-life-of-one-permission-request); [A pure core inside a process shell](md/docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
37. **(operator; exploration)** Decide whether Stratta gets a graph of its own code, and
    what for. The `code-graph-stratta-beatcode-lean` analysis, in the archive repo and
    listed under stratta in its root `MANIFEST.md`, ran the tools on the three apps and
    sets out the choices in its sections 5 and 7. Nothing in use has called for this.
    Decide:
    - What a graph would be for: checks in CI and views for you, which the analysis
      assumes because an agent can read the three apps whole, or something agents
      navigate by.
    - How much of it: nothing; Graphify as a picture only (it has 89% of the calls the
      compiler resolves and none of the 70 connections that are not calls); the
      compiler's calls, through Fathom or a small tracer; or Stratta's own connections
      as well (named operations, GenServer messages, PubSub topics), with checks. The
      last can ride on step 17, which already needs the list of operations.
    - Whether the spans of step 14 carry the name of the function that handled them, so
      that a trace points into the code.
    - Whether any check made from this joins the gate, or runs beside it and reports.
    The analysis also found four things in this repo that no issue records, in its
    section 8. Say whether an agent should check each against the code and file it in
    `md/issues/`: a cloud session ran Mix and all three suites from git checkouts, which
    step 6 and `state.md` say it cannot; the app reaches the core by direct calls and no
    named operation, which bears on step 17's protocol document; `ping` and
    `thread.draft_pr` have no caller by name; and ctags gives no last line for an Elixir
    function. Numbered after the others so that no step's number changes. Nothing waits
    on it.
    Read first, in the tutorial: [PubSub: topics and subscribers](md/docs/tutorial/source/tutorial.md#13-pubsub-topics-and-subscribers); [Stratta.API: a closed set of named operations](md/docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations); [Traces and measures](md/docs/tutorial/source/tutorial.md#27-traces-and-measures).
38. **(agent; need)** Phase 1 of
    [`md/plans/2026-12-03-review-fixes/review-fixes.md`](md/plans/2026-12-03-review-fixes/review-fixes.md):
    six fixes from an adversarial review, each with its failing test first. A stopped
    thread ends its session and saves, which does step 29; a restarted thread resumes the
    agent's conversation; `thread.approve` refuses a decision that is not `approve` or
    `deny` (today `"reject"` approves); threads created at once get their own slots; agent
    text is cleaned on every path the terminal draws; the data directory is private and
    the development app checks origin. All but the origin check were run against the demo
    agent at `3c752b5` ([the issue](md/issues/2026-12-03-adversarial-review.md)). Needs
    nothing. The plan's Phase 2 is four choices for the operator, step 39; Phase 3 waits on steps 3 and 28; Phase 4 corrects four plans.
    Best done before step 13, which reads the stored timeline and the session that the
    first two fixes change; after step 4 if possible, so that the third fix sits beside
    that change's check. Numbered last so that no step's number changes.
    Read first, in the tutorial: [Links, monitors and letting it crash](md/docs/tutorial/source/tutorial.md#7-links-monitors-and-letting-it-crash); [Events, sequence numbers and what survives a restart](md/docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart); [Stratta.API: a closed set of named operations](md/docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations); [Terminals: escape sequences, raw mode and pseudo-terminals](md/docs/tutorial/source/tutorial.md#20-terminals-escape-sequences-raw-mode-and-pseudo-terminals).
39. **(operator; need)** Four choices from the review-fixes plan's Phase 2, each for a
    defect that was run and seen ([the issue](md/issues/2026-12-03-adversarial-review.md),
    items 5, 6 and 9). Each fix waits on your answer:
    - **Push and ship from a thread that works in the project folder itself**, with no
      worktree of its own. Today it commits every change in the folder, yours included,
      and pushes to whatever branch the folder was on when the thread was made. Refuse
      push and ship for such a thread; push the branch the folder is on now; or commit
      only the files the agent changed.
    - **Removing a project whose threads have uncommitted work.** Today the work is
      deleted, though the app says no files are deleted. Refuse while work is uncommitted;
      ask, listing the files; or keep the folders and only take the project out of the
      list.
    - **`y` and `n` in `stratta attach`.** Today one key answers a request whenever the
      box you type in is empty, so a request that arrives as you start a word with `y`
      or `n` is answered unread. Keep it; ask for a second key; or ignore the key for a
      moment after a request appears.
    - **A request nobody answers.** Today it is denied after ten minutes and shown as if
      you had denied it. Keep ten minutes and show it as timed out; another limit; or no
      limit. This bears on what waiting time means, the open question in
      [the waiting-time issue](md/issues/2026-11-30-waiting-time-and-what-is-measured.md).
    Step 38 needs none of these. Numbered last so that no step's number changes.
    Read first, in the tutorial: [The life of one permission request](md/docs/tutorial/source/tutorial.md#3-the-life-of-one-permission-request); [Terminals: escape sequences, raw mode and pseudo-terminals](md/docs/tutorial/source/tutorial.md#20-terminals-escape-sequences-raw-mode-and-pseudo-terminals).
40. **(agent; experiment)** The two parts of
    [`md/plans/2026-12-03-verification-gaps/verification-gaps.md`](md/plans/2026-12-03-verification-gaps/verification-gaps.md)
    that need nothing. That plan covers five things on verification that no other plan or
    step does: weakened checks, races, where a requirement came from, a scenario-to-test
    check, and how much verification a change gets.
    - Phase 1, item 1: list every commit on `main` that weakened a check, and whether its
      message said so. Write the list in the plan's Findings. An empty list says the
      report in item 2 is not needed yet.
    - Phase 2, item 1: list every place where two callers can change the same state with
      no single process between them, each marked read or run. Its item 2, the
      concurrent tests, follows step 38.
    Phases 3 and 5 are questions for the operator, best decided with steps 35 and 9.
    Phase 4 needs step 4. Numbered last so that no step's number changes.
    Read first, in the tutorial: [Tasks: work that must not block the owner](md/docs/tutorial/source/tutorial.md#10-tasks-work-that-must-not-block-the-owner); [PubSub: topics and subscribers](md/docs/tutorial/source/tutorial.md#13-pubsub-topics-and-subscribers); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
41. **(operator; exploration)** Decide whether Stratta gets a `md/governance/DOCTRINE.md`
    with one statement: *judgment that a pipeline relies on is kept as checks shown able
    to fail; a judge's findings advise until they become one.* A judge here is a model
    asked to review or grade work. The choices: add it as doctrine; write it into the
    verification-gaps plan instead; or leave it. Nothing waits on it. Numbered last so
    that no step's number changes.
42. **(agent; need)** The parts of
    [`md/plans/2026-12-03-pstack-borrowings/pstack-borrowings.md`](md/plans/2026-12-03-pstack-borrowings/pstack-borrowings.md)
    that need nothing. The plan takes from pstack, a set of agent skills in Cursor's
    plugin repository, what fits this repository's rules.
    - Phase 1: a table of every rule in `AGENTS.md` and the design commitments with what
      enforces it, then a check that the code has no comments, run in CI. A change to the
      workflow, so `md/docs/ci.md` changes in the same commit and the control follows: the
      check must fail on the parent of `1c021fb`, which still has the 169 comments, and
      on a branch with one comment seeded into each app, written up in `md/tested/`.
    - Phase 3: in group 3 of the first change's `tasks.md`, rerun each finding before it
      is settled, and count what was dropped. Best done before step 4.
    Phase 2, a skill that drives a daemon with the demo agent, needs a session that runs
    Mix; its control uses step 38. Phases 4 and 6 are questions for the operator, Phase 5
    waits on step 34, and Phase 7 is a note for the graphs plan's Phase 2. Numbered
    last so that no step's number changes.
    Read first, in the tutorial: [The life of one permission request](md/docs/tutorial/source/tutorial.md#3-the-life-of-one-permission-request); [The gate, and the machine that runs it](md/docs/tutorial/source/tutorial.md#41-the-gate-and-the-machine-that-runs-it).
