# Failure modes

Repo-specific catalog `to-plan` reads to fill each phase's `Prone to:` line, and `review-phase`
reads to know what to probe. See `skills/workflow/review-phase/references/failure-modes.md` for
the format this file follows and when to add an entry.

## skill-in-one-place-only

**Shows up as:** a skill installs or lists incorrectly because only some of its required locations
were updated.
**Probe:** confirm the directory, the manifest entry, and the README bullet all exist — a directory
with no manifest entry is uninstallable and nothing else catches it.

## manifest-unparseable

**Shows up as:** every skill in the repo becomes uninstallable because `marketplace.json` is
malformed.
**Probe:** `node -e "JSON.parse(...)"` against the file — the only gate.

## rule-added-enforcement-surface-untouched

**Shows up as:** a rule lands in the prose that states it while the surface that enforces it keeps
the old shape, so verification that only reads the new prose passes.
**Probe:** name the surface the rule governs (a template, a report form, a registration list) and
check the rule reached *it*, not just its description.

## rename-sweep-reads-empty-as-clean

**Shows up as:** a repo-wide rename is declared finished while references remain, because the
sweep's pattern could not match them. A grep for `CONTEXT(-MAP)?\.md` misses prose like "CONTEXT
files", and `git grep -E` with `\b` returns nothing, with no error, on macOS.
**Probe:** search the bare word, case-sensitive, and leave out `\b`. Before trusting an empty
result, confirm the same command finds a term known to be present.

## citation-drifted-in-batch

**Shows up as:** a `file:line` reference written by one phase is confidently wrong by the time
anyone reads it, because a sibling phase in the same batch inserted lines above it.
**Probe:** re-resolve every `file:line` in the diff, or cite files only.

## changeset-missing

**Shows up as:** a change under `skills/` or `plugins/` lands without a changeset, so the next
version PR and `CHANGELOG.md` leave it out.
**Probe:** `git diff --cached --name-only` lists a path under `skills/` or `plugins/` but no new
file in `.changeset/`.

## skill-names-a-skill-it-cannot-assume

**Shows up as:** a skill's rule says "use `<other-skill>` if installed", and the model names that
skill in its answer even when it is not installed (or does not fit), only to say it is missing.
The same happens with `Invoke: none`.
**Probe:** read the rule for a named skill that the rule's own condition can exclude; the
suggestion should come from what is installed, and leave the line out when nothing fits. Test with
the named skill absent, not only present.

## language-rule-covers-one-channel

**Shows up as:** a skill that must answer in the workspace language replies in English, because
the rule is a clause in one step while the repo's "English only" rule is read as covering the
conversation too.
**Probe:** the rule must name every channel (summary, replies, questions including option boxes,
status lines), say what language applies before the workspace file is read, and say that the
repo's English rule is only for what is committed.

## close-step-read-as-reply-format

**Shows up as:** a skill that runs over many replies (a discussion, a resumed workspace) ends
every reply with its continue line, often telling the user to type the slash command of the skill
that is already running. The close step never said which reply it belongs to, so it is read as
the format of every reply.
**Probe:** every close or report step names the one reply it applies to, and says later replies
do not repeat it. A continue line never names the skill that is running in the same conversation;
it names another skill, or the running one only for a new session.

## stop-check-buried-in-a-read-step

**Shows up as:** a skill's "stop before doing anything" check is skipped at run time because it was
appended as one more sentence to a step whose job is reading or locating something; the agent
finishes that step's main job and moves on. The check fires later, if at all, after the work it
should have prevented.
**Probe:** a stop check gets its own numbered step with a command to run and a `Done when` line
that names it; read the step list alone and confirm the check is visible there.

## decision-after-the-reads-it-governs

**Shows up as:** a step that should decide how to do the work (delegate or not, which mode) sits
after the step's own reading list, so the agent does the reads first and reaches the decision once
the work it governs is done. In one test, `to-plan` read nine skill files itself because the
delegation rule came after its per-repo reading list. In another, `update-wiki` asked for a count
that only the diff could give, so the agent opened the diff and every wiki page in one command and
decided afterwards; a sentence forbidding that changed nothing, moving the decision did.
**Probe:** the decision rests only on counts a listing gives (`git diff --stat`, `ls`, `git grep -l`),
comes right after its inputs are known and before the first file is read,
and the skill makes the agent announce it in one line (`Exploration: …`); re-run the scenario and
check that the line precedes the first read.

## delegation-waits-for-permission

**Shows up as:** a step hands work to a sub-agent above a threshold, the threshold is met, and the
agent still does the work itself because "the user did not ask for a sub-agent". A harness can tell
its agent to start sub-agents only when the user asks, and the skill's "when" reads as weaker than
that. A threshold written without its counts fails the same way: the agent calls the work small.
**Probe:** the step says that running the skill asks for the sub-agent, and its announcement line
holds the counts (`Search: sub-agent — 4 code units, 7 flow pages`). Run the scenario with
`--output-format stream-json` and count the Agent calls in the log; the skill's report is not proof.

