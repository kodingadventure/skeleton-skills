# skeleton-skills

A catalog of agent skills that take a feature from discussion to a reviewed commit: workspaces, plans, guarded execution and documentation.

## Language

**Commit mode**:
How the guardian treats each guarded phase — commit it (`commit`), ask before committing it (`confirm`), or stage it and wait for the user's commit (`print`) — derived from the repo's own commit rules.
_Avoid_: Run mode

**Manual Test Checkpoint**:
A point in a plan, after a named phase, where the changed behaviour is driven at its real surface and its observed result compared with the expected one.
_Avoid_: Smoke test, QA step

**Runner**:
Who carries out a plan item or a Manual Test Checkpoint that is not the executor's: the guardian (an agent) or a human.
_Avoid_: Owner, actor

**Guide session**:
A separate agent session that walks a person through a human-run Manual Test Checkpoint, one step at a time, and records what they observe without fixing anything.
_Avoid_: Test session, helper session

**Companion**:
A sub-agent the guardian sends to drive an agent-run Manual Test Checkpoint and record its result, without fixing anything; the agent counterpart of a guide session.
_Avoid_: Tester agent, verifier

**Handoff prompt**:
The file the guardian writes for a guide session: the checkpoint's scenarios word for word, the setup, and where to record the result.
_Avoid_: Test script

**Result file**:
The record of one Manual Test Checkpoint — one row per scenario with its expected and observed result — kept next to the plan and read back by the guardian.
_Avoid_: Test log, report

**Explorer**:
A sub-agent `to-plan` sends to locate what a plan touches in one target repo, whose report is re-checked before the plan cites it.
_Avoid_: Scout, research agent

**Fresh-session suggestion**:
The agent's advice to close the session and continue in a new one, judged from visible signals (the step is done, the next step runs from the files, the session is long) rather than a token count.
_Avoid_: Context reset, clear prompt

**Safe-to-close line**:
The first line of a workspace skill's close, saying whether the workspace files already hold everything the session produced, or what still lives only in the conversation.
_Avoid_: Save status, handoff check
