# FAQ

This page answers nine common questions about the skills.

## Is the Matt Pocock suite required?

Only for the skills in the "Needed by" column of the Prerequisites table in the [root README](https://github.com/kodingadventure/skeleton-skills/blob/main/README.md#prerequisites). A skill that needs a missing one stops with a message that names what to install. Every other skill is unaffected. An "optional" skill is used only if it is installed.

## Is the workspace folder committed?

Not by the main repo. The workspace root (`.scratch/workspaces/` by default) must be ignored by git. You can give the folder above it its own git repository (`git init .scratch`) to keep a history of your notes after a workspace is deleted. That is optional.

The skills never run git in that repository unless your repo's instructions tell them to. To have the agent commit your notes, add a rule like this to `CLAUDE.local.md` (Claude Code; yours alone as long as git ignores it, so check your `.gitignore`) or to `AGENTS.md` / `CLAUDE.md` when the whole team keeps notes this way:

```markdown
## Workspace notes

`.scratch/` is its own git repository. After you create or change files under `.scratch/workspaces/`, commit them there: `git -C .scratch add <explicit paths>`, then `git -C .scratch commit -m "docs: <summary>"`. Never stage `.scratch/` from the main repo, and leave out changes you did not make.
```

With that rule, a skill that writes notes (`kickoff`, `discuss`, `pause-here`, `spin-off`, `wrap-up`) commits only the files it wrote and names the commit in its report. Without it, nothing changes: the notes stay uncommitted until you commit them.

## What is the plan root, and how is it different from the workspace root?

The workspace root holds your feature workspaces, one folder each. A plan made for a workspace stays inside that workspace, in its `plans/` folder. The plan root is only for plans written outside any workspace, such as a `/to-plan` on a small task. Each of those plans gets its own dated folder, `<plan root>/<YYYY-MM-DD>-<slug>/`. If you never plan outside a workspace, the plan root stays empty.

Keep them as two separate folders: the plan root is never the workspace root, nor a folder inside it. To keep all your notes in one place, put them side by side, for example `Workspace root: _local/workspaces/` and `Plan root: _local/plans/`. Both lines go in `CLAUDE.md` or `AGENTS.md`; the [README](https://github.com/kodingadventure/skeleton-skills/blob/main/README.md#configuration) shows the defaults.

## What is the commit reminder hook, and do I need it?

It is an optional hook for Claude Code only. After the agent runs `git commit`, and when the `INDEX.md` in your workspace root has a row under `## Active`, the hook reminds the agent to update the workspace the commit moved (`WHATNEXT.md`, `TRACKER.md` and the `INDEX.md` row). In every other case it stays silent, including a commit in another repository, such as a separate repository for your notes.

It helps when a session commits without ever opening the workspace, for example an ordinary session that is not started with `/resume-here`. If you work alone and follow the skills' flow, you can skip it.

It is not installed for you: neither `npx skills add` nor the plugin installs it. To install it, copy `skills/workspace/hooks/workspace-reminder.mjs` from this catalog repo into `.claude/hooks/` in your project. Then copy the block in `skills/workspace/hooks/settings-snippet.json` into `.claude/settings.local.json` (yours alone, which suits a workspace folder that is not committed) or into `.claude/settings.json` (the whole team). Start a new session.

To check it works, make sure one row is listed under `## Active` in `INDEX.md`, then run this from your project folder. It should print a JSON reminder:

```bash
echo '{"tool_input":{"command":"git commit -m x"}}' | CLAUDE_PROJECT_DIR="$PWD" node .claude/hooks/workspace-reminder.mjs
```

## What are tracker, so-far and msg for when nobody receives reports?

Progress reports are optional. `kickoff` asks whether anyone receives them, and the default is no audience.

- `tracker` is still the work log: item status, weights and the Action Log. With no audience, `tracker report` and `tracker sent` decline, and `wrap-up` skips the final report.
- `so-far` is for you, not for a reader. It opens a recap page that tells you what was done and decided, and why the next step is next. It only reads. If you say yes to its recommendation to continue here, it starts the next step's skill in the same session.
- `msg` drafts a chat message to a teammate, such as a question or a short update. If you work alone, you never need it.

## What does a good PRD look like?

A PRD is `.scratch/workspaces/<slug>/PRD.md`, in plain prose. You can write it yourself, or let `kickoff` (or `spin-off`) write it from the conversation; its first line then says so, and it is yours to correct. To write one, `kickoff` needs two things in your own words: what you want changed, and the result you expect. It asks for whichever is missing, and leaves the rest open in the PRD. `kickoff` reads it, so these are worth having in it, as far as you know them:

- What the feature is.
- Decisions already made.
- Open questions, and who can answer each one.
- Whether anyone receives progress reports, and in which language.
- How much is already done, if any.
- The work items, and which modules or paths they touch.

You do not need all of it. `kickoff` asks for the missing parts in one round. Put mockups and sample data next to the PRD; `kickoff` moves them into the workspace's `docs/` folder. The language of the PRD's prose becomes the workspace language.

## What is a review page?

It is a short HTML page that an agent writes to your temp folder and opens in your browser, so you can decide several things in a few minutes. It has plain-word text, diagrams, a recommended option for each decision, and an answer box at the end. You copy the answer and paste it back into the conversation. There is no server and nothing is saved in the browser, so the page never changes behind your back. The Explain button works the same way: it copies a question for you to paste into the conversation, and the agent answers there. The reasons are in [ADR 0007](https://github.com/kodingadventure/skeleton-skills/blob/main/docs/adr/0007-review-page-answers-by-copy-paste.md). The skill is `review-page`.

## What do I do when I am lost?

Run one of these, depending on what you lost:

- `/whatnext` names the single next step and the skill to call.
- `/so-far <slug>` recaps a workspace for you: what was done, what was decided, and what comes next.
- `/resume-here <slug>` starts a fresh session on a workspace and takes the next step from `WHATNEXT.md`.

## Does guard-plan save tokens?

That is the design goal, but it has not been measured, so this guide gives no number. Each phase runs in an agent with a fresh context, on a model chosen from the phase's Weight, and the main session only checks the result instead of doing the work. See [Model and effort](./model-and-effort.md) for the Weight table.

## When does a skill start a sub-agent?

Only when your agent can start one with its own context, and only where doing the work in your session would crowd it with output the skill does not need to read. `to-plan` hands a large codebase exploration to a sub-agent. `update-wiki` hands over the search for the pages and tests a wide change touches; it still reads the code, judges and writes in your session. `what-you-did` hands over the search for callers when you ask it to explain a part that many files use. `refine-docs` hands over the mapping of your documents when it drafts the Docs Layout of a large repo. A plan with L or XL work gets a fresh-eyes check by a sub-agent that reads the plan the way the executor will. `review-phase` and `guard-plan` send a test suite, a build or a drive of the surface to a `verify` sub-agent, which writes a full log; the guardian checks that log itself and does not take the sub-agent's word for it. Formatter and syntax checks stay in your session. Without sub-agents, every one of these runs in your session, with the same checks.

The goal is focus and accuracy. Saving tokens is a side effect, not the aim.

## Why does my agent sometimes suggest a fresh session?

Three skills run this check, and only at these points: `resume-here` (after it catches up with work done since the last session, and after each finished next step), `discuss` (when it closes a topic) and `guard-plan` (see below). `so-far` also closes its recap with one recommendation, continue here or a fresh session, and one command for later. The agent checks three signals: the step or topic just finished, the next step can start from the workspace files alone, and the session has grown long. No token count decides it. When all three hold, it suggests a new session with one command: the one next step 1 of `WHATNEXT.md` names, else `/resume-here <slug>`, and adds `/pause-here` only if the session holds something the workspace files do not yet have. It only suggests: it runs `pause-here` after you agree, and never clears the session on its own.

`guard-plan` checks before it starts the next phase and before it repeats a failed test. Think of a security guard at the end of a shift: the logbook is complete, so the next guard can take over. Once the session has guarded two phases or repeated a test round, it stops and gives you `/guard-plan <plan>` for a new session, which picks up at the same place. Answer "go on" to continue in the same session, or ask for the whole plan in one run at the start.

## Why does the agent give only one command for the next session?

Two commands make you choose, and the wrong one wastes a session. The agent gives one, picked from step 1 of `WHATNEXT.md`: the skill command it names (such as `/discuss <slug> <topic>`), else `/resume-here <slug>`. Inside the same session, answer "yes" to its recommendation to continue.

## What happens at a manual test under guard-plan?

The guardian writes a prompt for a separate session and prints one command per checkpoint that opens it (all at once when several are due after the same phase), with a suggested model and effort. That session guides you through the test step by step and records the result in the plan's folder. The guardian suggests whether to wait for you or to stop, and you choose. If it stops, run `/guard-plan` in a new session: it reads the result and carries on.

A checkpoint the plan marks for the agent is run by a sub-agent instead, without stopping the run. The report lists each such checkpoint with its result file, so you can check it yourself. If the agent cannot drive a scenario, that scenario is handed to you the same way as a manual test.

An agent checkpoint costs more than it looks. Each scenario the sub-agent drives is a full Claude session on your account, and a scenario that runs `guard-plan` also starts its own executors, so one scenario can be three sessions. A few rounds of "fix, then re-run everything" can reach your plan's usage limit even from a fresh start: a four-scenario checkpoint re-run five times did, about 30 nested sessions, with three `guard-plan` runs going at once at the end. To keep it cheap:

- After a fix, re-run only the scenarios the fix touched, once each.
- Run them one after another, never several `guard-plan` runs in parallel.
- When a re-run still fails for a reason outside the change you are testing (the agent misread a folder, a session ended early), stop and decide instead of running it again. Say so to the guardian before the third round.

Back to [Start here](./README.md)
