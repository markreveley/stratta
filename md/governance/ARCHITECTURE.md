# Stratta: architecture

> Status: draft v2 · 2026-11-30 · describes what is built, read from the code at `b59df68` and not run

## 1. Thesis

Stratta is a control plane for coding agents: one daemon, built on `Jido.Harness`, owns
each agent thread as a supervised process, and its front ends, a LiveView app and a
terminal client, are clients of that daemon.

## 2. Parts

Read from the code at `b59df68`, not run. The tutorial explains each part from the
process up; the links go to its sections.

| part | where | what it does |
|---|---|---|
| The supervision tree | `core/lib/stratta/application.ex` | Starts, each restarted on its own: PubSub, the store, the registry of thread processes, the supervisor that starts them, a supervisor for short tasks, and the socket. Registers the demo agent ([tutorial 8](../docs/tutorial/source/tutorial.md#8-supervisors-and-the-application)). |
| The store | `Stratta.Store` | One process that owns the data directory (`STRATTA_DATA_DIR`, else `~/.stratta`). `state.json` holds projects, thread records and each workspace's current thread; `threads/<id>.json` holds one thread's timeline. Every write goes through this process and is written to a temporary file, then renamed. |
| A thread's process | `Stratta.ThreadServer` | One per open thread, started when the thread is first touched and found by its id ([tutorial 9](../docs/tutorial/source/tutorial.md#9-one-process-per-thread-found-by-name)). It owns the agent's session, which it starts only on the first message; a task that reads the session's events and sends them to it; and the thread's timeline. It saves the timeline and announces every change. |
| The timeline | `Stratta.Timeline` | Pure code with no process: it folds the agent's events into the items a thread shows, of eight kinds (user, assistant, thinking, tool, plan, approval, turn end, notice) ([tutorial 11](../docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell)). |
| Threads and projects | `Stratta.Threads` | Creates a thread, in its own git branch and worktree when asked; hands a thread to another agent; deletes; slots; each workspace's current thread; diff, commit, push and ship. |
| Git | `Stratta.Git` | Runs `git`, and `gh` for pull requests, in the thread's folder, with the user's own configuration and sign-in. |
| Agents | `Stratta.Providers`, `Stratta.DemoAdapter` | The list of agents `Jido.Harness` knows, with each one's readiness, checked at most once a minute. The demo agent is a scripted stand-in for a real one. |
| The operations | `Stratta.API` | A closed list of named operations with JSON-shaped arguments and results, such as `thread.send` and `thread.approve`. An operation returns a result or an error message and never raises ([tutorial 16](../docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations)). |
| The socket | `Stratta.Socket` | A Unix socket in the data directory. Each frame is JSON with its length in front. It serves the operations, and lets a client subscribe to a thread, to the list of threads or to a workspace's current thread ([tutorial 15](../docs/tutorial/source/tutorial.md#15-the-control-socket)). |
| The app | `gui/` | A Phoenix LiveView app on `127.0.0.1:4001`. It runs the core in its own node, so a running app is the daemon. It calls `Stratta.Threads` and `Stratta.ThreadServer` directly, not the operations. |
| The terminal client | `tui/` | `stratta`, a separate program: a dashboard, a thread viewer, a diff view and one-shot commands. It reaches the daemon only through the socket. |
| The agent's session | `Jido.Harness` (a dependency) | Starts an agent's CLI, speaks to it and turns what it says into events. A session does not outlive the BEAM node that started it. |

## 3. Flow

**A message.** The terminal client sends `thread.send` over the socket, and the socket
runs the operation in a short task; the app calls `ThreadServer.send_input` itself.
Either way the thread's process starts if it is not running, and starts the agent's
session if there is none: it checks that the agent is ready, and resumes the agent's own
earlier conversation when the agent supports it. The text then goes out as a new turn,
is queued if a turn is running, or steers the running turn when asked and supported.
The timeline gets a user item, and the change is announced.

**Events coming back.** A task reads the session's event stream and sends each event to
the thread's process. The process folds it into the timeline, saves at most 400 ms
later, and announces a new snapshot on the topic `thread:<id>`. When the thread's
status, record or waiting requests change, it also announces on `threads`
([tutorial 12](../docs/tutorial/source/tutorial.md#12-events-sequence-numbers-and-what-survives-a-restart),
[13](../docs/tutorial/source/tutorial.md#13-pubsub-topics-and-subscribers)). The app re-renders from the snapshot. Each
socket connection collects what arrives within 40 ms and sends only the latest, so a slow
terminal does not fall behind a fast agent
([tutorial 14](../docs/tutorial/source/tutorial.md#14-snapshots-and-pushing-no-faster-than-a-client-reads)).

**A permission request** ([tutorial 3](../docs/tutorial/source/tutorial.md#3-the-life-of-one-permission-request)). The
agent asks; the timeline adds an approval item with the thread's next label (`a`, `b`,
…) and the status `pending`. A client answers by slot and label, such as `2a`.
`thread.approve` finds the request with that label in that thread, refuses it if it is
no longer pending, and passes the answer to the session. The item is marked at once,
and the session's own event confirms it. When a turn ends, its requests still waiting
are marked `expired`.

**A restart.** The daemon gives a slot to any thread without one. A thread's process
starts when the thread is next touched: it loads the stored items, carries on counting
ids from them, and marks what can no longer be answered, a waiting request as `expired`
and an unfinished tool call as `interrupted`, with a notice. No agent session starts
until the next message.

## 4. Boundaries and invariants

**Boundaries.**

- Nothing is opened on the network. The app listens on `127.0.0.1` and has no login.
  The socket is readable and writable by its owner only. Whoever can reach either can
  do anything it offers: nothing yet says who may answer what
  ([the delegated-authority plan](../plans/2026-11-25-delegated-authority/delegated-authority.md)).
- There are two ways in. The app calls the core's modules in the same node; every other
  client goes through `Stratta.API` over the socket. The two meet in the thread's
  process (`ThreadServer`), so a rule that must hold for every client belongs there; a
  rule placed on the operations does not reach the app.
- Agents run as their own CLIs under the user's own sign-in. Stratta stores no
  credentials.
- Two contracts are read by others: the operations and the socket's frames, by `tui/`
  and any other client; and the files in the data directory, by every later version of
  the daemon.

**Invariants.** What the code keeps, as read; where something is known to break one, it
is named.

1. One daemon per data directory. The socket does not start if another daemon answers
   on its path.
2. One process per thread. The registry holds each thread id once.
3. An item's id names one item for as long as the thread exists, across restarts.
   Loading gives a fresh id to any item stored without one or with a repeated one.
4. A request's label is never reused in a thread. The count carries on from the highest
   label stored.
5. An answer goes to the request it names, in the thread it names, and only while that
   request is waiting. With several waiting and none named, the answer is refused, not
   guessed. Known gaps: these checks are in `Stratta.API`, so the app's answers skip the
   one on waiting ([the issue](../issues/2026-11-30-app-answer-skips-pending-check.md));
   and a later answer event from the agent can overwrite one already given
   ([the issue](../issues/2026-11-29-approval-resolution-can-overwrite-final-status.md)).
6. History survives a restart: the timeline is saved at most 400 ms after a change, and
   when the thread's process ends. Not established: whether that last save runs when a
   thread is deleted or the daemon stops
   ([the issue](../issues/2026-11-27-thread-server-terminate.md), step 38 of `next.md`).
7. Every stored file keeps loading in later versions. This is a rule the code is held to
   (`AGENTS.md`), not something the code checks.
8. After a restart nothing is left waiting on a session that is gone. Known gaps: a
   repeated warning, a tool call left `in_progress`, and a finished turn reported as
   unfinished ([the fold issue](../issues/2026-11-27-timeline-fold.md), items 1, 3 and 4).
9. An operation never raises: it returns a result or an error message.

## 5. Decisions

Each decision opens with its status, the date of that status, and the analysis and thread
it came from, both in direction (repo-template R35). A plan's decision moves here when
the operator accepts it (repo-template R27).

### D1. The method is PropertyDamage's, whole

*accepted · 2026-11-28*

- Stratta is built by the method PropertyDamage's repository uses: behaviour specified in
  OpenSpec, a gate of commands every change must pass, evidence rules, a second reader on
  each change, a pinned toolchain, and its library for testing the daemon with generated
  sequences.
- The alternative was the verification design assembled for Stratta from several
  sources, which [the verification plan](../plans/2026-11-27-verification/verification.md)
  would have built. It lost because it had produced nothing, while the method has
  produced a working library in the same language, with the same agent tooling, whose
  subject is verification.
- What the assembled design has and the method lacks is D6.
- Decided by the operator. The order of putting it in place is in
  [the adopt plan](../plans/2026-11-28-adopt-propertydamage-method/adopt-propertydamage-method.md).

### D2. OpenSpec sits at the root, as the tool ships

*built · 2026-11-28*

- `openspec/` holds the specs and the changes; the tool's skills are in
  `.agents/skills/`.
- It is a declared exception to repo-template's rule that documents live under `md/`.
  Moving it under `md/` was the alternative; the tool expects its folder at the root.
- Recommended by the drafting agent when the operator asked. Undone by deleting those
  folders.

### D3. The method and the library are separate commitments

*accepted · 2026-11-28*

- PropertyDamage's library is committed to only after it has run against the daemon.
- If it does not fit, PropCheck or StreamData takes its place, and nothing else in D1
  changes.

### D4. Generated tests: StreamData for the pure modules; PropertyDamage tried on the daemon from a pinned commit

*accepted · 2026-11-30*

- **The pure modules** (the timeline's fold, diff parsing, label arithmetic) are tested
  with StreamData, declared as `{:stream_data, "~> 1.4", only: :test}`, the range
  PropertyDamage requires, so that both resolve to one version. The timeline spike's
  properties that pass come in at once. Each one that fails comes in as the
  failing-first test of its fix, as Phase 2 of the adopt plan orders, because two of the
  four failing rules wait on the operator's decisions.
- **The daemon**: PropertyDamage, in step 6 of `next.md`, as a git dependency pinned to
  its `main` at `7bfa10a8c8ec166eaffed4615f9de08082ddb692`, with the
  `pd-model-interview` skill from the same commit.
  - Not Hex: no Hex release ships the interview skill, and the latest, 0.2.0, is from
    June.
  - Not its `ground-up` branch: there the interview skill still writes the same engine as
    `main`, and the new engine, `PropertyDamage.Next`, is reached only by writing a
    model by hand.
- **PropEr and PropCheck are not added.** They stay D3's fallback. Against them: their
  state machines shrink by removing commands and leave arguments as drawn, and no option
  caps the executions a shrink spends; their published licence is GPL 3.0 and Stratta's
  is Apache-2.0. For them: PropEr's parallel state machine is the only one of the three
  that runs commands in real concurrent processes. Races between a thread's process, the
  socket and subscribers are tested by neither library chosen here.
- Superseded if step 6 says no to PropertyDamage.

### D5. What plans, steps and spec changes are for

*accepted · 2026-11-30*

- A plan in `md/plans/` and a step in `next.md` say what is next and why.
- An OpenSpec change is how one step's behaviour is specified and carried out.
- `state.md` and `next.md` stay the handoff.
- Drafted by the agent that wrote the adopt plan, with no alternatives recorded, and
  accepted by the operator.

### D6. What the method lacks is added only on evidence

*accepted · 2026-11-30*

- What the assembled verification design has and PropertyDamage's method lacks is added
  one part at a time, when something shows it is needed: checks held back from the
  coding session, seeded bugs in the code, a check of the front ends, review rules read
  from the base branch.
- The alternative was to build them all in from the start, as
  [the verification plan](../plans/2026-11-27-verification/verification.md) would have.
  It lost for the reason in D1.
- Drafted by the agent that wrote the adopt plan and accepted by the operator.

### D7. The first thread in a VM is a whole Stratta inside it

*accepted · 2026-12-02*

- To run a coding agent in a Mjolnir VM, the daemon, the agent and the project's files
  all go inside the VM. The operator reaches the app through an SSH tunnel.
- The alternative was Stratta on the operator's machine with only the agent in the VM. It
  lost because Stratta reads diffs and makes commits on its own machine, so it would miss
  the agent's edits.
- Recommended by the drafting agent and chosen by the operator. Nothing has been run. The
  phases are in
  [the plan](../plans/2026-12-02-stratta-in-a-mjolnir-vm/stratta-in-a-mjolnir-vm.md).

### D8. Stratta requires Elixir 1.20 on Erlang/OTP 29

*accepted · 2026-12-02*

- Stratta requires Elixir 1.20 and Erlang/OTP 29, the pair on the operator's machine,
  and CI's required jobs run on that pair. Elixir 1.19 is no longer supported.
- The alternative was to stay on Elixir 1.19 with Erlang/OTP 28. It lost because the
  operator's machine could not then pass the gate, and because 1.20's type checker
  reports code that does nothing, which 1.19 does not see.
- What was known when it was decided: on Elixir 1.20.5 with Erlang/OTP 28 every test
  passes in CI and the compiler reports three things, none a defect a user would meet
  ([the issue](../issues/2026-11-28-ci-first-run.md), item 3). Stratta had not been run
  on Erlang/OTP 29. Jido Harness's own CI tests Elixir 1.20 on Erlang/OTP 29.
- Recommended by the `elixir-1-20` analysis and decided by the operator. Not yet in
  place: step 1 of `next.md`.

### D9. The first spec is one rule about answers, built with Stratta and read by a second agent the operator drives

*accepted · 2026-12-02*

- The first change made through OpenSpec is
  [`answer-only-waiting-requests`](../../openspec/changes/answer-only-waiting-requests/proposal.md):
  an answer reaches only a request that is still waiting. The timeline's spec, which
  Phase 2 of the adopt plan named first, comes second.
- It is built in a Stratta thread by one coding agent and read by a second agent, from
  another maker, in a second Stratta thread. The operator starts both and answers every
  request. No agent answers a request, so the open question of who may answer
  (section 4, rule 5) is not in play.
- The alternatives. For the first spec: the timeline, which lost because two of its
  requirements wait on decisions not yet made. For the second reader on this change: an
  outside tool that has one agent delegate to another, which lost because Stratta
  already runs several agents in threads; and a reviewer in CI, which is still open.
- This decides the method for this one change. How a second reader sees every change is
  still step 11 of `next.md`, and this change's report is evidence for it.
- Proposed in conversation with a drafting agent and decided by the operator.

### D10. The whole method runs once, thin, on the first change, before Mjolnir

*accepted · 2026-12-04*

- The first change (D9) carries every link of the method, each as thin as will work:
  the decision behind it, recorded where the operator's decisions are kept; its spec;
  the roles of the agents that build and read it; the size of a commit; a reading by a
  second model; and verification. Each link gets a done state, agreed with the operator
  before the link starts. The link that run shows to be weakest is the one thickened
  next.
- Work on Mjolnir (D7) starts after that run, not alongside it. Verification comes
  before Mjolnir, and the method comes before verification can be trusted.
- The alternative was to finish each link on its own before starting the next. It lost
  because a link is built ahead of use that way, which design commitment 3 warns about.
  The other alternative, Mjolnir first so that it could be shown sooner, lost on the
  order above; the operator accepted that it may cost a demonstration planned for the
  week of December 7.
- Proposed in conversation with a drafting agent and decided by the operator.

