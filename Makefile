.PHONY: install check

## install: link every skill into $CODEX_HOME/skills (default ~/.codex/skills); others' entries stay
install:
	@sh bin/link-skills

## check: shell syntax and the link-skills test
check:
	@sh -n bin/link-skills && sh -n test/link-skills.sh
	@sh test/link-skills.sh
