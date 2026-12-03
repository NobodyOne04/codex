---
name: roundtable-setup
description: "Check the owner's roundtable setup read-only (roundtable seats Claude Code and Codex at one table): which models sit there (models.toml), who may ask whom, and whether model-to-model `ask` can work. Use when asked to check, plan or debug roundtable's models, when a model there has no `ask` tool or can't reach another, or when an `@` mention doesn't reach the intended model. You report and propose; Claude or the owner applies."
---

# Roundtable setup (read-only)

Decision: ADR 0010 in the owner's `~/projects/claude` repo. The rules are in roundtable's
README, section "Setting up the table" (`~/projects/roundtable/README.md`): read it first and
follow it over this skill. If the section is missing, say so and stop: that checkout predates
it.

## Your role
Read-only, as everywhere outside this repo (`AGENTS.md`). You never edit `models.toml`,
never start or message roundtable, never run a live check yourself. You return findings and
the exact edits and test messages for Claude (its `roundtable-setup` skill) or the owner to
apply. Never print secrets: `key = "keyring:…"`/`"env:…"` references are fine, a key value is
not, and a file holding one is itself a finding.

## Steps
1. **Read** `models.toml`: macOS `~/Library/Application Support/roundtable/`; Linux
   `$XDG_CONFIG_HOME/roundtable/` if roundtable was started with an absolute
   `XDG_CONFIG_HOME`, else `~/.config/roundtable/` (your environment may differ from the one
   roundtable started in: if unsure, ask the owner for the path). Missing: roundtable hasn't
   run yet; the owner starts it once. Never `cat` the file: set `FILE` to its path and read it
   only through this (Python 3.11 or later; no heredoc, which a read-only sandbox can't write).
   It fails closed (nothing shown and a non-zero exit if the file doesn't parse: then stop),
   prints only the fields this review needs, replaces any `key` that isn't a
   `keyring:`/`env:` reference, shows only the origin of a `base_url`, flags an `allow` list
   roundtable would refuse, names unknown fields without their values, and gives commented
   `key` lines by number only:
   ```sh
   python3 -I -c '
   import json, sys
   if sys.version_info < (3, 11):
       sys.exit("not shown: this reader needs Python 3.11 or later (tomllib)")
   import tomllib
   from urllib.parse import urlsplit
   try:
       with open(sys.argv[1], "rb") as f:
           data = tomllib.load(f)
   except Exception as e:
       sys.exit("not shown: models.toml does not parse (" + type(e).__name__ + "); ask the owner to look")
   def ref(v):
       return v if isinstance(v, str) and v.startswith(("keyring:", "env:")) else "[literal key]"
   def origin(v):
       try:
           u = urlsplit(v)
           port = u.port
           if u.username or u.password:
               return "[user info in URL: roundtable refuses it; may hold a credential]"
           return u.scheme + "://" + (u.hostname or "") + (":" + str(port) if port else "")
       except Exception:
           return "[invalid URL]"
   SHOWN = {"id", "name", "kind", "cmd", "model", "role", "enabled", "ask", "context_window"}
   out = {k: data[k] for k in ("default", "writer") if isinstance(data.get(k), str)}
   seats = []
   for m in data.get("model") if isinstance(data.get("model"), list) else []:
       if not isinstance(m, dict):
           continue
       seat = {k: m[k] for k in SHOWN if k in m and isinstance(m[k], (str, bool, int))}
       if "key" in m:
           seat["key"] = ref(m["key"])
       if "base_url" in m:
           seat["base_url (origin only)"] = origin(m["base_url"])
       other = sorted(set(m) - SHOWN - {"key", "base_url"})
       if other:
           seat["other fields (values not shown)"] = other
       seats.append(seat)
   out["model"] = seats
   talk = data.get("talk") if isinstance(data.get("talk"), dict) else {}
   out["talk"] = {k: talk[k] for k in ("enabled", "max_turns", "max_depth", "budget_tokens") if isinstance(talk.get(k), (bool, int))}
   allow = talk.get("allow") if isinstance(talk.get("allow"), dict) else {}
   if "allow" in talk and not isinstance(talk["allow"], dict):
       out["talk"]["allow (refused)"] = "[not a table: roundtable refuses the file]"
   out["talk"]["allow"] = {}
   for k, v in allow.items():
       ok = isinstance(v, list) and all(isinstance(t, str) for t in v)
       out["talk"]["allow"][k] = v if ok else "[not a list of strings: roundtable refuses the file]"
   top = sorted(set(data) - {"default", "writer", "model", "talk", "editor"})
   if top:
       out["other settings (values not shown)"] = top
   print(json.dumps(out, indent=1, ensure_ascii=False))
   ' "$FILE" && grep -nE '#.*["'"'"']?key["'"'"']?[[:space:]]*=' "$FILE" | cut -d: -f1 | sed 's/^/commented key line: /'
   ```
   A `[literal key]`, or a credential-looking unknown field (`api_key`), is a P1 finding: name
   the seat and field, never the value. Commented key lines are usually the default file's
   example (`keyring:ollama`): list their numbers and ask the owner to confirm they hold only
   references.
2. **Tools**: `command -v roundtable`; for each seat, resolve its `cmd` (`command -v`) and run
   `--version` only when it is a known install of `claude` or `codex` (on `PATH` or in the
   usual npm/Homebrew place). Any other path or wrapper: don't run it, list it for the owner to
   check. Compare with the README's Requirements (Claude Code 2.1.333 or later for the table
   note). Whether the binary has dialogues (roundtable ADR 0039, commit `f16aa02`) can't be
   read from it: if in doubt, recommend a rebuild from a checkout that contains the commit.
3. **Check the file** against the README's rules and report each finding as one line:
   - ids lowercase `a-z0-9-`, not `all`/`user`/`router`/`you`; display names unique and not
     another seat's id, both case-insensitively (roundtable refuses the file otherwise);
   - every id in `writer`, `default` and `allow` (both sides) is defined (`default = "all"`
     is the broadcast, not a seat); `writer` an enabled CLI seat;
   - a seat that should ask but can't, silently: empty or missing `allow` list, `ask = false`,
     `[talk] enabled = false`, or a list naming only itself (no one asks itself);
   - routes the owner may not expect: edges to hosted providers, and chains (A may ask B,
     B may ask C);
   - Codex seats: a git checkout (or `--outside-repo`), no project `.codex/config.toml` in
     the launch folder, its parents or the mirror (the owner's own `~/.codex/config.toml`, or
     `$CODEX_HOME`'s, is exempt).
4. **Propose**: the edit per `[[model]]` block and setting, as field old → new (never a raw
   diff of the file, never a `key` line's value), with `writer`, `default` and talk as
   old → new and the routes it turns on. Renaming an id: the same rename in `writer`,
   `default` and both sides of `allow`, and a note that the model starts a fresh session.
5. **What roundtable loaded**: ask the owner whether the chat showed an error after the edit,
   and for `/models` and `/talk show`. A refused reload leaves the previous registry running
   (and neither command shows a seat's `ask` switch): treat the change as unverified until the
   chat shows no error, and an enabled seat can be unavailable: choose test
   targets from these outputs, not from the file alone. A change to a seat's `ask` switch shows
   in neither command. Once the reload is accepted it applies from the seat's next turn, no
   restart needed. Turning it on is verified by an accepted ask from that seat (step 6);
   turning it off, by a fresh turn where that seat has no `ask` tool while talk stays on, its
   list stays non-empty and no `ask tool: …` notice shows. Note `max_turns` from `/talk show`: a
   full exchange (ask, reply, the asker's follow-up) needs at least 2; below that a missing
   conclusion is the limit, not a broken route.
6. **Live check, for the owner to run**: the messages from the README's step 5, built from the
   approved edges (each seat that may ask, a ready target from its own list), with what a pass
   looks like, and which seats can't be tested and why. Before it: the owner comments out
   `writer` (a direct message to the writer may edit), then runs `/models` again and goes on
   only when no seat shows as writer (a refused or slow reload keeps the old one). After it:
   restore `writer` and check `/models` shows it. That confirms the role, not the writer's own
   `ask`: a writable turn is configured differently, so report it as untested.

## Findings format
`[P1|P2|P3] models.toml:<line>: problem (why it matters)`, or `nothing found`. P1: a seat
that should ask can't, or a route the owner didn't intend; P2: a setup that works now but
breaks on the next change (an id renamed in one place only); P3: tidiness.
