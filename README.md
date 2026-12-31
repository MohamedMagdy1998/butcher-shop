# Butcher Shop

A TypeScript starter for an online butcher shop. The customer storefront and the admin panel share one Express API and one PostgreSQL database.

Both React apps intentionally render a blank page. Products, catalog management, orders, authentication and business tables are still to be implemented. The only API endpoint checks database connectivity.

| Directory | Purpose | Stack | Local URL |
| --- | --- | --- | --- |
| [store](store/) | Customer storefront | React 19, Vite, TypeScript | [Store](http://localhost:5173) |
| [admin](admin/) | Catalog and product administration | React 19, Vite, TypeScript | [Admin](http://localhost:5174) |
| [server](server/) | Shared API and database access | Node.js 24, Express 5, TypeScript, pg | [Health check](http://localhost:4000/api/health) |

## Quick start with Docker

Install Git and Docker Desktop with Linux containers, or Docker Engine with Compose v2. Docker builds the apps from source, so you can skip installing Node.js on the host.

### Windows PowerShell

Run these commands once to clone the repository to drive G and generate two local passwords. Use an empty destination.

```powershell
git clone https://github.com/MohamedMagdy1998/butcher-shop.git G:\butcher-shop
if ($LASTEXITCODE -ne 0) { throw "Git clone failed" }
Set-Location G:\butcher-shop -ErrorAction Stop
if (!(Test-Path .env)) {
  @("POSTGRES_PASSWORD=$([guid]::NewGuid().ToString('N'))", "APP_DB_PASSWORD=$([guid]::NewGuid().ToString('N'))") | Set-Content .env -Encoding ascii
}
docker compose up --build -d
```

### Linux or macOS

```sh
git clone https://github.com/MohamedMagdy1998/butcher-shop.git && cd butcher-shop || exit 1
if [ ! -e .env ]; then
  (umask 077 && printf 'POSTGRES_PASSWORD=%s\nAPP_DB_PASSWORD=%s\n' "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" > .env)
fi
docker compose up --build -d
```

If you already have the source, start in the repository root. You can also copy [.env.example](.env.example) to `.env` and set two different, long random passwords. Keep `.env` out of Git.

## How the services connect

```text
Store  5173 -> Nginx ─┐
                      ├─ /api/* -> Express (server:4000) -> PostgreSQL (db:5432)
Admin  5174 -> Nginx ─┘
```

[Docker Compose](docker-compose.yaml) starts PostgreSQL first. Express waits for PostgreSQL, and the two web services wait for Express. Each Nginx container serves a Vite production build. Use relative URLs such as `fetch('/api/health')` in both React apps. Vite proxies the same requests during local development.

Open the health check through the [store](http://localhost:5173/api/health), the [admin panel](http://localhost:5174/api/health) and the [API](http://localhost:4000/api/health). A successful `SELECT 1` returns HTTP 200 with `{"status":"ok"}`. A database connection failure returns HTTP 503.

| Command | Effect |
| --- | --- |
| `docker compose ps` | Show service status |
| `docker compose logs -f server db` | Follow API and database logs |
| `docker compose up --build -d` | Rebuild and restart after source changes |
| `docker compose down` | Stop the stack and keep database data |

## Database

The image is pinned to `postgres:19.0-alpine`. PostgreSQL 19.0 was the latest stable release when the project was created. See the [official release list](https://www.postgresql.org/support/versioning/) and [PostgreSQL 19 release notes](https://www.postgresql.org/docs/19/release-19.html).

The `postgres_data` volume persists data under `/var/lib/postgresql`. On first initialization, [init.sql](server/db/init.sql) creates a non-superuser role named `butcher_app` in the `butcher_shop` database. The API uses `APP_DB_PASSWORD`. The database administrator uses `POSTGRES_PASSWORD`.

Changing an environment variable later does not change a password stored in PostgreSQL. Rotate the role password in PostgreSQL and update the matching secret together. Back up the volume before changing major versions. Running `docker compose down -v` deletes the volume.

## Local development

Use Node.js 24.12+ and npm. The three apps use npm workspaces and one root lockfile. With the root `.env` in place, start only the database to free the application ports for development.

```sh
docker compose down
docker compose up -d --wait db
npm ci
```

From the root, run each command in a separate terminal.

```sh
npm run dev --workspace=server
npm run dev --workspace=store
npm run dev --workspace=admin
```

Edit [store/src/App.tsx](store/src/App.tsx) and [admin/src/App.tsx](admin/src/App.tsx) to build the interfaces. Add API routes in [server/src/index.ts](server/src/index.ts). The database pool lives in [server/src/db.ts](server/src/db.ts).

## Quality checks

| Command | Scope |
| --- | --- |
| `npm run lint` | Type-aware ESLint rules, React Hooks, Fast Refresh and zero warnings |
| `npm run typecheck` | Strict TypeScript checks for all three apps and the lint configuration |
| `npm run check` | Lint and type checks without producing build files |
| `npm run build` | Lint, check types and compile all apps into their respective `dist/` directories |

Docker runs the same build checks before producing the runtime images.

## Hostinger VPS

Use a VPS with Docker Compose v2. Deploy the full Git repository and select [docker-compose.yaml](docker-compose.yaml) in the root. The build needs the Dockerfile, app sources, Nginx configuration and database initialization file.

1. Set fresh `POSTGRES_PASSWORD` and `APP_DB_PASSWORD` secrets on the VPS before first startup.
2. Run `docker compose up --build -d` from the checkout or deploy the Compose project through Docker Manager.
3. With a reverse proxy running on the VPS host, route the store domain to `127.0.0.1:5173` and the admin subdomain to `127.0.0.1:5174`. Enable HTTPS. Override `STORE_PORT` or `ADMIN_PORT` if the ports are occupied.
4. Check `/api/health` on both domains. Keep ports 4000 and 5432 private. Restrict admin access before adding or publishing management features.

The default port bindings are loopback-only. A reverse proxy running inside Docker needs a shared network with the web services and should use `store:80` and `admin:80` on that network.
