# Trash Button

## Purpose
A two-step delete control: a default trash button that turns into Confirm plus Cancel, so a single click cannot destroy anything.

## When to use
Use this for row actions and other tight delete controls where a modal would be heavy. Use `FlatPack::Button::Component` with `style: :danger` when the action is already behind another confirm step. Opt in per call; existing Button markup is unchanged.

## Class
- Primary: `FlatPack::TrashButton::Component`
- Related classes: `FlatPack::Button::Component`

## Props
| name | type | default | required | description |
| --- | --- | --- | --- | --- |
| `text` | String, nil | `nil` | no | Visible label. Omit for icon-only (accessible name defaults to the `flatpack.trash_button.trash` copy). |
| `confirm_label` | String, nil | locale `Confirm` | no | Label on the danger confirm button. |
| `url` | String, nil | `nil` | no | Form action for confirm. Relative or `http`/`https`/`mailto`/`tel` only. When set, confirm submits like `button_to` (Turbo-friendly). |
| `method` | Symbol | `:delete` | no | Form method when `url` is set. Allowed: `:delete`, `:post`, `:put`, `:patch`, `:get`. |
| `expand` | Symbol | `:right` | no | Where Cancel slides in, so the confirm button stays under the pointer. Allowed: `:right`, `:left`. Use `:left` in a right-aligned table cell. |
| `size` | Symbol | `:md` | no | Same scale as Button: `:sm`, `:md`, `:lg`. Rest, Confirm, and Cancel share that size’s icon-only height. Cancel is the square footprint. |
| `timeout` | Integer, false | `4000` | no | Milliseconds before it returns to rest. `0` or `false` disables auto-revert. |
| `armed` | Boolean | `false` | no | Start on the Confirm + Cancel step. |
| `style` | Symbol, String | `:default` | no | Look of the rest and Cancel buttons. Same names as Button, including styles registered with `FlatPack::Button::StyleRegistry`. Confirm stays `:danger`. `nil` is `:default`. An unknown name raises `ArgumentError`. |
| `turbo_frame` | String, nil | `nil` | no | Sets `data-turbo-frame` on the confirm form. `"_top"` breaks out of a surrounding Turbo Frame, including `FlatPack::Modal::Screen`. Wins over `form_data` when both set a frame. |
| `form_data` | Hash, nil | `{}` | no | Extra `data` attributes on the confirm form. Merged after `turbo: true`, so a caller can override Turbo. The Stimulus form target stays `"form"`. Anything other than a Hash or `nil` raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | Forwarded to the outer group (`class`, `id`, `data`, `aria`). |

## Slots
None.

## Variants
- Icon-only (default) or labelled (`text:`). Rest, Confirm, and Cancel share that size’s icon-only height. Cancel is the square footprint of the icon-only trash control.
- Expand `:right` or `:left`
- Rest, hover/focus (danger tokens), and armed (Confirm + Cancel). The swap is opacity plus Cancel sliding in; the buttons do not scale, so height does not jump.
- Form confirm (`url:`) or JS-only (`flat-pack:trash-button:confirm`)
- Rest and Cancel follow `style:`. Confirm stays danger.
- `#menu_row` is the Button Group menu form of the same control. The wide row keeps the compact chrome. The menu row is full width, shows the label, and still arms before Confirm. The row sets `data-flat-pack-dropdown-keep-open`, so an overflow menu stays open while the control arms or cancels.

## Example
```erb
<%= render FlatPack::TrashButton::Component.new(url: take_path(@take)) %>
```

Labelled, expanding left in a row:

```erb
<%= render FlatPack::TrashButton::Component.new(
  text: "Trash",
  url: take_path(@take),
  method: :delete,
  expand: :left,
  size: :sm
) %>
```

Inside a navigable modal screen, send the confirm form to the top window:

```erb
<%= render FlatPack::TrashButton::Component.new(
  url: take_path(@take),
  turbo_frame: "_top"
) %>
```

Ghost rest and Cancel, for an outlined Button Group:

```erb
<%= render FlatPack::ButtonGroup::Component.new(variant: :outlined) do |group| %>
  <% group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm)) %>
  <% group.button(FlatPack::TrashButton::Component.new(style: :ghost, size: :sm, url: take_path(@take))) %>
<% end %>
```

JS-only callers listen on the group:

```js
element.addEventListener("flat-pack:trash-button:confirm", (event) => {
  event.preventDefault() // skip the form submit when `url:` is set
})
```

## Accessibility
Icon-only uses an accessible name (`text:` or the locale trash copy). Hover and keyboard focus both use the theme danger button tokens. Clicking the trash control moves focus to Confirm. Cancel, Escape, or a click outside returns focus to the trash control. A polite live region announces the armed and restored states. Confirm ignores clicks for 300ms after it appears so a double-click cannot submit. `prefers-reduced-motion` makes the swap instant (`--duration-*` collapses to `0ms`). Rest, Confirm, and Cancel stay one height for the chosen `size:` so arming and cancelling do not jump.

## Dependencies
- FlatPack Button (`style:` at rest and on Cancel, `style: :danger` on confirm). Hover/focus danger colour is scoped to `.fp-trash-button__arm` and does not change other buttons.
- Stimulus controller `flat-pack--trash-button` (`app/javascript/flat_pack/controllers/trash_button_controller.js`).
- Locale keys under `flatpack.trash_button.*` and `flatpack.common.cancel`.
- Rebuild host Tailwind so `sr-only` and `contents` generate. Reload kit CSS and JavaScript.
