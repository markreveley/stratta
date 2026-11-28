# A spec and verification architecture for Stratta: a proposal, and what running its parts showed

**Date:** 2026-11-28

**Question.** The operator asked for one spec system that he navigates the same way in Stratta and in beatcode, which has a Lean layer he plans to try here. An earlier thread the same day proposed "the same two tiers in both repos": OpenSpec for observable behaviour, and units with Lean twins for what is proved. What should Stratta's layers be, how is one requirement traced to its formal counterpart and to a test that runs the real program, how is a change accepted, and which document governs when two disagree? And is it possible, and a good idea, for both projects to run the same system? During the thread the operator set two rules for the answer: the same system in both projects is a convenience and not a requirement; and a tool off the shelf is preferred to a bespoke one unless the bespoke one shows a concrete, measurable advantage.

**Sources read.** Stratta at `903a073`: `AGENTS.md`, `state.md`, `next.md`, `openspec/config.yaml`, the plan to adopt PropertyDamage's method, the analyses of 27 and 28 November (verification design and its `spike/`, PropertyDamage, borrowing its method, methods compared, where rules live), `md/docs/design-commitments.md`, `md/docs/operator.md`, the five issue files, and `core/lib/stratta/timeline.ex` in full. Checkouts of `verse-lab/veil` at `b1128cc`, `informalsystems/quint` at `42c827c` (its changelog and its `quint-verification` skill), `marquesds/quint-connect` at `b98b0f9` and `sig-id/tla-connect-elixir` at `341066b` (README and source of each). The earlier thread's two documents, kept in the operator's private notes. Read as search excerpts only: Quint's post of 27 November on its Lean backend, the Hex pages of `quint_connect` and `tla_connect`, Kiro's pages on property tests. Not read: PropertyDamage's source, Veil's own documentation beyond its README, OpenSpec's source.

**Method caveat.** Everything in section 4 was run in a cloud session with two cores, against `timeline.ex` by itself beside a stand-in for `Jido.Harness.Event`, as the spike did. Nothing was run against the daemon, with Mix, on a Mac, or with a real agent. PropertyDamage was not run. The trial's Quint model was written by the agent that wrote this analysis, from the code and the spike, so it has that agent's blind spots. Quint's Lean backend was released the day before this was written. Model: Claude Fable 5.2.

---

## 1. The short answer

1. **One spec system in both projects is possible, and it is not the best thing to do.** Stratta is a daemon whose rules are about sequences of events. beatcode is a pure calculation whose rules are definitions and equalities. OpenSpec is built for the first and rejects the second (the earlier thread ran this, and it reproduces). What the two projects can share at no cost is the frame: what the operator accepts, what a requirement names, and how a name is checked. Section 6 says what that is.
2. **For Stratta, keep what was adopted on 28 November and add one layer, as a trial.** OpenSpec holds the requirements, as decided. A model in Quint holds the same rules in a form a machine can check, where order matters. Tests run the real program. Lean enters as the proof checker behind the model, not as a second system with its own rules.
3. **The choice "Veil inside Lean, or Quint with a connector" no longer has to be made.** Since 27 November, Quint checks a model with Veil and accepts Lean proofs about it. A model of the timeline was simulated, model-checked with TLC, Apalache and Veil, and replayed against Stratta's code, and a rule of a second, smaller model was proved in Lean, all in this session.
4. **Both connectors on Hex work against the timeline.** `quint_connect` and `tla_connect` each replayed model traces against `Stratta.Timeline` with no mismatch, and each failed when given a model the code does not follow. Both are young, and both report a mismatch in a form the operator could not read.
5. **A requirement can name its model rule, its Lean twin and its test, and a script can check the names.** OpenSpec keeps the lines. Its limit of 500 characters counts them.
6. **Nothing here has been asked for by a defect met in use.** It is an exploration, in the sense of design commitment 3.

## 2. What exists today

| layer | state at `903a073` |
|---|---|
| Requirements | OpenSpec 2.2.0 at `openspec/`, adopted on 28 November with PropertyDamage's method. No spec yet. The first planned is the timeline's, from the spike's fourteen rules. |
| A model beside the code | None in the repository. The spike has a small model in Elixir inside its test file. PropertyDamage's interview would write a `model_spec.md` and generate a model from it; that trial is step 2 of `next.md` and has not run. |
| Tests on the real program | 23, 3 and 22 tests in `core/`, `gui/` and `tui/`, run by CI on every push. Generated tests exist only in the spike. |
| Proof | None. |

