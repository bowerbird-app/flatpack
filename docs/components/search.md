# Search

## Purpose
Render a search input with optional live-result dropdown backed by local items or a JSON endpoint.

## When to use
Use Search where users need quick keyword filtering in top nav or content surfaces.

## Class
- Primary: `FlatPack::Search::Component`

## Props

| name | type | default | required | description |
|------|------|---------|----------|-------------|
| `placeholder` | String | `"Search..."` | No | Input placeholder text. |
| `name` | String | `"q"` | No | Input `name` and query param key used for live search requests. |
| `value` | String | `nil` | No | Initial input value. |
| `search_url` | String | `nil` | No | Enables remote live search when present. URL is sanitized (safe protocols + relative URLs). Ignored when `items` is present. |
| `items` | Array | `[]` | No | Local results to filter in the browser. Each item is `{ title:, description:, url: }`. Prefer this for static catalogs. Title matches rank above description matches, and description matches whole tokens (`form` matches Forms, not "formatting"). |
| `max_width` | Symbol | `:md` | No | Wrapper max width. Allowed: `:none`, `:md`, `:lg`, `:xl`. |
| `size` | Symbol | `:md` | No | Field size. Allowed: `:sm`, `:md`, `:lg`. `:md` matches the previous default height and type. |
| `min_characters` | Integer | `2` | No | Minimum trimmed query length before results are shown. |
| `debounce` | Integer | `250` | No | Debounce delay in milliseconds for remote requests. Not used for local `items`. |
| `no_results_text` | String | `"No results found"` | No | Empty-state text shown in dropdown when no results match. |
| `collapsible` | Boolean | `false` | No | Rest as a square icon button that grows into this field. The button and the field share `--search-input-radius`. Off leaves a plain field. |
| `collapsed` | Boolean | `true` | No | Starting posture when `collapsible` is on. `false` starts expanded. A present `value` stays open either way. |
| `grow` | Symbol | `:end` | No | Which way the field grows. `:end` keeps the start edge put. `:start` keeps the end edge put, for a control on the trailing side of a toolbar. |
| `round` | Boolean | `false` | No | `true` adds `fp-search--round` and sets `--search-input-radius` to `--radius-full` on any theme. The open field is a pill and the collapsed button is a circle. The inset focus ring follows that radius. `false` leaves the theme token. Rounded sets it to `--radius-full`. Other themes alias `--form-control-radius`. The results dropdown still uses `--menu-radius`. Anything other than `true` or `false` raises `ArgumentError`. Off is the default for collapsible Search too. |
| `submit_on_clear` | Boolean | `false` | No | `true` makes the clear X empty the field, keep focus, dispatch `input`, then call `form.requestSubmit()` when the input is inside a form. Works with Turbo GET forms. Typing the field empty does not submit. Escape, blur, and live search ignore this flag. Off omits `data-flat-pack--search-input-submit-on-clear-value`. Anything other than `true` or `false` raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | No | Standard HTML attributes merged into the wrapper/input (`class`, `id`, `data`, `aria`). `aria: { label: }` names the round button. |

## Slots
None.

## Variants
- Sizes: `:sm`, `:md` (default), `:lg`

## Example

```erb
<%= render FlatPack::Search::Component.new(
  items: [
    {title: "Buttons", description: "Button variants", url: "/demo/buttons"}
  ],
  placeholder: "Search components...",
  size: :lg
) %>
```

Remote live search still works when you need a server query:

```erb
<%= render FlatPack::Search::Component.new(
  search_url: search_results_path,
  placeholder: "Search components..."
) %>
```

Expected live-search response shape:

```json
{
  "results": [
    {
      "title": "Buttons",
      "description": "Button variants and examples",
      "url": "/demo/buttons"
    }
  ]
}
```

The controller also accepts a top-level JSON array instead of `{ "results": [...] }`.

Local `items:` ranking prefers exact title, then title prefix, then title substring, then whole description tokens. Dummy top-nav search uses `items: DemoCatalog.searchable_items`.

## Collapsible toolbar

