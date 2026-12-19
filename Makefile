NVIM ?= nvim

.PHONY: test
test:
	$(NVIM) --headless --clean -u NONE -l tests/kaizen_spec.lua
	$(NVIM) --headless --clean -u NONE -c 'try | helptags doc | catch | echo v:exception | cquit | endtry' -c 'qa'
	@rm -f doc/tags
