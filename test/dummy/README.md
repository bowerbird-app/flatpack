# FlatPack Dummy Application

This is a Rails 8 application that demonstrates the FlatPack component library and hosts a thin Recording Studio API + OAuth + MCP stack for integration demos.

## Purpose

This dummy app serves as:
- A testing environment for the FlatPack gem during development
- A demo/showcase of FlatPack components
- Reference implementation showing how to integrate FlatPack into a Rails app
- A host wiring demo for Recording Studio Users, Admin, API, OAuth Connect, MCP, and locale switching (see `docs/recording_studio_dummy.md` and `docs/i18n.md`)

## Setup

The dummy app is configured to use the checked-in FlatPack snapshot at `vendor/flat_pack`.

**Requirements:** Ruby `>= 3.3`, Postgres, and Redis.

Default Postgres:

- host `localhost`, user/password `postgres`/`postgres`
- development DB `flatpack_dummy_development`
- test DB `flatpack_dummy_test`

### Quick Setup

Run the setup script to automatically install all dependencies and prepare the app:

```bash
bin/setup --skip-server
```

This will:
- Install all Ruby gem dependencies (including the vendored FlatPack snapshot)
- Prepare the database
- Build Tailwind CSS assets
- Clear logs and temporary files

### Manual Installation Steps

1. **Install dependencies:**
   ```bash
   bundle install
   ```

2. **Setup the database:**
   ```bash
   bin/rails db:prepare db:seed
   ```

3. **Build Tailwind CSS:**
  ```bash
  bundle exec tailwindcss -i app/assets/stylesheets/application.css -o app/assets/builds/application.css
  ```

  `application.css` re-exports `application.tailwind.css` (tokens stay in `flat_pack/variables`; no `--color-fp-*` fork).

4. **Start the server:**
   ```bash
   bin/rails server
   ```

5. **Visit the app:**
   Open http://localhost:3000 in your browser

Public FlatPack demos stay at `/demo` without login. Sign in at `/users/sign_in` with `admin@admin.com` / `Password123!` for Admin, OAuth, and MCP demos. Signed-in `/studio` uses the Recording Studio host sidebar shell (`flat_pack_sidebar`). From `/studio`, **Registered apps** switches to the Admin root and opens the OauthClient list. Opening `/admin` while a workspace root is selected still yields a blank `403` — use the root switcher or the studio button.

## FlatPack Integration

The dummy app demonstrates proper FlatPack installation:

### 1. Gemfile Configuration

The FlatPack gem is loaded from the checked-in vendor directory:

```ruby
gem "flat_pack", path: "vendor/flat_pack"
```

### 2. Stylesheet load order

The dummy app loads gem CSS first, then the compiled host Tailwind bundle last (`layouts/_flat_pack_stylesheets.html.erb`):

```erb
<%= stylesheet_link_tag "flat_pack/variables", "data-turbo-track": "reload" %>
<%= stylesheet_link_tag "flat_pack/application", "data-turbo-track": "reload" %>
<%= stylesheet_link_tag "flat_pack/rich_text", "data-turbo-track": "reload" %>
<%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
```

That is the install-contract set plus the host sheet. `flat_pack/application.css` imports `variables`, `rich_text`, `content_editor`, and `inline_edit` with `@import url(...)`. Propshaft rewrites those to digested files, so the demo does not link `content_editor` or `inline_edit` on its own. The `variables` and `rich_text` tags repeat imports inside `application.css`. The repeat is harmless, and it matches `bin/rails generate flat_pack:install`.

Do not use a bare `@import "flat_pack/variables.css"` in a Propshaft-served stylesheet. The browser requests `/assets/flat_pack/flat_pack/variables.css` and gets a 404. Do not fork tokens as `--color-fp-*` in the Tailwind entry.

Host overrides (for example `[data-theme~="sunrise"] { --brand-hue: 35; --brand-chroma: 0.19; --brand-lightness: 0.52; }`) live in `app/assets/stylesheets/application.tailwind.css` and win because `application` loads last. The same file re-sets `--font-sans` / `--font-mono` and kit `--radius-*` on unlayered `:root` so Tailwind `@layer theme` does not keep `ui-sans-serif` or `--radius-md: 0.375rem`.

### 3. Tailwind Configuration

The Tailwind CSS 4 entrypoint includes both the dummy app and FlatPack component sources:

```css
@import "tailwindcss" source(none);
@source "../..";
@source "../../../../../app";

:root {
  --font-sans: system-ui, "Segoe UI", Roboto, Helvetica, Arial, sans-serif, "Apple Color Emoji", "Segoe UI Emoji";
  --font-mono: ui-monospace, "SF Mono", Menlo, Consolas, "Liberation Mono", monospace;
  --radius-xs: 0.125rem;
  --radius-sm: 0.25rem;
  --radius-md: 0.5rem;
  --radius-lg: 0.75rem;
  --radius-xl: 1.25rem;
  --radius-xxl: 2rem;
  --radius-xxxl: 2.5rem;
  --radius-full: 9999px;
}
```

