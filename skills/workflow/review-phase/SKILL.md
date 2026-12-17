---
name: review-phase
description: >
  Reviews one staged, uncommitted phase before it's committed — the guardian step after
  execute-plan hands off under a `Review: guardian` plan. Re-runs the phase's own verification
  itself, checks the executor's report against the repo, fixes what's wrong, then prepares the
  commit. Use when the user says "review this phase", "guardian review", or wants an executor's
  work checked before it's committed. Do not use for a full code review (use /code-review
  if installed), for re-planning, or to widen a phase beyond what the plan specified.
---

# Review Phase

The guardian: reviews one staged, uncommitted phase, fixes what's wrong, then prepares the commit,
which runs under the repo's own commit rules. Its whole economy rests on one property — **the reviewer never explores.** The
executor already paid for reading the codebase; this skill works from the diff, the phase file,
and verification it runs itself.

## The rhythm

1. **Read the phase spec** — the phase file `execute-plan` just handed off, including its Manual
   Test Checkpoints and `Suggested commit:` line.
2. **Read the diff.** `git status` / `git diff --staged` across every repo named in the plan's
   `**Repo:**` line (or its `## Environment` table, for a plan that touches 2+ repos) — batch the calls into one message, not one round trip per repo.
3. **Re-run the phase's own verification yourself.** Never accept the executor's report as given —
   running the check again is usually cheaper than reading the code that implements it, and it's
   strictly more conclusive: a report can be wrong about what it ran, a fresh run can't.

   **Choose the route before you run any gate, and say it in one line:**
   `Gates: sub-agent — <the suite, build or drive>` or `Gates: in session — <reason>`. Delegate
   only when your harness can start a sub-agent with its own context, the `verify` skill is installed, and at least one gate
   the diff hits is a test suite, a build, or a drive of the surface. A diff whose gates are only
   formatter or syntax checks (`prettier --check`, `node --check`, `py_compile`, parsing JSON)
   stays in the session, as does any review without a sub-agent or without `verify`: run the
   gates as the rest of this step says.

   On the sub-agent route, start a `verify` sub-agent (Claude Code: Sonnet, medium effort; the
   verdict is yours, not its). Its brief holds: the repo path, "the staged diff"
   (`git diff --cached`), a log path in the temp directory, and the test scope the repo's verify
   config names for a review. It runs the "Run by a guardian" section of `verify`, which defines
   the log format. Then decide from the log, not from its report:

   - run `grep -n '^\$ \|^exit:' <log>` yourself;
   - every gate row the diff hits must appear with `exit: 0`, or its failure must already be in
     the baseline;
   - a gate with no block is a gate you run yourself;
   - read each failing block in full before you call it a defect;
   - read the `## Surface` block for the behaviour check (see "A green gate is not a working
     feature" below).

   The gates come from one source, in the same order as `execute-plan`: the `verify` skill when
   it is installed; otherwise `docs/agents/verify.md`; otherwise the plan header's `Verify:` line;
   with none of these, report `no gate`. Run a slow test suite at the scope the repo's verify
   config (`docs/agents/verify.md`) names for a review — usually the focused part the diff reaches, not the whole suite. The full suite
   runs only where that config says (e.g. the plan's last phase of that stack, or a diff into
   shared infrastructure); then report any failure outside the focused part with its cause line.
   With no such config, run the phase's own verification as written.

4. **Probe the failure mode the phase's `Prone to:` line names** — even when nothing in the diff
   looks wrong. A mode that's already bitten this repo is the first place to look, not the last.
   The names resolve against the repo's `docs/agents/failure-modes.md`; `references/failure-modes.md`
   here is its format, plus four generic modes worth probing when the repo has no file of its own.
   No file yet? Copy the Starter set from this skill's `references/failure-modes.md` into
   `docs/agents/failure-modes.md` when the first defect gets through review.
5. **Check each factual claim in the executor's report against the repo itself** — especially a
   claim that something is absent, unavailable, or already correct. Those are exactly the claims
   nobody double-checks. For example, a report that says "staged" when nothing is staged.
6. **Fix what's wrong.** Prefer fixing the source over patching a generated copy — a fix that lands
   in generated output disappears the next time the generator runs.
7. **Prove any new guard discriminates.** Break the thing it's supposed to catch, confirm the guard
   actually fails, then restore. A guard that has only ever been seen passing hasn't been tested —
   it's been observed, which is a different claim. Run each break against the focused test scope
   only — one probe per break, restoring the file each time — so a handful of probes costs less
   than one full-suite run.
8. **Prepare the commit.** Split commits when the repo asks for it (for example fix and test separately); one commit per repo. Who runs it, and when, is set
   by the repo's `CLAUDE.md` / `AGENTS.md`, never by this skill. Where they let the agent commit,
   commit. Where they ask for confirmation, ask, then commit. Where they reserve it for the user,
   or say nothing, print the commands for the user to run.
9. **Record what was found in the phase file** — including anywhere the plan itself was wrong.
10. **Close the phase in the workspace** — when the plan lives in a feature workspace (`CONTEXT.md`,
    `TRACKER.md` and `WHATNEXT.md` two levels above the plan folder; else skip, and report
    `Workspace: n/a`). Under guardian the review is the moment a phase actually finishes, and the
    executor stopped at `in-progress` / "waiting for review" on purpose, so this bookkeeping is
    the reviewer's. A commit still pending changes nothing here: the workspace is git-ignored and
    never waits on one. Reading and editing these files is part of the rhythm, not exploration.

    If an ADR is due (below) and the `domain-modeling` skill is not installed, stop before
    changing anything: say that `domain-modeling` (from `mattpocock/skills`) is missing, and "see
    this repo's README for the pinned install command". Do not write an ADR format yourself.

    Update the workspace as its `TRACKER.md` `## How this tracker works` says, plus `WHATNEXT.md`
    and the workspace's `INDEX.md` row. What differs from the executor's pass (the `execute-plan` skill):
    - **Status.** The phase's work item (the plan's Phase Index `Tracker` column, else its Notes)
      → `done` when the review passed and this phase was the item's last one. It stays
      `in-progress` while a defect is unfixed or another phase of the item is still open.
    - **Action Log.** The executor's row for this phase: still unticked → rewrite it in place
      with the outcome (reviewed and finished, plus what the review fixed, in plain words for the
      report's audience); already ticked → add a new row instead.
    - **`WHATNEXT.md`.** Rewrite State now (phase reviewed, the commit made or its commands handed to the user)
      and Next steps: the review step leaves, and what follows the phase becomes step 1.
    - **ADR candidates.** A decision tagged `ADR: candidate` in `CONTEXT.md` whose reasoning this
      phase's code now embodies becomes an ADR now, written with the `domain-modeling` skill, with
      its tag replaced by the ADR id and the terms the phase coined added to the glossary; under guardian this is the reviewer's, like the `done`
      status, and the ADR is a repo file to stage with the phase.

    Done when: the item's status, the Action Log row and `WHATNEXT.md` all reflect the review, no
    `ADR: candidate` this phase settled is left without its ADR, and `grep -c '^| \[x\]' TRACKER.md`
    prints the same number as before you edited it.

Steps 3–5 and 7 are where defects actually surface — running things and checking claims, not
reading prose. Steps 1–2 alone catch none of them: a review that only reads the diff reproduces
the executor's own blind spots, because the diff is exactly what the executor already looked at.

## Four rules

- **Never re-derive.** No codebase exploration beyond what the rhythm above already calls for. If a
  diff is unreadable without context the report should have carried, that's not a gap to go fill —
  it's a finding about the report.
- **Raw output.** When a check decides something, run it through a tool whose output isn't
  summarized by a shell wrapper before reading it. A confidently wrong "identical" or "0" is worse
  than no check at all — it looks like verification and isn't one.
- **A green gate is not a working feature.** `typecheck`/`lint`/`test` passing says the code
  compiles, nothing more. Step 3's re-run has to exercise the behavior itself, not just the gates
  around it.
- **A finding is a claim too.** Check it against the repo before writing it down, the same way
  step 5 checks the executor's claims — for example, a "stale cross-reference" that turns out to
  point at exactly the section it names. The reviewer isn't exempt from the rule it enforces.

## What this is not

Not a full code review — that's `/code-review` (if installed), and covers standards and spec compliance across a
whole branch. Not a re-planning session — a phase that's wrong gets a `> Plan correction`, not a
redesign. And not permission to widen the phase's scope: fix what the phase touched, note anything
else as follow-up, and stop there.

## Report template

Write this into the phase file as its `## Review` section:

```markdown
## Review

<One sentence: what was re-run, by the reviewer, and the verdict — "Clean — no fixes needed" or
"N defects found", plus how they surfaced (re-running verification, probing `Prone to:`, checking a
claim against the repo).>

<If defects were found, one bullet each:>

- **<Short bold label>.** <One line: what was wrong, and why it matters.>

<If the plan itself was wrong:>
> Plan correction — <what the plan said> / <what is true>

<Anything investigated and ruled out is worth one line, so the next reviewer doesn't recheck it.>
```

Keep `## Review` short: the verdict sentence, one line per defect, and at most one line for what was ruled out. It is read again by every later reviewer; do not retell the diff.

Then, in chat — never written into the phase file:

```
**Workspace:** <`TRACKER.md` <ID> → <status>, Action Log row updated, `WHATNEXT.md` rewritten | n/a>

**Commit:**
`git commit -m "<type>(phase-<NN>): <subject>"`
```

One fenced command per commit, in the order they should run (fix before test), or the hash when the repo's rules had you commit. If nothing needed
fixing, the executor's own `Suggested commit:` line is still the message — reviewing doesn't invent
a new one.
