# `guard-plan` stops for a fresh guardian session at a safe point

Status: accepted

## Context

Delegation saves the cost of implementing a phase, not the cost of guarding it. Every phase leaves its diff, executor report and gate logs in the guardian session, and each later reply carries them, so a long plan makes the session grow. ADR 0021 limited the fresh-session suggestion to skills that open a workspace; `guard-plan` runs the longest sessions and was left out.

## Decision

`guard-plan` checks the three signals of ADR 0021 before it dispatches the next phase and before it repeats a failed checkpoint test: the work behind is finished, what is left runs from files, and the session has grown long (two or more guarded phases, or a repeated test round). When all three hold, it stops, writes a `Fresh session:` line in the plan and gives one command. The user can answer "go on" to stay in the session. This extends ADR 0021 to one more skill.

## Considered options

- **Read the diff in part.** Rejected: the saving is small and a defect can slip through.
- **Only suggest a new session and keep running.** Rejected: the session keeps growing before the user can answer.
- **A token threshold.** Rejected for the reasons in ADR 0021.

## Consequences

A long plan needs several sessions and does not finish without the user, unless the user asks for the whole plan in one run. A new session repeats the preflight and repeats the baseline only when HEAD changed. A repeated test uses a new companion.
