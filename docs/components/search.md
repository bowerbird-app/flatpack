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
| `items` | Array | `[]` | No | Local results to filter in the browser. Each item is `{ title:, description:, url: }`. Extra string, number, and boolean keys are kept, so a trailing control named `scope` can match `scope`. Prefer this for static catalogs. Title matches rank above description matches, and description matches whole tokens (`form` matches Forms, not "formatting"). |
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
| `modal` | Boolean | `false` | No | Rest as the same square icon button as collapsible Search. Click opens a top-anchored `FlatPack::Modal` with the full-width field (`max_width: :none`). Live results render in the dialog body. Combining `modal: true` with `collapsible: true` raises `ArgumentError`. Anything other than `true` or `false` raises `ArgumentError`. Off leaves a plain field. |
| `**system_arguments` | Hash | `{}` | No | Standard HTML attributes merged into the wrapper/input (`class`, `id`, `data`, `aria`). `aria: { label: }` names the round button. |

## Slots

| name | description |
|------|-------------|
| `trailing` | Content after the input, inside the same shell. Call `with_trailing`. A `<select name="scope">`, a filter button, or anything else the host draws. Search does not grow filter props. Omit the block and the field markup matches a Search with no slot. |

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

`collapsible: true` rests the field as a square icon button. The button is `FlatPack::Button` with `icon_only: true`. Its corner is `--search-input-radius`, painted on `.fp-search__toggle`, the same token `.fp-search__input` uses. The button stays square at `--button-round-size-sm`, `--button-round-size-md`, or `--button-round-size-lg`. A full radius on that square is a circle. Click, Enter, or Space grows the shell to `--search-expanded-width` (capped at the parent's width) and focuses the input.

The open field keeps the plain search padding. Its magnifying glass uses `FlatPack::Button::Component.painted_icon_size` and sits in the same box as the button, so the glyph keeps its size. The field icon and the toggle both skip the optical nudge. The icon span is already centred on the input (`inset-y-0` with `items-center`, or `place-items: center` on `.fp-search__icon`). `-translate-y-0.5` would lift the glass above that centre. `grow: :end` keeps that box on the start edge. `grow: :start` keeps it on the end edge, and the clear button moves to the start edge. A plain field still uses `ICON_SIZES` (`sm` and `md` paint `sm`, `lg` paints `md`).

Rounded sets `--search-input-radius` to `--radius-full`, including when dark is combined with rounded. The square button is a circle and the open field is a pill. Other themes leave the token on `--form-control-radius`. Pass `round: true` on any theme to force the pill. The inset focus ring is on the input, so it follows that radius. The results dropdown stays on `--menu-radius`. The shell height stays on `--button-round-size-*`. Width, min-width, max-width, flex-grow, flex-shrink, flex-basis, and height ease with `--duration-base` and `--easing-standard` in both directions. `prefers-reduced-motion: reduce` drops those transitions.

The open field keeps the X visible even when the input is empty. That X is `flatpack.search.close` ("Close search") while the trimmed query is blank, and `flatpack.search.clear` ("Clear search") while the query has text. Clicking Close collapses the field and returns focus to the search button. Clicking Clear empties the input, keeps the field open, focuses the input, and fires `input`. `submit_on_clear: true` still submits after that clear. A second click on the empty field then closes it. Whitespace-only input counts as empty for both the X and collapse, so the field never sits between clear and close.

Escape, a click outside, or blur while the focused field is empty collapses it and returns focus to the button. A click elsewhere leaves an open field alone until that field holds focus. Tabbing to another control collapses an empty field and leaves focus on that control. A typed value stays open. Enter still submits a host form. Search itself is not a form.

`grow: :end` (default) anchors the start edge. `grow: :start` anchors the end edge, so a trailing toolbar slot opens back into the bar. On a narrow row the open width is `min(100%, var(--search-expanded-width))` and the shell can shrink beside a sibling. With `with_trailing`, the open width is `calc(var(--search-expanded-width) + 8rem)`. The toggle stays on `--button-round-size-*`. The slot sits in the open field, after a hairline, and the collapsed control stays a square or a circle.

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

## Modal toolbar

`modal: true` is for compact and phone toolbars where an inline or collapsible field wraps awkwardly. The resting control is the same icon-only button as collapsible Search. Click, Enter, or Space opens a `FlatPack::Modal` with `align: :start`, so the dialog stays at the top of the viewport and a phone keyboard does not cover the field.

The dialog title is the button's accessible name. The body holds the same Search field at `max_width: :none`. Opening focuses that input, not the close control. Closing returns focus to the button. The overlay uses Modal's frost, focus trap, scroll lock, backdrop close, Escape close, and `turbo:before-cache` cleanup.

Live results (`items:` or `search_url:`) render in the dialog body, under the field. They are not an absolute dropdown, so `overflow-hidden` on the card does not clip them. Tall lists scroll with the modal body. Escape closes an open result list first. A second Escape closes the dialog. Closing the dialog also hides the list.

Search is still not a form. Put `modal: true` inside a host GET or POST form when Enter should submit the query. Opening the dialog moves the overlay to `document.body`, so the field is no longer a descendant of that form. `flat-pack--search-modal` writes the HTML `form` attribute on named controls inside the dialog, pointing at the host form. Enter, and `submit_on_clear: true`, then submit that form in a normal request and in Turbo. Give the host form an `id`, or Search assigns one.

```erb
<div class="flex items-center gap-2">
  <%= render FlatPack::Search::Component.new(
    modal: true,
    items: [
      {title: "Buttons", url: "/demo/buttons"}
    ],
    placeholder: "Find pages",
    min_characters: 1
  ) %>
</div>

<%= form_with url: search_path, method: :get do %>
  <%= render FlatPack::Search::Component.new(
    modal: true,
    name: "q",
    value: params[:q],
    submit_on_clear: true,
    placeholder: "Find pages"
  ) %>
<% end %>
```

## Clear and submit

Search is not a form. Put it in a host GET or POST form when the X should run that form again with an empty field. Pass `submit_on_clear: true`. The existing clear button stays a `type="button"`. It empties the input, keeps focus, fires `input` for live-search listeners, then calls `this.inputTarget.form?.requestSubmit()`. Typing the field empty still only toggles the X. Omit the flag and the X behaves as it does today. On a collapsible field the same X stays visible when the query is empty and then closes the field.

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

## Trailing slot

The slot is generic. Pair it with `FlatPack::Modal` or `FlatPack::ModalFilter` from the host. Search does not open modals and does not count filters.

When the slot is present, the shell owns the border, the background, `--search-input-radius` (including `round: true`), and one inset focus ring. On a collapsible field that chrome sits on `.fp-search__field`, so the resting toggle is unchanged. A `border-left` in `--search-input-border-color` splits the input from the slot. The clear button stays in `.fp-search__query`.

`flat-pack--search` reads named `input`, `select`, and `textarea` controls inside the slot when it searches. Blank values, disabled fields, buttons, and a control whose name is the query param are skipped. A remote `search_url` request adds the rest beside `q`. Local `items` keep a row when it has no matching key, and drop it when the key is set and differs. `change` inside the slot calls `search()` again. A query shorter than `min_characters` still closes the list.

```erb
<%= render FlatPack::Search::Component.new(
  items: [
    {title: "Buttons", url: "/demo/buttons", scope: "controls"},
    {title: "Modal", url: "/demo/modals", scope: "overlays"}
  ],
  placeholder: "Find a component"
) do |search| %>
  <% search.with_trailing do %>
    <select name="scope" aria-label="Scope">
      <option value="">All</option>
      <option value="controls">Controls</option>
      <option value="overlays">Overlays</option>
    </select>
  <% end %>
<% end %>
```

A filter count uses the same slot. The button opens a `FlatPack::Modal`. `FlatPack::ModalFilter` is the same idea when the trigger lives outside the field.

```erb
<%= render FlatPack::Search::Component.new(placeholder: "Search the catalog") do |search| %>
  <% search.with_trailing do %>
    <%= render FlatPack::Button::Component.new(
      text: "Filters",
      type: "button",
      data: {"modal-id": "search-filters"}
    ) do |button| %>
      <% button.with_trailing do %>
        <%= render FlatPack::Badge::Component.new(text: "2", style: :primary, size: :xs) %>
      <% end %>
    <% end %>
  <% end %>
<% end %>
```

## Accessibility
When live search is enabled (`items` or `search_url`), the input includes `aria-haspopup="listbox"` and toggles `aria-expanded` as the dropdown opens/closes. `Escape` closes the dropdown. On a collapsible field that is empty, that same Escape then collapses the field. The collapsible X uses `aria-label` `Clear search` while the query has text and `Close search` while it is empty. A plain field and a modal field keep `Clear search` and hide the X when the input is empty. On a modal field, Escape closes an open list first, then the dialog. Give a trailing `<select>` its own accessible name. The joined shell uses one focus ring for the input and the slot. The modal trigger uses `aria-haspopup="dialog"` and `aria-controls` for the dialog id.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Live search behavior requires Stimulus controller `flat-pack--search`.
- `collapsible: true` requires Stimulus controller `flat-pack--search-collapse`. Importmap hosts already pin the controllers directory. esbuild, webpack, and Vite hosts register `flat-pack--search-collapse` by hand.
- `modal: true` requires Stimulus controllers `flat-pack--search-modal` and `flat-pack--modal`. Importmap hosts already pin the controllers directory. esbuild, webpack, and Vite hosts register `flat-pack--search-modal` by hand.
- The field icon is centred in the input and skips the magnifying-glass optical nudge, the same way an icon-only button does. The collapsible toggle is an icon-only button, so that nudge is off there too. Add other handle-heavy icons to `IconComponent::OPTICAL_NUDGES` instead of Search CSS.
