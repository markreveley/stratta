# labels Specification

## Purpose
How a thread labels its permission requests.

## Requirements

### Requirement: A label is never reused
The system SHALL give each permission request in a thread a label that no earlier request in that thread has had.

- Model: `md/analysis/2026-11-28-spec-and-verification-architecture/trial/model/timeline.qnt` `labelsNeverReused`
- Twin: `Labels.label_never_reused`
- Test: `core/test/timeline_test.exs` "permission requests get letters that are never reused, even after a reload"

#### Scenario: A second request after the first was answered
- **WHEN** a request labelled `a` has been answered and the agent asks again
- **THEN** the new request is labelled `b`

### Requirement: An answer is final
The system SHALL keep the answer given to a permission request: once a request is approved, denied or expired, its status never changes.

- Model: `md/analysis/2026-11-28-spec-and-verification-architecture/trial/model/timeline.qnt` `answerIsFinal`

#### Scenario: A turn ends after a request was approved
- **WHEN** a request has been approved and its turn then ends
- **THEN** the request is still shown as approved
