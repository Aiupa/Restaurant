# Restaurants autour de soi

Application Symfony pour trouver les restaurants autour d'une position donnée et organiser des restaurants d'équipe (calendrier d'événements avec inscriptions).

Ce dépôt contient pour l'instant le **socle technique** : Symfony 8.2 sur PHP 8.6, servi par FrankenPHP (serveur Caddy intégré) sous Docker, avec PostgreSQL 18, avec une page d'accueil et un point de contrôle de la base.

## Prérequis

- Docker et Docker Compose v2 (`docker compose version`)
- `make` (facultatif, les commandes équivalentes sont indiquées)

## Démarrage

```bash
make build      # ou : docker compose build --pull
make up         # ou : docker compose up -d --wait
```

Au premier démarrage, le conteneur lance `composer install` (une à deux minutes). Ensuite :

- Application : https://localhost (Caddy génère un certificat local : acceptez l'avertissement du navigateur, ou faites confiance à l'autorité locale, voir plus bas)
- État PHP et base : https://localhost/health (renvoie `{"status":"ok","database":"ok"}`)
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
| `php` | `dunglas/frankenphp:1-php8.6-alpine` (`Dockerfile` à la racine) | FrankenPHP 1.14 : PHP 8.6 et serveur web Caddy dans le même conteneur, HTTPS et HTTP/3 automatiques. Extensions apcu, intl, opcache, pdo_pgsql, zip, et Composer |
| `database` | `postgres:18-alpine` | Base de données |

La configuration Caddy est dans `docker/frankenphp/Caddyfile`, les réglages PHP dans `docker/frankenphp/conf.d/`.

Les ports 80 et 443 se changent en ligne de commande, par exemple si un autre serveur les occupe : `SERVER_NAME=:80 HTTP_PORT=8080 make up` sert l'application en HTTP simple sur http://localhost:8080. `DB_PORT=5433` change le port de PostgreSQL.

Pour supprimer l'avertissement HTTPS, exportez l'autorité locale de Caddy puis importez-la dans votre système ou navigateur :
`docker compose cp php:/data/caddy/pki/authorities/local/root.crt ./caddy-root.crt` Les surcharges locales vont dans `compose.override.yaml` (ignoré par Git).

## Choix supposés (à valider)

1. **PHP 8.6 et Symfony 8.2** : dernières versions stables au 19 décembre 2026 (PHP 8.6.1, Symfony 8.2.2). Symfony 8.2 n'est pas une version LTS : maintenue jusqu'en juillet 2027. Pour viser la stabilité longue, la prochaine LTS sera Symfony 8.4 (novembre 2027).
2. **PostgreSQL 18** plutôt que MySQL/MariaDB : il permet d'ajouter PostGIS plus tard pour les recherches géographiques (« restaurants dans un rayon de X km »).
3. **FrankenPHP en mode classique** en développement (chaque requête relit le code). Le mode « worker », plus rapide, est pris en charge nativement par Symfony depuis la 7.4 : il sera activé dans l'image de production.
4. **Application web avec Twig** (pas d'API seule pour l'instant). On pourra ajouter API Platform si un front séparé ou une appli mobile arrive.
5. **Environnement de développement uniquement**. Une image de production (code copié dans l'image, `APP_ENV=prod`, opcache sans revalidation, mode worker) viendra plus tard.
6. **Identifiants de base simples** (`app`/`app`) car c'est un environnement local.

## Prochaines étapes envisagées

- Source des restaurants : API externe (OpenStreetMap/Overpass, Google Places, Yelp…) ou base propre avec PostGIS.
- Entités `Restaurant`, `Evenement`, `Inscription`, et l'authentification des membres de l'équipe.
- Calendrier (FullCalendar ou équivalent) pour créer des événements et s'y inscrire.
