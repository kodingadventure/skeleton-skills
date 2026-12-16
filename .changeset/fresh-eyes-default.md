---
"skeleton-skills": minor
---

`writing-great-plan` (through `to-plan`) now always runs a fresh-eyes check by a sub-agent on a plan that has an L or XL phase or item, when your agent supports sub-agents. The sub-agent reads the plan with only what the executor will have. Its findings are checked against the plan and the repo before the plan changes, and the one-line report says how many were found and fixed.
