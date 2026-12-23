# Changelog

## Unreleased

### Changed
- Codex is a full coder in every repo and may contact Claude at any time; the read-only role, the read-only git rule and the limits on the bridge are gone (ADR 0015 in ~/.agents/claude)
- The repo lives in `~/.agents/codex` (archminimal-setup ADR-0015): `make install` links the skills and re-points links into the old `~/projects/codex`; paths in the instructions and skills follow
- Skills move from `.agents/skills/` to `skills/` and link into `~/.codex/skills`, so Antigravity (agy) no longer loads Codex's reviewer skills from the shared `~/.agents/skills`; Claude's skills are read in place instead of linked; the active writer can be agy once its merge guard is verified (ADR 0012 in ~/projects/claude); the global `~/.codex/AGENTS.md` gets the same role change by hand, outside this repo

### Added
- roundtable-setup skill: read-only check of roundtable's models.toml and `ask` matrix, with proposed edits and live-check messages for Claude or the owner (ADR 0010 in ~/projects/claude)
- Skills for Codex's role: `code-review`, `adr-critique`, `root-cause`, `security-audit`, `docs-writer`, `git-flow`; README setup links them user-wide
- Codex instructions and a read-only Claude CLI bridge skill.
- codex-context skill: Codex keeps an AGENTS.md context file in every repo

### Changed
- Document the local Git workflow and network access limits in Codex instructions.
