---
description: Build, commit and push site changes with a message
agent: site/sync
subagent: true
---

Publish the sites with this commit message: $ARGUMENTS

Only if the message is not empty, run:

`~/.local/bin/site-sync publish "$ARGUMENTS"`

Then report the result. If the message is empty, ask for one and do nothing.
