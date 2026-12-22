# DigitalOcean Deployment for the Dummy App

This guide deploys the Rails demo app in `test/dummy` to DigitalOcean App Platform. It does not turn the FlatPack gem itself into a hosted service.

## What is already wired in this repository

- `test/dummy/config/puma.rb` starts the web process on the port App Platform provides.
- `test/dummy/config/database.yml` uses Postgres. Production reads `DATABASE_URL` when that variable is set. A catalog-only deploy can omit it.
- `test/dummy/config/environments/production.rb` serves precompiled assets, enables SSL, uses Solid Cache on a SQLite cache database, and defaults Active Job to `async` unless you explicitly opt into another adapter.
- `test/dummy/.do/app.yaml` defines the web service. The checked-in spec binds Postgres and Redis because it also hosts studio, Admin, and MCP.
- `test/dummy/Gemfile` and `test/dummy/Gemfile.lock` are deploy-safe and point at `test/dummy/vendor/flat_pack`.
- `test/dummy/Gemfile.app_platform` and `test/dummy/Gemfile.app_platform.lock` mirror the same vendored source for manual deploy-specific Bundler use.
- `test/dummy/bin/refresh_flat_pack_vendor` refreshes that vendored FlatPack snapshot from the repository root.

## Recommended DigitalOcean resources

- One App Platform app
- One managed Postgres database (`DATABASE_URL`) when you also host login, studio, Admin, MCP, or OAuth
- One managed Redis cluster (`REDIS_URL`) when Action Cable or Sidekiq need it. Production `Rails.cache` uses Solid Cache on SQLite, so Redis is not required for cache or RecordingStudioUser rate limits
- One custom domain if you want a stable public URL

## Required application secrets

Set these in App Platform before the first successful deploy:

- `SECRET_KEY_BASE`: required
- `DATABASE_URL`: optional for a public-catalog-only deploy (`/` and `/demo`). Required for login, `/studio`, Admin, MCP, and OAuth
- `RAILS_SERVE_STATIC_FILES=1`: required so Rails serves Propshaft assets
- `RAILS_FORCE_SSL=true`: recommended
- `ACTIVE_STORAGE_SERVICE=local`: default for the demo app unless you add Spaces-backed storage
- `ACTIVE_JOB_QUEUE_ADAPTER=async`: recommended default unless you run Sidekiq workers
- `REDIS_URL`: required when Action Cable or Sidekiq use Redis
- `RAILS_MASTER_KEY`: optional unless you rely on encrypted credentials

## App Platform setup

1. Create a managed Postgres database and a managed Redis cluster if you host login, studio, Admin, MCP, OAuth, Action Cable, or Sidekiq.
2. Create an App Platform app from this GitHub repository.
3. Point the app at `test/dummy/.do/app.yaml`, or mirror that file in the App Platform UI.
4. Keep the service source directory set to `test/dummy` so App Platform uses the dummy app's default deploy-safe `Gemfile`.
5. If you host those paths, bind the managed database so `DATABASE_URL` is injected, and set Redis as `REDIS_URL`. A catalog-only deploy can skip both.
6. Replace the placeholder secret values from the app spec with your real `SECRET_KEY_BASE` value.
7. Deploy the web service.
8. Verify `https://your-app.example.com/up` returns healthy before checking demo pages.
9. Public FlatPack demos stay at `/` and `/demo` and do not need Postgres. Login, `/studio`, Admin, OAuth, and MCP need a seeded admin user (`bin/rails db:seed`) and `DATABASE_URL`.

## Vendored FlatPack setup

The dummy app's default `test/dummy/Gemfile` points `flat_pack` at the checked-in snapshot under `test/dummy/vendor/flat_pack`.

This avoids both the mutable parent path gem previously used for repo development and the buildpack issues that can occur when App Platform tries to run `bundle exec rake -P` before a git-based dependency is available.

When FlatPack gem code changes in a way that the deployed dummy app should pick up, refresh the vendored snapshot and lockfiles before deploying:

```bash
cd test/dummy
bin/refresh_flat_pack_vendor
bundle lock
BUNDLE_GEMFILE=Gemfile.app_platform bundle lock
```

Commit the updated `vendor/flat_pack` snapshot, `Gemfile.lock`, and `Gemfile.app_platform.lock` along with the app or engine change.

App Platform runs Bundler in deployment/frozen mode. Before you push, confirm the vendored gemspec matches both lockfiles and that a frozen install does not rewrite them:

```bash
cd test/dummy
BUNDLE_WITHOUT=development:test BUNDLE_DEPLOYMENT=1 bundle install
# second run should be a no-op
BUNDLE_WITHOUT=development:test BUNDLE_DEPLOYMENT=1 bundle install
git diff --exit-code Gemfile.lock Gemfile.app_platform.lock
```

If frozen install fails with a path-gem / gemspec mismatch, the vendored snapshot and lockfiles are out of sync — refresh again rather than disabling frozen mode in the app spec.

## Commands used by the checked-in app spec

Web build command:

```bash
bundle install && bundle exec rails assets:precompile
```

Web run command:

```bash
bundle exec rails db:prepare && bundle exec puma -C config/puma.rb
```

The checked-in app spec also sets:

- `BUNDLE_WITHOUT=development:test`
- `ACTIVE_JOB_QUEUE_ADAPTER=async`

## Production notes

- The public FlatPack catalog (`/` and most `/demo` pages) can render without managed Postgres. Collection editor, comments, chat, articles, draggable tables, movable cards, and `/users/sign_in` need Postgres to save and to sign in. Without it they render an in-memory or unavailable state instead of an empty 500.
- `db:prepare` creates a new database, loads the schema, and seeds it. On a database that already exists it only migrates. The run command does not call `db:seed`. Seeding on every boot resets the demo admin password, site names, and OAuth rows, and a seed failure would stop Puma from booting.
- Set `DATABASE_URL` to the managed Postgres URL before deploy. Do not rely on a SQLite file in the app container for the primary database. The checked-in app spec binds Postgres because it hosts login, `/studio`, Admin, MCP, and OAuth.
- Production cache is Solid Cache on `storage/production_cache.sqlite3`. `db:prepare` creates that file and loads `db/cache_schema.rb`. The SQLite cache is local to the web instance and is enough for a single-service demo. Redis stays optional unless Action Cable or Sidekiq need it.
- Seed once, from the dummy app root, when you mean to load demo rows and the sign-in user: `bundle exec rails db:seed`. `db:prepare` already does that the first time it creates the database. An optional App Platform pre-deploy job can run `bundle exec rails db:seed` instead of putting it in the run command. That job needs the owner's approval before it is added. Do not point either command at production unless you mean to.
- Active Storage defaults to local disk, which is ephemeral on App Platform. Uploads do not persist across rebuilds unless you move them to Spaces or another external store.
- Keep the demo on a single web service unless Postgres and Redis are shared external services.
- If you need Sidekiq or multiple services, set `ACTIVE_JOB_QUEUE_ADAPTER=sidekiq` plus `REDIS_URL` against the managed Redis cluster.
- If you want persistent uploads, add a production storage service backed by DigitalOcean Spaces and switch `ACTIVE_STORAGE_SERVICE` to that service name.
- The checked-in app spec disables `deploy_on_push` by default. Enable it if you want every push to `main` to roll out automatically.
- If the deploy starts failing after FlatPack engine changes, refresh `vendor/flat_pack` and regenerate the dummy app lockfiles so the vendored dependency stays aligned with the code you want App Platform to use.
