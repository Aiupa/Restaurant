# syntax=docker/dockerfile:1
FROM php:8.6-fpm-alpine AS php_base

# Installeur d'extensions PHP (gère les dépendances système automatiquement)
COPY --from=mlocati/php-extension-installer:latest /usr/bin/install-php-extensions /usr/local/bin/
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

RUN apk add --no-cache git unzip bash \
    && install-php-extensions intl pdo_pgsql opcache zip

WORKDIR /var/www/app

ENV COMPOSER_ALLOW_SUPERUSER=1

COPY docker/php/conf.d/app.ini $PHP_INI_DIR/conf.d/zz-app.ini

# ---- Image de développement (utilisée par compose.yaml) ----
FROM php_base AS php_dev
ENV APP_ENV=dev
RUN mv "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"

COPY docker/php/docker-entrypoint.sh /usr/local/bin/docker-entrypoint
RUN chmod +x /usr/local/bin/docker-entrypoint
ENTRYPOINT ["docker-entrypoint"]
CMD ["php-fpm"]
