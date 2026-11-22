# nvim-forge — thin entry points.
# The config itself is lua/forge; these targets are for humans and CI.

NVIM ?= nvim

.PHONY: help test start check fmt lint

help:
	@echo "make test   run the forge spec suite headless"
	@echo "make start  headless startup smoke test"
	@echo "make lint   stylua --check"
	@echo "make fmt    stylua (writes)"
	@echo "make check  lint + test + start"

test:
	@$(NVIM) --headless -u NONE -l tests/run.lua

start:
	@$(NVIM) --headless +q >/dev/null 2>&1 && echo "startup: ok"

lint:
	@stylua --check lua init.lua tests

fmt:
	@stylua lua init.lua tests

check: lint test start