## rule-restated-shorter-elsewhere

**Shows up as:** a skill writes one list or rule twice, in full in a template and shortened in its
`SKILL.md`, or states a rule and then breaks it in its own example. The agent copies the short
version or the example, so the output loses exactly what the full rule named (a plan's docs-phase
review check dropped file paths, UI text and links; a glossary entry got a code pointer because
an example had one).
**Probe:** grep the rule's key terms across the skill and its references. Keep one full copy, have
the other places point to it ("copy word for word"), and check that every example obeys the rule.

## rule-only-in-principles

**Shows up as:** a rule that lives only in a principles or checklist section is ignored by the
step that produces the output, most often when the rule is an abstract word ("no behaviour").
The agent's own report even claims the rule was followed. In one re-test, a glossary entry read
"…which moves it to the refunded status" under a vocabulary-only rule.
**Probe:** the step that writes the output names the rule as a concrete test, with one wrong and
one right example. Re-run the scenario that failed, and check the file, not the skill's report.

## repo-change-with-no-owner

**Shows up as:** a skill writes a repo file as a side effect (a `Workspace root:` line in
`CLAUDE.md`) and calls it "a repo change to commit" or "list it among the files you wrote",
but no step commits it. Every later skill stages only its own paths, so the change stays
uncommitted until the work ships, and `wrap-up` reports it as "left alone".
**Probe:** grep the skill for "repo change" and "list it". Each hit names who commits the
change and when, under the repo's rules, and the last skill of the flow catches a leftover.

## unhandled-state-reported-as-expected

**Shows up as:** a step lists the normal case and one skip case, and its `Done when` names the
normal end state. In a state the step does not cover (a repo with no remote), the agent
reports the normal end state anyway ("level with the remote") and may act on a check that is
trivially true there ("the branch is gone from the remote").
**Probe:** for each git or environment command a step runs, ask what it does with no remote,
no branch, or no network. Each such state gets its own line and its own report wording, and
`Done when` allows for it.

## literal-text-inside-placeholder

**Shows up as:** a template wraps text that must be copied word for word inside a `<…>`
placeholder (`<When the root has its own git repository: …rule…>`). The agent treats the
placeholder as something to fill: it rewrites the text, often to match the repo's own wording
for the same rule, and drops a condition. A "copied word for word" in the `SKILL.md` does not
stop it, and a step that translates the template into the workspace language rewrites it too.
**Probe:** keep the placeholder to the instruction alone ("keep the next two lines word for word,
in English; otherwise delete them and this line") and put the literal text on its own lines
outside `<…>`. List those lines in the step's "keep literal" set, then `grep -F` the generated file
for the exact sentence.

## location-changed-copies-left

**Shows up as:** a skill changes where a file lives (or the rule that locates it) while a group
README or guide page keeps the old location, and files already written there stay put. Readers
follow whichever copy they meet first, and the skill no longer finds the existing file (`msg`
moved `TEAM.md` next to `INDEX.md`; the group README still said `.scratch/TEAM.md`).
**Probe:** `git grep` the file name across `skills/`, `docs/` and `README.md`, and check every hit
names the new location. Name what has to move for users already on the old one.

## trigger-without-condition

**Shows up as:** a skill's description lists only what the user says ("stop for today"), not the state that makes the skill needed. Any closing offer ("continue or stop?") then pulls the agent to that skill even when it has nothing to do: after `guard-plan` had already rewritten `WHATNEXT.md` and `TRACKER.md`, the agent still offered `/pause-here`. An "if installed" route behaves the same way when the target skill is hidden from the agent's skill list: `guard-plan` never printed `/resume-here <slug>` until the workspace skills kept `disable-model-invocation: false` (ADR 0018).
**Probe:** the description names the state as one leading word (the files are *behind*), and every skill that stops a session says what its last report names instead. Write it as the condition to meet, not as a "Not for" clause: a ban names the skill and makes it more likely.

## frontmatter-only-claude-code-reads

**Shows up as:** a `SKILL.md` frontmatter value Claude Code accepts but the `skills` CLI's YAML parser rejects, most often a plain (unquoted) `description` with `: ` inside it. The skill still loads in this repo's own sessions, so nothing looks wrong, while every user's `skills update` reports "Failed to update <skill>" and `skills add` finds "No valid skills" (`pause-here` shipped this way in v0.5.0 and v0.6.0).
**Probe:** `npm run check-frontmatter` (CI runs it on every pull request). Reword the value — an em dash in place of `: ` — or quote it.
