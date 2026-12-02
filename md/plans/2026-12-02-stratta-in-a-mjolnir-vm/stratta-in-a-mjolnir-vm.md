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

- Some steps in `next.md` need a machine with Elixir 1.19 and Erlang/OTP 28. This VM is
  one.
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

## Safety rules

1. **Save the snapshot before any login.** A copy of a snapshot has every file in it,
   logins included.
2. **Treat the VM as readable by whoever runs the server.** Use only accounts and
   repositories where that is acceptable.
3. **Give GitHub access to one repository only**, with a token that can be revoked.
4. **Never open port 4001 to the network.** The app has no login. Reach it only through
   the tunnel.
5. **Run Stratta and the agent as an ordinary user**, not as root.
6. **Keep VM ids and server names in `LOCAL.md`.** This repository is public.

## Phases

### Phase 1: build the VM and save it (agent; about half a day, a guess)

Needs a session on the operator's Mac, where `mj` is signed in.

1. Start a VM with 4 GB of memory: `mj spawn --base ubuntu-24.04 --memory 4096`.
2. Make an ordinary user, `stratta`, that accepts the operator's SSH key.
3. Install Elixir 1.19, Erlang/OTP 28, a C++ compiler, Node, `gh`, Claude Code and
   `@agentclientprotocol/claude-agent-acp@0.70.0`.
4. Clone Stratta and run `mix setup` in `gui/` and `tui/`.
5. Run the gate in `core/`, `gui/` and `tui/`. Write the result in `md/tested/`.
6. Make the app start by itself when the VM starts.
7. Run one thread with the demo agent: send a message, approve an edit, read the diff.
8. Check that no login is on the disk: Claude, `gh`, and private SSH keys.
9. Delete the test thread, stop the app, and save the snapshot: `mj snapshot create`.
10. Start a second VM from the snapshot, with 4 GB again, and repeat item 7. Then remove
    the second VM.

**Done when** item 10 works. Write the commands that worked into Findings, so the VM can
be rebuilt.

### Phase 2: sign in and do one real task (operator; about an hour, a guess)

1. Start a VM from the snapshot and note its id:
   `mj spawn --snapshot SNAPSHOT --memory 4096`.
2. Sign in to Claude inside it. Run `claude` and follow its prompts:
   `ssh -t -o ProxyCommand='mj proxy VM_ID' stratta@mj-VM_ID claude`
3. Open the tunnel and leave it running. It sends port 4002 on the Mac to port 4001 in
   the VM, so it does not clash with a Stratta on the Mac:
   `ssh -N -L 4002:127.0.0.1:4001 -o ProxyCommand='mj proxy VM_ID' stratta@mj-VM_ID`
4. Open `http://localhost:4002`. Add a project that is inside the VM.
5. Start a Claude thread and give it a small real task. Approve a request, read the diff
   and commit.
6. Close the tunnel while the agent is working, then open it again.
7. Restart the VM with `mj reboot VM_ID`, then send another message.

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

It is a script outside Stratta's code, because the code does not depend on an environment
provider ([design commitments](../../docs/design-commitments.md), 1).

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

## Findings

*Empty until Phase 1 is run.*
