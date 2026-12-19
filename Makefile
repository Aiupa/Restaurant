# Raccourcis pour l'environnement Docker. Tapez "make" pour l'aide.
DC = docker compose
PHP = $(DC) exec php

.DEFAULT_GOAL := help
.PHONY: help up down build logs sh composer console test db-test

help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

build: ## Construit les images
	$(DC) build --pull

up: ## Démarre l'environnement en arrière-plan
	$(DC) up -d --wait

down: ## Arrête l'environnement
	$(DC) down --remove-orphans

logs: ## Suit les logs
	$(DC) logs -f

sh: ## Ouvre un shell dans le conteneur FrankenPHP
	$(PHP) sh

composer: ## Lance Composer, ex. make composer c="require symfony/uid"
	$(PHP) composer $(c)

console: ## Lance la console Symfony, ex. make console c="debug:router"
	$(PHP) php bin/console $(c)

db-test: ## Crée la base de test
	$(PHP) php bin/console doctrine:database:create --env=test --if-not-exists

test: ## Lance les tests PHPUnit
	$(PHP) vendor/bin/phpunit
