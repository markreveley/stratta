# Brief for the second reader

You are reviewing one change to Stratta. Another agent wrote it. Your job is to show
that it is wrong, not to confirm that it is right.

## What you are given

- The requirement: `openspec/changes/answer-only-waiting-requests/specs/permission-requests/spec.md`.
- The diff of the change against its base commit.
- The repository, to read and to run. `AGENTS.md` has its rules.

You are not given the builder's conversation, and you should not ask for it.

## What to look for

1. A way to make an answer reach the agent, or change a request's recorded status,
   when the request is not waiting. Try every way an answer can arrive, not only the
   ones the tests use.
2. A scenario in the spec that no test exercises, or a test that would pass whether or
   not the rule held. For each new test, find the change to the code that should make
   it fail, make that change, and run it.
3. Anything that worked before and does not now: an answer to a waiting request, a
   message `thread.approve` gives, a stored thread that no longer loads.
4. A claim in the test report or the commit message that the code or a run does not
   bear out.

## What counts as a finding

A finding has a failing test, or an exact input and the output it gave. "This looks
fragile" is not a finding. If you cannot produce either, write it under *Not shown* and
say what you tried.

## What to write

One file in `md/audits/`, in that folder's form: what you read, what you ran, with the
commit and versions, each finding with its evidence, and what you did not check. If you
found nothing, say so and list what you tried.

## What not to do

Do not fix anything. Do not change the spec. Do not commit to the builder's branch;
put your tests in your own.
