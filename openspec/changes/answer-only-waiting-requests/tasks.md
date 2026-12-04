# Tasks

How this change is built is step 4 of `next.md`: one agent builds it in a Stratta
thread, a second agent from another maker tries to break it in another thread, and the
operator answers every request. `review-brief.md` in this folder is what the second
agent is given.

## 1. Find out what the code does today

- [ ] 1.1 Add tests in `core/test/` that answer, through
      `Stratta.ThreadServer.respond_approval/3` with the demo agent, a request that was
      already answered, a request that expired when its turn ended, and a request id
      the thread does not have; each asserts that the answer is refused and the item's
      status is unchanged. Verify by running `mix test` in `core/` and keeping the
      output.
- [ ] 1.2 Add the same three cases through `thread.approve` over the socket, beside the
      existing case in `core/test/socket_test.exs`. Verify with `mix test` in `core/`.
- [ ] 1.3 Write the result in `md/tested/`: which tests failed and which passed against
      the unchanged code, with the commit, the Elixir and Erlang/OTP versions and the
      Harness commit that was fetched. Verify that the report names a result for each
      scenario in the spec.

## 2. Make the rule Stratta's own

- [ ] 2.1 If every test in group 1 passed, add the control: a test set-up in which the
      session accepts every answer. Verify that the tests from 1.1 fail with it, and
      record that output in the report.
- [ ] 2.2 Move the check into the thread's process as `design.md` decision 2 says, with
      the return values of decision 4. Verify that the tests from 1.1 and 1.2 pass,
      with the control from 2.1 still in place if it was needed.
- [ ] 2.3 Update the tutorial sections that describe or quote the answer path and
      rebuild the pages. Verify with `python3 md/docs/tutorial/scripts/check_excerpts.py`
      and `python3 md/docs/tutorial/scripts/check_site.py`.
- [ ] 2.4 Update `md/issues/2026-11-30-app-answer-skips-pending-check.md` with what was
      run and its status, and the "known gaps" sentence of ARCHITECTURE section 4, rule
      5. Verify that neither still says the gap is open, or says exactly what is left.

## 3. The second reader and the gate

- [ ] 3.1 Give `review-brief.md`, the spec and the diff to the second agent in its own
      thread. Verify that its findings are written in `md/audits/`, each with a failing
      test or an input that shows it, or that the audit says it found none.
- [ ] 3.2 Settle each finding: fix it with a test shown failing first, or write why it
      is not one. Verify that the audit lists a result beside every finding.
- [ ] 3.3 Run the gate in `core/`, `gui/` and `tui/`, unpiped, and push. Verify by
      reading CI's run for the commit that was pushed.

## Workflow follow-up

- Archive the change once the operator has read the audit and the test report.
- Write in `md/tested/` what the spike showed about the method itself: what OpenSpec
  added, what the second agent found that the gate did not, and what was awkward.
