---
"skeleton-skills": patch
---

`review-page` and `what-you-did`: the page check now rejects brackets in a flowchart label that is not wrapped in double quotes, which used to pass and then show Mermaid's syntax error on the page. `review-page` says when to quote a label, and the label line length no longer counts the wrapping quotes.
