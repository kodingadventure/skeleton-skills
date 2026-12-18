# `wrap-up` runs before the merge and again after it

Status: accepted

## Context

`wrap-up` would only run after the merge. In a repo whose default branch accepts changes only through a pull request (ADR 0013), the repo notes (ADRs, glossary terms, moved findings) then always need a second pull request, with a second round of push and merge permission, separate from the review and release of the work itself.

## Decision

One command, two visits. Before the merge, the repo notes are committed on the feature branch, so they land in the same pull request as the work. After the merge, the skill writes the final report, moves the `INDEX.md` row to `## Shipped` and hands over the folder. The skill decides which visit this is from the git state and from a `Wrap-up notes:` line in `WHATNEXT.md`. Work that is already merged with no first visit is closed in one run.

## Considered options

- **Only after the merge, as before.** Rejected: there is always a second pull request.
- **Only before the merge, the rest by hand.** Rejected: the merge number exists only after the merge, and a manual step is easy to forget.
- **A second skill for after the merge.** Rejected: one command is easier to remember, and the git state is enough to tell the visits apart.

## Consequences

The notes can fall behind a pull request that changes after the first visit. This risk is accepted, and both visits check the commits that arrived since. A small extra pull request is needed only when a note became wrong. The user runs the command twice.
