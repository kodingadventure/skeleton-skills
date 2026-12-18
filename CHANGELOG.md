# skeleton-skills

## 0.8.0

### Minor Changes

- [#51](https://github.com/kodingadventure/skeleton-skills/pull/51) [`8d124c3`](https://github.com/kodingadventure/skeleton-skills/commit/8d124c39b5ffe20fda527f743b5f7eed144a82e3) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan`: a long guardian session now stops at a safe point, before the next phase or before a repeated checkpoint test, once it has guarded two phases or repeated a test round. It gives one command, `/guard-plan <plan>`, and a new session picks up at the same place, including a test that still has to be repeated. Answer "go on" to stay in the session, or ask for the whole plan in one run.

- [#51](https://github.com/kodingadventure/skeleton-skills/pull/51) [`5bb9325`](https://github.com/kodingadventure/skeleton-skills/commit/5bb93257ef4e4453afcdd8ffce559aadfd0f0d00) Thanks [@budiadiono](https://github.com/budiadiono)! - `refine-docs`: when a large repo (more than 30 Markdown files) has no Docs Layout yet, a sub-agent now maps its documents, and your session checks the map and writes the draft for you to correct. Documents are recognised by their content, not only their file name. Without sub-agents it explores in your session.

- [#51](https://github.com/kodingadventure/skeleton-skills/pull/51) [`48c0baa`](https://github.com/kodingadventure/skeleton-skills/commit/48c0baa9e98a393a1ce7cd8f49e8ce9cbe5bc923) Thanks [@budiadiono](https://github.com/budiadiono)! - `update-wiki`: for a change that touches three or more code units, in a wiki of six or more flow pages, the search for wiki pages and tests now runs in a sub-agent, so your session stays focused on the code and the writing. It opens every page and test the sub-agent names before relying on it. Without sub-agents it searches in your session as before.

- [#51](https://github.com/kodingadventure/skeleton-skills/pull/51) [`b65a2d9`](https://github.com/kodingadventure/skeleton-skills/commit/b65a2d9e4d8a0b3ecce7ec90f202faa6f6f65194) Thanks [@budiadiono](https://github.com/budiadiono)! - `what-you-did`: when you ask it to explain a part that more than five other files use, the search for callers now runs in a sub-agent, including callers that use an alias or a re-export. Your session reads every caller it shows and does the explaining. Without sub-agents it searches in your session.

- [#49](https://github.com/kodingadventure/skeleton-skills/pull/49) [`c64f92e`](https://github.com/kodingadventure/skeleton-skills/commit/c64f92e7582399c1630203bdc48543c77fb16cc9) Thanks [@budiadiono](https://github.com/budiadiono)! - `wrap-up`: run it before the merge and its ADRs, glossary terms and moved findings are committed on the feature branch, so they land in the same pull request as the work; run it again after the merge to move the workspace to `## Shipped` and hand over the folder. The second run checks commits added in between. Work that is already merged is still closed in one run. `pause-here` and `whatnext` now point to `wrap-up` before the merge.

## 0.7.0

### Minor Changes

- [#47](https://github.com/kodingadventure/skeleton-skills/pull/47) [`5d4686c`](https://github.com/kodingadventure/skeleton-skills/commit/5d4686ca8edcbebdc5b6f425e6f108a25415d119) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan`: the explorer now runs on Sonnet at medium effort, and on the session's model at high effort only when the plan turns on runtime behaviour. It locates what the plan touches instead of quoting it, reports the searches it ran in a fixed seven-section report of at most 120 lines, and checks the workspace's findings and decisions instead of rediscovering them. `writing-great-plan`: the fresh-eyes check runs on Sonnet at high effort, and the docs phase's template lines stay in English in a plan written in another language.

### Patch Changes

- [#47](https://github.com/kodingadventure/skeleton-skills/pull/47) [`5075385`](https://github.com/kodingadventure/skeleton-skills/commit/5075385f8cf8ad9bd99ececb2f44f2c0c520e694) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan`: a feature workspace named in the arguments is recognised in step 1 and its decisions are read before exploring, so the explorer's brief carries the workspace's claims.

## 0.6.2

### Patch Changes

- [#43](https://github.com/kodingadventure/skeleton-skills/pull/43) [`238f03e`](https://github.com/kodingadventure/skeleton-skills/commit/238f03ededc94e79846db2938142d226e4a17b3a) Thanks [@budiadiono](https://github.com/budiadiono)! - `review-page` and `what-you-did`: the page check now rejects brackets in a flowchart label that is not wrapped in double quotes, which used to pass and then show Mermaid's syntax error on the page. `review-page` says when to quote a label, and the label line length no longer counts the wrapping quotes.

## 0.6.1

### Patch Changes

- [#40](https://github.com/kodingadventure/skeleton-skills/pull/40) [`d9c556c`](https://github.com/kodingadventure/skeleton-skills/commit/d9c556c18f9eea78947cce876f95cd6109056559) Thanks [@budiadiono](https://github.com/budiadiono)! - `pause-here`: installs and updates again with the `skills` CLI. Its description had a `: ` that the CLI's YAML parser rejects, so `skills update` reported "Failed to update pause-here" and kept the old copy.

## 0.6.0

### Minor Changes

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`9170732`](https://github.com/kodingadventure/skeleton-skills/commit/91707320ad5f472e0a52eafebb2ce5dac53743e5) Thanks [@budiadiono](https://github.com/budiadiono)! - `discuss` ends with one recommendation, either continue here or start a fresh session, and one command for later. When you say yes to continuing, it starts the work skill (`to-plan`, `execute-plan`, `guard-plan`) in the same session without re-reading the workspace files.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`28f2816`](https://github.com/kodingadventure/skeleton-skills/commit/28f28168d5a292f2d3b595bcc58273a764f028b1) Thanks [@budiadiono](https://github.com/budiadiono)! - `discuss` now starts its closing message by saying whether the session is safe to close. When everything is in the workspace files, it names them. When something lives only in the conversation, it names that and offers to record it before you end the session.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`8e74c4e`](https://github.com/kodingadventure/skeleton-skills/commit/8e74c4ecc396dc341d7e63db6251a9eaf920ac53) Thanks [@budiadiono](https://github.com/budiadiono)! - `writing-great-plan` (through `to-plan`) now always runs a fresh-eyes check by a sub-agent on a plan that has an L or XL phase or item, when your agent supports sub-agents. The sub-agent reads the plan with only what the executor will have. Its findings are checked against the plan and the repo before the plan changes, and the one-line report says how many were found and fixed.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`bb63b2d`](https://github.com/kodingadventure/skeleton-skills/commit/bb63b2df3b4506a2c6e073fc8c4b252ec1f90b60) Thanks [@budiadiono](https://github.com/budiadiono)! - `resume-here` (after each finished next step) and `discuss` (when it closes a topic) now suggest a fresh session when the topic is finished, the next step can start from the workspace files alone, and the session has grown long. No token count decides it. The agent only suggests: it runs `pause-here` after you agree, and never clears the session on its own.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`270787b`](https://github.com/kodingadventure/skeleton-skills/commit/270787bf0453f013a89fabdeff356306fbb2a4f5) Thanks [@budiadiono](https://github.com/budiadiono)! - `review-phase` and `guard-plan` now run a test suite, a build or a drive of the surface through a `verify` sub-agent, when your agent supports sub-agents and `verify` is installed. The sub-agent writes every gate's full output to a log. The guardian decides from the `exit:` lines of that log, so long test output stays out of its session, and a gate with no block in the log counts as not run. A diff with only formatter or syntax gates still runs in the session. `verify` gets a "run by a guardian" mode that defines the log.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`51c8108`](https://github.com/kodingadventure/skeleton-skills/commit/51c8108454a0c5dca28b3d5cd9b663281baac0bf) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan`, `pause-here` and `kickoff` give exactly one command for the next session: the one the next step names (such as `/discuss <slug> <topic>`), else `/resume-here <slug>`.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`d1e7563`](https://github.com/kodingadventure/skeleton-skills/commit/d1e756367d0f5ae37213488e7b11d7251d713d21) Thanks [@budiadiono](https://github.com/budiadiono)! - `resume-here` catches up on work done since the last session without handing its close to `pause-here`, ends with whether the session is safe to close and one recommendation, and offers to start a step that names another skill instead of asking you to type it.

- [#36](https://github.com/kodingadventure/skeleton-skills/pull/36) [`b254d33`](https://github.com/kodingadventure/skeleton-skills/commit/b254d335bac525475cd83c4c7233bb752bd6e506) Thanks [@budiadiono](https://github.com/budiadiono)! - `review-page`'s page check accepts sequence, state, ER and git diagrams, rejects other diagram types, and catches the sequence-diagram traps that break a diagram or silently cut its text (`;`, `#`, an opaque highlight). Flowchart size limits only warn now, and allow more: up to 6 nodes left to right, 5 branches from one node and 3 subgraphs.

- [#36](https://github.com/kodingadventure/skeleton-skills/pull/36) [`6ed97ad`](https://github.com/kodingadventure/skeleton-skills/commit/6ed97ad8d7b4c5d7bc7ee73d5bdf3de7c404ad11) Thanks [@budiadiono](https://github.com/budiadiono)! - `review-page` picks the diagram type that fits the question: sequence diagrams for who does what between parties, state diagrams for status cycles, ER diagrams for data and vertical git graphs for branches; flowcharts stay the default. `what-you-did` draws who calls whom as a sequence diagram.

- [#36](https://github.com/kodingadventure/skeleton-skills/pull/36) [`defe9ab`](https://github.com/kodingadventure/skeleton-skills/commit/defe9ab6963e7d35802c9fdeb8a765ae4a4bcee9) Thanks [@budiadiono](https://github.com/budiadiono)! - `review-page` keeps wide diagrams readable: a diagram whose text would shrink below 8px shows at its real size and scrolls sideways, and every diagram has an Enlarge button that opens it full screen with zoom.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`51a1139`](https://github.com/kodingadventure/skeleton-skills/commit/51a1139026000eae714c791ce63ba8d805023771) Thanks [@budiadiono](https://github.com/budiadiono)! - `so-far` ends with one recommendation, either continue here or start a fresh session. When you say yes to continuing, it starts the next step's skill in the same session without re-reading the workspace. Its recap page shows one command, for a new session.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`c98260f`](https://github.com/kodingadventure/skeleton-skills/commit/c98260f1f6d088bb53454e3f1161e8a7cbe61772) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan` hands a large codebase exploration (two or more repos, or more than five files to open) to one sub-agent per repo when your agent supports it. It re-checks every fact it copies into the plan, and explores in the session as before otherwise.

- [#36](https://github.com/kodingadventure/skeleton-skills/pull/36) [`4b2ed4b`](https://github.com/kodingadventure/skeleton-skills/commit/4b2ed4bc7c2591ff9285363516d951b03cbeefca) Thanks [@budiadiono](https://github.com/budiadiono)! - `what-you-did` pages keep wide diagrams readable like `review-page` pages: a diagram whose text would shrink below 8px scrolls sideways at its real size, every diagram has an Enlarge button, and the page check accepts sequence, state, ER and git diagrams.

### Patch Changes

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`99d1a73`](https://github.com/kodingadventure/skeleton-skills/commit/99d1a737058a615c7ad12f2f2ce3cd53da49bc43) Thanks [@budiadiono](https://github.com/budiadiono)! - `resume-here` and `discuss` open their close with the safe-to-close line, before any summary of what was done.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`c8391cb`](https://github.com/kodingadventure/skeleton-skills/commit/c8391cb8088994329d4cb0715f8f556b64f6dfdd) Thanks [@budiadiono](https://github.com/budiadiono)! - `resume-here` and `discuss` now say plainly when they suggest a fresh session, and why (which signals hold), so the suggestion can no longer be mistaken for the usual "pick this up later" line.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`1cbef55`](https://github.com/kodingadventure/skeleton-skills/commit/1cbef55ffae8f55b5ab3c2598d5a56b797b5bcb6) Thanks [@budiadiono](https://github.com/budiadiono)! - `resume-here` also checks whether to suggest a fresh session right after it brings the workspace notes up to date with work done since the last session, not only after a finished next step.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`fb8fc63`](https://github.com/kodingadventure/skeleton-skills/commit/fb8fc63c6466a62465ac51b9e1f12cff3ed4ce09) Thanks [@budiadiono](https://github.com/budiadiono)! - `spin-off` ends a hand-off to an existing workspace with one command for the next session, the one its next step names, instead of a choice of two.

- [#38](https://github.com/kodingadventure/skeleton-skills/pull/38) [`6780868`](https://github.com/kodingadventure/skeleton-skills/commit/67808685832a300109da2f5382434c2173f5fc33) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan` now decides whether a sub-agent explores the codebase before it opens any file, and says which way in one line (`Exploration: sub-agent — …` or `Exploration: in session — …`). A request that names more than five files, modules or skills counts as a large exploration.

## 0.5.0

### Minor Changes

- [#32](https://github.com/kodingadventure/skeleton-skills/pull/32) [`b063639`](https://github.com/kodingadventure/skeleton-skills/commit/b0636393efe828cbfd0a169415d2c10e66773311) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan` and `writing-great-plan`: every manual test checkpoint now says who runs it, an agent (`Runner: guardian`) or you (`Runner: human`). The plan writer marks a checkpoint for the agent only when your `docs/agents/verify.md` runtime policy lets the agent drive every surface it needs; you can change the mark when you review the plan.

- [#32](https://github.com/kodingadventure/skeleton-skills/pull/32) [`b063639`](https://github.com/kodingadventure/skeleton-skills/commit/b0636393efe828cbfd0a169415d2c10e66773311) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan`: a manual test checkpoint marked `Runner: guardian` is now run by a companion sub-agent without stopping the run, re-run after each fix, and listed in the report with its result file so you can spot-check it. When the agent cannot drive a scenario, that scenario is handed to you like any manual test. The guardian may adjust how a scenario is run to match the code, never what it expects.

- [#32](https://github.com/kodingadventure/skeleton-skills/pull/32) [`b063639`](https://github.com/kodingadventure/skeleton-skills/commit/b0636393efe828cbfd0a169415d2c10e66773311) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan` no longer asks how to commit and whether to continue: it reads your repo's commit rules, commits each phase and goes on, asks before each commit when your rules ask for confirmation or are unclear, and stages the phase and waits for you when your rules forbid agent commits.

- [#32](https://github.com/kodingadventure/skeleton-skills/pull/32) [`b063639`](https://github.com/kodingadventure/skeleton-skills/commit/b0636393efe828cbfd0a169415d2c10e66773311) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan`: at a manual test you run yourself, the guardian now writes a prompt for a separate guide session and prints one command to open it, with a suggested model and effort. The guide session walks you through the test step by step and records the result next to the plan. The guardian suggests whether to wait or stop; if it stops, `/guard-plan` in a new session reads the result and continues, without re-running the baseline when nothing was committed in between.

- [#35](https://github.com/kodingadventure/skeleton-skills/pull/35) [`5616f2f`](https://github.com/kodingadventure/skeleton-skills/commit/5616f2fee359f9033f6e00860c5b3e430cc3e27f) Thanks [@budiadiono](https://github.com/budiadiono)! - `kickoff` no longer stops without a `PRD.md`. It writes the PRD from the conversation or from the words after the slug once it knows what should change and the expected result, asks in its one question round when either is missing or when the conversation holds several ideas, and suggests `/spin-off` for an idea that already has commits.

- [#34](https://github.com/kodingadventure/skeleton-skills/pull/34) [`d5e58d1`](https://github.com/kodingadventure/skeleton-skills/commit/d5e58d1da6ea4ec162fe3a69e56577d4d6471591) Thanks [@budiadiono](https://github.com/budiadiono)! - `discuss`, `msg`, `resume-here`, `so-far`, `tracker`, `wrap-up` and the GitHub skills are now visible to the agent, so other skills can recommend them when installed (`whatnext` suggests `/wrap-up <slug>`, `guard-plan` suggests `/resume-here <slug>`); they still start only when you name them.

- [#35](https://github.com/kodingadventure/skeleton-skills/pull/35) [`2b24347`](https://github.com/kodingadventure/skeleton-skills/commit/2b2434781f4bc642299be16347fd5ef11abc6a64) Thanks [@budiadiono](https://github.com/budiadiono)! - `discuss` and `whatnext` no longer know a "seeded" workspace: every workspace is active from the start, and `whatnext` suggests `/kickoff <slug>` for an idea talked through in a session.

- [#35](https://github.com/kodingadventure/skeleton-skills/pull/35) [`9302568`](https://github.com/kodingadventure/skeleton-skills/commit/9302568d3ff5abc3534b8d73bcf7e65967d6696e) Thanks [@budiadiono](https://github.com/budiadiono)! - `spin-off` and `github-spin-off` no longer leave a half-set-up "seeded" workspace. For a new workspace they write `PRD.md` and the brief from the thread or issue only, then run `kickoff`, so the workspace is active right away.

### Patch Changes

- [#32](https://github.com/kodingadventure/skeleton-skills/pull/32) [`b063639`](https://github.com/kodingadventure/skeleton-skills/commit/b0636393efe828cbfd0a169415d2c10e66773311) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan` now always sends a companion for an agent-run manual test checkpoint, even a one-command one, so every such checkpoint leaves a result file, and reports it with the fixed `🧪 Checkpoint N — agent` line. `execute-plan` lists every manual test checkpoint for you in its phase report, including those marked `Runner: guardian`.

- [#32](https://github.com/kodingadventure/skeleton-skills/pull/32) [`b063639`](https://github.com/kodingadventure/skeleton-skills/commit/b0636393efe828cbfd0a169415d2c10e66773311) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan` now prints all the guide-session commands at once when several manual tests fall due after the same phase, reports every checkpoint (agent or human) with the same one-line format, and the guide prompt says which terminal each command runs in.

- [#35](https://github.com/kodingadventure/skeleton-skills/pull/35) [`f0a4662`](https://github.com/kodingadventure/skeleton-skills/commit/f0a4662cc47ad7f8b136ce4867034a5442743641) Thanks [@budiadiono](https://github.com/budiadiono)! - `kickoff` keeps the ideas it leaves out of a new `PRD.md` out of the file entirely, out-of-scope list included; they are named in its report only.

- [#34](https://github.com/kodingadventure/skeleton-skills/pull/34) [`d5e58d1`](https://github.com/kodingadventure/skeleton-skills/commit/d5e58d1da6ea4ec162fe3a69e56577d4d6471591) Thanks [@budiadiono](https://github.com/budiadiono)! - `pause-here` now starts only when the workspace files are behind what happened. `guard-plan` ends a stop, and the final report of a plan, in a workspace with next step 1 of `WHATNEXT.md` and the resume line, so it no longer points to `/pause-here` after it has already recorded every phase. `whatnext` no longer recommends `/pause-here` just because a work item finished.

- [#34](https://github.com/kodingadventure/skeleton-skills/pull/34) [`d5e58d1`](https://github.com/kodingadventure/skeleton-skills/commit/d5e58d1da6ea4ec162fe3a69e56577d4d6471591) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan` keeps agent checkpoint re-runs cheap: after a fix the companion re-runs only the scenarios the fix touched, once each and one at a time, and the guardian asks you before a third re-run round or when a re-run fails for a reason outside the change. `so-far`'s description now matches the other manual skills: it runs when you name it.

- [#35](https://github.com/kodingadventure/skeleton-skills/pull/35) [`7ccfe20`](https://github.com/kodingadventure/skeleton-skills/commit/7ccfe204897da37825508b17b41a66cd0a3b2b6f) Thanks [@budiadiono](https://github.com/budiadiono)! - `spin-off` (and `github-spin-off`, which uses the same step) now invokes the `kickoff` skill for a new workspace instead of filling its templates by hand, so `kickoff`'s question round and checks always run.

- [#35](https://github.com/kodingadventure/skeleton-skills/pull/35) [`d3f13dd`](https://github.com/kodingadventure/skeleton-skills/commit/d3f13ddfd22973b837fcd17ed2ae2e4455e740fe) Thanks [@budiadiono](https://github.com/budiadiono)! - `spin-off` keeps the session's other threads out of a new workspace's `PRD.md` entirely, first line and out-of-scope list included.

## 0.4.0

### Minor Changes

- [#25](https://github.com/kodingadventure/skeleton-skills/pull/25) [`52a2589`](https://github.com/kodingadventure/skeleton-skills/commit/52a25898dd127420243f8b534b089987701bcc58) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan`, `writing-great-plan` and `whatnext`: plans written outside a workspace now default to `.scratch/plans/`, next to the default workspace root `.scratch/workspaces/`, instead of `.plans/`. All your local notes now sit under `.scratch/` by default. When your workspace root is a `workspaces/` folder somewhere else (such as `_local/workspaces/`), the plan root offered is its sibling (`_local/plans/`). A repo that already has a `Plan root:` line keeps it.

### Patch Changes

- [#25](https://github.com/kodingadventure/skeleton-skills/pull/25) [`bbd431b`](https://github.com/kodingadventure/skeleton-skills/commit/bbd431b7d5a4251c9e41d74f57f2e14f6aa1bc45) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan` and other plan writers: when they ask for the plan root on a repo's first plan outside a workspace, they now refuse the workspace root itself or a folder inside it, and offer a sibling folder (such as `_local/plans/` next to `_local/workspaces/`) so all your local notes stay in one folder. The README explains what each root is for and adds a sentence you can paste to have your agent set the skills up.

## 0.3.0

### Minor Changes

- [#8](https://github.com/kodingadventure/skeleton-skills/pull/8) [`67fdba3`](https://github.com/kodingadventure/skeleton-skills/commit/67fdba39350b78f2de4ef6ea2a077efcd13af74d) Thanks [@budiadiono](https://github.com/budiadiono)! - `update-wiki` and `refine-docs`: after a run you start yourself, they now commit their own changes when the repo's rules let the agent commit (only the files they changed), ask first when the rules say so, and otherwise print the commit command. Run from a plan's docs phase, they leave the commit to the plan runner, so a phase stays one reviewed commit.

- [#8](https://github.com/kodingadventure/skeleton-skills/pull/8) [`7344edc`](https://github.com/kodingadventure/skeleton-skills/commit/7344edc9c2d09840abcf9f68c3f4cb457ad8a2af) Thanks [@budiadiono](https://github.com/budiadiono)! - `writing-great-plan`: a feature plan that changes behaviour now ends with a docs phase, reviewed and committed like the code. It holds one item per installed documentation skill (`update-wiki` for the wiki, `refine-docs` for glossaries and reference docs); a repo without a wiki gets one only when there is something to write. Missing tests become their own phase before it. A doc sentence that one code phase makes wrong is fixed in that phase.

- [#8](https://github.com/kodingadventure/skeleton-skills/pull/8) [`7cd8b90`](https://github.com/kodingadventure/skeleton-skills/commit/7cd8b904f90267072418c8776840ae8950d9b740) Thanks [@budiadiono](https://github.com/budiadiono)! - `to-plan`: while exploring, it now finds the doc pages the plan will touch, so a feature plan that changes behaviour ends with a docs phase naming those pages, and a doc sentence one phase makes wrong is fixed in that phase.

- [#17](https://github.com/kodingadventure/skeleton-skills/pull/17) [`6cc1153`](https://github.com/kodingadventure/skeleton-skills/commit/6cc11531038ab112d4608b844b7b38e2e0c1b95d) Thanks [@budiadiono](https://github.com/budiadiono)! - Workspace skills (`kickoff`, `discuss`, `pause-here`, `spin-off`, `wrap-up`): when your workspace root sits in its own git repository and your repo's instructions (`CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`) say to commit the workspace notes, they now commit the files they wrote in that repository and name the commit in their report. Without such an instruction nothing changes. The guide's FAQ shows a rule you can copy.

- [#11](https://github.com/kodingadventure/skeleton-skills/pull/11) [`d4b369b`](https://github.com/kodingadventure/skeleton-skills/commit/d4b369b68fe2a5a2c958b7c4c5794c13140568c4) Thanks [@budiadiono](https://github.com/budiadiono)! - `wrap-up`: a new first step switches to the default branch and pulls the merged work before anything is written, and stops when the pull request is still open. `pause-here`: when a finished workspace's work is still in an open pull request, the next steps are now merge, then switch to the default branch and pull, then `/wrap-up`.

### Patch Changes

- [#6](https://github.com/kodingadventure/skeleton-skills/pull/6) [`71d47c9`](https://github.com/kodingadventure/skeleton-skills/commit/71d47c9bd9f7f5f4eb828473988a99e4077e148c) Thanks [@budiadiono](https://github.com/budiadiono)! - `discuss`: the close now comes once, in the reply that records what the discussion settled (or when you say you are stopping). It offers the next topic directly (not when you are stopping), and names `/discuss <slug> <topic>` only as the way to pick it up in a new session.

  `so-far`, `kickoff`, `pause-here`, `spin-off`: the continue line appears once, in the skill's closing reply, and is not repeated on later replies. `whatnext`: in a conversation that already resumed or is discussing a workspace, it names that workspace's next step and never suggests the skill already running for it (`/resume-here` after a resume, `/discuss` inside a discussion).

- [#8](https://github.com/kodingadventure/skeleton-skills/pull/8) [`b8c58f4`](https://github.com/kodingadventure/skeleton-skills/commit/b8c58f4de3996932a00924d2849e8c05dd5b95ad) Thanks [@budiadiono](https://github.com/budiadiono)! - `execute-plan`: the completion report's `Docs:` line names the plan's docs phase and the documentation skills it ran, instead of always `refine-docs`. `wrap-up`: the behaviour step checks what the plan's docs phase already documented, and writes the rest with the installed documentation skills (`update-wiki`, `refine-docs`).

- [#10](https://github.com/kodingadventure/skeleton-skills/pull/10) [`9dd965d`](https://github.com/kodingadventure/skeleton-skills/commit/9dd965d7ab0a09d81b15247e69f251a93441e7c9) Thanks [@budiadiono](https://github.com/budiadiono)! - `refine-docs`: the steps that write a glossary entry now run a short test that strikes any clause about a status change, a rule or a side effect, so an entry no longer says what the term causes, only what it is.

- [#10](https://github.com/kodingadventure/skeleton-skills/pull/10) [`eea6ecd`](https://github.com/kodingadventure/skeleton-skills/commit/eea6ecde50ad6f7df5d2150e3b3c5e7ea7f26096) Thanks [@budiadiono](https://github.com/budiadiono)! - `refine-docs`: glossary entries now hold the term's definition only, with no behaviour and no code paths, and link out only to doc pages. Its own examples no longer put a code pointer or a rule in a glossary entry.

- [#8](https://github.com/kodingadventure/skeleton-skills/pull/8) [`5b4426a`](https://github.com/kodingadventure/skeleton-skills/commit/5b4426a82d09c08b9cb9cf08a92a0b4e40caa150) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan`: the check for the `domain-modeling` skill is now its own preflight step, so a plan whose workspace holds an `ADR: candidate` stops before the first phase runs instead of after it is committed. `guard-plan`, `execute-plan` and `review-phase`: the "reported rows unchanged" check now counts the tracker's table rows (`grep -c '^| \[x\]' TRACKER.md`); the old pattern always counted 0.

- [#8](https://github.com/kodingadventure/skeleton-skills/pull/8) [`c6fdf3e`](https://github.com/kodingadventure/skeleton-skills/commit/c6fdf3e75471bf0dc9eed6b4f48393b311ebd901) Thanks [@budiadiono](https://github.com/budiadiono)! - `guard-plan`: after guarding each phase, it now closes the phase in the feature workspace — the work item's status, the Action Log, `WHATNEXT.md`, the `INDEX.md` row — and writes the ADR for any `ADR: candidate` the phase settled, committed with the phase. Before, these waited until `wrap-up`.

- [#10](https://github.com/kodingadventure/skeleton-skills/pull/10) [`f0a5606`](https://github.com/kodingadventure/skeleton-skills/commit/f0a5606732c7be7bc9cc96ef91b6f31ea49cddfc) Thanks [@budiadiono](https://github.com/budiadiono)! - `writing-great-plan`: the docs phase's review check is now written once, in the plan template, and copied into the plan word for word, so a plan no longer drops file paths, UI text or links from the claims it checks against the code.

- [#17](https://github.com/kodingadventure/skeleton-skills/pull/17) [`5e48038`](https://github.com/kodingadventure/skeleton-skills/commit/5e48038e7db3bd0d7968e89dbe60508ea4eb4fe1) Thanks [@budiadiono](https://github.com/budiadiono)! - Workspace commit reminder hook: it now stays silent for a commit in another git repository, such as a separate repository that holds your workspace notes above the workspace root, including a commit run from a shell already inside that folder. Commits in your project's own repository still get the reminder.

- [#16](https://github.com/kodingadventure/skeleton-skills/pull/16) [`64d03a0`](https://github.com/kodingadventure/skeleton-skills/commit/64d03a010a2f0940fd9c4d024a1e5513c720350f) Thanks [@budiadiono](https://github.com/budiadiono)! - `writing-great-plan` (used by `to-plan`): a plan now keeps the `**Review:** guardian` line whenever your agent has the `review-phase` skill, including when the plan's `Repo` is another folder with no `.claude/skills/` of its own, such as a new project or a gitignored one. Before, `to-plan` dropped the line for those plans, so `execute-plan` committed each phase itself instead of handing it to `/review-phase`.

- [#15](https://github.com/kodingadventure/skeleton-skills/pull/15) [`8120831`](https://github.com/kodingadventure/skeleton-skills/commit/8120831ee844468c74e0503f6c7f7c55e1e6b00d) Thanks [@budiadiono](https://github.com/budiadiono)! - `kickoff`, `spin-off` and `writing-great-plan`: the `Workspace root:` or `Plan root:` line they write to `CLAUDE.md` / `AGENTS.md` is now committed right away when your repo's rules let the agent commit (otherwise they print the command), instead of being left uncommitted for the rest of the work. When the file already had other uncommitted changes, they leave the commit to you and say so.

- [#17](https://github.com/kodingadventure/skeleton-skills/pull/17) [`d06cb2d`](https://github.com/kodingadventure/skeleton-skills/commit/d06cb2d010bf2200b443f4a0ff217b3e3f8d4c09) Thanks [@budiadiono](https://github.com/budiadiono)! - `kickoff`: when the workspace root has its own git repository, the notes-commit rule is now copied into the new workspace's `CONTEXT.md` word for word, in English, instead of being rewritten to match the repo's own rule (which could drop the "only when the repo's instructions say so" condition). `discuss`: its closing reply now names the notes commit, or says the notes were not committed.

- [#15](https://github.com/kodingadventure/skeleton-skills/pull/15) [`3e9b16a`](https://github.com/kodingadventure/skeleton-skills/commit/3e9b16aea3e6048d0e4b1fe56b589a3d1433c391) Thanks [@budiadiono](https://github.com/budiadiono)! - `wrap-up`: in a repo with no remote it now says "no remote; nothing to pull" instead of claiming the branch is level with a remote, and checks locally that a feature branch is merged before switching away from it. It also commits a `Workspace root:` or `Plan root:` line a skill left uncommitted, when that line is the file's only change. `pause-here`: suggests a pull request and a pull only when the repo has a remote.

## 0.2.0

### Minor Changes

- [#3](https://github.com/kodingadventure/skeleton-skills/pull/3) [`cf95c2d`](https://github.com/kodingadventure/skeleton-skills/commit/cf95c2de4f7e77753475a9af086243b0799a50dd) Thanks [@budiadiono](https://github.com/budiadiono)! - `refine-docs`: the Docs Layout gains an optional Wiki section (flow pages, feature index, preserved behaviour) and a `Required` column in the deep-context tier. `refine-docs` routes flow content to the wiki without writing it, and takes a commit range (`HEAD~3..HEAD`); with a clean tree and no argument it asks which recent commits to document.

- [#3](https://github.com/kodingadventure/skeleton-skills/pull/3) [`85604c2`](https://github.com/kodingadventure/skeleton-skills/commit/85604c2fe849ee623b00ee36e56aec389478c23e) Thanks [@budiadiono](https://github.com/budiadiono)! - New skill `update-wiki` (workflow group, optional): writes the wiki from committed changes — flow pages across code units, the feature index and, if the repo keeps one, a page of behaviour kept wrong on purpose. Reads every path from the Docs Layout's Wiki section; install it with `refine-docs`.

- [#3](https://github.com/kodingadventure/skeleton-skills/pull/3) [`e7d0f52`](https://github.com/kodingadventure/skeleton-skills/commit/e7d0f52d59fd38249cb4da15261d33e0e4cdce5e) Thanks [@budiadiono](https://github.com/budiadiono)! - `whatnext`: after a commit that changed behaviour, it now suggests updating the docs — once for a plan's whole commit range after its last phase, or right away for a commit outside a plan — with `update-wiki` if installed, else `refine-docs`. It also flags code units the Docs Layout says must each have a glossary but don't.

### Patch Changes

- [#3](https://github.com/kodingadventure/skeleton-skills/pull/3) [`3f4170d`](https://github.com/kodingadventure/skeleton-skills/commit/3f4170d0657817509ff7569d7cec65c6b1fe1d83) Thanks [@budiadiono](https://github.com/budiadiono)! - `whatnext`: for committed code with no test, it now suggests adding tests for that code instead of a test-first skill, and never names a skill that is not installed. `resume-here` and `discuss`: every message, question included, is in the workspace language, even in a repo whose committed files are English-only.

- [#3](https://github.com/kodingadventure/skeleton-skills/pull/3) [`b8785d3`](https://github.com/kodingadventure/skeleton-skills/commit/b8785d3e7e0390c482ad92ee1ad7f017b118e0d5) Thanks [@budiadiono](https://github.com/budiadiono)! - `whatnext`: when no installed skill fits, the answer now leaves out the `Invoke` line entirely instead of writing `Invoke: none`.

- [#3](https://github.com/kodingadventure/skeleton-skills/pull/3) [`229e330`](https://github.com/kodingadventure/skeleton-skills/commit/229e3303f197e184faa0639ba2eaa2bbe60255ec) Thanks [@budiadiono](https://github.com/budiadiono)! - `whatnext`: when a commit changed behaviour without a test beside it, it now asks for the missing tests before suggesting the docs update, and keeps asking for them even after a later commit documented the change.

## 0.1.1

### Patch Changes

- [`236e4e7`](https://github.com/kodingadventure/skeleton-skills/commit/236e4e7b2099508cbc23047239811e78691e064e) Thanks [@budiadiono](https://github.com/budiadiono)! - `review-page`: the page template is reformatted; pages look and behave the same.
