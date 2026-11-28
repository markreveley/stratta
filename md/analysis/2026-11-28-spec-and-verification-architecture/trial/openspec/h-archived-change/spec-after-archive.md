# labels Specification

## Purpose

TBD - created by archiving change add-labels. Update Purpose after archive.

## Requirements

### Requirement: A label is never reused
The system SHALL give each permission request in a thread a label that no earlier request in that thread has had.

- Model: `timeline.qnt` `labelsNeverReused`
- Twin: `Labels.label_injective`

#### Scenario: A second request after the first was answered
- **WHEN** a request labelled `a` has been answered and the agent asks again
- **THEN** the new request is labelled `b`
