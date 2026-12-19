#!/bin/sh
set -e

# Au premier démarrage, installe les dépendances et prépare la base.
if [ "$1" = 'php-fpm' ]; then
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
