# syntax=docker/dockerfile:1
# FrankenPHP = PHP 8.6 + serveur web Caddy dans une seule image
FROM dunglas/frankenphp:1-php8.6-alpine AS frankenphp_base

WORKDIR /app

VOLUME /app/var/

# Outils système utiles à Composer
RUN apk add --no-cache git unzip file

# Extensions PHP (install-php-extensions est fourni par l'image)
RUN set -eux; \
	install-php-extensions \
		@composer \
		apcu \
		intl \
		opcache \
		pdo_pgsql \
		zip \
	;

ENV COMPOSER_ALLOW_SUPERUSER=1
ENV PHP_INI_SCAN_DIR=":$PHP_INI_DIR/app.conf.d"

COPY --link docker/frankenphp/conf.d/10-app.ini $PHP_INI_DIR/app.conf.d/
COPY --link --chmod=755 docker/frankenphp/docker-entrypoint.sh /usr/local/bin/docker-entrypoint
COPY --link docker/frankenphp/Caddyfile /etc/frankenphp/Caddyfile

ENTRYPOINT ["docker-entrypoint"]

HEALTHCHECK --start-period=60s CMD wget -q -O /dev/null http://localhost:2019/config/ || exit 1
CMD ["frankenphp", "run", "--config", "/etc/frankenphp/Caddyfile"]

# ---- Image de développement (utilisée par compose.yaml) ----
FROM frankenphp_base AS frankenphp_dev

ENV APP_ENV=dev

RUN mv "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"

COPY --link docker/frankenphp/conf.d/20-app.dev.ini $PHP_INI_DIR/app.conf.d/
