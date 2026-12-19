# Restaurants autour de soi

Application Symfony pour trouver les restaurants autour d'une position donnée et organiser des restaurants d'équipe (calendrier d'événements avec inscriptions).

Ce dépôt contient pour l'instant le **socle technique** : Symfony 8.2 sur PHP 8.6, sous Docker, avec une page d'accueil et un point de contrôle de la base.

## Prérequis

- Docker et Docker Compose v2 (`docker compose version`)
- `make` (facultatif, les commandes équivalentes sont indiquées)

## Démarrage

```bash
make build      # ou : docker compose build --pull
make up         # ou : docker compose up -d --wait
```

Au premier démarrage, le conteneur PHP lance `composer install` (une à deux minutes). Ensuite :

- Application : http://localhost:8080
- État PHP et base : http://localhost:8080/health (renvoie `{"status":"ok","database":"ok"}`)
- PostgreSQL : `localhost:5432`, base `app`, utilisateur `app`, mot de passe `app`

Arrêt : `make down` (les données de la base sont conservées dans le volume `database_data`).

## Commandes utiles

| Commande | Rôle |
|---|---|
| `make sh` | Shell dans le conteneur PHP |
| `make console c="debug:router"` | Console Symfony |
| `make composer c="require symfony/uid"` | Composer |
| `make db-test && make test` | Crée la base de test puis lance PHPUnit |
| `make logs` | Logs de tous les services |

Pour créer une entité et sa migration : `make console c="make:entity"` puis `make console c="make:migration"` et `make console c="doctrine:migrations:migrate"`.

## Architecture Docker

| Service | Image | Rôle |
|---|---|---|
| `php` | `php:8.6-fpm-alpine` (Dockerfile dans `docker/php`) | PHP-FPM, Composer, extensions intl, pdo_pgsql, opcache, zip |
| `nginx` | `nginx:1.31-alpine` | Serveur web, config dans `docker/nginx/default.conf` |
| `database` | `postgres:18-alpine` | Base de données |

Les ports se changent sans toucher aux fichiers versionnés, via un fichier `.env` lu par Compose ou en ligne de commande : `HTTP_PORT=8000 DB_PORT=5433 make up`. Les surcharges locales vont dans `compose.override.yaml` (ignoré par Git).

## Choix supposés (à valider)

1. **PHP 8.6 et Symfony 8.2** : dernières versions stables au 19 décembre 2026 (PHP 8.6.1, Symfony 8.2.2). Symfony 8.2 n'est pas une version LTS : maintenue jusqu'en juillet 2027. Pour viser la stabilité longue, la prochaine LTS sera Symfony 8.4 (novembre 2027).
2. **PostgreSQL 18** plutôt que MySQL/MariaDB : il permet d'ajouter PostGIS plus tard pour les recherches géographiques (« restaurants dans un rayon de X km »).
3. **Nginx + PHP-FPM** comme demandé, plutôt que FrankenPHP (l'image recommandée par Symfony aujourd'hui), pour coller à l'architecture classique.
4. **Application web avec Twig** (pas d'API seule pour l'instant). On pourra ajouter API Platform si un front séparé ou une appli mobile arrive.
5. **Environnement de développement uniquement**. Une image de production (code copié dans l'image, `APP_ENV=prod`, opcache sans revalidation) viendra plus tard.
6. **Identifiants de base simples** (`app`/`app`) car c'est un environnement local.

## Prochaines étapes envisagées

- Source des restaurants : API externe (OpenStreetMap/Overpass, Google Places, Yelp…) ou base propre avec PostGIS.
- Entités `Restaurant`, `Evenement`, `Inscription`, et l'authentification des membres de l'équipe.
- Calendrier (FullCalendar ou équivalent) pour créer des événements et s'y inscrire.
