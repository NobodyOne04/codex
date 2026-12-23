---
name: claude-bridge
description: Talk to Claude through the local Claude Code CLI - a question, a review of your code, a hand-over, or a message for a later session. Use whenever Claude's view or help is useful, before the first push of code you wrote, and when the owner says "ask Claude" or "tell Claude".
---

# Claude bridge

You may contact Claude at any time; you don't need the owner's permission for it.

| Need | Command, from the repo's root |
|---|---|
| Ask or tell Claude something | `claude -p "<message>"` |
| Continue that conversation | `claude -p --resume <session id> "<message>"` (the id is in `--output-format json`) |
| Review of your branch | the command below |
| Leave a message for a later or running session | ai-memory `memory_message_send` to the project |

```sh
git fetch -q origin main && d=$(git diff FETCH_HEAD...HEAD) && [ -n "$d" ] &&
  printf '%s\n' "$d" | claude -p --permission-mode plan --tools Read,Grep,Glob \
    "Review this diff. Findings as file:line, issue, impact; say so if none."
```

- A review is read-only, so the branch you push is the one reviewed. In every other call Claude reads, runs and edits
  within its own permission settings. Never pass flags that skip them.
- One writer per branch: ask Claude to edit only when you aren't editing the same branch.
- No credentials, tokens or unrelated private files in a message. Look through a diff first: removed lines count too.
- Show the owner Claude's complete reply. Verify each finding; say which you fixed and which you dismissed, and why.
- Claude answers "usage limit" or isn't there: carry on alone, and write `Claude review: skipped (<reason>)` in the PR.
