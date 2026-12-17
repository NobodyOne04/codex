#!/bin/sh
# bin/link-skills against a throwaway HOME and CODEX_HOME: new, ours (here and at the old
# ~/projects/codex) and someone else's entries.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail=0; bad() { echo "  FAIL $*"; fail=1; }
S=$T/codex/skills; mkdir -p "$S" "$T/other"
set -- "$here"/skills/*/
first=$(basename "$1"); second=$(basename "$2"); third=$(basename "$3")
ln -s "$T/projects/codex/skills/$first" "$S/$first"   # ours, from the old place (dangling)
ln -s "$T/other" "$S/$second"                         # someone else's link
mkdir "$S/$third"                                     # someone else's folder
HOME=$T CODEX_HOME=$T/codex sh "$here/bin/link-skills" >/dev/null || bad "link-skills failed"
[ "$(readlink "$S/$first")" = "$here/skills/$first" ] || bad "old link not re-pointed"
[ "$(readlink "$S/$second")" = "$T/other" ] || bad "someone else's link replaced"
[ -d "$S/$third" ] && [ ! -L "$S/$third" ] || bad "someone else's folder replaced"
for d in "$here"/skills/*/; do
    n=$(basename "$d")
    case $n in "$second" | "$third") continue ;; esac
    [ "$(readlink "$S/$n")" = "${d%/}" ] || bad "$n not linked"
done
HOME=$T CODEX_HOME=$T/codex sh "$here/bin/link-skills" >/dev/null || bad "second run failed"
if [ $fail = 0 ]; then echo "  ok   link-skills"; else exit 1; fi
