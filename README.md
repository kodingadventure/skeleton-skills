# skeleton-skills

Agent skills for people who forget what they were doing yesterday.

Skills for working with a coding agent in plans and feature workspaces: start from a PRD, turn it into a workspace (`kickoff`), pause and resume across sessions, run a phased plan with a guardian reviewing every phase, and close the work out (`wrap-up`). Decisions that need you go to a short review page instead of a wall of chat.

A skill is a folder of instructions (a `SKILL.md`) that your coding agent loads when you call it, for example `/kickoff`. Install the skills into your project, open your agent there, and type `/kickoff`.

- **PRD** (product requirements document): your request in your own words, a `PRD.md` file you write by hand, or that `kickoff` or `spin-off` writes for you from the conversation.
- **Workspace**: one git-ignored folder per feature or task, holding the PRD and three living documents (`CONTEXT.md`, `TRACKER.md`, `WHATNEXT.md`); every later session starts from `CONTEXT.md` and `WHATNEXT.md`.
- **Guardian**: when a plan runs through sub-agents (helper agents that each do one phase), the main session is the guardian: it re-checks each phase and commits it, or prints the commit command when your rules leave commits to you.
- **Review page**: a short HTML page the agent writes and opens for you when it needs you to read or decide.

A short tour (about 90 seconds):

