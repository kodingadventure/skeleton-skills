---
name: resume-here
description: Run only when the user asks for it by name. Resume work on a workspace in a fresh session — reads WHATNEXT.md, CONTEXT.md and the linked handoff, reconciles drift with the repo, briefs the user, then starts the first next step.
argument-hint: "<workspace> [what to do today, if different]"
disable-model-invocation: false
---

# Resume Here

Pick up a **workspace** (a feature folder set up by `kickoff`, `.scratch/workspaces/<slug>/` unless the repo's `CLAUDE.md` / `AGENTS.md` names another root) where `pause-here` left it.

## Language

Every message to the user is in the workspace language from `CONTEXT.md` `## Workspace rules`: the brief, each question (through a question tool too), each progress line. Before `CONTEXT.md` is read, use the language of the user's message. A repo rule that code, docs or commits be in English covers what gets committed, not the conversation.

## Steps

### 1. Locate

The same order as every workspace skill: the slug or path in the argument; else `INDEX.md` at the workspace root — the only row under `## Active` (no `INDEX.md` → the only `*/WHATNEXT.md` under the root); else ask, listing the `## Active` rows (slug, goal, progress, `Updated:`, who is being waited on) for the user to pick from. A fresh session has no conversation to fall back on: never pick between two live workspaces.

Done when: one workspace is chosen and named in one line (`Workspace: <slug>`).

### 2. Read, in order

1. `WHATNEXT.md` — the whole file.
2. `CONTEXT.md` — the whole file. `## Workspace rules` sets the language (see [Language](#language)).
3. The handoff named under "How to resume", if any.

Open anything else (`TRACKER.md`, a finding, a plan phase) only when a next step needs its detail.

Done when: you can state the first next step, who acts on it, and every guardrail.

### 3. Check for drift

Compare `## State now` with the repo, read-only: `git branch --show-current`, `git log --oneline <recorded commit>..HEAD`, `git status --short`. Not a git repository → skip this and say "not a git repo" in the brief. Note each mismatch: a different branch, commits made since, uncommitted files that appeared or vanished.

Drift means work happened after `WHATNEXT.md` was written. Map each new commit (and each plan checkbox ticked since) to the next steps: done, partly done, or unrelated. Anything you cannot place is a question for the user, not a guess.

Done when: every line of `## State now` is confirmed, or every drift item is mapped or listed as a question.

### 4. Brief the user

Short:

- where the work stands (3–5 bullets);
- drift, if any, with your mapping, as a question;
- who and what is still awaited;
- the next step you are about to take.

### 5. Start

**Drift first.** Once the user confirms the mapping, bring the workspace up to date by reading the `pause-here` skill's steps from "Reconcile what happened" to "Rewrite `WHATNEXT.md`" as rules and doing them yourself. Do not run the `pause-here` skill: its report and its `paused` status are not this skill's. This workspace's row in `INDEX.md` stays `active`, and the close stays with `resume-here` (step 6). (If the `pause-here` skill is not installed, update `WHATNEXT.md` State now and Next steps, and the `INDEX.md` row.) Then run the **Fresh session** check in step 6 before anything else: the catch-up is a finished step. When it does not hold, re-read the new next step 1.

Take next step 1 (or what the argument asks for instead), under the repo's own rules and the guardrails. A step that belongs to the user — a manual test, a decision, a message to someone — becomes guidance: tell them exactly what to do and what to report back.

When step 1 is the user running another skill's command (`/discuss <slug> <topic>`, `/wrap-up <slug>`, `/guard-plan <plan>`), do not tell the user to type it. Offer to start it in this session, with the command written in full ("Start `/discuss <slug> <topic>` here now?"). A "yes" to an offer that writes the command in full counts as the user asking for that skill by name. Then run that skill in this session. It skips the reads this session already did (`CONTEXT.md`, `WHATNEXT.md`, the handoff), except what changed since. A skill that is not in your skill list is not offered: treat the step as guidance, as above.

From here on, the workspace's conventions in `CONTEXT.md` apply: settled decisions go into `CONTEXT.md` (with their `ADR:` tag) and `TRACKER.md`, each finished next step updates `WHATNEXT.md` and this workspace's row in the root `INDEX.md` — by rewriting `State now` and `Next steps`, never by patching around them: a finished step is deleted (not struck through, not kept as "done" or numbered 0), and a half-done step keeps only what remains (the full rules are in the `pause-here` skill's "Rewrite `WHATNEXT.md`" step) — and `/pause-here` closes the session when those files are behind (new findings, open questions, a half-done step, a handoff to write). If every finished step already updated them as it went, the session can end without it: the next `/resume-here` reads the same files.

### 6. Close

Only a reply that stops gets the close: the user says they are stopping, or the skill stops after the catch-up, or after a finished step while it waits for the user. A progress reply in the middle of the work gets no close, and the reply after it does not repeat one.

In the workspace language, the close opens the reply: its first line, before any summary of what was done, says whether the session is safe to close:

- **Safe to close:** the files already hold everything this session produced; name them (`WHATNEXT.md`, `TRACKER.md`, …).
- **Not safe to close yet:** something lives only in this conversation, such as a finding, a decision or a half-done step. Name it and offer `/pause-here`. Never call a session safe when something is only in the conversation.

Then one recommendation with its reason, either:

- **Continue in this session:** name step 1 and why this conversation helps with it; or
- **A new session:** check that **Fresh session** below applies, and name the signals.

Never name both ways without choosing. Choose to continue here only when the next step needs something that exists only in this conversation (turning a discussion into a plan, deciding from reasoning not yet written down). A step that runs from the files alone (running a plan or phase, `wrap-up`) is better in a new session when this session already carries a lot (many files read, several skills loaded), because every later reply carries all of it. The recommendation gives both reasons: what this conversation adds, and how heavy it is.

The new-session line is exactly one command: the skill command that step 1 of `WHATNEXT.md` names, with its arguments, when step 1 names a skill; otherwise `/resume-here <slug>`. Never write a second new-session command in the same reply.

**Fresh session.** At the end of the drift catch-up and of each finished next step, after `WHATNEXT.md` and the `INDEX.md` row are updated, and only there, check three signals:

1. the step or topic just finished;
2. the next step can start from the workspace files alone (`WHATNEXT.md`, the plan), without this conversation;
3. this session has grown long: many files read, or several topics or steps passed.

No token count decides it. When all three hold, say in the workspace language that this is a good point for a fresh session, and why: name the signals that hold (for example "the topic is done, `WHATNEXT.md` holds the next step, and this session has read many files"). Do not start anything new in this reply. This suggestion is its own sentence, never folded into a standing "In a new session" or "to pick this up later" line. When this session holds something the workspace files do not yet have (a finding, a decision, a half-done step), suggest `/pause-here`, then a new session with the one command this close gives. When the files already hold everything, say so and give only the new-session line. Run `pause-here` only after the user agrees; never run it, or clear the session, on your own.

Two neighbours of this skill: the user who wants to think a topic through rather than work on it → `/discuss <slug> <topic>`; every work item `done` → `/wrap-up <slug>`.
