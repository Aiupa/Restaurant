#!/bin/sh
set -e

# On server startup: dependencies, permissions and migrations.
if [ "$1" = 'frankenphp' ] || [ "$1" = 'php' ] || [ "$1" = 'bin/console' ]; then
	if [ ! -f vendor/autoload_runtime.php ]; then
		composer install --prefer-dist --no-progress --no-interaction
	fi

	# Apply pending migrations (none initially)
	if [ -n "$(find migrations -name '*.php' -print -quit 2>/dev/null)" ]; then
		php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration
	fi

	mkdir -p var/cache var/log
	chmod -R a+rwX var
fi

exec docker-php-entrypoint "$@"
