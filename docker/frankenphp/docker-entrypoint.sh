#!/bin/sh
set -e

# Au démarrage du serveur : dépendances, droits et migrations.
if [ "$1" = 'frankenphp' ] || [ "$1" = 'php' ] || [ "$1" = 'bin/console' ]; then
	if [ ! -f vendor/autoload_runtime.php ]; then
		composer install --prefer-dist --no-progress --no-interaction
	fi

	# Applique les migrations en attente (aucune au départ)
	if [ -n "$(find migrations -name '*.php' -print -quit 2>/dev/null)" ]; then
		php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration
	fi

	mkdir -p var/cache var/log
	chmod -R a+rwX var
fi

exec docker-php-entrypoint "$@"
