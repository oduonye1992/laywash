.DEFAULT_GOAL := dev

# Load the database targets when the schema Makefile is present.
-include Makefile

.PHONY: install dev build start

install:
	npm ci

dev:
	npm run dev -- --hostname 127.0.0.1

build:
	npm run build

start:
	npm run start -- --hostname 127.0.0.1
