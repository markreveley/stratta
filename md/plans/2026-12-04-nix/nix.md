---
type: plan
kind: need
---

# Nix: one pinned toolchain for the gate, and three places to try it after that

> Status: proposed · 2026-12-04

## Summary

[Nix](https://nixos.org) builds software from a declared, pinned description and keeps
every version side by side, so the same file gives the same tools on any machine that has
Nix. NixOS 26.11 came out on 3 December 2026, and its discussion on Hacker News was mostly
about using Nix with coding agents: an agent changes a declared config held in git, the
system is rebuilt, and a bad change is undone by dropping the commit.

For Stratta the useful part is narrower than that discussion:

1. **One file that pins the tools the gate needs**, a `flake.nix` at the root, used the
   same way on the operator's Mac, in CI and in the Mjolnir VM. This is the part with
   evidence behind it.
2. Three explorations that would build on it: the Mjolnir VM rebuilt from that file
   rather than kept only as a snapshot; NixOS's test driver for runs that need more than
   one machine; and an environment implementation that starts a thread's agent inside the
   project's own Nix shell.

Nothing here has been run. Nothing in `core/`, `gui/` or `tui/` would know about Nix
([design commitments](../../docs/design-commitments.md), 1).

## Why this exists

Kind: **experiment** for Phase 0, a question with a gate that may end in "no" (step 2 of
`next.md`). **Need** for Phase 1, from facts in this repository. **Exploration** for
Phases 2 to 4: the operator asked what Nix could do for Stratta after reading the NixOS
26.11 release and its Hacker News thread, and no use of Stratta has needed them. Read at
`028ad68`; nothing was run.

- **Three machines set up three ways.** CI installs Erlang and Elixir with
  `erlef/setup-beam` on `ubuntu-24.04` (`.github/workflows/ci.yml`). The Mjolnir plan's
  Phase 1 installs them with `mise` and installs the system programs with `apt-get`. The
  operator's Mac has whatever he installed. `.tool-versions` does not exist yet; step 1
  of `next.md` adds it.
- **The versions are about to move.** [ARCHITECTURE D8](../../governance/ARCHITECTURE.md#d8-stratta-requires-elixir-120-on-erlangotp-29)
  requires Elixir 1.20 on Erlang/OTP 29, and step 1 of `next.md` puts it in place. CI has
  run 1.20 only on OTP 28.
- **D1 asks for a pinned toolchain.** [ARCHITECTURE D1](../../governance/ARCHITECTURE.md#d1-the-method-is-propertydamages-whole)
  lists "a pinned toolchain" as part of the method. `.tool-versions` pins Erlang and
  Elixir, and only for a machine whose version manager reads it. The rest of what
  Quick start in the README requires (git, a C++17 compiler and `make` for Harness's
  native helper, Python 3 for the demo agent, `gh`) is pinned by nothing.
- **Drift has already happened once.** [The CI issue](../../issues/2026-11-28-ci-first-run.md)
  records `core/` running its tests against a newer Jido Harness than the app does,
  because `core/` has no lock file. That is a Hex problem, which Nix does not fix (see
  *Not in this plan*), but it is the kind of difference this plan is about.

## What is known and what is not

| fact | how it is known |
|---|---|
| NixOS 26.11 was released on 2026-12-03, with Nix 2.35 | read, the release announcement; Nix's version from a summary of the release notes |
| NixOS's test driver can now run its machines as systemd-nspawn containers, not only QEMU VMs | read, a summary of the release notes |
| The release adds a `programs.devenv` module for declared development environments | read, a summary of the release notes |
| Nothing about Elixir or Erlang appeared in the parts of the release notes read | read, partly; the Nixpkgs release notes were not read |
| Whether Nixpkgs carries Elixir 1.20 and Erlang/OTP 29 at the patch versions step 1 pins | **not known**: Phase 0 |
| Whether Harness's native helper builds inside a Nix shell, on Linux and on macOS | **not known**: Phase 0 |
| Whether the gate passes inside a Nix shell | **not known**: Phase 0 |

## Phases

### Phase 0: does it work on the operator's Mac? (agent, on the operator's Mac; experiment; small; step 2 of `next.md`)

In a session on the operator's Mac, which is where it has to prove itself. The operator
has agreed to Nix being installed there for this spike; whether it stays depends on the
result. Record how it was installed, so that it can be removed if the answer is no.

1. Find the Nixpkgs attributes for Erlang/OTP 29 and Elixir 1.20 (for example
   `beam.packages.erlang_29.elixir_1_20`) and the exact versions they give. Compare
   them with the pair step 1 writes into `.tool-versions`.
2. On a branch, write a first `flake.nix` with a development shell holding those two, git, a C
   compiler toolchain, `make`, Python 3 and `gh`, and lock it.
3. In that shell, in each of `core/`, `gui/` and `tui/`: `mix deps.get` and the gate's
   four commands, none of them piped.

4. Compare with the same gate run without Nix on the same Mac (step 3), if that has
   been done: the same results, and how long each took.

Write the result in `md/tested/`: the versions Nixpkgs gave, whether they match step 1's
pair, the gate's outcome in the shell, and what was awkward. End with a recommendation on
question 1.

**Gate.** If Nixpkgs does not have the pair, the native helper does not build, or the gate
does not pass in the shell on the Mac, the plan stops here, `.tool-versions` alone stays
the pin, and Nix can come off the Mac. "No" is a possible answer.

### Phase 1: the flake is how every machine gets the tools (agent; small to medium; needs a yes from Phase 0)

- `flake.nix` and `flake.lock` at the root, with the shell from Phase 0.
- CI installs Nix and runs the gate through the shell (`nix develop -c mix test` and the
  others) in the required jobs. `md/docs/ci.md` changes in the same commit, and the
  control follows (`bin/ci_control.sh seed` on a branch, written up in `md/tested/`).
- The README's Quick start gains one line: with Nix, `nix develop` gives every
  requirement. Installing by hand stays documented. The tutorial's section on the gate
  says the same, in the same commit.
- How `flake.nix` and `.tool-versions` stay in step is question 1.

**Done when** CI's run is green through the shell, its control fails every check, and the
operator has run the gate through the shell on his Mac (step 3's run, done that way).

### Phase 2: the Mjolnir VM gets its tools from the flake (exploration; needs Phase 1 and the Mjolnir plan's Phase 1)

The Mjolnir plan's Phase 1, items 4 and 5, install the tools with `apt-get` and `mise`.
With Phase 1 here, the VM installs Nix and uses the same shell. The saved snapshot can
then be rebuilt from a commit of this repository instead of existing only as a snapshot.

A further step, a VM image that is itself NixOS and declared in this repository, is not
proposed: the Mjolnir plan uses Mjolnir's default image, and changing that is its call.

### Phase 3: runs that need more than one machine (exploration)

NixOS's test driver starts several declared machines and runs a script against them. As
of 26.11 it can use containers instead of VMs, which may make it cheap enough for CI.
A first test: one machine runs the daemon with the demo agent, a second runs `stratta`
against it over a forwarded socket, and the script makes a thread, approves a request
and reads the diff. That is a scripted form of what the
[remote-access plan](../2026-11-25-remote-access/remote-access.md), Phase 0, would try by
hand.

It needs a Linux machine with Nix, and KVM if it uses VMs. Whether a GitHub-hosted runner
can run it is part of the question.

### Phase 4: a thread's agent inside the project's Nix shell (exploration; with thread environments)

An implementation of the `Stratta.Environment` behaviour that the
[thread-environments plan](../2026-11-25-thread-environments/thread-environments.md)
proposes: when the thread's project has a `flake.nix`, the agent process is started inside
its shell (`nix develop -c <agent command>`), so the agent finds the tools the project
declares. It lives as one implementation behind the behaviour, or as a command the
operator configures, never as a check for Nix in the core.

What it does not solve: that plan's login spike (a fresh environment has no agent login),
and a warm start for Mix, whose `deps/` and `_build/` live outside the Nix store.

A per-thread container declared in Nix (a systemd-nspawn container that sees only the
worktree) belongs to the same plan's environments and to the
[adversarial-boundaries plan](../2026-11-26-adversarial-boundaries/adversarial-boundaries.md),
which places isolation with the environment, outside this repository.

## Not in this plan

- **Lock files for Hex.** `core/` lacking a `mix.lock` is the CI issue's item, fixed by
  committing one. Nix pins the toolchain, not Mix's dependencies.
- **Installing the agent CLIs through Nix.** Claude Code, Codex and `claude-agent-acp`
  release often and Nixpkgs follows them later. Harness asks for exact versions of some
  (`claude-agent-acp` 0.70.0). They stay with their own installers.
- **Requiring Nix.** Installing by hand stays a supported way to build Stratta.
- **NixOS as the operator's operating system**, or anything about his machine's
  configuration beyond the development shell.
- **Detecting Nix in the code.** See design commitment 1.

## Questions for the operator

1. **Which file says which versions to use, if both exist?** Both files are short lists
   of exact versions. `.tool-versions` (from step 1) is read by version managers such as
   `mise` and by CI. `flake.nix` is read by Nix, and names more tools. If both exist they
   can disagree, and one of them has to be the one that wins. The drafting agent's
   suggestion: the flake wins, and a check in CI fails when `.tool-versions` says
   something different, so machines without Nix still get the same versions. Not to be
   decided now: Phase 0's report recommends, and the operator decides then.

## Answered

- **Nix on the Mac** (2026-12-04): yes, if Phase 0 shows it is worth it on the Mac with
  Elixir. So Phase 0 runs on the Mac, and Nix is installed there for the spike.

## Findings

*To be filled in by Phase 0.*
