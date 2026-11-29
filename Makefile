.DEFAULT_GOAL := dev

SUPABASE ?= npx --yes supabase@3.4.0
# Read only the Make settings from .env.local.
read-local-env = $(strip $(shell sed -n 's/^[[:space:]]*$(1)[[:space:]]*=//p' .env.local 2>/dev/null | tail -n 1 | cut -d '\#' -f 1))
PROJECT_REF ?= $(call read-local-env,PROJECT_REF)
SUPABASE_POOLER_URL ?= $(call read-local-env,SUPABASE_POOLER_URL)
DUMP_DIR ?= $(CURDIR)/../laywash-dumps
export PROJECT_REF SUPABASE_POOLER_URL DUMP_DIR

.PHONY: setup install dev build start migrate migrate-local dump-schema dump-data check-project check-pooler

setup: check-pooler install
	$(SUPABASE) db push --remote="$$SUPABASE_POOLER_URL" --skip-vault --include-seed --yes

install:
	npm ci

dev:
	npm run dev -- --hostname 127.0.0.1

build:
	npm run build

start:
	npm run start -- --hostname 127.0.0.1

migrate: check-pooler
	$(SUPABASE) db push --remote="$$SUPABASE_POOLER_URL" --skip-vault --yes

migrate-local:
	$(SUPABASE) migration up

dump-schema: check-pooler
	@set -eu; umask 077; mkdir -p "$$DUMP_DIR"; \
		dump=$$(mktemp "$$DUMP_DIR/.schema.XXXXXX"); \
		trap 'rm -f "$$dump"' EXIT; \
		$(SUPABASE) db dump --remote="$$SUPABASE_POOLER_URL" --schema public --file "$$dump"; \
		mv -f "$$dump" "$$DUMP_DIR/$$PROJECT_REF-schema.sql"

dump-data: check-pooler
	@set -eu; umask 077; mkdir -p "$$DUMP_DIR"; \
		dump=$$(mktemp "$$DUMP_DIR/.data.XXXXXX"); \
		trap 'rm -f "$$dump"' EXIT; \
		$(SUPABASE) db dump --remote="$$SUPABASE_POOLER_URL" --schema public --data-only --use-copy --file "$$dump"; \
		mv -f "$$dump" "$$DUMP_DIR/$$PROJECT_REF-data.sql"

check-project:
	@if ! printf '%s\n' "$$PROJECT_REF" | grep -Eq '^[a-z0-9]{20}$$'; then \
		printf '%s\n' 'Set PROJECT_REF in .env.local to the 20-character Supabase project reference.' >&2; \
		exit 1; \
	fi

check-pooler: check-project
	@printf '%s\n' \
		'const value = process.env.SUPABASE_POOLER_URL;' \
		'const url = value && URL.canParse(value) ? new URL(value) : null;' \
		'const ref = process.env.PROJECT_REF;' \
		'if (!url || !["postgres:", "postgresql:"].includes(url.protocol) ||' \
		'    !/^aws-[0-9]+-[a-z0-9-]+[.]pooler[.]supabase[.]com$$/.test(url.hostname) ||' \
		'    url.port !== "5432" || !url.username.endsWith("." + ref) ||' \
		'    !url.password || /YOUR-DATABASE-PASSWORD/i.test(url.password)) {' \
		'  console.error("Set SUPABASE_POOLER_URL in .env.local to the password-bearing Session pooler URL (port 5432) for PROJECT_REF.");' \
		'  process.exitCode = 1;' \
		'}' | node
