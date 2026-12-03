# Doctrine

> Status: held · 2026-12-03

What Stratta holds to be true: the principles its rules derive from. A statement here is
not checked by any tool; it is the reason a rule or a plan exists. Each is argued in an
analysis kept in the archive repo, which also records where each statement came from and
every change to it. When a statement changes, the rules and plans it serves are reread.

## Verification

**T1. Verification is solved for a class of changes when a merge can be decided from
evidence that is much cheaper to check than the change was to make, and whose miss rate
is measured.** A class of changes is a kind of change that gets the same treatment, such
as a change to a document or a change to the path that answers requests. It is solved
only when all five of these hold for it:

1. **An accepted intent.** What the change must do is written down, and a person
   accepted it. A check against a requirement the agent wrote and nobody accepted shows
   that the change agrees with itself, not that it is right.
2. **An independent checker.** The evidence comes from something other than the author
   of the change, and something that does not share its mistakes. A model grading its own
   work, or a model of the same family grading it, is not independent.
3. **Checks shown able to fail.** Each check has been seen to catch a fault: a seeded
   bug, a removed rule, a broken input. A check never seen to fail is not evidence.
4. **A measured miss rate.** Faults that got through for this class are counted
   afterwards, and the count is no worse than the class had under a person's full review.
   Without the count, "low risk" is a guess.
5. **Review cost that follows the evidence, not the diff.** Accepting the change means
   reading the evidence, and that cost does not grow with the size of the change. If
   accepting it still means reading the code, nothing is solved: the work has only
   moved.

*From:* an analysis of 2026-12-03 in the archive repo, which also records this
statement's source and its history. *Serves:* the evidence rules in `AGENTS.md` (the
first of "This repo's own rules"); ARCHITECTURE D1 and D6; the verification plan; the
verification-gaps plan, whose last phase asks how much verification each class of change
gets.