Two things from the record of 27 and 28 November bear on what follows. The plan keeps the method and the library as separate commitments, so the library that generates tests is still open. And the comparison of methods says of proof: "It needs a language with a verifier. Elixir has none". That is still true: what can be proved here is a model of Stratta, not Stratta's code.

## 3. The proposal

### 3.1 The layers

| layer | what it holds | tool | where the files live | who reads it |
|---|---|---|---|---|
| 1. Requirements | What Stratta must do, as seen through `Stratta.API`, the socket and the files under `~/.stratta`. One sentence and at least one scenario each. | OpenSpec | `openspec/specs/<capability>/spec.md`; each change in `openspec/changes/` | the operator |
| 2. Model | The same rules as statements about a small model of one subsystem: its operations, and what must hold after any sequence of them. A checker looks for a sequence that breaks a rule. | Quint | `models/<capability>.qnt` | agents; the operator reads the rule's sentence and any counterexample |
| 3. Proof | For a rule that fits: a proof that it holds in every state the model can reach, for any size, checked by Lean. | Lean, through Quint's Veil backend | `models/<capability>_proofs.lean` | nobody needs to; the checker's verdict is the product |
| 4. Tests | Example tests; generated tests that drive the code with many sequences; the gate. | ExUnit; StreamData, PropertyDamage or a replay of the model's traces; CI | `core/test/`, `gui/test/`, `tui/test/`, `.github/workflows/ci.yml` | agents; the operator reads a failure as a short sequence of steps |

Layers 2 and 3 check the model. Only layer 4 runs Stratta. A rule proved in layer 3 is proved of the model, and it says something about the code only as far as layer 4 shows the code does what the model does.

Layers 2 and 3 are the proposal. Layers 1 and 4 are what Stratta has already decided on. A capability gets a model only where order matters: a thread's items, requests and answers, restarts. Diff parsing or Markdown rendering would not.

### 3.2 How one requirement is traced

The example is run, in `trial/links/`. The requirement, in OpenSpec's form, names what holds it:

```markdown
### Requirement: A label is never reused
The system SHALL give each permission request in a thread a label that no earlier
request in that thread has had.

- Model: `models/timeline.qnt` `labelsNeverReused`
- Test: `core/test/timeline_test.exs` "permission requests get letters that are never reused, even after a reload"

#### Scenario: A second request after the first was answered
- **WHEN** a request labelled `a` has been answered and the agent asks again
- **THEN** the new request is labelled `b`
```

- **To the model.** `labelsNeverReused` is a rule in the Quint model. Quint simulates it, model-checks it, and where a proof file exists, has Lean check the proof.
- **To the test that runs the real program.** The named test is in `core/test/`. A generated test, if the capability has one, replays the model's steps against `Stratta.Timeline` and compares the thread after each step.
- **The check.** A script reads every requirement and fails if a named rule, Lean declaration or test does not exist, or if a Lean proof rests on anything but Lean's three standard axioms. It would run in CI.

How strongly a rule is held (simulated, checked to a depth, proved) is printed by the tools when they run. It is not written into the requirement by hand, so it cannot go stale.

One limit, found by running: OpenSpec counts the link lines in its limit of 500 characters for a requirement. A sentence with a model line and one or two test lines fits. A long list of tests does not. If that bites, the tests can name the requirement instead, in an ExUnit tag, which is code and not a comment; Kiro's specs tie a generated test to its requirement the same way round. That variant was not run.

### 3.3 One change, from proposal to accepted

1. A step in `next.md` says what is next and why, as now.
2. An agent writes an OpenSpec change: the proposal, the requirement in its new wording with its scenarios, and the tasks. It is written from what the operator said, not from the code.
3. **The operator reads the requirement's sentence and scenarios.** Whether the change waits for him is his to decide; section 5.2 has the choices. Today nothing waits.
4. If the capability has a model, the agent adds or changes the rule there and runs the checks. A counterexample that the requirement does not settle goes to the operator as a short sequence of steps, before any code is written.
5. The agent writes a test and shows it failing, then the code, then runs the gate. This is the evidence rule already in `AGENTS.md`.
6. CI runs the gate, OpenSpec's validator, the model's checks and the link check.
7. The change is archived, which moves the requirement into `openspec/specs/`.

Steps 4 and 6 are the only new work for a change. In the trial the model's checks took seconds for a rule that fails and about two minutes to simulate ten thousand runs of rules that hold.

### 3.4 Which document governs

In order, each answering to the one above it:

