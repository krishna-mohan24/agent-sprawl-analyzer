.DEFAULT_GOAL := help
.PHONY: help up down clean test lint fmt check-env check-docker check-port

WEB := ui/web

help: ## List targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-6s %s\n", $$1, $$2}'

up: check-env check-docker check-port ## Start Postgres and wait until it is healthy
	docker compose up -d --wait --wait-timeout 60

down: check-docker ## Stop containers, keep data
	docker compose down

clean: check-docker ## Stop containers and DELETE the database volume
	docker compose down --volumes

test: $(WEB)/node_modules ## Run pytest and vitest
	uv run pytest
	pnpm -C $(WEB) test

lint: $(WEB)/node_modules ## ruff, ruff format --check, mypy, eslint
	uv run ruff check .
	uv run ruff format --check .
	uv run mypy
	pnpm -C $(WEB) lint

fmt: $(WEB)/node_modules ## Format Python and auto-fix eslint issues
	uv run ruff format .
	pnpm -C $(WEB) lint:fix

check-env:
	@test -f .env || { echo "Missing .env. Run: cp .env.example .env"; exit 1; }

check-docker:
	@docker info >/dev/null 2>&1 || { echo "Docker is not running. Start Docker Desktop (or the Docker daemon) and try again."; exit 1; }

# Docker Desktop on macOS can publish a port another process holds on 127.0.0.1 without erroring,
# so check ourselves. Skipped when our own Postgres is already running, or when lsof is missing.
check-port:
	@port=$$(sed -n 's/^POSTGRES_PORT=//p' .env); port=$${port:-5432}; \
	if [ -z "$$(docker compose ps -q postgres 2>/dev/null)" ] && command -v lsof >/dev/null \
		&& lsof -nP -iTCP:$$port -sTCP:LISTEN >/dev/null 2>&1; then \
		echo "Port $$port is already in use (see: lsof -nP -iTCP:$$port -sTCP:LISTEN)."; \
		echo "Set POSTGRES_PORT in .env to a free port, or stop the process using it."; \
		exit 1; fi

# Installs web dependencies on first use, and again whenever the lockfile changes.
$(WEB)/node_modules: $(WEB)/package.json $(WEB)/pnpm-lock.yaml
	pnpm -C $(WEB) install --frozen-lockfile
	@touch $@