[![A short tour of skeleton-skills](https://img.youtube.com/vi/yoQ7tD5FEtE/maxresdefault.jpg)](https://youtu.be/yoQ7tD5FEtE)

The idea is simple, and you keep control: you can always call a skill by name, and the agent hands you the decisions on a review page instead of making them. The agent may also start some skills on its own, while the rest run only when you call them (see [Which skills start on their own](#which-skills-start-on-their-own)).

## Guide

New here? Read the [guide](https://kodingadventure.github.io/skeleton-skills/) first. It covers how to start in a new or an existing project, one feature followed from PRD to wrap-up, how the look-alike skills differ, and an FAQ (also readable in [docs/guide](./docs/guide/README.md)).

## Prerequisites

You need Node.js (a current version; this repo's own automation runs on 22), git, and an agent that reads skills. `review-page`, `so-far` and `what-you-did` also need Python 3 (standard library only), because they build their pages with Python scripts. The `github` group also needs `gh`, logged in. Skills are installed with the [`skills`](https://github.com/vercel-labs/skills) CLI, run through `npx` (nothing to install first). Claude Code is the best supported (the `phase-*` executor agents and the commit-reminder hook are Claude Code only).

The examples below use `-a claude-code`. With opencode, pass `-a opencode`; for other agents, `npx skills --help` lists the names.

Some skills depend on the [`mattpocock/skills`](https://github.com/mattpocock/skills) suite (MIT). It is not copied here: install it from its source, pinned to the ref this catalog was checked against.

```bash
npx skills add 'mattpocock/skills#4ae2317' -a claude-code --skill domain-modeling setup-matt-pocock-skills writing-for-agents grilling diagnosing-bugs code-review
```

Then run `/setup-matt-pocock-skills` once in each repo where you use `refine-docs`, `update-wiki`, `github-new-issue` or `github-spin-off`. You can skip it for your first workspace: `to-plan` and `execute-plan` carry on without it. (On an agent without slash commands, ask it to use the setup-matt-pocock-skills skill.) It writes `docs/agents/` (`domain.md`, `issue-tracker.md`, `triage-labels.md`) that several skills read.

| Skill from `mattpocock/skills` | Needed?            | What it is for                                                          | Needed by                                                                                                                      |
| ------------------------------ | ------------------ | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `domain-modeling`              | yes                | Writes ADRs (decision records) and the glossary                         | `wrap-up`, `execute-plan`, `review-phase` and `guard-plan` (when an ADR is due), `refine-docs`; `discuss` uses it if installed |
| `setup-matt-pocock-skills`     | yes                | Creates `docs/agents/domain.md`, `issue-tracker.md`, `triage-labels.md` | `refine-docs`, `update-wiki`, `github-new-issue`, `github-spin-off`; `to-plan` and `execute-plan` carry on without it          |
| `writing-for-agents`           | yes, for one skill | How to write a skill well                                               | `skill-from-context`                                                                                                           |
| `grilling`                     | optional           | Stress-tests a plan or idea                                             | `discuss`, `skill-from-context`, `whatnext`                                                                                    |
| `diagnosing-bugs`              | optional           | Diagnosis loop when verify keeps failing                                | `execute-plan`, `whatnext`                                                                                                     |
| `code-review`                  | optional           | Full standards-and-spec review                                          | `whatnext` recommends it; `review-phase` and `what-you-did` point to it                                                        |

A skill marked "yes" is needed only by the skills in the last column. When it is missing, that skill stops with a message naming what to install; nothing else is affected. An optional skill is used "if installed".

## Install

```bash
npx skills add kodingadventure/skeleton-skills
```

This is the simplest route, and it works with several agents. The CLI lists the skills and lets you pick, or pass names. To follow the whole flow (a workspace, then a plan, with review pages for your decisions and a page of what changed), install the `workspace` and `workflow` groups plus `review-page` and `what-you-did`:

```bash
npx skills add kodingadventure/skeleton-skills -a claude-code --skill \
  kickoff discuss tracker pause-here resume-here so-far spin-off wrap-up msg \
  to-plan writing-great-plan execute-plan review-phase guard-plan verify whatnext refine-docs update-wiki \
  review-page what-you-did
```

Check the current flags with `npx skills --help`.

- **Folders.** The CLI flattens the groups: with Claude Code each skill lands in `.claude/skills/<skill>/`; with opencode and codex in `.agents/skills/<skill>/` (both share it). Installing one skill brings only that skill, so install a group's skills together when they refer to each other. The CLI also writes `skills-lock.json`, its record of each skill's source and ref; commit it alongside the skill folders if you commit them.
- **Claude Code plugin.** An alternative to the `skills` CLI, for Claude Code only (pick one of the two for a project, not both). The same repo is a Claude Code marketplace: `claude plugin marketplace add kodingadventure/skeleton-skills`, then `claude plugin install workspace@skeleton-skills --scope project` (likewise `workflow`, `agent`, `github`).
- **Executor agents.** `guard-plan` dispatches `phase-s`, `phase-m`, `phase-l` and `phase-xl`. The `skills` CLI never installs agents. Add the marketplace as above, then install the `phase-agents` plugin once: `claude plugin install phase-agents@skeleton-skills --scope project` (the agents are then named `phase-agents:phase-s` and so on), or, from a clone of this repo, copy `plugins/phase-agents/agents/phase-*.md` into `.claude/agents/` (bare names). Without sub-agents, `execute-plan` with `review-phase` does the same job in one session.
- **Commit-reminder hook.** The file `skills/workspace/hooks/workspace-reminder.mjs` is optional, Claude Code only, and installed by hand: see [skills/workspace/README.md](./skills/workspace/README.md). When it helps, and how to check it is installed: [the FAQ](./docs/guide/faq.md#what-is-the-commit-reminder-hook-and-do-i-need-it).

### Let your agent set it up

Rather not type the commands? Open your agent in your project and paste this, with the folder you want for your local notes:

```text
Set up https://github.com/kodingadventure/skeleton-skills in this project. Download its README with `curl -sL https://raw.githubusercontent.com/kodingadventure/skeleton-skills/main/README.md` (not a web fetch, which only returns a summary) and follow its "Let your agent set it up" section word for word. Keep my local notes in `_local/`.
```

Leave out the last sentence to keep the defaults (`.scratch/workspaces/` and `.scratch/plans/`). Restart the agent afterwards so it loads the new skills.

If you are the agent doing the setup, read this section word for word from the raw README (the `curl` above), not from a summary, then do exactly this and nothing more:

1. Install the full flow with the second command under [Install](#install), with the `-a` flag of the agent you are, and the `mattpocock/skills` line under [Prerequisites](#prerequisites).
2. If the user named a folder for their local notes, write these two lines, backticks included, in `CLAUDE.md` (or `AGENTS.md` when the project keeps its agent rules there): ``Workspace root: `<folder>/workspaces/` `` and ``Plan root: `<folder>/plans/` ``. Never make the named folder itself the workspace root. If the user named no folder, write neither line: the skills ask on first use.
3. Make sure the notes folder (or both roots) is listed in `.gitignore`. Then check the installed skill folder (`git check-ignore .claude/skills/x`, or `.agents/skills/x`): when it is ignored, add `skills-lock.json` (the `skills` CLI's record of where each skill came from) to `.gitignore` as well; when it is not, leave the lockfile untracked so it is committed with the skills.
4. Commit nothing unless the project's rules let the agent commit. If the project is not a git repository with at least one commit, say so: the skills need one. Do not run `git init` yourself.
5. Do not install the executor agents or the commit-reminder hook. Name them in one line each as optional, with a link to [Install](#install), where their steps are.
6. End with what you installed, what you wrote, and the next step: restart the agent, then [Your first workspace](#your-first-workspace).

### Calling a skill

| How you installed               | What you type                                                        |
| ------------------------------- | -------------------------------------------------------------------- |
| Claude Code plugin              | `/workspace:kickoff` (group first)                                   |
| `skills` CLI                    | `/kickoff` (plain name)                                              |
| An agent without slash commands | "use the kickoff skill" (only for skills the agent may start itself) |

The rest of this README uses plain names; add the group in front if you installed the plugin.

Asking in words only works for skills the agent may pick by itself (see below). The manual-only skills (`discuss`, `resume-here`, `so-far`, `tracker`, `wrap-up`, `msg` and the GitHub skills) are manual-only on purpose: they start only when you name them, so they need the slash command (the agent still sees them as installed and may suggest one): "use the discuss skill" gets you a confused agent, `/discuss` gets you a discussion. On an agent without slash commands, those skills are out of reach.

### Which skills start on their own

Two kinds of skills can start without you typing the name:

- **Three workspace skills: `pause-here`, `spin-off` and `kickoff`.** They close a session, split a topic out, and turn a discussion into a workspace the moment you say so ("let's stop for today", "spin this off").
- **The `workflow` and `agent` skills.** The agent may pick one when your request matches what it is for ("create a plan", "verify this"), and some are called by other skills: `to-plan` calls `writing-great-plan`, `execute-plan` calls `verify` and, under `Review: guardian`, stops each phase for the `/review-phase` you run, `review-page` steps in when there are two or more decisions, and `skill-from-context` only offers. Don't count on them starting by themselves, though: call them by name when it matters. A skill that calls another needs that one installed too.

Everything else (the other workspace skills and all GitHub skills) is manual-only: it runs only when you call it by name. That's on purpose: you stay in control. The agent still sees these skills as installed, so other skills can recommend them (`whatnext` suggests `/wrap-up <slug>`, `guard-plan` prints the one command for your next session).

## What is inside

| Group                                     | Skills | What it covers                                                            |
| ----------------------------------------- | ------ | ------------------------------------------------------------------------- |
| [workspace](./skills/workspace/README.md) | 9      | Feature workspaces: discuss, kickoff, pause and resume, spin-off, wrap-up |
| [workflow](./skills/workflow/README.md)   | 9      | Phased plans: write, execute, guard and verify them                       |
| [agent](./skills/agent/README.md)         | 3      | Review pages, skill capture and change explainers                         |
| [github](./skills/github/README.md)       | 3      | Announce, update and import GitHub issues (needs `workspace` and `gh`)    |

The `workflow` skills work alone; inside a feature workspace they also use the `workspace` group. The `workspace` group also hands off to `workflow`: after `kickoff`, the next step is a plan, written by `to-plan`, so install both groups for the whole flow.

## Your first workspace

1. Get the idea down. Pick a slug, a short name for the work such as `login-page`. Either write `.scratch/workspaces/<slug>/PRD.md` yourself (create the folder if needed), in your own words, or skip the writing and talk the idea through with the agent (optionally with `/grilling`). When the idea came up in a session that already changed files for it, `/spin-off new <slug>` moves that thread into its own workspace instead.
2. Run `/kickoff <slug>`. With no `PRD.md`, it writes one from the conversation, or from the words after the slug (`/kickoff login-page add a login page with email and password`); it asks first when what you want changed or the result you expect is missing. On the first run, unless `spin-off` already asked, it asks where workspaces live (the default is `.scratch/workspaces/`; if you wrote a PRD and pick another folder, move it there) and checks the folder is git-ignored.
3. Settle what the PRD left open with `/discuss <slug>`, or just keep talking.
4. Run `/to-plan`, then `/execute-plan` (one session) or `/guard-plan` (sub-agents that each do one phase; needs the executor agents above). If unsure, start with `/execute-plan`.
5. Stop with `/pause-here <slug>`; come back with `/resume-here <slug>`. Lost? `/whatnext` tells you where you are.
6. Done? Run `/wrap-up <slug>` before you merge, so its notes land with the work, and once more after the merge to close the workspace (and draft a final report if it has someone to report to).

The full flow, with every other command, is in [skills/workspace/README.md](./skills/workspace/README.md#the-flow).

## Configuration

Two optional lines in the file where your agent reads repo instructions (`CLAUDE.md` or `AGENTS.md`); the skills ask once and write them for you.

```markdown
Workspace root: `.scratch/workspaces/`
Plan root: `.scratch/plans/`
```

- **`Workspace root:`** is where feature workspaces live, one folder per workspace (`<root>/<slug>/`), plus the `INDEX.md` that lists them. A plan made for a workspace stays inside it, in `<root>/<slug>/plans/`.
- **`Plan root:`** is only for plans written outside a workspace, for example a `/to-plan` on a small task. Each plan gets its own dated folder, `<root>/<YYYY-MM-DD>-<slug>/`, so no plan overwrites another. If you never plan outside a workspace, this folder is never created.

Both defaults are shown above. Both folders must be git-ignored, and they must be two separate folders: the plan root is never the workspace root, nor a folder inside it.

To keep all your local notes in one folder (for example to give it its own git repository), put the two roots side by side in it:

```markdown
Workspace root: `_local/workspaces/`
Plan root: `_local/plans/`
```

## Versions

The whole repo has one version, recorded in `CHANGELOG.md`. It is still before 1.0, so a skill's behavior can change between versions. If that makes you nervous (fair), pin to a tag: `npx skills add 'kodingadventure/skeleton-skills#vX.Y.Z' ...`, replacing `vX.Y.Z` with a tag from [the list of tags](https://github.com/kodingadventure/skeleton-skills/tags).

## Contributing

Found a bug? Something confusing? Tell me in [GitHub Issues](https://github.com/kodingadventure/skeleton-skills/issues). Want to send a fix? Open an issue before a pull request, as explained in [CONTRIBUTING.md](./CONTRIBUTING.md#pull-requests). To work on the skills themselves, see [CONTRIBUTING.md](./CONTRIBUTING.md).

## Why this exists

I'm forgetful. Very. "Why did I decide this three weeks ago, and who approved it? Oh. Me." forgetful.

I started using [Matt Pocock's skills](https://github.com/mattpocock/skills) to manage my projects, and I learned a lot from them, especially about project documentation. Then I started bending them to fit how I actually work, and skeleton-skills is what came out.

The trick is that I don't have to remember. Each piece of work lives in its own workspace, with the decisions and the next step written down, so I can focus on one thing and safely forget the rest. A pile of unfinished work stops being scary when every pile knows where it left off, and `/whatnext` tells me what to do when I don't. I use it every day: grouping tasks into workspaces, writing plans that are easy to track and follow, and writing progress reports.

These skills lived in a private repo for a long time. I'm opening them up in case your brain leaks the same way mine does.

Thank you, Matt Pocock!

## Credits

- [Matt Pocock](https://github.com/mattpocock/skills) (MIT) — the suite above is a dependency, not copied.

## License

[MIT](./LICENSE)
