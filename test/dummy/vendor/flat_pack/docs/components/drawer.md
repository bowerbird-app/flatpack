# Drawer

## Purpose
Slide a panel in from the left, right, or bottom for filters, details, or short actions.

## When to use
Use Drawer when the work stays on the current page but needs more room than a popover. Use Modal for a centered blocking dialog. Do not use Drawer in place of `SidebarLayout`.

## Class
- Primary: `FlatPack::Drawer::Component`

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `id` | String | none | yes | DOM id. Triggers open with `data-drawer-id` matching this value. |
| `title` | String | `nil` | no | Header title when the `header` slot is omitted. |
| `side` | Symbol | `:right` | no | Edge: `:left`, `:right`, or `:bottom`. |
| `size` | Symbol | `:md` | no | Width for left/right (`:sm` / `:md` / `:lg`) or height for bottom. |
| `close_on_backdrop` | Boolean | `true` | no | Close when the dimmed backdrop is clicked. |
| `close_on_escape` | Boolean | `true` | no | Close on Escape. |
| `scrollbar` | Symbol | `:hidden` | no | `:hidden` hides the body bar. `:visible` uses the browser bar. Anything else raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes merged into the overlay root. |

## Slots
| name | type | required | description |
|---|---|---|---|
| `header` | method/slot | no | Replaces the title text area. |
| `body` | method/slot | no | Scrollable panel body. A hidden bar is a named region ("Drawer") in the tab order, so the body scrolls from the keyboard. The width is `--pane-scrollbar-width`. A fade on `--pane-scroll-fade-size` marks the edge that has more content. |
| `footer` | method/slot | no | Action row. |

Use `drawer.header` / `drawer.body` / `drawer.footer`. There is no `with_` prefix.

## Variants
- Edge via `side`.
- Size via `size`.

## Example
```erb
<%= render FlatPack::Button::Component.new(text: "Open filters", data: { "drawer-id": "filters-drawer" }) %>

<%= render FlatPack::Drawer::Component.new(id: "filters-drawer", title: "Filters", side: :left) do |drawer| %>
  <% drawer.body do %>
    <p>Narrow the list without leaving the page.</p>
  <% end %>
  <% drawer.footer do %>
    <%= render FlatPack::Button::Component.new(text: "Apply", data: { action: "click->flat-pack--drawer#close" }) %>
  <% end %>
<% end %>
```

## Accessibility
- Renders `role="dialog"`, `aria-modal="true"`, and `aria-labelledby` when a title or header is present.
- A click on the dimmed backdrop closes when `close_on_backdrop` is on. The check is `isBackdropClick` in `flat_pack/click_outside.js`: the target is the backdrop element. A click inside the panel is not. Escape close stays on this controller.
- Focus moves into the panel; Tab cycles inside through `trapTab` in `flat_pack/focus_trap.js`; close restores the trigger. An empty panel focuses the panel. Tab does not pull focus back in from outside the panel. The close control is a ghost icon-only Button. `.fp-drawer__close` maps `--drawer-close-icon-*` onto `--button-ghost-*`. The glyph sits at the start of the hit area and is centered on the cross axis. The action stays `flat-pack--drawer#close`.
- Body scroll lock shares the same count key as Modal (`flatPackModalLockCount`).
- Overlay and `.fp-drawer-body` use `overscroll-behavior: contain`. The panel uses `.fp-overlay-pad`.
- Enter uses `--duration-slow` / `--easing-enter`; exit uses `--duration-base` / `--easing-exit`. Reduced motion fades without a slide. Motion writes the Tailwind v4 `translate` property (not `transform`).
- Opening moves the overlay onto `document.body` so `--z-drawer` (70) can sit above the mobile sidebar (`--z-modal`, 50). A hidden `data-fp-drawer-slot` marker holds the original place. Stimulus reconnect after the move does not restore the overlay while it is still on `document.body`; close puts it back.

## Dependencies
- Stimulus controller: `flat-pack--drawer`.
- Tokens alias Modal: `--drawer-backdrop-color`, `--drawer-surface-color`, `--drawer-border-color`, `--drawer-title-color`, `--drawer-body-color`, `--drawer-close-icon-color`, `--drawer-close-icon-hover-color`, `--drawer-backdrop-blur`.
