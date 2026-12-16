# Spec Delta

## Purpose

How Stratta holds a permission request that an agent makes and how an answer to it is
accepted or refused, as seen through `Stratta.API`, the control socket and a thread's
timeline.

## ADDED Requirements

### Requirement: [PERM-1] An answer reaches only a waiting request

Stratta SHALL pass an answer to the agent only when the request it names is waiting in
the thread it names. Any other answer MUST be refused, MUST NOT reach the agent, and
MUST leave the request's recorded status as it was. This holds for every way an answer
can arrive: the `thread.approve` operation, and the app's buttons.

#### Scenario: [PERM-1.1] A waiting request is answered

- **GIVEN** a thread with a request whose status is `pending`
- **WHEN** an answer of approve or deny names that request
- **THEN** the answer is accepted, the agent receives it, and the request's status
  becomes `approved` or `denied`

#### Scenario: [PERM-1.2] A request that was already answered

- **GIVEN** a request whose status is `approved`
- **WHEN** an answer of deny names that request
- **THEN** the answer is refused, the agent receives nothing, and the status stays
  `approved`

#### Scenario: [PERM-1.3] A request that expired

- **GIVEN** a request whose status is `expired`, because its turn ended before it was
  answered
- **WHEN** an answer of approve names that request
- **THEN** the answer is refused, the agent receives nothing, and the status stays
  `expired`

#### Scenario: [PERM-1.4] A request the thread does not have

- **WHEN** an answer names a request id that is not in the thread
- **THEN** the answer is refused and no item in the thread's timeline changes

#### Scenario: [PERM-1.5] The app's path keeps the rule

- **GIVEN** a request that has stopped waiting, and a page of the app drawn while it
  was still waiting
- **WHEN** the button on that page is pressed
- **THEN** the answer is refused, the agent receives nothing, and the request's status
  stays as it was
