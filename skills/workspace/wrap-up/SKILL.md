---
name: wrap-up
description: Run only when the user asks for it by name. Close a finished feature workspace in two visits — before the merge it writes the ADRs still owed and moves durable findings and vocabulary into the repo on the feature branch; after the merge it sends the final report when the workspace has a report audience, updates the workspace index, and hands the folder to the user to delete.
argument-hint: "<workspace>"
disable-model-invocation: false
---

# Wrap Up

The last stage of a **workspace** (a feature folder set up by `kickoff`, `.scratch/workspaces/<slug>/` unless the repo's `CLAUDE.md` / `AGENTS.md` names another root). The folder is deleted after this, so anything still only in it is about to be lost: this skill is the sweep that moves what must survive into the committed repo.

It is a sweep, not the main transfer. Decisions become ADRs as the code that embodies them lands (`execute-plan` Step C / `review-phase`), and a feature plan's docs phase documents shipped behaviour as it ships. What reaches this skill is the remainder.

It runs in two visits with the same command. **Before the merge**, on the feature branch, it commits the repo notes so that they land in the same pull request as the work. **After the merge**, it closes the workspace. Work that is already merged with no first visit gets everything at once.

## Resolving the workspace

The same order in every workspace skill:

1. the slug or path in the argument;
2. the workspace this conversation has already been working in;
3. `INDEX.md` at the workspace root: the only row under `## Active` (no `INDEX.md` → the only `*/WHATNEXT.md` under the root);
4. still more than one → ask, listing the `## Active` rows.

Never pick between two live workspaces. Before writing anything, name the one you resolved in one line: `Workspace: <slug>`.

## Steps

### 1. Find out which visit this is

Read `WHATNEXT.md` for a `Wrap-up notes: <branch> @ <commit>` line: the first visit leaves it. Run `git remote` and `git branch --show-current`. The **feature branch** is the first of these that applies: the branch that line names, even when it was deleted since (never take the current branch in its place); the current branch, when it is not the default one; the branch `WHATNEXT.md` names under its state, when it is not the default one; the default branch.

Then settle whether the feature branch is merged. Stop at the first line that answers:

1. The feature branch is the default branch → merged (the work was done there).
2. With a remote: run `git fetch --prune`, then `gh pr view <feature branch> --json number,state,mergeCommit`. `MERGED` → merged. `OPEN` → not merged. `CLOSED` → ask the user what happened to the work, and stop until they answer.
3. `git merge-base --is-ancestor <feature branch> <default>` succeeds (with a remote, compare with `origin/<default>`; when the branch was deleted, test the commit on the `Wrap-up notes:` line instead) → merged.
4. `git for-each-ref --format='%(upstream:track)' refs/heads/<feature branch>` prints `[gone]` → merged: its remote branch was deleted. A branch that was never pushed prints nothing, and is not merged.
5. The local branch no longer exists → ask the user whether the work was merged.
6. Otherwise → not merged.

With no remote, the default branch is whichever of `main` and `master` exists; both or neither → ask. Say "no remote; nothing to pull" in the report, never that the branch is level with a remote. Not a git repository → **all at once**, with no git command and no commit; say so in the report.

| Merged? | `Wrap-up notes:` line | Visit            | Steps                                 |
| ------- | --------------------- | ---------------- | ------------------------------------- |
| no      | no                    | **before merge** | 2 to 7, then stop                     |
| no      | yes                   | **before merge** | 2 to 7, only for the later commits    |
| yes     | yes                   | **after merge**  | check the later commits, then 8 to 10 |
| yes     | no                    | **all at once**  | 2 to 6, then 8 to 10                  |

Say the visit and its evidence in one line before going on, in the workspace language: `Visit: before merge — pull request #12 is open`.

**Get on the right branch.** Before merge: the feature branch (`git switch <feature branch>` when another one is checked out). After merge and all at once: read the later commits first (below), then `git switch <default>`, `git pull --ff-only` when there is a remote, and `git branch -d <feature branch>`. When `-d` refuses (a squash merge does this), leave the branch and name it in the report; never use `-D`. When uncommitted changes block a switch, stop and name them.

**The later commits** are the ones made after the commit on the `Wrap-up notes:` line. List them with `git log --oneline --first-parent --no-merges <commit>..<feature branch>`. When the work went through a pull request, its head may hold commits the local branch lacks: run `git fetch origin pull/<number>/head` and use `FETCH_HEAD` in place of the branch. When the branch was deleted and there was no pull request, use the second parent of the merge commit, or the default branch after a fast-forward. When the commit is no longer in that history (a rebase), read every commit of the branch. None → say so and go on. Otherwise read their diff against the notes the first visit wrote:

- Before merge → run steps 3 to 6 for what these commits changed, and for any `ADR: candidate` or untagged finding added since.
- After merge → when a note is now wrong, or a new `ADR: candidate` or untagged finding appeared, fix only that with steps 3 to 6, and tell the user it needs a small pull request of its own. When every note still holds, commit nothing in the main repo.

Done when: the visit is named with its evidence, the right branch is checked out, and the later commits are checked when there is a `Wrap-up notes:` line.

### 2. Check the work is actually finished

Read `CONTEXT.md` (`## Workspace rules`, `## Decisions`, `## Findings`, `## Conventions`), `TRACKER.md` and `WHATNEXT.md`.

**Check the dependency before anything is written.** If `CONTEXT.md` holds an `ADR: candidate` or a coined term to move (steps 3 and 4) and the `domain-modeling` skill is not installed, stop here, before changing anything, with one message: the `domain-modeling` skill is missing, it comes from `mattpocock/skills`, and see this repo's README for the pinned install command. Do not write an ADR or glossary format of your own.

Every work item `done`? If not, list the items that are not and ask the user whether to wrap up anyway — a feature parked indefinitely is a legitimate reason, a feature still in progress is not. Stop until they answer.

Done when: either every item is `done`, or the user has said to continue with the open ones listed.

### 3. Write the ADRs still owed

`grep -n "ADR: candidate" CONTEXT.md`. For each hit: write the ADR with the `domain-modeling` skill (from `mattpocock/skills`), where the repo keeps them, then replace the tag with the ADR id in `CONTEXT.md`.

Each one is a decision whose reasoning now exists nowhere else. Write what was decided, the alternatives that were on the table and why they lost — the workspace's decision entry, its question file and the findings it rests on are the sources; the ADR must stand on its own once they are gone.

A candidate that turns out not to meet `domain-modeling`'s three criteria (hard to reverse · a later reader will ask why · a real trade-off) is retagged `ADR: no` with one line saying where its reasoning lives instead. Do not pad the repo with ADRs for decisions that were never trade-offs.

Done when: no `ADR: candidate` is left in `CONTEXT.md`.

### 4. Move the vocabulary and the behaviour

- **Terms** the workspace coined or sharpened (the ones in `CONTEXT.md` that a new reader of the code would not guess) → the repo's glossary, via `domain-modeling`.
- **What shipped** — a module's rules, a status transition, a route, a screen, a flow → the repo's documentation. A plan's docs phase usually did this already: check it, and write only what is missing, with the documentation skills your agent lists: `update-wiki` for flows across code units and the feature index (when the Docs Layout has a `### Wiki` table), `refine-docs` for reference docs. Neither installed → edit the doc that owns the subject.

Done when: a reader of the repo alone can find what this feature does and what its words mean.

### 5. Triage `findings/` — the step that is easy to skip

Every file in `findings/` is about to be deleted. Each one is exactly one of:

- **Repo knowledge** — a tool, platform, device or environment gotcha that will bite the next feature too (not just this one). Move its content to the repo document that owns that subject, and mark the entry in `CONTEXT.md` `## Findings` as `repo: <path>`. Trim it on the way: the repo wants the rule and the evidence, not the session narrative.
- **Workspace knowledge** — a test result or dead end that only mattered inside this feature. Mark it `scope: workspace`; it goes away with the folder.

Same pass, briefly: `questions/` (an answer that constrains future work is a decision — it belongs in step 3 or 4), and `logs/` (raw logs are workspace-only unless a document cites one).

Done when: every finding carries `repo: <path>` or `scope: workspace`, and every `repo:` one exists at that path.

### 6. Commit the repo side

Before merge, commit on the feature branch. All at once, or after the merge when a note needs fixing, commit on a new branch when the repo's rules send changes through a pull request, else on the default branch. Nothing to commit → say so and go on.

Verify the repo gates for what you touched (docs-only changes have nothing to gate — say so), then commit under the repo's own rules, with an explicit pathspec.

Before that commit, run `git diff HEAD -- CLAUDE.md AGENTS.md`. When a file's only change is an added `Workspace root:` or `Plan root:` line (a skill wrote it and it was never committed), add that file to this commit's pathspec and name it in the report. When the file holds other uncommitted changes, leave it alone and say in the report that the line is still uncommitted.

Never stage or commit anything under the workspace root from the main repo; a notes commit, when the repo's instructions ask for one, happens in step 7 or 9.

Done when: the ADRs, glossary, docs, moved findings and any leftover root line are committed, and the commit hash is in your report; or there was nothing to commit.

### 7. Before the merge, stop here

Only for the before-merge visit; the other visits go to step 8.

- In `WHATNEXT.md`, put this line under its state, in English whatever the workspace language, replacing an older one: `Wrap-up notes: <feature branch> @ <commit>`. The commit is the branch's last commit after step 6. When the user has yet to make the notes commit themselves, use the last commit there is.
- Rewrite its next steps: 1. the user merges the work (push and pull request first when there is a remote; with no remote, a local merge into the default branch); 2. `/wrap-up <slug>` again, to close the workspace.
- In the root `INDEX.md`, keep the row under `## Active`: today's date, waiting on the user to merge.
- Commit these notes only as the "Never stage anything under the workspace root" bullet of step 9 allows.

Then report: the ADRs, docs, terms and findings moved, the commit, the notes commit hash (or "notes not committed" and why), and the two next steps. Say that commits added to the branch from here on are checked by the next run. Never push, open a pull request or merge unless the repo's rules or the user allow it. Do not write the final report, move the index row or name the folder for deletion: those wait for the merge.

Done when: the `Wrap-up notes:` line is in `WHATNEXT.md`, and the user knows to merge and run this skill again.

### 8. Final report

`Audience: none` on `TRACKER.md` `## Report rules` → skip this step: no final report is written, and say so in step 10. Otherwise write it in the language of the `Language:` line.

`/tracker report` → the user sends it → `/tracker sent <date> <N>%`. The progress number should land at 100% once every item is `done` and reported; if it does not, say which item's weight is missing rather than adjusting the arithmetic.

Done when: the final report is sent and ticked, or the user has said they will send it later, or `Audience: none` made the step moot.

### 9. Close the index and hand over the folder

- If the workspace has a `github.md`, offer (do not run) a closing comment on its issue with the `github-send-update` skill, when that skill is installed, and check the issue is closed: `gh issue view <url> --json state`. Report the state; closing the issue is the user's call.
- Move the workspace's row from `## Active` to `## Shipped` in the root `INDEX.md`: the slug, today's date, and **where the knowledge landed** (the pull request number or merge commit, ADR ids, doc paths, glossary terms). That row outlives the folder and is the only pointer from the feature's name to its reasoning.
- Rewrite `WHATNEXT.md` one last time: state that the wrap-up is done, and that the only step left is the user deleting the folder.
- Never stage anything under the workspace root from the main repo. When the root, or a folder above it, has its own git repository, run git there only when the repo's instructions (`CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`) say to commit the workspace notes: then commit in that repository only the files this run wrote, with explicit paths and a short message, leave out every change this run did not make, and name those in your report. Without such an instruction, run no git there.
- Tell the user the exact path to delete, and that you are not deleting it. When the root has its own git repository, note that its history keeps these notes recoverable after the folder is gone.

Done when: the index shows the feature shipped, and the user has been told exactly what to delete.

### 10. Report

After merge and all at once only (the before-merge visit reported in step 7). In the workspace language: the ADRs written, the docs and glossary terms updated, the findings moved (and to where), the commit, the notes commit hash (or "notes not committed" and why), the report status (or that no report was due), and the deletion line for the user.
