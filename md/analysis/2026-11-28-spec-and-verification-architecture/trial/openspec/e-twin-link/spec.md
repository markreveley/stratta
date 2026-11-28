# e-twin-link Specification

## Purpose
A requirement that names what holds it: a model rule, a Lean twin and a test.

## Requirements

### Requirement: A label is never reused
The system SHALL give each permission request in a thread a label that no earlier request in that thread has had.

- Model: `timeline.qnt` `labelsNeverReused`
- Twin: `Labels.label_injective`
- Test: `core/test/timeline_test.exs` "labels are never reused"

#### Scenario: A second request after the first was answered
- **WHEN** a request labelled `a` has been answered and the agent asks again
- **THEN** the new request is labelled `b`
