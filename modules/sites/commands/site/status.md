---
description: Show site-sync health: repos, timer, logs
agent: site/sync
subagent: true
---

Run `~/.local/bin/site-sync doctor` and report concisely:

- Hugo and GitHub status;
- per project: branch, commit, dirty/ahead/behind, public files;
- timer state;
- last report and last log lines.

Do not change anything.
