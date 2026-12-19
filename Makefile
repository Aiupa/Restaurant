# Shortcuts for the Docker environment. Type "make" for help.
DC = docker compose
PHP = $(DC) exec php

.DEFAULT_GOAL := help
.PHONY: help build up down logs sh composer console cc install update db-test phpunit behat test phpcs phpcsfix phpstan quality qa

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

build: ## Build the images
	$(DC) build --pull

up: ## Start the environment in the background
	$(DC) up -d --wait

down: ## Stop the environment
	$(DC) down --remove-orphans

logs: ## Follow the logs
	$(DC) logs -f

sh: ## Open a shell in the FrankenPHP container
	$(PHP) sh

composer: ## Run Composer, e.g. make composer c="require symfony/uid"
	$(PHP) composer $(c)

console: ## Run the Symfony console, e.g. make console c="debug:router"
	$(PHP) php bin/console $(c)

cc: ## Clear the Symfony cache (dev and test)
	$(PHP) php bin/console cache:clear
	$(PHP) php bin/console cache:clear --env=test

install: ## Install composer.json
	$(DC) exec php composer install --no-interaction

update: ## Update composer
	$(DC) exec php composer update

## TESTING ##
db-test: ## Create the test database
	$(PHP) php bin/console doctrine:database:create --env=test --if-not-exists

phpunit: ## Run the PHPUnit tests
	$(PHP) vendor/bin/phpunit

behat: ## Run the Behat scenarios
	$(PHP) vendor/bin/behat

test: db-test phpunit behat ## Run all tests (create test database, PHPUnit, Behat)

## Quality
phpcs: ## Check the code style (without changing anything)
	$(PHP) vendor/bin/php-cs-fixer fix --dry-run --diff

phpcsfix: ## Fix the code style
	$(PHP) vendor/bin/php-cs-fixer fix

phpstan: ## Static analysis
	$(PHP) php bin/console cache:warmup --env=dev
	$(PHP) vendor/bin/phpstan analyse --memory-limit=1G

quality: phpcsfix phpstan ## Fix the code style, then run static analysis

qa: quality test ## Quality Control