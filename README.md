# codex

Personal Codex workflow and Claude Code interoperability notes.

Claude Code is installed locally as `claude`. This repo documents the Codex-side workflow
for asking Claude for a read-only second opinion. The sibling `../claude` repo documents
the reverse direction: Claude calls Codex through `codex exec` and `codex review`.

## Setup

Make the skills load in every repo, not only this one:
```
S="${CODEX_HOME:-$HOME/.codex}/skills"
mkdir -p "$S"
for d in ~/projects/codex/skills/*/; do
  n=$(basename "$d"); t="$S/$n"
  if [ -L "$t" ] && case "$(readlink "$t")" in "$HOME"/projects/codex/*) true;; *) false;; esac; then
    ln -sfn "${d%/}" "$t"                      # our own link: refresh it
  elif [ -e "$t" ] || [ -L "$t" ]; then
    echo "skip $n: $t is someone else's"       # never replace another install
  else
    ln -s "${d%/}" "$t"
  fi
done
```
Each skill gets its own link (in `$CODEX_HOME/skills`, default `~/.codex/skills`), so other
skills there stay untouched; rerun it
after adding a skill here, and after pulling a change that moves skills.

**Upgrading from the old layout** (skills linked from `.agents/skills` into `~/.agents/skills`):
run the loop above, then remove the old links from the shared folder, only the ones that
point into this repo or into `~/projects/claude`:
```
for l in ~/.agents/skills/*; do
  [ -L "$l" ] || continue
  case "$(readlink "$l")" in "$HOME"/projects/codex/*|"$HOME"/projects/claude/*) rm "$l";; esac
done
```
Then check that agy no longer offers them: `/skills` in agy lists the `zero-g` copies of the
owner's skills and none of Codex's. The links go to `~/.codex/skills`, which only Codex reads, not
`~/.agents/skills`: Antigravity (agy) loads that shared folder too, and these skills are
written for Codex's reviewer role. The owner's Claude skills aren't linked: read them where
they live, `~/projects/claude/plugins/*/skills/<name>/SKILL.md`.
Codex loads whatever branch is checked out here, so keep the repo on `main`.

## Skills

| Skill | For |
|---|---|
| `code-review` | read-only review of a branch or PR, verified findings |
| `adr-critique` | critique of ADR drafts before the owner approves them |
| `root-cause` | independent root-cause analysis of a bug before Claude fixes it |
| `security-audit` | second auditor next to Claude, read-only, secrets redacted |
| `docs-writer` | docs in its own worktree; Claude commits them |
| `git-flow` | branch/commit/PR flow, only in this repo |
| `claude-bridge` | ask Claude for a read-only second opinion |
| `roundtable-setup` | check roundtable's models and who may ask whom; propose edits, Claude applies |

## Use the bridge

From a project directory, ask Codex to use the `claude-bridge` skill. It invokes Claude
through `claude -p` with read-only tools and returns the reply for Codex to assess. Verify
Claude's findings against the project before acting.

## Context file in every repo

The `codex-context` skill makes Codex keep an `AGENTS.md` in each repo it works in: its
role there, the repo's state, and a "Pending for Codex" list to resume from. Linked into
`~/.codex/skills` like the other skills (loop above), so it applies everywhere; the global
`~/.codex/AGENTS.md` tells Codex to always follow it. When Codex is unavailable, Claude writes the pending items for it.

## MCP and plugins

No custom MCP server is required for the bridge. The Claude CLI is the communication
endpoint, and invoking it through the shell keeps the exchange visible. Exposing Claude's
general tools to Codex through MCP would grant broader capabilities than needed.

The skill works directly from `skills/`. `plugins/claude-bridge` records the
packaging location for a future Codex plugin; no plugin is installed by this repo yet.
