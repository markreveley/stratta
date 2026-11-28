# g-short-plus-lines Specification

## Purpose
A sentence of 113 characters followed by link lines; sentence and lines together are 751 characters.

## Requirements

### Requirement: A label is never reused
The system SHALL give each permission request in a thread a label that no earlier request in that thread has had.

- Model: `timeline.qnt` `labelsNeverReused`
- Twin: `Labels.label_injective`
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 1 of the list"
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 2 of the list"
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 3 of the list"
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 4 of the list"
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 5 of the list"
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 6 of the list"
- Test: `core/test/timeline_test.exs` "labels are never reused, case number 7 of the list"

#### Scenario: A second request after the first was answered
- **WHEN** a request labelled `a` has been answered and the agent asks again
- **THEN** the new request is labelled `b`