1. **The OpenSpec requirement** is what Stratta must do. It is the only one of these the operator accepts.
2. **The model** answers to the requirement. A rule in the model that no requirement states is either a missing requirement or a mistake in the model. It is never a requirement by itself.
3. **PropertyDamage's `model_spec.md`**, if that library is adopted. The interview calls it "the source of truth". It is that for the test model generated from it, and for nothing else. Where it and a requirement differ, the requirement stands and the model spec is written again.
4. **The code** answers to all three. **Tests** are evidence about the code and are never a source of what it should do.
5. **The tutorial** describes and governs nothing.

One subsystem should have one model. If the timeline had a `model_spec.md` and a Quint model, they would be two descriptions that can drift apart, and the trial below suggests either one alone does the job of driving the code. Which of the two it is waits on step 2 of `next.md`.

## 4. What was run, and what it showed

Versions, all run in this session: Elixir 1.19.7 on Erlang/OTP 28.5.0.9, the pair CI ran, with OTP built from its source release. Quint 0.35.0 with its TypeScript simulator, TLC, Apalache 0.62.4 and its Veil backend (Veil `5744772` on Lean 4.35.0). Lean 4.34.1 and 4.35.0 from GitHub's release archives. OpenSpec 2.2.0 on Node 22.23.5. `stream_data` at `7e161eb`, `jason` at `4ede428`. No Mix and no Hex: every Elixir dependency was compiled from a git checkout with `elixirc`. The files are in [`trial/`](trial/); each script says how to run it.

### 4.1 The spike, on the versions Stratta requires

The spike's `run.sh` ran unchanged. Fifteen properties, four failures: the same three rules as before (a turn's end leaves a tool call open; a restart leaves one open; a restart warns about a finished turn), and the stream of malformed events. The spike had only been run on Elixir 1.14.0.

### 4.2 Veil and the Lean version

The question was whether one Veil commit builds on Lean 4.34.1, the version beatcode-lean pins.

- Veil's latest commit, `b1128cc`, which pins Lean 4.35.0: on 4.34.1 it fails in two seconds, in its build file, on a function that Lean's build tool only has from 4.35.
- The last commit that pins an older Lean, `2baede1b` (4.32.0; Veil never pinned 4.33 or 4.34): on 4.34.1, 570 files build and 20 fail, most of them in the libraries Veil depends on.
- `b1128cc` on Lean 4.35.0: builds, 1,315 jobs in 14 minutes 40 seconds.

So no Veil commit builds on 4.34.1 as it stands. It does not have to: each repository pins its own Lean, and Quint keeps the Lean it needs to itself, under `~/.quint/veil` (2.0 GB here, built in 18 minutes 48 seconds). Lean 4.35.0 is the one version on which Veil, Quint's Lean library, and the Lean tools proposed for beatcode all work today.

### 4.3 A Quint model of the timeline

