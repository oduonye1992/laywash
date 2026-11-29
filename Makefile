.DEFAULT_GOAL := dev

SUPABASE ?= npx --yes supabase@3.4.0
# Read the project reference without loading other environment values.
PROJECT_REF ?= $(strip $(shell sed -n 's/^[[:space:]]*PROJECT_REF[[:space:]]*=//p' .env.local 2>/dev/null | tail -n 1 | cut -d '\#' -f 1))
DUMP_DIR ?= $(CURDIR)/../laywash-dumps
export PROJECT_REF DUMP_DIR

.PHONY: setup install dev build start migrate migrate-local dump-schema dump-data check-project

setup: check-project install
	$(SUPABASE) db push --remote="$$PROJECT_REF" --skip-vault --include-seed --yes

install:
	npm ci

dev:
	npm run dev -- --hostname 127.0.0.1

build:
	npm run build

start:
	npm run start -- --hostname 127.0.0.1

migrate: check-project
	$(SUPABASE) db push --remote="$$PROJECT_REF" --skip-vault --yes

migrate-local:
	$(SUPABASE) migration up

dump-schema: check-project
	@set -eu; umask 077; mkdir -p "$$DUMP_DIR"; \
		dump=$$(mktemp "$$DUMP_DIR/.schema.XXXXXX"); \
		trap 'rm -f "$$dump"' EXIT; \
		$(SUPABASE) db dump --remote="$$PROJECT_REF" --schema public --file "$$dump"; \
		mv -f "$$dump" "$$DUMP_DIR/$$PROJECT_REF-schema.sql"

dump-data: check-project
	@set -eu; umask 077; mkdir -p "$$DUMP_DIR"; \
		dump=$$(mktemp "$$DUMP_DIR/.data.XXXXXX"); \
		trap 'rm -f "$$dump"' EXIT; \
		$(SUPABASE) db dump --remote="$$PROJECT_REF" --schema public --data-only --use-copy --file "$$dump"; \
		mv -f "$$dump" "$$DUMP_DIR/$$PROJECT_REF-data.sql"

check-project:
	@if ! printf '%s\n' "$$PROJECT_REF" | grep -Eq '^[a-z0-9]{20}$$'; then \
		printf '%s\n' 'Set PROJECT_REF in .env.local to the 20-character Supabase project reference.' >&2; \
		exit 1; \
	fi
