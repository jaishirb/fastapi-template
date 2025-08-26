.PHONY: help migration migrate rollback reset-db build up down logs shell

# Default target
help:
	@echo "Available commands:"
	@echo "  migration MSG='description'  - Create a new migration"
	@echo "  migrate                     - Apply pending migrations"
	@echo "  rollback                    - Rollback last migration"
	@echo "  reset-db                    - Reset database (drop all tables and reapply migrations)"
	@echo "  build                       - Build Docker images"
	@echo "  up                          - Start all services"
	@echo "  down                        - Stop all services"
	@echo "  logs                        - Show logs for all services"
	@echo "  shell                       - Open shell in app container"

# Database migrations
migration:
	@if [ -z "$(MSG)" ]; then \
		echo "Usage: make migration MSG='your migration description'"; \
		exit 1; \
	fi
	docker compose exec app alembic -c /app/alembic.ini revision --autogenerate -m "$(MSG)"

migrate:
	docker compose exec app alembic -c /app/alembic.ini upgrade head

rollback:
	docker compose exec app alembic -c /app/alembic.ini downgrade -1

reset-db:
	docker compose exec app alembic -c /app/alembic.ini downgrade base
	docker compose exec app alembic -c /app/alembic.ini upgrade head

# Docker commands
build:
	docker compose build

up:
	docker compose up -d

down:
	docker compose down && rm -rf db-data && rm -f alembic/versions/*.py && rm -rf alembic/versions/__pycache__

logs:
	docker compose logs -f

shell:
	docker compose exec app /bin/bash

# Local development (when running without containers)
local-migration:
	@if [ -z "$(MSG)" ]; then \
		echo "Usage: make local-migration MSG='your migration description'"; \
		exit 1; \
	fi
	source .venv/bin/activate && alembic revision --autogenerate -m "$(MSG)"

local-migrate:
	source .venv/bin/activate && alembic upgrade head

local-rollback:
	source .venv/bin/activate && alembic downgrade -1