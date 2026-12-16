---
"skeleton-skills": minor
---

`review-phase` and `guard-plan` now run a test suite, a build or a drive of the surface through a `verify` sub-agent, when your agent supports sub-agents and `verify` is installed. The sub-agent writes every gate's full output to a log. The guardian decides from the `exit:` lines of that log, so long test output stays out of its session, and a gate with no block in the log counts as not run. A diff with only formatter or syntax gates still runs in the session. `verify` gets a "run by a guardian" mode that defines the log.
