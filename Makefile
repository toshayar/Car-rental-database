COMPOSE := docker compose
DB_NAME := d.kostenko
DB_USER := postgres
DUMP := d.kostenko.sql

.PHONY: db dump check

# Start PostgreSQL 17 and wait until its healthcheck passes.
db:
	$(COMPOSE) up -d --wait db

# Export a portable plain-SQL dump, including database creation commands.
dump:
	$(COMPOSE) exec -T db pg_dump -U $(DB_USER) --no-owner --no-privileges --clean --if-exists --create --encoding=UTF8 -d "$(DB_NAME)" > $(DUMP)

# Execute the ten demonstration queries in order; stop on the first SQL error.
check:
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/01_easy.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/02_easy.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/03_easy.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/04_easy.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/05_medium.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/06_medium.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/07_medium.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/08_hard.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/09_hard.sql
	$(COMPOSE) exec -T db psql -X -v ON_ERROR_STOP=1 -U $(DB_USER) -d "$(DB_NAME)" -f /queries/10_hard.sql
