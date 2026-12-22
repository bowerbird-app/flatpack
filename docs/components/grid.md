# Grid

## Purpose
Lay out block content in responsive CSS grid columns with configurable gaps and alignment.

## When to use
Use Grid for card collections, dashboards, and responsive sections that need predictable spacing and a shared row height. Put [Tile](tile.md) in a grid for a selectable thumbnail, such as a file import. Use `Stack` for a single vertical column. Use `Cluster` for a wrapping horizontal row. Use `Masonry` when portraits and landscapes should keep their own shape and stack without empty holes.

## Class
- Primary: `FlatPack::Grid::Component`
- Related classes: `FlatPack::Grid::Item`, `FlatPack::Tile::Component`

## Props

| name | type | default | required | description |
|------|------|---------|----------|-------------|
| `cols` | Symbol or Integer | `:auto` | No | Column preset. Allowed: `:auto`, `1`, `2`, `3`, `4`, `6`, `12`. `4` is `grid-cols-1 md:grid-cols-2 lg:grid-cols-4`. |
| `gap` | Symbol | `:md` | No | Gap preset. Allowed: `:sm`, `:md`, `:lg`. |
| `align` | Symbol | `:stretch` | No | Item alignment preset. Allowed: `:start`, `:center`, `:stretch`. |
| `span_mode` | Symbol | `:default` | No | How a bare integer `span:` is placed. `:default` starts at the first breakpoint with enough columns. `:proportional` keeps the same fraction of the row at every breakpoint (`span: 2` on `cols: 4` is `col-span-1 lg:col-span-2`). A hash, including `base:`, is still emitted as written. Unknown names raise `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | No | Standard HTML attributes merged into grid container. |

`with_item` / `FlatPack::Grid::Item` props:

| name | type | default | required | description |
|------|------|---------|----------|-------------|
| `span` | Integer, `:full`, or Hash | omit | No | How many columns this cell covers. A bare integer `1`–`12` starts at the first breakpoint where the grid preset has at least that many columns. Later breakpoints with the same count are omitted. A hash, including `base:`, is emitted as written. `:full` is `col-span-full` at `base`. Omit `span:` and the cell is one track wide. A host `col-span-*` class on the item wins over `span:`. |

## Slots
- `with_item` — optional. The slot wrapper is the grid cell and has the class `fp-grid__item`. Pass `span:` to cover more than one column.
Default block content is also accepted: each direct child is a grid item and is not wrapped. You can render `FlatPack::Grid::Item` inside that block. Existing grids that pass children with no `with_item` keep the same markup.

## Variants

| variant | description |
|---------|-------------|
| `cols: :auto` | Responsive preset `grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4`. |
| `cols: 2/3/6/12` | Fixed preset mappings defined in component constants. |
| `cols: 4` | `grid-cols-1 md:grid-cols-2 lg:grid-cols-4`. One column below `md`. |
| `gap: :sm/:md/:lg` | Applies `gap-[var(--stack-gap-sm)]`, `gap-[var(--stack-gap-md)]`, or `gap-[var(--stack-gap-lg)]`. Same presets as Stack and Cluster. |
| `align: :start/:center/:stretch` | Applies `items-start`, `items-center`, or `items-stretch`. `:stretch` is the default. |
| `span: 2` on `cols: :auto` | `sm:col-span-2`. `:auto` is two columns from `sm`. |
| `span: 2` on `cols: 2`, `3`, or `4` | `md:col-span-2`. Those presets are one column until `md`. |
| `span_mode: :proportional` and `span: 2` on `cols: 4` | `col-span-1 lg:col-span-2`. Half of four columns at every width. |
| `span: 3` on `cols: 2` | `md:col-span-2`. The preset never has three columns, so the span clamps to 2 and starts at `md`. |
| `span: {base: 2}` | `col-span-2` only. A hash is not rewritten. |
| `span: {base: 1, md: 2, lg: 8}` | `col-span-1 md:col-span-2 lg:col-span-8`. |

`with_item` passes the column preset into the item. A hand-built `FlatPack::Grid::Item` without `columns:` emits no span class for a bare integer. Pass a hash, including `base:`, when that item should span without a preset.

A span wider than the explicit columns at that breakpoint adds an implicit track sized `auto` (the cell's minimum content, not `1fr`). Later cells flow into that track, so the columns are unequal. `span: :full` is `grid-column: 1 / -1`. Those lines count only the explicit tracks, so the full cell does not cover the implicit one. Pass `base:` when a cell must span on a phone, and only when the preset already has that many base columns (`cols: 6` and `cols: 12` are `grid-cols-2` at base). A non-integer such as `2.5` raises `ArgumentError`.

## Row height

`align: :stretch` is the default. A card rendered straight in the grid already fills the row. `with_item` wraps that card in `.fp-grid__item`. The cell becomes a flex column, and a lone `.fp-card` grows to the row. `FlatPack::Card::Body` is `flex-1`, so the footer sits on the bottom.

`align: :start` and `align: :center` leave the card at its own height.

A cell that holds more than the card, or a cell that is not a card, keeps its own height. An overlay card with `aspect_ratio:` keeps that ratio. An overlay card without `aspect_ratio:` fills the row. Featured cards are not `flex flex-col` on the root. In a stretched cell the inner grid fills the card, and the footer still sits on the bottom. While that card is stacked, the extra height goes to the copy and the photo keeps its own size.

## Example

```erb
<%= render FlatPack::Grid::Component.new(cols: 3, gap: :md, align: :stretch) do %>
  <%= render FlatPack::Card::Component.new(border: :strong) { "Item 1" } %>
  <%= render FlatPack::Card::Component.new(border: :strong) { "Item 2" } %>
  <%= render FlatPack::Card::Component.new(border: :strong) { "Item 3" } %>
<% end %>
```

One cell spanning two columns, then two ordinary cells:

```erb
<%= render FlatPack::Grid::Component.new(cols: 4) do |grid| %>
  <% grid.with_item(span: {base: 1, md: 2, lg: 2}) do %>
    <%= render FlatPack::Card::Component.new(border: :strong) { "Wide" } %>
  <% end %>
  <% grid.with_item do %>
    <%= render FlatPack::Card::Component.new(border: :strong) { "Item 2" } %>
  <% end %>
  <% grid.with_item do %>
    <%= render FlatPack::Card::Component.new(border: :strong) { "Item 3" } %>
  <% end %>
<% end %>
```

Optional drag-reorder pattern in demos can be composed with Stimulus `flat-pack--grid-sortable` by wrapping grid items with `data-flat-pack--grid-sortable-target="item"` and `data-id`. An item added after the controller connects is draggable too. The PATCH body matches the table reorder contract. `items[].id` is the `data-id` string as rendered (`"7"` for an integer primary key, the UUID text for a UUID). `position` stays a number.

## Accessibility
Grid is structural layout only. Accessibility is determined by the semantics of content rendered inside each grid item.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Tailwind must see each `grid-cols-*` and `col-span-*` class as a complete string. `COLUMN_CLASSES` on the grid and `SPAN_CLASSES` on the item are frozen hashes keyed by breakpoint and count. A built name such as `grid-cols-#{count}` is not generated.
- Optional drag-reorder integration uses Stimulus controller `flat-pack--grid-sortable`.
