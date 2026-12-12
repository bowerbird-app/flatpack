# Per-Page Theme Token References

This document explains how per-page token reference tables are wired into the FlatPack dummy app demo pages (for example `/demo/buttons`, `/demo/popovers`, `/demo/forms/*`).

Token value changes in the central theme source are automatically reflected on all mapped demo pages.

## How It Works

### Token Extraction

Tokens are extracted from:

```
app/assets/stylesheets/flat_pack/variables.css  →  :root, [data-theme] { … }
```

All `--token-name: value;` declarations inside the `:root, [data-theme]` block are read and built into rows with `variable` and `default_value` fields. `@theme inline` only lists the same names as `var(--token)` so Tailwind can emit utilities; dummy tables do not use that block for displayed values.

Named theme overrides live in slim `[data-theme~="…"]` blocks (only tokens that differ from the default). `[data-theme~="rounded"]` sets the spacing scale, the remapped menu shells, and the component radii (pill buttons, 16px form controls, larger shells). `--space-*`, `--density`, and `--radius-*` live on a bare `:root` block after the palette, so demo tables include them. Component radii that rounded changes live on that same block, not on `[data-theme]`, so a nested `data-theme="harbor"` inside a rounded page keeps `--card-radius`, pill buttons, and `--form-control-radius: 1rem`. `--form-control-round-radius` stays `--radius-full` on every theme, including that nested region. The moderate shape is that name on the root, with no `rounded` ancestor. Component aliases that are pure `var(--semantic)` references are defined once on `:root, [data-theme]` and are not re-copied per named theme. That shared selector is what lets a host put `data-theme` on `<body>` and still have `--color-ring` follow `--color-primary`. Primary button paint is not one of those aliases. The button reads `--color-primary` on itself, so a wrapper can rebrand it. Hover is a mix on that button. Overlay dimming is `--overlay-backdrop-color`. On-media chrome is `--overlay-scrim-color`. Overlay item gaps are px: one, two, and three times `--overlay-edge-offset` (`8px`, `16px`, and `24px` at the default), resolved on the item. `:root` does not assign `--overlay-inset-sm`, `--overlay-inset-md`, or `--overlay-inset-lg`. A plain parent sets `--overlay-edge-offset` to move every size. A parent `--overlay-inset-*` token wins for that one size, because the item reads the token and does not set it.

### Controller Mapping

`PagesController` defines a `DEMO_THEME_TOKEN_MAPPINGS` constant that connects page action names to token families:

```ruby
{ action: /\Abuttons\z/, title: "Buttons", patterns: [/\A--button-/] }
```

A `before_action :load_demo_theme_tokens` applies the mapping automatically — no per-page template changes needed.

### Rendering

A shared partial renders the token table section when `@demo_theme_token_rows` is present:

- **Section wrapper**: `test/dummy/app/views/pages/_theme_token_reference.html.erb`
- **Table partial**: `test/dummy/app/views/themes/_token_table.html.erb` (reused from existing theme tooling)
- **Layout hook**: `test/dummy/app/views/layouts/application.html.erb` conditionally renders the section below page content.

## What Syncs Automatically

- Updating token **values** in `variables.css` updates the displayed values on all mapped pages immediately.
- Adding or removing token names under an already-mapped prefix (e.g. `--button-*`) automatically updates those pages.

## What Requires Manual Updates

- Adding a **new token family** (e.g. `--range-*`) requires a new entry in `DEMO_THEME_TOKEN_MAPPINGS`.
- Adding a **new demo page** that should show token references requires a matching action pattern in the mapping.

## Adding a New Mapping Entry

Open `test/dummy/app/controllers/pages_controller.rb` and add to `DEMO_THEME_TOKEN_MAPPINGS`:

```ruby
{ action: /\Amycomponent\z/, title: "My Component", patterns: [/\A--mycomponent-/] }
```

- `action` — regex matched against the controller action name
- `title` — label shown in the section subtitle
- `patterns` — array of regexes matched against token variable names

## Source Files

| File | Role |
|------|------|
| `app/assets/stylesheets/flat_pack/variables.css` | Single source of truth for all token definitions |
| `test/dummy/app/controllers/pages_controller.rb` | `DEMO_THEME_TOKEN_MAPPINGS`, `load_demo_theme_tokens`, `extract_theme_tokens` |
| `test/dummy/app/views/pages/_theme_token_reference.html.erb` | Shared section wrapper partial |
| `test/dummy/app/views/themes/_token_table.html.erb` | Reusable token table partial |
| `test/dummy/app/views/layouts/application.html.erb` | Conditional render of token section |

## Troubleshooting

If the token section does not appear on a demo page:

1. Confirm the page action name matches an entry in `DEMO_THEME_TOKEN_MAPPINGS`.
2. Confirm matching tokens exist inside `:root, [data-theme] { … }` in `variables.css`.
3. Confirm the page is rendered through the standard dummy app layout.
