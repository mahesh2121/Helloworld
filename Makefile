.PHONY: up up-mock up-ui down logs health bootstrap reset verify

up:
	docker compose up -d

up-mock:
	docker compose -f docker-compose.yml -f docker-compose.mock.yml up -d

up-ui:
	docker compose --profile ui up -d

down:
	docker compose --profile ui down

logs:
	docker compose logs -f floci-gcp

health:
	bash scripts/healthcheck.sh

bootstrap:
	bash scripts/bootstrap-state-bucket.sh

reset:
	docker compose --profile ui down -v
	rm -rf data/
	docker compose up -d
	sleep 3
	bash scripts/bootstrap-state-bucket.sh

verify:
	python3 scripts/verify-repo.py
