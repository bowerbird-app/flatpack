# Badge

## Purpose
Render compact status/count labels with optional dot and removable behavior.

## When to use
Use Badge to annotate items with short labels, status states, or counts.

## Class
- Primary: `FlatPack::Badge::Component`

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `text` | String | `nil` | yes | Badge text content. |
| `style` | Symbol | `:default` | no | Variant style: `:default`, `:primary`, `:success`, `:warning`, `:danger`, `:info`; invalid values raise `ArgumentError`. |
| `size` | Symbol | `:md` | no | Size: `:xs`, `:sm`, `:md`, `:lg`; invalid values raise `ArgumentError`. |
| `dot` | Boolean | `false` | no | Shows small leading dot indicator. |
| `removable` | Boolean | `false` | no | Shows remove button and enables removable behavior. |
| `shape` | Symbol | `:pill` | no | `:pill` (default) is today's badge. `:circle` makes a short count as wide as it is tall, centres the text, and skips the extra top padding. Text wider than that height keeps the height and grows sideways, so it stays a pill. A dot or a remove button widens it the same way. Anything else raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes for badge wrapper. |

## Slots
None.

## Variants
- Styles: `:default`, `:primary`, `:success`, `:warning`, `:danger`, `:info`.
- Sizes: `:xs`, `:sm`, `:md`, `:lg`.
- Shapes: `:pill` (default), `:circle`. `:circle` is for a short count. Longer text grows into a pill of the same height.
- `:xs` and `:sm` use `--badge-leading-xs` and `--badge-leading-sm` (both `1`) instead of the pill leading (`1.5`). Padding grows by `0.25em` on each side so the badge stays the same height. `:xs` shifts `0.5px` of that padding to the bottom, and `:sm` shifts `0.5px` to the top. The rules also require `fp-type-size-xs` or `fp-type-size-sm`, so the sidebar count badge (extra-small padding, small type) keeps the pill leading. `:md` keeps the pill leading and shifts `0.5px` of padding to the top. `:lg` is unchanged.

## Example
```erb
<%= render FlatPack::Badge::Component.new(
  text: "Online",
  style: :success,
  size: :md,
  dot: true,
  removable: false
) %>

<%= render FlatPack::Badge::Component.new(
  text: "Blocked",
  style: :danger,
  size: :md
) %>

<%= render FlatPack::Badge::Component.new(
  text: "8",
  size: :sm,
  shape: :circle
) %>
```

## Accessibility
- Badge text is always visible so color is not the only status signal.
- Removable mode uses a button with `aria-label="Remove"`.
- Remove-button hover uses `--badge-remove-hover-background-color`, which aliases `--chip-remove-hover-background-color`.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Removable mode attaches Stimulus controller `flat-pack--badge`.
- Remove collapses width, height, and opacity on `--duration-slow` / `--easing-exit` via `playCollapseExit`. Reduced motion snaps. Colour hover uses `--duration-fast` / `--easing-standard`.
