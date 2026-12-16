# Color Swatch

## Purpose
Render a circular colour control that shows a colour, optionally names it in a tooltip, and opens the native browser colour picker on click.

## When to use
Use Color Swatch when the person should edit a colour with the native picker — theme editors, brand settings, a single accent well. Compose several pickers in a flex row with kit gap tokens for named roles such as Background, Text, Accent.

To let someone pick one colour from a fixed palette (press-kit covers, accent presets), use `FlatPack::RadioGroup::Component` with `variant: :swatches`. That keeps real radios, one submitted value, and the same circle/ring tokens. Do not wrap either control in `ChipGroup`.

## Class
- Primary: `FlatPack::ColorSwatch::Component`
- Related classes: `FlatPack::Tooltip::Component`, `FlatPack::RadioGroup::Component` (`variant: :swatches` for a fixed palette)

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `color` | String | none | yes | Current colour (American spelling). `#rrggbb` hex is shown, submitted, and used by the native picker. CSS colours and `var(--token)` paint the swatch as that token and are submitted unchanged until the person picks a colour. Invalid values raise `ArgumentError`. |
| `size` | Symbol | `:md` | no | Circle size: `:xs`, `:sm`, `:md`, `:lg`. `:lg` matches a round icon-only `Button` at `:lg` (`--button-round-size-lg`). Invalid values raise `ArgumentError`. |
| `selected` | Boolean | `false` | no | When true, shows a selected ring on the circle. |
| `name` | String | `nil` | no | Optional form field name. Hex colours submit on the native colour input. A CSS variable or other CSS colour submits on a hidden field with this name until the person picks. |
| `value` | String | `nil` | no | Optional submitted-value override. Defaults to `color`. Hex `#rrggbb` is the native input value. A CSS colour is the hidden field value, and the picker hex is resolved in the browser from the painted swatch. |
| `text` | String | `nil` | no | Human label used as tooltip copy and accessible name. |
| `disabled` | Boolean | `false` | no | Disables the native colour input. |
| `show_tooltip` | Boolean | `true` | no | Wraps the circle in `FlatPack::Tooltip::Component` when `text` is present. |
| `tooltip_placement` | Symbol | `:top` | no | Tooltip placement: `:top`, `:right`, `:bottom`, `:left`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes for the root element. `id` is applied to the colour input. |

## Slots
None.

## Variants
- Sizes: `:xs`, `:sm`, `:md`, `:lg`. `:lg` matches a round icon-only `Button` at `:lg`.
- Selected vs idle: selected shows a ring on the circle.
- Click the circle to open the native `<input type="color">` dialog directly — no intermediate panel.

## Public reset
The native colour picker cannot be empty. `reset` restores the swatch face and the submitted field to the server-rendered colour on `data-flat-pack--color-swatch-color-value`. That value is `value:` when present, otherwise `color:`. For `#rrggbb` it is also the picker hex. For a CSS variable or other CSS colour it is that token; the picker hex is resolved with `getComputedStyle` on the swatch and is not submitted until the person picks. Reset does not read the input's value at connect time.

Hosts must not reach into the colour input, hidden field, or swatch face. Dispatch a bubbling event on the Color Swatch root (`[data-controller='flat-pack--color-swatch']`), or call the Stimulus method.

| Trigger | What happens |
|---|---|
| Stimulus `reset` | Restores the face and submitted value to the server colour, fires `color-swatch:change`, then fires `input` and `change` on the colour input. A CSS-colour reset leaves the picker on the resolved hex without submitting it. |
| Event `color-swatch:reset` | Same as `reset`. Wired on the root as `color-swatch:reset->flat-pack--color-swatch#reset`. |
| `event.detail.value` | Optional `#rrggbb`. Sets the picker, the face, and the submitted value to that hex instead of the server colour. A blank string keeps the server colour. Anything else throws. |

`detail.value` accepts only `#rrggbb` (six hex digits, either case). `#rgb`, `rgb()`, and `var(--token)` throw. A CSS colour on `color:` stays on the face after connect. The picker uses the resolved hex so it opens on the colour the swatch shows. Reset puts the CSS token back on the face and in the submitted field.

```js
const swatch = document.querySelector("[data-color-swatch='accent']")
swatch.dispatchEvent(new CustomEvent("color-swatch:reset", { bubbles: true }))
swatch.dispatchEvent(new CustomEvent("color-swatch:reset", {
  bubbles: true,
  detail: { value: "#321100" }
}))
```

```erb
<%= render FlatPack::ColorSwatch::Component.new(
  color: "#321100",
  text: "Accent",
  data: { color_swatch: "accent" }
) %>
<button type="button" data-action="click->host-theme#resetAccent">Reset</button>
```

A sibling button is not inside the Color Swatch controller. Dispatch `color-swatch:reset` on the swatch root from the host controller. A descendant control can use `click->flat-pack--color-swatch#reset` directly.

## Example
```erb
<div class="flex flex-wrap items-start gap-[var(--stack-gap-md)]">
  <%= render FlatPack::ColorSwatch::Component.new(
    color: "#f8f9fa",
    text: "Background",
    name: "theme[background]",
    selected: true,
    size: :lg
  ) %>
  <%= render FlatPack::ColorSwatch::Component.new(
    color: "#333333",
    text: "Text",
    name: "theme[text]",
    size: :lg
  ) %>
  <%= render FlatPack::ColorSwatch::Component.new(
    color: "#321100",
    text: "Accent",
    name: "theme[accent]",
    size: :lg
  ) %>
</div>
```

## Accessibility
- The control is a native `input[type="color"]` covering the circle, with `aria-label` from `text` (or `"Color"`).
- Tooltip content uses `role="tooltip"` via `FlatPack::Tooltip::Component` when `text` is present.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Stimulus controllers: `flat-pack--color-swatch`, and `flat-pack--tooltip` when tooltips are enabled.
- Public action: `reset`. Public event in: `color-swatch:reset`. Public events out: `input` and `change` on the colour input, and `color-swatch:change` on the root.
- Composes `FlatPack::Tooltip::Component` for the name on hover/focus.
