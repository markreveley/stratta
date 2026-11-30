# Stratta: architecture

> Status: draft v1 · 2026-11-30 · describes what is built; sections 2 to 4 are not written yet

## 1. Thesis

Stratta is a control plane for coding agents: one daemon, built on `Jido.Harness`, owns
each agent thread as a supervised process, and its front ends, a LiveView app and a
terminal client, are clients of that daemon.

## 2. Parts

Not written yet. Until it is, the diagram in the [README](../../README.md#layout) and the
tutorial's sections 11 to 16, from
[a pure core inside a process shell](../docs/tutorial/source/tutorial.md#11-a-pure-core-inside-a-process-shell)
to [Stratta.API](../docs/tutorial/source/tutorial.md#16-strattaapi-a-closed-set-of-named-operations),
describe the parts.

## 3. Flow

Not written yet; as section 2.

## 4. Boundaries and invariants

Not written yet. The rules the design keeps across its plans are in
[the design commitments](../docs/design-commitments.md).

## 5. Decisions

Each decision opens with its status, the date of that status, and the analysis and thread
it came from, both in direction (repo-template R35). A plan's decision moves here when
the operator accepts it (repo-template R27).

### D1. The method is PropertyDamage's, whole

*accepted · 2026-11-28 · analysis: [borrowing its method whole](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-borrowing-property-damage/borrowing-property-damage.md), [the wider comparison](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-methods-compared/methods-compared.md) · thread: none*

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

*built · 2026-11-28 · analysis: [borrowing its method whole](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-borrowing-property-damage/borrowing-property-damage.md) · thread: none*

- `openspec/` holds the specs and the changes; the tool's skills are in
  `.agents/skills/`.
- It is a declared exception to repo-template's rule that documents live under `md/`.
  Moving it under `md/` was the alternative; the tool expects its folder at the root.
- Recommended by the drafting agent when the operator asked. Undone by deleting those
  folders.

### D3. The method and the library are separate commitments

*accepted · 2026-11-28 · analysis: [borrowing its method whole](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-borrowing-property-damage/borrowing-property-damage.md) · thread: none*

- PropertyDamage's library is committed to only after it has run against the daemon.
- If it does not fit, PropCheck or StreamData takes its place, and nothing else in D1
  changes.

### D4. Generated tests: StreamData for the pure modules; PropertyDamage tried on the daemon from a pinned commit

*accepted · 2026-11-30 · analysis: [test libraries](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-30/outputs/stratta-test-libraries/test-libraries.md) · thread: [2026-11-30](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-30/outputs/stratta-test-libraries/2026-11-30_stratta-test-libraries.md)*

- **The pure modules** (the timeline's fold, diff parsing, label arithmetic) are tested
  with StreamData, declared as `{:stream_data, "~> 1.4", only: :test}`, the range
  PropertyDamage requires, so that both resolve to one version. The timeline spike's
  properties that pass come in at once. Each one that fails comes in as the
  failing-first test of its fix, as Phase 2 of the adopt plan orders, because two of the
  four failing rules wait on the operator's decisions.
- **The daemon**: PropertyDamage, in step 2 of `next.md`, as a git dependency pinned to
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
- Superseded if step 2 says no to PropertyDamage.

### D5. What plans, steps and spec changes are for

*accepted · 2026-11-30 · analysis: [borrowing its method whole](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-borrowing-property-damage/borrowing-property-damage.md) · thread: [2026-11-30](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-30/outputs/stratta-test-libraries/2026-11-30_stratta-test-libraries.md)*

- A plan in `md/plans/` and a step in `next.md` say what is next and why.
- An OpenSpec change is how one step's behaviour is specified and carried out.
- `state.md` and `next.md` stay the handoff.
- Drafted by the agent that wrote the adopt plan, with no alternatives recorded, and
  accepted by the operator.

### D6. What the method lacks is added only on evidence

*accepted · 2026-11-30 · analysis: [borrowing its method whole](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-borrowing-property-damage/borrowing-property-damage.md) · thread: [2026-11-30](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-30/outputs/stratta-test-libraries/2026-11-30_stratta-test-libraries.md)*

- What the assembled verification design has and PropertyDamage's method lacks is added
  one part at a time, when something shows it is needed: checks held back from the
  coding session, seeded bugs in the code, a check of the front ends, review rules read
  from the base branch.
- The alternative was to build them all in from the start, as
  [the verification plan](../plans/2026-11-27-verification/verification.md) would have.
  It lost for the reason in D1.
- Drafted by the agent that wrote the adopt plan and accepted by the operator.