`collapsible: true` rests the field as a square icon button. The button is `FlatPack::Button` with `icon_only: true`. Its corner is `--search-input-radius`, painted on `.fp-search__toggle`, the same token `.fp-search__input` uses. The button stays square at `--button-round-size-sm` (`2.75rem`), `--button-round-size-md` (`2.75rem`), or `--button-round-size-lg` (`3rem`). A full radius on that square is a circle. Click, Enter, or Space grows the shell to `--search-expanded-width` (capped at the parent's width) and focuses the input.

The open field keeps the plain search padding. Its magnifying glass uses `FlatPack::Button::Component.painted_icon_size` and sits in the same box as the button, so the glyph keeps its size. The toggle is icon-only, so it skips the optical nudge and the glass is centred in the circle. The field icon beside the placeholder keeps `-translate-y-0.5`. `grow: :end` keeps that box on the start edge. `grow: :start` keeps it on the end edge, and the clear button moves to the start edge. A plain field still uses `ICON_SIZES` (`sm` and `md` paint `sm`, `lg` paints `md`).

Rounded sets `--search-input-radius` to `--radius-full`, including when dark is combined with rounded. The square button is a circle and the open field is a pill. Other themes leave the token on `--form-control-radius`. Pass `round: true` on any theme to force the pill. The inset focus ring is on the input, so it follows that radius. The results dropdown stays on `--menu-radius`. The shell height stays on `--button-round-size-*`. Width, min-width, max-width, flex-grow, flex-shrink, flex-basis, and height ease with `--duration-base` and `--easing-standard` in both directions. `prefers-reduced-motion: reduce` drops those transitions.

Escape, a click outside, or blur while the focused field is empty collapses it and returns focus to the button. A click elsewhere leaves an open field alone until that field holds focus. Tabbing to another control collapses an empty field and leaves focus on that control. A typed value stays open. Enter still submits a host form. Search itself is not a form.

`grow: :end` (default) anchors the start edge. `grow: :start` anchors the end edge, so a trailing toolbar slot opens back into the bar. On a narrow row the open width is `min(100%, var(--search-expanded-width))` and the shell can shrink beside a sibling.

```erb
<div class="flex items-center gap-2">
  <%= render FlatPack::Search::Component.new(
    collapsible: true,
    grow: :start,
    round: true,
    placeholder: "Find pages"
  ) %>
  <%= render FlatPack::Button::Component.new(
    icon: "bell",
    icon_only: true,
    round: true,
    aria: { label: "Notifications" }
  ) %>
</div>
```

The button's accessible name is `flatpack.common.search` ("Search"). Pass `aria: { label: }` to replace it. `aria-expanded` and `aria-controls` live on that button. Live search keeps its own `aria-expanded` on the input.

## Clear and submit

Search is not a form. Put it in a host GET or POST form when the X should run that form again with an empty field. Pass `submit_on_clear: true`. The existing clear button stays a `type="button"`. It empties the input, keeps focus, fires `input` for live-search listeners, then calls `this.inputTarget.form?.requestSubmit()`. Typing the field empty still only toggles the X. Omit the flag and the X behaves as it does today.

```erb
<%= form_with url: search_path, method: :get do %>
  <%= render FlatPack::Search::Component.new(
    name: "q",
    value: params[:q],
    submit_on_clear: true,
    placeholder: "Find pages"
  ) %>
<% end %>
```

## Accessibility
When live search is enabled (`items` or `search_url`), the input includes `aria-haspopup="listbox"` and toggles `aria-expanded` as the dropdown opens/closes. `Escape` closes the dropdown. On a collapsible field that is empty, that same Escape then collapses the field.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Live search behavior requires Stimulus controller `flat-pack--search`.
- `collapsible: true` requires Stimulus controller `flat-pack--search-collapse`. Importmap hosts already pin the controllers directory. esbuild, webpack, and Vite hosts register `flat-pack--search-collapse` by hand.
- The field icon is aligned by `FlatPack::Shared::IconComponent` (block SVG; magnifying-glass, plus, and minus are optically nudged beside text). The collapsible toggle is an icon-only button, so that nudge is off and the glass is centred. Add other handle-heavy icons to `IconComponent::OPTICAL_NUDGES` instead of Search CSS.
