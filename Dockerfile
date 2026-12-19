# syntax=docker/dockerfile:1
# FrankenPHP = PHP 8.6 + Caddy web server in a single image
FROM dunglas/frankenphp:1-php8.6-alpine AS frankenphp_base

WORKDIR /app

VOLUME /app/var/

# System tools needed by Composer
RUN apk add --no-cache git unzip file

# PHP extensions (install-php-extensions is provided by the image).
# OPcache has been built into PHP since 8.5. PECL no longer exists in the
# PHP 8.6 images: PECL extensions (e.g. apcu) will have to go through PIE.
RUN set -eux; \
	install-php-extensions \
		@composer \
		intl \
		mbstring \
		pdo_pgsql \
		zip \
	;

ENV COMPOSER_ALLOW_SUPERUSER=1
RUN git config --system --add safe.directory /app
ENV PHP_INI_SCAN_DIR=":$PHP_INI_DIR/app.conf.d"

COPY --link docker/frankenphp/conf.d/10-app.ini $PHP_INI_DIR/app.conf.d/
COPY --link --chmod=755 docker/frankenphp/docker-entrypoint.sh /usr/local/bin/docker-entrypoint
COPY --link docker/frankenphp/Caddyfile /etc/frankenphp/Caddyfile

ENTRYPOINT ["docker-entrypoint"]

HEALTHCHECK --start-period=60s CMD wget -q -O /dev/null http://localhost:2019/config/ || exit 1
CMD ["frankenphp", "run", "--config", "/etc/frankenphp/Caddyfile"]

# ---- Development image (used by compose.yaml) ----
FROM frankenphp_base AS frankenphp_dev

ENV APP_ENV=dev

RUN mv "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"

COPY --link docker/frankenphp/conf.d/20-app.dev.ini $PHP_INI_DIR/app.conf.d/
