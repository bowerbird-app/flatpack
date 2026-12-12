# FlatPack AI Entry Point

Use this directory when FlatPack is being installed, inspected, or consumed by external AI tooling.

## Retrieval order

1. Read `docs/ai/install_contract.json`
2. Read `docs/components/manifest.yml`
3. Read `docs/installation.md`
4. Read `README.md`
5. Read the specific component doc under `docs/components/`

## Install commands

```bash
bundle install
bin/rails generate flat_pack:install
bin/rake flat_pack:contract
bin/rake flat_pack:verify_install
```

## Runtime contract commands

```bash
bin/rake flat_pack:contract
bin/rake flat_pack:verify_install
```

## Canonical artifacts

- `docs/ai/install_contract.json`: machine-readable host-app integration contract
- `docs/components/manifest.yml`: docs and AI reading order for the repo inventory
- `docs/components/DOC_FORMAT.md`: normalized component doc structure
- `docs/installation.md`: human-readable installation guide
- `docs/i18n.md`: English kit copy under `flatpack.*`; hosts provide other languages. `FlatPack::Copy.t` uses English when the active locale has no `flatpack.*` value

The running inventory is `FlatPack::ComponentCatalog` (HTTP `GET /recording_studio_api/api/v1/flatpack/components` on a host that registers those endpoints, including this dummy). `manifest.yml` is not the runtime catalog. `list` is skinny records plus `meta`. `show(name)` adds `parameters`, `slots`, and `examples` from the component doc `## Example` section. A parameter may include `default` when the `initialize` kwarg is a JSON-safe literal. The key is omitted when that default is unknown. Catalog copy comes from the first path segment's family markdown (`DOC_KEYS`, then `docs/components/<family>.md`). `DOC_PATH_OVERRIDES` is the exception list. Today that is only `text/component.rb` → `docs/components/text.md`. Other `text/*` files still use `text-stream.md`.

## Shape

Radius is a theme dimension, same pattern as `--space-*`. The moderate scale (`--radius-xs` through `--radius-xxxl`, plus `--radius-full`) lives on bare `:root`. `--radius-xxl` is `2rem` (32px). `--radius-xxxl` is `2.5rem` (40px). A host Tailwind entry re-sets that full scale on unlayered `:root` (`--radius-xs: 0.125rem; --radius-sm: 0.25rem; --radius-md: 0.5rem; --radius-lg: 0.75rem; --radius-xl: 1.25rem; --radius-xxl: 2rem; --radius-xxxl: 2.5rem; --radius-full: 9999px;`). `@theme` registers the names only. Component tokens such as `--button-border-radius`, `--button-group-radius`, `--form-control-radius`, `--form-control-round-radius`, `--search-input-radius`, `--badge-radius`, `--card-radius`, `--menu-radius`, and `--modal-radius` alias a step. `--button-round-border-radius` is the opt-in Button `round:` corner and stays `--radius-full` on every theme. `--form-control-round-radius` is the opt-in single-line field `round:` corner and stays `--radius-full` on every theme. `TextArea` does not accept `round:`. `--search-input-radius` aliases `--form-control-radius`. Search `round: true` sets it to `--radius-full`. `[data-theme~="rounded"]` turns buttons, the outlined button group, badges, tabs, and the chat composer into pills. Form controls use `--form-control-radius`, which is `1rem` (16px) on rounded and `--radius-md` otherwise. Chips and menu item highlights stay `--radius-md`. The rounded sidebar highlight is `--radius-md`. The floating panel stays `--radius-xxxl`. Cards, menus, and modals step up to `--radius-xl`. Dark and ocean inherit the moderate shape. A nested color theme such as `data-theme="harbor"` inside a rounded page keeps that rounded shape, because `[data-theme]` does not restate the moderate radii. The moderate shape is `harbor` on the root, with no `rounded` ancestor. See `docs/theming.md`.

## Stacking

Page layers are tokens on `:root, [data-theme]` in `flat_pack/variables.css`. `--z-overlay` is 1 and stays inside `.fp-overlay` (`isolation: isolate`), so a badge on a later card cannot cover the top nav. `--z-top-nav` is 20. `content_scroll: :behind` uses `calc(var(--z-top-nav) + 10)`. `--z-dropdown` is 40 (Select, Search, Popover, Combobox, and Bottom Nav). `--z-scrim` is 48 (the sidebar backdrop and a modal's frost) and sits above the FAB. `--z-fab` is 45 and replaces `--fab-z-index`. An open modal moves to `document.body`, so the frost and the dialog cover the sidebar and the top nav. `--z-modal` is 50 (Modal, the mobile sidebar, Tooltip, Command palette, Lightbox, and Button Dropdown). `--z-toast` is 60. `--z-drawer` is 70 (Drawer and Icon picker). `--z-skip-link` is 100. See `docs/theming.md`.

## Notes

- A layout `background` stretches `FlatPack::Backdrop::Component` to the shell. The shell is at least one viewport tall. Page Layout and Sidebar Layout `scroll: :page` grow the photo with the page. Sidebar Layout `scroll: :pane` keeps the photo on the locked shell while the main pane scrolls. See `docs/components/backdrop.md`, `docs/components/page_layout.md`, and `docs/components/sidebar_layout.md`.
- Treat the installed gem as the primary source of truth.
- Prefer the verification command over manual file inspection.
- Use component docs for examples only after the install contract and manifest have been read.