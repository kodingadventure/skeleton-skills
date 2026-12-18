# Delegating steps name their sub-agent's model and effort

Status: accepted

## Context

ADR 0020 lets a skill step hand repo work to a sub-agent, but says nothing about the model or effort it runs at. The `to-plan` explorer and the fresh-eyes check ran with no override, so they inherited the session's model and effort; one real exploration of about 15 files cost about 200k tokens while every fact it reported was re-checked in the session anyway. Accuracy and completeness still come before saving tokens.

## Decision

Each delegating step names its sub-agent's model and effort in the step itself. Default is a mid-tier model (Sonnet) at medium effort. A step escalates by the kind of task, not its size: judging or diagnosing, reasoning about runtime behaviour, or reading as an executor would. The `to-plan` explorer defaults to Sonnet medium and uses the session's model at high effort for runtime behaviour; it locates (paths, symbols, lines, the command behind each fact) instead of quoting, and reports the searches it ran so the session can judge its coverage. The fresh-eyes check runs on Sonnet at high effort, since a reader stronger than the executor fills gaps instead of reporting them. Phase executors keep their model in their agent definition, chosen by Weight. ADR 0020's rules are unchanged.

## Considered options

- **Inherit the session's model.** Rejected: there is no effort rule at all, and the cost bought nothing the re-check did not already guarantee.
- **Pick the model by kind of brief, a light model for doc-page greps and the full model for files to touch.** Rejected: one brief usually holds both.
- **Escalate by size, or split a large repo across explorers.** Rejected: links between areas get lost and coverage is harder to judge.
- **The session's model at high effort for the fresh-eyes check.** Rejected: it fills the gaps it should report.
