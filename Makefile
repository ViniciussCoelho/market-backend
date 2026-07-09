.PHONY: build up server down db-prepare test-db-prepare test bash

build:
	docker compose build

up: db-prepare test
	docker compose up

server:
	docker compose up

down:
	docker compose down

db-prepare:
	docker compose run --rm web bin/rails db:prepare

test-db-prepare:
	docker compose run --rm test bin/rails db:prepare

test: test-db-prepare
	docker compose run --rm test bundle exec rspec

bash:
	docker compose exec web bash
