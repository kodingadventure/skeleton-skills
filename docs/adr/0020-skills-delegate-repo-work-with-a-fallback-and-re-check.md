# Skills delegate repo work to sub-agents, with a fallback and a re-check

Status: accepted

## Context

A long session loses focus: every file an agent opens to explore, check or gate stays in its context, and later analysis in the same session gets worse. A sub-agent starts with its own context, so handing it that work keeps the main session focused. But a sub-agent starts cold, so it does not always save total tokens, and its summary can drop detail the main agent needed. Accuracy and completeness come before saving tokens.

## Decision

A skill step may hand work to a sub-agent only under these rules:

- **Only work that needs the repo, not the conversation.** Exploring code, reading a written plan with fresh eyes, running gates. Anything that depends on what was said in the session stays in it.
- **Delegation is optional.** When the harness cannot start a sub-agent, the step runs in the session and produces the same output.
- **A size threshold.** Small work stays in the session; each delegating step names its own threshold.
- **The agent decides, and the step says so.** Whether to delegate follows from the threshold, not from the user naming a sub-agent. Some harnesses tell their agent to start sub-agents only on request, so the step states that running the skill is that request.
- **The report carries provenance.** Every fact comes with the command or file read that established it.
- **The report is a claim, not evidence.** The main agent re-runs every command whose result it copies, and reads every file it quotes or changes, before acting on it.
- **Each delegating step states its own rule** (when, brief, check, fallback), instead of pointing to a shared rule, because rules that live only in a principles section get skipped and skills are installed separately.

The first such step is `to-plan` step 2: one explorer per target repo for a large exploration.

## Considered options

- **Always delegate.** Rejected: small work costs more cold-started than done in place, and the saving is the main context, not total tokens.
- **Trust the sub-agent's summary.** Rejected: a summary loses detail, and the plan or verdict would rest on a claim nobody checked.
- **One shared delegation reference.** Rejected: a skill installed alone would lose it, and a rule only in a principles section is ignored.
