# What a follow-up to the verification analyses found: two connectors that the analysis said did not exist, a limit in `state.md` that no longer holds, and compiled files in git

| | |
|---|---|
| What was checked | One row of the verification-design analysis; what a cloud session can install and run; the working tree after the tutorial's checks |
| Commit | `903a073` |
| How | Item 1: read on 28 November from search excerpts of two Hex pages, then run the same day: both packages compiled from git checkouts and replayed traces against `core/lib/stratta/timeline.ex` on Elixir 1.19.7 with Erlang/OTP 28.5.0.9. Item 2: run. Item 3: run. The runs are described in [the architecture proposal](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-28-spec-systems-openspec-lean/outputs/stratta-spec-and-verification-architecture/spec-and-verification-architecture.md), section 4 |
| Rechecked | not yet |
| Reported | here only; no tracker entry |

## 1. The analysis says no connector from Quint to Elixir was found; two are on Hex, and both run

- **Location.** [direction: `stratta-verification-design/verification-design.md`](https://github.com/markreveley/direction/blob/main/2026/11/2026-11-27-weekly-review-three-legged-stool/outputs/stratta-verification-design/verification-design.md), section 4, the row "A formal model (Quint, TLA+)". Seen in stratta at `903a073`, where the file was `md/analysis/2026-11-27-verification-design/verification-design.md`.
- **Expected.** A row that names what exists.
- **Observed.** The row ended: "No connector from Quint to Elixir was found." Two packages on Hex connect a formal model to Elixir code. Their repositories date from March and May 2026, months before the analysis:
  - `quint_connect`, versions 0.1.0 to 0.3.0, first committed on 12 May 2026. It has Quint write traces and replays them against a driver.
  - `tla_connect`, version 0.1.0, committed on 7 March 2026. It has the Apalache checker write traces from a TLA+ model and replays them, and can also check a recorded run of the code against the model.
- **Run.** Each replayed traces of a model of the timeline against `Stratta.Timeline` with no mismatch, and each failed when given a model the code does not follow: 1,500 traces through `quint_connect` at `b98b0f9`, 21 through `tla_connect` at `341066b`. Neither was installed from Hex or run under Mix; both were compiled with `elixirc`. What got in the way of each is in the proposal, section 4.4.
- **Why it matters.** The row was one reason the analysis gave for setting a formal model aside. It does not change what was decided on 28 November. It changes what is possible if a model is wanted.
- **What was done.** The row is corrected in place, with the date, as the row above it was on 27 November.
- **Status.** Fixed.

## 2. `state.md` says a cloud session can reach Elixir 1.14.0 at most

- **Location.** `state.md`, Environment facts, at `903a073`: "A cloud session can install Elixir 1.14.0 with Erlang/OTP 25 at most and cannot reach the Hex registry, so it cannot run the suite itself."
- **Expected.** What such a session can do.
- **Observed.** Erlang/OTP 28.5.0.9 built from the source archive on GitHub's release page in 4 minutes 22 seconds, with the system's compiler and two packages from apt for the headers. Elixir 1.19.7's release for OTP 28, also from GitHub, unpacked and ran. That is the pair CI ran. The spike's `run.sh` then ran unchanged on them: fifteen properties, four failures, the same four as on Elixir 1.14.0. Hex is still out of reach, and so is the address Rust's pinned toolchains come from.
- **Not tried.** The three apps' own suites. They need Harness and its dependencies compiled from checkouts, with Mix or without it.
- **What was done.** `state.md` now says what was run.
- **Status.** Fixed.

## 3. Three compiled Python files are tracked, and a check that runs before every push changes one

- **Location.** `md/docs/tutorial/scripts/__pycache__/build.cpython-313.pyc`, `steps.cpython-313.pyc` and `svg.cpython-313.pyc`.
- **Expected.** Files a program writes for its own use are ignored, so that the working tree changes only when someone changes something.
- **Observed.** After `python3 md/docs/tutorial/scripts/check_next.py`, which `AGENTS.md` asks for before every push, `git status` shows `steps.cpython-313.pyc` as modified. The content is the same size and nobody edited it.
- **Proposed.** Stop tracking the three files and add `__pycache__/` to `.gitignore`.
- **Status.** Open. Not changed here; the file was restored before committing.
