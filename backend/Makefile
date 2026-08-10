.PHONY: build run lint check test migrate migration db-reset

export PYTHONPATH := .

build:
	uv sync

run:
	uv run python -m main

lint:
	uv run ruff format matcha tests main.py
	uv run ruff check --fix matcha tests main.py

check:
	uv run ruff format --check matcha tests main.py
	uv run ruff check matcha tests main.py
	uv run pyright matcha tests main.py

test:
	uv run pytest --cov=matcha --cov-report=term --durations=10 tests

migrate:
	cd .. && supabase db push

migration:
	cd .. && supabase migration new $(m)

db-reset:
	cd .. && supabase db reset
