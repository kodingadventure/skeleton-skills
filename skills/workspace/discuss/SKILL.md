---
name: discuss
description: Run only when the user asks for it by name. Open a discussion about a feature workspace's topic — loads CONTEXT.md, WHATNEXT.md and only the files the topic touches, then talks it through and records whatever gets settled. No code changes, no commits.
argument-hint: "<workspace> [topic]"
disable-model-invocation: false
---

# Discuss

Talk about a **workspace** (a feature folder set up by `kickoff`; `.scratch/workspaces/<slug>/` unless the repo's `CLAUDE.md` / `AGENTS.md` names another root) without starting work on it. `resume-here` takes the next step; this skill thinks about it instead, and makes sure nothing the discussion settles is lost.

## Resolving the workspace

The same order in every workspace skill:

1. the slug or path in the argument;
2. the workspace this conversation has already been working in;
3. `INDEX.md` at the workspace root: the only row under `## Active` (no `INDEX.md` → the only `*/WHATNEXT.md` under the root);
4. still more than one → ask, listing the `## Active` rows.

Never pick between two live workspaces. Before writing anything, name the one you resolved in one line: `Workspace: <slug>`.

## Language

Every message to the user is in the workspace language from `CONTEXT.md` `## Workspace rules`: each reply, each question (through a question tool too), each progress line. Before `CONTEXT.md` is read, use the language of the user's message. A repo rule that code, docs or commits be in English covers what gets committed, not the conversation.

## Steps

### 1. Load, narrowly

1. `CONTEXT.md` — the whole file. `## Workspace rules` sets the language (see [Language](#language)).
2. `WHATNEXT.md` — the whole file, so the discussion knows where the work stands.
3. **Only what the topic touches.** Grep the topic's words across `## Decisions` and `## Findings` in `CONTEXT.md`, `findings/`, `questions/` and the plans' Phase Index, and open the few files that hit. A plan phase, `TRACKER.md` or a handoff is opened only when the topic is about that phase, the progress numbers, or an interrupted session.

Do not load the workspace wholesale: `TRACKER.md` and the plans are the big files, and a discussion rarely needs them.

No topic in the argument → say what is live (the open questions, the `ADR: candidate` decisions, next step 1, who is being waited on) and ask what to discuss.

Done when: you can state what the workspace already settled about this topic, and what it left open.

### 2. Discuss

In the workspace language. Lead with what the existing decisions and findings already fix, then the part that is genuinely open — a question that is already answered in `CONTEXT.md` gets the answer, not a fresh debate.

- Contradiction between what the user says now and a settled decision or finding → surface it immediately, naming the decision ("decision 9 says the row is deleted on logout; you are describing it staying").
- The topic is a term or a model boundary → bring in the `domain-modeling` skill (from `mattpocock/skills`), if installed.
- The user wants their own thinking stress-tested → `grilling` (if installed).
- The question is empirical and cheap to answer from the repo → read the code and answer it, rather than speculating.

### 3. Record before the end

A discussion that changes nothing on disk is how decisions get lost. Before your closing message, write down whatever the discussion produced, in the workspace's own language and format:

- **Settled something** → a `## Decisions` entry in `CONTEXT.md`, carrying its `ADR:` tag (see `## Conventions` there), plus a Decision row and an Action Log row in `TRACKER.md`, unticked. Say in the entry how the user decided, in the words `so-far` looks for: "after reviewing" / "saat meninjau" (read the material and chose), "without reviewing" / "tanpa meninjaunya" (approved unread), skipped (waived a scheduled checkpoint or review), "agree to all" / "setuju semua" (accepted a proposal, nothing said about reading it). Where the user said none of this, add nothing and do not guess.
- **A question for someone outside the session** → its file in `questions/`, its `TRACKER.md` row and its `CONTEXT.md` index line (format: the files already in `questions/`, else [`references/question-template.md`](references/question-template.md)). `/msg <file>` drafts the message.
- **A discovery a later agent must not re-learn** → `findings/YYYY-MM-DD-<topic>.md`, with its one-line entry and `scope:` tag in `CONTEXT.md` `## Findings`.
- **Changed what comes next** → rewrite the affected part of `WHATNEXT.md` (Next steps, Waiting on) and refresh the workspace's `INDEX.md` row.
- **Settled nothing** → say so, and write nothing.

Tick no checkbox: only `/tracker sent` does that.

Never stage anything under the workspace root from the main repo. When the root, or a folder above it, has its own git repository, run git there only when the repo's instructions (`CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`) say to commit the workspace notes: then commit in that repository only the files this run wrote, with explicit paths and a short message, leave out every change this run did not make, and name those in your report. Without such an instruction, run no git there.

Done when: every outcome of the discussion is in exactly one file, or you have said there was none.

### 4. Boundaries

- No code changes, and no staging or commits in the main repo. When the user agrees to go on with work in this session (a "yes" to the close's recommendation counts), run the skill that work needs in this session: `to-plan` for new scope, `execute-plan` or `guard-plan` for the next plan phase. Only a skill that is in your skill list. Never go through `resume-here`: it only re-reads and summarises what this session already holds. Tell that skill in one line which files this session has read or written (`CONTEXT.md`, `WHATNEXT.md`, …), and skip re-reading them unless they changed since. Tidying the workspace notes stays this skill's own work. A user who wants a plan written or work run without more discussion can still type the command themselves.
- Secrets (keys, tokens, passwords, personal data) stay out of every file; refer to where they are kept.

### 5. Close

Only the reply in which you run step 3 gets the close: the reply that writes down what a topic settled, or the reply to a user who says they are stopping or moving on (run step 3 then, even when it writes nothing). Every other reply — an answer to a follow-up, a question back, a proposal — ends without a continue line. A long discussion can close more than once, once per topic it finishes.

In the workspace language, every close opens its reply: the first line, before any summary of what was done, says whether the session is safe to close:

- **Safe to close:** everything this discussion produced is in the files step 3 wrote; name them (`CONTEXT.md`, `TRACKER.md`, …). When step 3 settled nothing and wrote nothing, say that nothing needed recording.
- **Not safe to close yet:** something discussed lives only in this conversation, such as an option weighed but not chosen, the reasoning behind an open point, or a topic left half-way. Name it and offer to record it before the session ends (an open question in `CONTEXT.md`, or `/pause-here` for a handoff). Never call a session safe when something is only in the conversation.

Then: what the discussion settled, what it left open, and what you wrote where (with the notes commit hash, or "notes not committed" and why). Then one recommendation with its reason, either:

- **Continue in this session:** the next step needs this conversation (see below) and the work needs another skill. Name the step and the skill that will run it, then ask "yes?";
- **The next topic:** offer it directly ("Discuss <next topic> now?"). This skill is already loaded, so never ask the user to type `/discuss` again here; or
- **A new session:** check that **Fresh session** below applies, and name the signals.

Name one of the three, never several without choosing. Choose to continue here only when the next step needs something that exists only in this conversation (turning a discussion into a plan, deciding from reasoning not yet written down). A step that runs from the files alone (running a plan or phase, `wrap-up`) is better in a new session when this session already carries a lot (many files read, several skills loaded), because every later reply carries all of it. The recommendation gives both reasons: what this conversation adds, and how heavy it is. When the user said they are stopping, skip the offer: the new-session line is enough.

The new-session line, labelled as the way to pick this up later ("In a new session"), is exactly one command: `/discuss <slug> <next topic>` when another topic is left; otherwise the skill command that step 1 of `WHATNEXT.md` names, with its arguments; otherwise `/resume-here <slug>`. Never write a second new-session command in the same reply.

**Fresh session.** At the close (the reply that runs step 3), and only there, check three signals:

1. the step or topic just finished;
2. the next step can start from the workspace files alone (`WHATNEXT.md`, the plan), without this conversation;
3. this session has grown long: many files read, or several topics or steps passed.

No token count decides it. When all three hold, say in the workspace language that this is a good point for a fresh session, and why: name the signals that hold (for example "the topic is done, `WHATNEXT.md` holds the next step, and this session has read many files"). Do not start anything new in this reply. This suggestion is its own sentence, never folded into a standing "In a new session" or "to pick this up later" line. When this session holds something the workspace files do not yet have (a finding, a decision, a half-done step), suggest `/pause-here`, then a new session with the one command the close gives. When the files already hold everything, say so and give only the new-session line. Run `pause-here` only after the user agrees; never run it, or clear the session, on your own.

The "In a new session" line stays either way.
