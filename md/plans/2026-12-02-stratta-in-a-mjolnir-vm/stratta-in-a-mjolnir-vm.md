---
type: plan
kind: exploration
---

# Stratta inside a Mjolnir VM

> Status: proposed · 2026-12-02

## Summary

Run all of Stratta inside a Mjolnir virtual machine (VM): the daemon, the agent and the
project's files. The operator uses it from his Mac through an SSH tunnel.

Everything an agent touches is then in one place, so diffs, commits and approvals should
work with no change to Stratta's code. Nothing here has been run yet.

**Mjolnir** starts small Linux VMs on a server and can save one as a snapshot to copy
later. Its command is `mj`.

## Why this exists

Kind: **exploration**.

The operator wants Stratta to run a coding agent in a Mjolnir VM. No use of Stratta has
needed it yet. It may also help two other things:

- Some steps in `next.md` need a machine with the versions Stratta requires and access
  to Hex. This VM can be one. The operator's Mac is one too, once step 1 of `next.md` is
  done, so nothing waits on the VM for that.
- The remote-access plan's Phase 0 needs a second machine. This VM can be it.

The operator chose running all of Stratta in the VM
([ARCHITECTURE D7](../../governance/ARCHITECTURE.md#d7-the-first-thread-in-a-vm-is-a-whole-stratta-inside-it)).
The phases and their order are the drafting agent's.

## What is known

| fact | how it is known |
|---|---|
| `mj` on the operator's Mac is signed in, and the server reports healthy | run, 2026-12-02 |
| `mj proxy` carries an SSH connection into a VM | read in Mjolnir at `191318b4` |
| The default VM image, `ubuntu-24.04`, runs an SSH server, and `mj spawn` gives it the operator's public key | read, same commit |
| That image has git and `mise` (a tool installer). It has no Elixir, Node or Claude | read, same commit |
| A VM gets 512 MB of memory unless told otherwise | `mj spawn --help` |
| Stratta's app listens only on the machine it runs on, port 4001, with no login | read in Stratta at `32a35d6` |
| Harness starts Claude through `claude-agent-acp`, version 0.70.0 | read in Harness at `891e09b` |

## What you need

| need | where |
|---|---|
| A session on the operator's Mac | a cloud session cannot do Phase 1 |
| The `mj` command, signed in | `~/.local/bin/mj`, version 0.1.0. Check with `mj status` and `mj doctor` |
| The operator's yes before the first VM starts | the server is shared. he chose this route and has not yet said to start a VM |
| Private details, such as local paths | `LOCAL.md` in this repository, on the operator's Mac only |
| How to start and use a VM | [Mjolnir: getting started](https://github.com/WorldTreeNetwork/mjolnir/blob/main/docs/guide/getting-started.md) |
| How snapshots work | [Mjolnir: snapshots](https://github.com/WorldTreeNetwork/mjolnir/blob/main/docs/guide/snapshots.md) |
| What is in the default image | [its build script](https://github.com/WorldTreeNetwork/mjolnir/blob/main/scripts/build-rootfs-ubuntu-24.04.sh) |
| What Stratta requires | [`README.md`](../../../README.md), Quick start |
| How the app is run | [`gui/README.md`](../../../gui/README.md) |
| The versions CI uses | [`md/docs/ci.md`](../../docs/ci.md) |

In the commands below, replace `VM_ID` with the id that `mj spawn` prints.

## Safety rules

1. **Save the snapshot before any login.** A copy of a snapshot has every file in it,
   logins included.
2. **Treat the VM and its snapshots as readable by others on the server.** Use only
   accounts and repositories where that is acceptable.
3. **Give GitHub access to one repository only**, with a token that can be revoked.
4. **Never open port 4001 to the network.** The app has no login. Reach it only through
   the tunnel.
5. **Run Stratta and the agent as an ordinary user**, not as root.
6. **Keep VM ids, tickets and server names in `LOCAL.md`.** This repository is public. A
   ticket is the long line `mj spawn` prints; it is a way into the VM.

## Known trouble

- `mj storage` printed nothing in 40 seconds. Do not use it.
- If SSH does not work, `mj connect VM_ID` opens a root shell another way. Write in
  Findings that SSH failed, because Phase 2 needs it.
- `mj info VM_ID` and `mj doctor VM_ID` say what state a VM is in.
- `mj exec` runs as root without the usual login settings, so programs may not be found.
  Use SSH for the long installs.

## Phases

### Phase 1: build the VM and save it (agent; about half a day, a guess)

None of these commands has been run. Where one is wrong, fix it here.

1. Ask the operator for a yes, then start a VM with 4 GB of memory:
   `mj spawn --base ubuntu-24.04 --memory 4096`
2. Open a root shell in it:
   `ssh -o ProxyCommand='mj proxy VM_ID' root@mj-VM_ID`
3. Make an ordinary user, `stratta`, that accepts the operator's SSH key:

   ```sh
   adduser --disabled-password --gecos "" stratta
   install -d -m 700 -o stratta -g stratta /home/stratta/.ssh
   install -m 600 -o stratta -g stratta /root/.ssh/authorized_keys /home/stratta/.ssh/
   ```

4. Install the system programs:
   `apt-get update && apt-get install -y build-essential git python3 unzip curl gh`
5. As `stratta`, install Erlang/OTP 29, Elixir 1.20 and Node
   ([ARCHITECTURE D8](../../governance/ARCHITECTURE.md#d8-stratta-requires-elixir-120-on-erlangotp-29)). The image's `mise` can do
   this. If it builds Erlang from source and that is too slow, use the ready-made builds
   that CI uses. Write which way worked.
6. As `stratta`, install the agent:
   `npm install -g @anthropic-ai/claude-code @agentclientprotocol/claude-agent-acp@0.70.0`.
   Check that 0.70.0 is still the version Harness asks for, in
   `gui/deps/jido_harness/lib/jido_harness/adapters/claude.ex`.
7. As `stratta`, clone `https://github.com/markreveley/stratta.git`. Run `mix setup` in
   `core/`, `gui/` and `tui/`.
8. Run the gate (see [`AGENTS.md`](../../../AGENTS.md), Working) in all three. Write the
   result in [`md/tested/`](../../tested/README.md).
9. Make the app start by itself: a systemd service that runs `mix phx.server` in `gui/`
   as `stratta`. Its `PATH` must include Elixir, Node and `claude-agent-acp`.
10. Run one thread with the demo agent: send a message, approve an edit, read the diff.
    Use the tunnel from Phase 2, item 4, or the `stratta` terminal client in the VM.
11. Delete the test thread and stop the app.
12. Check that no login is on the disk. These should be missing, except for
    `authorized_keys`: `~/.claude.json`, `~/.claude`, `~/.codex`, `~/.config/gh`,
    `~/.git-credentials` and any private key in `~/.ssh`. Check for `stratta` and `root`.
13. Save it: `mj snapshot create VM_ID stratta-base`
14. Start a second VM from the snapshot,
    `mj spawn --snapshot stratta-base --memory 4096`, and repeat item 10 on it. Then
    remove that second VM with `mj kill VM_ID`. Read the id twice: `mj kill` destroys the
    VM. Keep the first VM until the operator has finished Phase 2.

Items 4 and 5 could instead take the tools from a `flake.nix` in this repository,
if [the nix plan](../2026-12-04-nix/nix.md) reaches its Phase 1.

**Done when** item 14 works. Write into Findings: the commands that worked, the versions
installed, and how long it took.

### Phase 2: sign in and do one real task (operator; about an hour, a guess)

1. Start a VM from the snapshot and note its id:
   `mj spawn --snapshot stratta-base --memory 4096`
2. Sign in to Claude inside it. Run `claude` and follow its prompts:
   `ssh -t -o ProxyCommand='mj proxy VM_ID' stratta@mj-VM_ID`, then `claude`
3. In the same shell, give git a name and email for commits:
   `git config --global user.name "NAME"` and `git config --global user.email "EMAIL"`
4. Open the tunnel and leave it running. It sends port 4002 on the Mac to port 4001 in
   the VM, so it does not clash with a Stratta on the Mac:
   `ssh -N -L 4002:127.0.0.1:4001 -o ProxyCommand='mj proxy VM_ID' stratta@mj-VM_ID`
5. Open `http://localhost:4002`. Add a project that is inside the VM. The clone of
   Stratta is one: `/home/stratta/stratta`.
6. Start a Claude thread and give it a small real task. Approve a request, read the diff
   and commit.
7. Close the tunnel while the agent is working, then open it again.
8. Restart the VM with `mj reboot VM_ID`, then send another message.

Write in Findings what happened at each item, and in particular:

- Did the page stream, and did the diff appear?
- Did the thread survive the closed tunnel?
- Did the Claude login and the thread's history survive the restart?
- Was it fast enough to want to use?

Pushing to GitHub is optional here. If tried, follow safety rule 3.

**Done when** Findings answers those questions, whichever way they go.

### Phase 3: a thread in a VM with one command (agent; medium; needs Phase 2)

One command starts a VM from the snapshot, waits for it, opens the tunnel and opens the
app. A second command stops the VM and says first what would be lost.

The commands do not go in Stratta's code, because the code does not depend on an
environment provider ([design commitments](../../docs/design-commitments.md), 1).

### Phase 4: more than one machine in one app (not designed here)

One app that lists threads from several VMs is Phase 5 of
[the app-first plan](../2026-11-25-gui-first/gui-first.md), its list of hosts. This plan
adds nothing to it.

## Not in this plan

- **Signing in without doing it by hand.** Phase 0 of
  [thread environments](../2026-11-25-thread-environments/thread-environments.md).
  Phase 2 here gives it its first facts.
- **Pushing to GitHub without a token in the VM.** Phase 3 of the same plan.
- **Stratta on the Mac with only the agent in the VM.** Not chosen: Stratta reads diffs
  and makes commits on its own machine, so it would miss the agent's edits.
- **Copying a running thread.** Phase 4 of thread environments.

## Questions for the operator

These become `(operator)` steps when they come up.

- After Phase 2: go on to Phase 3, change something, or stop?
- One VM for each thread, or one VM for each project?
- Install Codex and Antigravity beside Claude Code in Phase 1, item 6, before the
  snapshot? Raised on 2026-12-02: a second agent from another maker is how the first
  OpenSpec change is read (step 5 of `next.md`), and the VM as planned has one agent.
- Save a second snapshot after signing in, so that a new VM needs no sign-in? Safety
  rule 1 advises against it, as its drafter's suggestion. The operator said on
  2026-12-02 that he knows the server's owner and is not worried about the disk being
  read there. Not known: whether two VMs holding one saved login both keep working.

## Findings

*Empty until Phase 1 is run.*
