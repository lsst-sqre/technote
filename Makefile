.PHONY: help
help:
	@echo "Make command reference"
	@echo "  make init ........ (initialize for development)"
	@echo "  make update-deps . (update uv.lock and the pre-commit hooks)"
	@echo "  make update ...... (update-deps, then init)"
	@echo "  make clean ....... (clean up build artifacts)"
	@echo "  make demo ........ (build the demo technotes)"

.PHONY: init
init:
	uv sync --group lint --group tox
	uv run pre-commit install
	rm -rf .tox

.PHONY: update-deps
update-deps:
	uv lock --upgrade
	uv run --only-group=lint pre-commit autoupdate

.PHONY: update
update: update-deps init

.PHONY: clean
clean:
	rm -rf .tox
	rm -rf docs/_build
	rm -rf docs/api
	rm -f demo/_build

.PHONY: demo
demo:
	npm run build
	uv run --only-group=tox tox run -e demo