[`trial/model/timeline.qnt`](trial/model/timeline.qnt) models a thread as the spike does: ten operations (a message, streamed text, a final reply, a tool call and its result, a request and its answer, a turn's end, a notice, a restart) and thirteen of the fourteen rules. The fourteenth, that reloading the stored items gives the same timeline, is about the storage format and is checked while replaying. One switch selects between two models: what the code does today, and what the rules ask for.

- **Simulated.** The ten rules the code keeps: no violation in 10,000 runs of up to 30 steps (110 seconds). Each of the three rules the code breaks: a violation found in 0.1, 0.1 and 1.6 seconds. The simulator does not shorten what it finds: those traces had 10 to 21 items.
- **Model-checked.** For "a turn's end leaves none of its tool calls open", each checker found the shortest counterexample, the three steps the spike found: a message, a tool call, the turn's end. TLC took 1.4 seconds, Apalache 16 seconds, Veil's checker 4 minutes 48 seconds (its first use compiles a checker, and the machine was busy).
- **Not finished.** Checking the ten kept rules in every state up to six steps with TLC did not finish in seven minutes and was stopped. The model lets each piece of text be one of ten values, which multiplies the states; it was not tuned.
- **Refused.** Veil's proof by induction would not load this model, because it reads list positions in a way that backend does not support. Quint's own guidance says lists make proofs a lot of work.

### 4.4 Replaying the model against the code

Both packages take traces a checker wrote and replay each step against a driver, comparing the model's state with the code's after every step. One driver served both ([`trial/replay/`](trial/replay/)).

**`quint_connect` 0.3.0** (`b98b0f9`; one author, five commits, the last in June).

- 1,500 traces of up to 30 steps, from three seeds: no mismatch, about 22 seconds per 500.
- Control: the model of what the rules ask for. The replay fails, as it should. With traces of three steps it fails on a message followed by two restarts, which is item 1 of the fold issue.
- What got in the way: the package's top file reads its version from Mix, so outside Mix that file has to be left out. An option given to the test to narrow the comparison is ignored unless the driver also states it and has been loaded first; until then the first step fails. Its default simulator is downloaded from an address a cloud session cannot reach; the TypeScript one works.
- A mismatch is reported as the whole state at the step that failed. There is no list of the steps that led there and no shortening.

**`tla_connect` 0.1.0** (`341066b`; one author, two commits, both on one day in March).

- Quint compiled the model to TLA+ (949 lines), and twenty lines were added by hand. Through the package, Apalache wrote 21 traces of seven states in 56 seconds, and the replay of 147 states found no mismatch.
- Control: 41 traces from the model of what the rules ask for. The replay fails at the 30th.
- A trace from Apalache does not name the step taken, so the model has to carry it in a variable. The package's client for Apalache's server needs another package and was not compiled or tried. A mismatch prints both whole states on two long lines.

### 4.5 Seeded bugs: three detectors

The spike's `mutate.py` seeds 85 one-change bugs into `timeline.ex`; 81 compile. Each was shown to three detectors ([`trial/replay/mutants.sh`](trial/replay/mutants.sh), results in [`trial/results/mutation-results.tsv`](trial/results/mutation-results.tsv)).

| detector | caught, of 81 |
|---|---|
| the existing tests | 45 (56%) |
| the spike's generated tests | 37 (46%) |
| either of those | 52 (64%) |
| the replay of 500 recorded Quint traces | 47 (58%) |
| any of the three | 58 (72%) |

The first three rows are the spike's own figures, reproduced on the required versions. The replay catches six that nothing else did, all in the code that handles a restart. It misses eleven that the others catch: ids repaired when an old file is loaded, labels after the twenty-sixth, and details of a tool call, none of which the model holds or the traces reach. Twenty-three survive everything.

What this does and does not show. The replay's gain comes from comparing the whole thread after every step, where the spike's tests check only the named rules. A model in any tool that is compared that way would likely gain the same, PropertyDamage's included. And to be compared that way the model has to copy what the code does today, including the three behaviours the rules call wrong.

### 4.6 A rule proved in Lean

[`trial/proof/requests.qnt`](trial/proof/requests.qnt) is a second, smaller model: requests, their labels and their answers, written with sets and maps, which Veil's proof backend accepts.

- "A label is never reused", together with one helper rule (every label given so far is below the next one), was proved by induction for any number of requests in 24 seconds. That route trusts the solver.
- A Lean file of seventeen lines, [`requests_proofs.lean`](trial/proof/requests_proofs.lean), proves the same with Lean's kernel checking every answer the solver gave: 34 seconds. Trusting the solver: 15 seconds.
- The Lean file failed until two bookkeeping rules were written into the model by hand. The induction command adds them itself; the proof file does not.
- Control: with the label counter made not to advance, the proof no longer checks and the simulator finds two requests with one label.

This is the smallest honest form of "Lean in Stratta": a rule the README states, proved for every case and not only the ones tried. It is a rule of the model.

### 4.7 Requirements that name what holds them

- OpenSpec 2.2.0 accepts link lines under a requirement, returns them with the requirement's text, and keeps them when a change is archived.
- The limit of 500 characters counts them: a sentence of 113 characters with lines that bring it to 751 fails the strict check.
- [`trial/links/check_links.py`](trial/links/check_links.py) checked a requirement naming a model rule, a Lean declaration (on Lean 4.34.1) and a test. Four seeded faults (a misspelt declaration, a proof replaced by a placeholder, a renamed test, a renamed rule) each made it fail with the reason.
- The earlier thread's four probes of OpenSpec's validator reproduce: a definition with no scenario is rejected.
- The seven skills in `.agents/skills/` are byte for byte what OpenSpec 2.2.0 writes, and this session listed them, which `state.md` says had not been checked.

### 4.8 What a cloud session can now run

Erlang/OTP 28.5.0.9 builds from GitHub's source release in 4 minutes 22 seconds, and Elixir 1.19.7's release for it unpacks and runs. `state.md` says such a session can reach Elixir 1.14.0 at most; that is out of date. Hex is still out of reach, so Mix cannot fetch, but code and dependencies compile with `elixirc` from git checkouts. Whether the three apps' own suites can be run that way was not tried.

## 5. The decisions, with their choices

Each of these is the operator's. What follows is the background and what the drafting agent would pick, not a decision.

### 5.1 Whether Stratta gets a model layer, and in which tool

| choice | what it is | for | against |
|---|---|---|---|
| **Quint, with Veil and Lean behind it** | The proposal of section 3. | One language for the model. Simulation, three checkers, the replay against the code and a Lean proof all ran here. Lean without a second system. Agent skills ship with it. | A second language beside Elixir. The Lean backend is one day old. The Elixir connector is one person's work, five commits. |
| PropertyDamage's model only | What was adopted: no layer 2 or 3. | Nothing to add. One language. Its failures are shortened. | No exhaustive checking, no proof. Not yet run here. Its mode for interleaved commands was removed. |
| TLA+, with `tla_connect` | The model in TLA+. | The oldest tool. | Quint already writes TLA+ and drives its checkers. The connector is two commits old. Harder to read. |
| Veil, written by hand | The model in Lean's syntax. | No Quint. | No simulator, no connector to Elixir. Quint reaches the same checker. |

The drafting agent would pick Quint, as a trial on one subsystem, and keep it only if it tells the operator something the generated tests did not. The subsystem that would test that is the one where two things can happen in either order: a request answered from two clients, an answer arriving as the turn ends, a restart with requests waiting. The timeline alone has no such races, and section 4.5 suggests generated tests already cover most of what a model of it would. This does not replace step 2 of `next.md`; it gives that trial a number to be compared with.

### 5.2 Who accepts a change to a requirement

In beatcode-lean only the operator accepts a change. Here agents push to `main`.

| choice | what waits for the operator | cost |
|---|---|---|
| As now | Nothing. CI and the evidence rules are the check. | A requirement can change without him seeing it. |
| **Requirements only** | A change under `openspec/specs/`. Code and other documents do not wait. | An exception to pushing to `main`, for one folder. A changed requirement waits until he reads it. |
| Every change | Everything, as in beatcode-lean. | He does not read the code, so approving it would be a stamp. |
| Recorded after the push | Nothing waits; CI lists every requirement changed since he last accepted it. | A small script, or a requirements tool that keeps such a mark. Nothing is stopped. |

This draft assumes "as now", because the operator did not answer when asked. The drafting agent would pick "requirements only": the requirement is the one thing here he reads, so his acceptance of it carries information, and it is the same act the beatcode proposal asks of him. It overlaps step 6 of `next.md`, the second reader, and is best decided with it.

### 5.3 Which library drives the generated tests

Not for now. Step 2 of `next.md` tries PropertyDamage on the operator's machine. Section 4.5 gives it something to be measured against: of 81 seeded bugs, the replay of a Quint model caught 47 and the spike's tests 37.

## 6. What Stratta and beatcode can share

A proposal for beatcode is filed in beatcode-lean as matter m0002, on a branch of that name until the operator rules on it. It does not use OpenSpec, and the reason is in this analysis's first point. What the two proposals share:

- **What the operator accepts.** Sentences: a requirement here, a statement there. Machines check everything under them.
- **What a sentence names.** Its formal counterpart and the test that runs the real program, with a check that every name exists.
- **The last checker.** Lean's kernel, at one version, 4.35.0: here behind Quint, there directly.
- **The words for how strongly a thing is held.** beatcode-lean's levels: believed, reviewed, checked on examples, checked against a reference, proved.
- **The handoff.** `state.md`, `next.md` and the layout both repositories already follow.

What differs is the engine in the middle: a model of sequences here, definitions and proofs there.

## 7. Cautions

From [operator.md](../../docs/operator.md), applied to this document.

- **A premise.** "Try Lean in Stratta" is the operator's, said once. That a model layer is worth its keep is the drafting agent's guess.
- **Numbers with no line drawn.** The counts in 4.5 are reported. No share of seeded bugs is a target.
- **Plans ahead of use.** Stratta has not been used for real work. No defect met in use asked for a model or a proof.
- **Agreement that came easily.** The four tools agree with each other because one model was given to all four. That is one source.
- **New tools.** Quint's Lean backend, `quint_connect` and `tla_connect` are days or months old. The trial shows they ran once, here.

## Sources

- Quint: <https://github.com/informalsystems/quint> at `42c827c`; "Specify with Quint, prove with Lean", <https://quint.sh/posts/quint-and-lean> (search excerpt)
- Veil: <https://github.com/verse-lab/veil> at `b1128cc`
- `quint_connect`: <https://github.com/marquesds/quint-connect> at `b98b0f9`; <https://hex.pm/packages/quint_connect>
- `tla_connect`: <https://github.com/sig-id/tla-connect-elixir> at `341066b`; <https://hex.pm/packages/tla_connect>
- OpenSpec: <https://github.com/Fission-AI/OpenSpec>, version 2.2.0 from npm
- Kiro, property tests drawn from requirements: <https://kiro.dev/docs/specs/correctness/> (search excerpt)
