# A fresh session is suggested from visible signals, with no token count and no hook

Status: accepted (extended to `guard-plan` by ADR 0024)

## Context

A workspace session that runs long loses focus, and auto-compaction condenses it with no control over what survives. The workspace files (`WHATNEXT.md`, the plan) can carry the work into a new session, so the agent should say when that is the better move.

## Decision

`resume-here` (after catching up with work done since the last session, and after each finished next step) and `discuss` (at the close of a topic) check three signals, and only there: the step or topic just finished, the next step can start from the workspace files alone, and the session has grown long. No token count decides it. When all three hold, the agent suggests a new session with one command: the one next step 1 names, else `/resume-here <slug>`, with `/pause-here` first only when the session holds something the files do not. The agent only suggests: it runs `pause-here` after the user agrees, and never clears the session itself. At the close, `discuss`, `resume-here` and `so-far` give one recommendation (continue here or a fresh session) with its reason. After a yes, `discuss` and `so-far` run the work skill in the same session without re-reading.

## Considered options

- **A token or context threshold measured by a hook.** Rejected for now: hooks exist only in Claude Code, while the judgement from visible signals works in any agent, and it already worked in another project with plain instructions.
- **Suggest it in every skill that closes a unit of work.** Rejected: the check sits only where a session starts work on a workspace; a session started without these skills gets no suggestion, a cost accepted.
- **Run `pause-here` automatically.** Rejected: the user decides when a session ends.