### 4. Importmap Configuration

FlatPack contributes its importmap pins through the engine's `config/importmap.rb`. The dummy app adds only app-specific pins in `test/dummy/config/importmap.rb`.

Stimulus loads the engine controllers under the `flat-pack--*` identifiers used by component markup.

### 5. Engine Mount

The FlatPack engine is mounted in `config/routes.rb`:

```ruby
mount FlatPack::Engine => "/flat_pack"
```

The dummy also mounts `RecordingStudioInternationalization` so the catalog can switch English/French. The language selector sits in the top nav, immediately left of the theme control. Full-page catalog cache keys include the locale. Kit French lives only in `config/locales/flatpack.fr.yml` — the FlatPack gem ships English only.

## Demo Pages

Sidebar links and the top-nav search field both read from `app/models/demo_catalog.rb`, so they stay in sync.

Long component families are split across focused routes:

- Buttons: `/demo/buttons`, `/demo/links`, `/demo/buttons/pills`, `/demo/buttons/segmented`, `/demo/buttons/groups`, `/demo/buttons/dropdowns`
- Charts: `/demo/charts`, `/demo/charts/types`, `/demo/charts/composition`, `/demo/charts/setup`
- Cards: `/demo/cards`, `/demo/cards/styles`, `/demo/cards/media`, `/demo/cards/composed`
- Collapse and Accordion are separate pages
- Avatar Groups and Chip Groups have their own pages
- Legacy `/demo/inputs` redirects to `/demo/forms`

Top-nav search filters `DemoCatalog.searchable_items` in the browser (`items:` on `FlatPack::Search::Component`). Title matches rank above description matches.

Other useful pages:

- **Home/Demo** (`/`): Overview of available components
- **Search** (`/demo/search`): Local catalog and remote JSON examples
- **Themes** (`/themes`): Live `:root` token catalog (brand → semantic → component aliases)
- **Theme demos** (`/themes/demos/:theme`): Light (`:root` dump), rounded (alias of `:root`), plus override-only dark/ocean

## Development

When developing FlatPack components, update the dummy app snapshot before testing:

1. Making changes to components in the parent `app/components` directory
2. Running `ruby test/dummy/bin/refresh_flat_pack_vendor` from the repository root
3. Rebuilding CSS or restarting the app when the changed assets require it

## Using Components

Example usage in views:

```erb
<%# Button Component %>
<%= render FlatPack::Button::Component.new(
  text: "Click me",
  style: :primary
) %>

<%# Table Component %>
<%= render FlatPack::Table::Component.new do |table| %>
  <% table.column(title: "Name") { |row| row.name } %>
  <% table.column(title: "Email") { |row| row.email } %>
<% end %>
```

## Testing

Run tests from the parent directory:

```bash
cd ../..
bundle exec rake test
```

## Deployment

The dummy app can be deployed to DigitalOcean App Platform with the checked-in example spec at `test/dummy/.do/app.yaml`.

- The default dummy `Gemfile` and `Gemfile.lock` point at the checked-in `vendor/flat_pack` snapshot, so App Platform can use the standard Bundler flow.
- `Gemfile.app_platform` mirrors the same vendored source for manual deploy-specific Bundler use.
- Production primary data stays on Postgres via `DATABASE_URL`
- Production cache uses Solid Cache on SQLite at `storage/production_cache.sqlite3`
- The checked-in App Platform spec runs `rails db:prepare` in the web command so the web instance initializes Postgres and the local SQLite cache database
- Active Job defaults to `async` for the App Platform path, so the demo runs on a single web service by default
- Set `SECRET_KEY_BASE` in App Platform secrets

When FlatPack engine changes should be reflected in App Platform, refresh the vendored engine snapshot and lockfiles:

```bash
cd test/dummy
bin/refresh_flat_pack_vendor
bundle lock
BUNDLE_GEMFILE=Gemfile.app_platform bundle lock
BUNDLE_WITHOUT=development:test BUNDLE_DEPLOYMENT=1 bundle install
git diff --exit-code Gemfile.lock Gemfile.app_platform.lock
```

See [../../docs/deployment_digitalocean.md](../../docs/deployment_digitalocean.md) for the full setup flow.

## Directory Structure

```text
test/dummy/
├── app/
│   ├── assets/
│   │   ├── stylesheets/application.css            # CI/build entry (imports application.tailwind.css)
│   │   ├── stylesheets/application.tailwind.css
│   │   └── tailwind/application.css
│   ├── controllers/pages_controller.rb
│   ├── models/demo_catalog.rb         # Sidebar + top-nav search catalog
│   ├── javascript/controllers/
│   └── views/
│       ├── pages/
│       └── shared/
│           ├── _demo_sidebar.html.erb
│           └── _related_demos.html.erb
├── config/
│   ├── importmap.rb
│   └── routes.rb
├── vendor/flat_pack/                # Checked-in engine snapshot
└── Gemfile                          # References vendor/flat_pack
```
