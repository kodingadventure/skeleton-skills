---
"skeleton-skills": patch
---

`pause-here`: installs and updates again with the `skills` CLI. Its description had a `: ` that the CLI's YAML parser rejects, so `skills update` reported "Failed to update pause-here" and kept the old copy.
