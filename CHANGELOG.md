# Changelog

## Unreleased

### Added
- roundtable-setup skill: read-only check of roundtable's models.toml and `ask` matrix, with proposed edits and live-check messages for Claude or the owner (ADR 0010 in ~/projects/claude)
- Skills for Codex's role: `code-review`, `adr-critique`, `root-cause`, `security-audit`, `docs-writer`, `git-flow`; README setup links them user-wide
- Codex instructions and a read-only Claude CLI bridge skill.
- codex-context skill: Codex keeps an AGENTS.md context file in every repo

### Changed
- Document the local Git workflow and network access limits in Codex instructions.
