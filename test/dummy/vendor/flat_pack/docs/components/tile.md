# Tile

## Purpose
A square thumbnail for a grid, such as a cloud file import. Tick a file, or open a folder.

## When to use
Use Tile inside [Grid](grid.md) when each cell is a file or folder. The square is always 1:1. A photo of any size crops to fill it. A file with no picture uses an icon in that same square.

Use [Media](media.md) when the picture keeps its own width and height. Use [Card](card.md) for a titled block. Use [Avatar](avatar.md) for a person. Use [Picker](picker.md) for a searchable list, not a thumbnail grid.

## Class
- Primary: `FlatPack::Tile::Component`
- Related classes: `FlatPack::Grid::Component`, `FlatPack::Shared::IconComponent`

## Props

| name | type | default | required | description |
|------|------|---------|----------|-------------|
| `label` | String |  | yes | Accessible name. Shown under the square when `caption` is true. Blank and HTML-safe strings raise `ArgumentError`. |
| `src` | String | `nil` | no | Image URL. `http(s)` or a relative URL. Omit it and `icon` fills the square. Anything else raises `ArgumentError`. |
| `alt` | String | `nil` | no | Image alt when `caption` is false. Omit it and the alt is `label`. When `caption` is true the alt is `""`, even if `alt` was passed, so the name is not doubled. Non-strings raise `ArgumentError`. |
| `icon` | String or Symbol | `"document"` | no | Heroicon used when `src` is omitted. `"document"` is the file icon. A folder passes `"folder"`. Unknown names raise `ArgumentError` in development and test. |
| `caption` | Boolean | `false` | no | `true` shows `label` under the square. Anything other than `true` or `false` raises `ArgumentError`. |
| `name` | String | `nil` | no | Checkbox name. Renders a real checkbox and makes the tile its `<label>`. Not with `href`. Blank values raise `ArgumentError`. |
| `value` | String | `"1"` | no | Checkbox value. Used only when `name` is set. |
| `checked` | Boolean | `false` | no | Initial checked state. The ring and check follow `:checked` with no JavaScript. Anything other than `true` or `false` raises `ArgumentError`. |
| `id` | String | `nil` | no | Checkbox id in selection mode. On a link or a static tile it is the root id. Omit it and the checkbox gets a generated id. Non-strings raise `ArgumentError`. |
| `href` | String | `nil` | no | Renders one `<a>` and no checkbox. `http(s)`, `mailto`, `tel`, or a relative URL. Not with `name`. Unsafe URLs raise `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes on the root. There is no `help_text`, `error`, `width`, or `height`. Those raise `ArgumentError`. |

`name` and `href` together raise `ArgumentError`. Omit both for a static square that is not a control.

## Slots
None.

## Variants
- Selection. Pass `name`. The root is a `<label>` around `<input type="checkbox">`. Click and Space toggle it.
- Link. Pass `href`. The root is one `<a>`. Folders use this with `icon: "folder"`.
- Picture or icon. `src` crops with `object-fit: cover`. No `src` draws `icon` in the same square.

The square uses `--media-radius`, which follows `--card-radius`. There is no radius, width, or height argument.

## Example

```erb
<%= render FlatPack::Grid::Component.new(cols: 4, gap: :md) do %>
  <%= render FlatPack::Tile::Component.new(
    src: "/photos/harbour.jpg",
    label: "Harbour",
    caption: true,
    name: "import_ids[]",
    value: "harbour",
    checked: true
  ) %>
  <%= render FlatPack::Tile::Component.new(
    label: "Trips",
    caption: true,
    href: "/folders/trips",
    icon: "folder"
  ) %>
<% end %>
```

A file with no thumbnail, name hidden until you use a screen reader:

```erb
<%= render FlatPack::Tile::Component.new(
  label: "Notes.pdf",
  name: "import_ids[]",
  value: "notes"
) %>
```

## Accessibility
- `label` is the accessible name in both modes.
- With `caption: true`, that name is the visible caption and the image `alt` is `""`.
- With `caption: false` and a picture, the image `alt` is `alt` or `label`. An explicit empty `alt` keeps a visually hidden copy of `label`.
- With `caption: false` and an icon, a visually hidden copy of `label` names the control. The icon is `aria-hidden`.
- Selection mode is a native checkbox inside its label. The tile does not use `role="checkbox"`. Click and Space are the browser's.
- The checked ring and the check mark are `aria-hidden`. They follow `:checked`.
- Keyboard focus draws a `:focus-visible` ring on the tile. A click does not.
- Link mode is one link. It has no checkbox.
- There is no help text and no error, so there is no `aria-describedby`.

## Dependencies
- Flatpack CSS (`.fp-tile` in `flat_pack/application.css`). Reload it. Do not rebuild Tailwind for this component.
- `FlatPack::Shared::IconComponent` when `src` is omitted.
- No Stimulus controller.
