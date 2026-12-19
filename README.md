# Restaurants Around You

A Symfony application to find restaurants around a given location and organize team lunches/dinners (an event calendar with sign-ups).

For now, this repository contains the **technical foundation**: Symfony 8.2 on PHP 8.6, served by FrankenPHP (built-in Caddy server) under Docker, with PostgreSQL 18, a home page and a database health check endpoint.

## Requirements

- Docker and Docker Compose v2 (`docker compose version`)
- `make` (optional, the equivalent commands are shown)

## Getting started

```bash
make build      # or: docker compose build --pull
make up         # or: docker compose up -d --wait
```

On first startup, the container runs `composer install` before starting the server (one to two minutes; the healthcheck allows up to five). Then:

- Application: https://localhost (Caddy generates a local certificate: accept the browser warning, or trust the local certificate authority, see below)
- PHP and database status: https://localhost/health (returns `{"status":"ok","database":"ok"}`, or HTTP 503 with `"status":"degraded"` if the database is unreachable)
- PostgreSQL: `localhost:5432`, database `app`, user `app`, password `app`

Stop: `make down` (database data is kept in the `database_data` volume).

## Make commands

All commands run inside the `php` container through `docker compose exec`, so the environment must be running (`make up`). Run `make` on its own to list the documented targets.

### Environment

| Command | Purpose |
|---|---|
| `make build` | Build the images (`docker compose build --pull`) |
| `make up` | Start the environment in the background and wait until it is healthy |
| `make down` | Stop the environment (the database volume is kept) |
| `make logs` | Follow the logs of all services |
| `make sh` | Open a shell in the FrankenPHP container |

### Symfony and Composer

| Command | Purpose |
|---|---|
| `make console c="debug:router"` | Run a Symfony console command |
| `make cc` | Clear the Symfony cache (dev and test) |
| `make composer c="require symfony/uid"` | Run any Composer command |
| `make install` | `composer install` |
| `make update` | `composer update` |

To create an entity and its migration: `make console c="make:entity"`, then `make console c="make:migration"` and `make console c="doctrine:migrations:migrate"`. Pending migrations are also applied automatically when the container starts.

### Tests

| Command | Purpose |
|---|---|
| `make db-test` | Create the test database (`app_test`) if it does not exist |
| `make phpunit` | Run the PHPUnit tests (`tests/`) |
| `make behat` | Run the Behat scenarios (`tests/Behat/features/`) |
| `make test` | All of the above: `db-test`, then `phpunit`, then `behat` |

### Code quality

| Command | Purpose |
|---|---|
| `make phpcs` | Check the code style with PHP CS Fixer (Symfony rules), without changing anything |
| `make phpcsfix` | Fix the code style |
| `make phpstan` | Warm up the dev cache, then run PHPStan (level 6, with the Symfony, Doctrine and PHPUnit extensions) |
| `make quality` | `phpcsfix`, then `phpstan` |
| `make qa` | Full quality control: `quality`, then `test` |

Note: `make quality` and `make qa` **rewrite files** to fix the code style. Use `make phpcs` if you only want to check.

The tool configurations are in `.php-cs-fixer.dist.php`, `phpstan.dist.neon`, `phpunit.dist.xml` and `behat.dist.php`.

## Docker architecture

| Service | Image | Purpose |
|---|---|---|
| `php` | `dunglas/frankenphp:1-php8.6-alpine` (`Dockerfile` at the root) | FrankenPHP 1.14: PHP 8.6 and the Caddy web server in the same container, with automatic HTTPS and HTTP/3. Extensions: intl, mbstring, pdo_pgsql, zip, plus Composer (OPcache is built into PHP since 8.5; PECL extensions such as apcu would have to be installed with PIE) |
| `database` | `postgres:18-alpine` | Database |

The Caddy configuration is in `docker/frankenphp/Caddyfile`, the PHP settings in `docker/frankenphp/conf.d/`.

Ports 80 and 443 can be changed from the command line, for example if another server is already using them: `SERVER_NAME=:80 HTTP_PORT=8080 make up` serves the application over plain HTTP at http://localhost:8080. `DB_PORT=5433` changes the PostgreSQL port.

To get rid of the HTTPS warning, export Caddy's local certificate authority, then import it into your system or browser:
`docker compose cp php:/data/caddy/pki/authorities/local/root.crt ./caddy-root.crt`

Local overrides go in `compose.override.yaml` (ignored by Git).

## Technical decisions

1. **PHP 8.6 and Symfony 8.2**: latest stable versions as of December 2026. Symfony 8.2 is not an LTS release (maintained until July 2027); we plan to move to Symfony 8.4 LTS when it is released (November 2027).
2. **PostgreSQL 18, without PostGIS for now**: restaurants are fetched live from OpenStreetMap (Overpass API, open data, attribution "© OpenStreetMap contributors" required). Only the restaurants used in events are stored in the database, with their OSM id. If we later need to import whole areas (performance, team ratings, advanced filters), we will add a Symfony import command and switch to the `postgis/postgis` image.
3. **FrankenPHP**: classic mode in development (code reloaded on each request), worker mode in production.
4. **API-first backend**: API Platform exposes the data to a separate front end (not Twig). The front-end framework is still to be chosen.
5. **Development environment only for now**: the production image (code copied into the image, `APP_ENV=prod`, OPcache without revalidation, worker mode) will be built at the end of the project.
6. **Local database credentials** (`app`/`app`): local use only. Proper secrets will be set up for the dev and production environments.

## Planned next steps

- CI with GitHub Actions: run the full quality control (`make qa`: PHP CS Fixer, PHPStan, PHPUnit, Behat) on every push and pull request.
- API Platform to expose the data, and a separate front end (framework to be chosen).
- `Restaurant`, `Event` and `Registration` entities, and authentication for team members.
- Restaurant search: query OpenStreetMap live (Nominatim to geocode an address, Overpass to find nearby restaurants) with a cache, behind a provider interface so another source can be plugged in later. Show cuisine type, price range and a link to the website/menu when OSM has them.
- A calendar (FullCalendar or similar) to create events and sign up for them.
- Later, if needed: a Symfony command to import the restaurants of an area into the database, with PostGIS.
- At the end: the production image (FrankenPHP worker mode) and continuous deployment (CD).
