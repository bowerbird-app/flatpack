# Popover

## Purpose
Render positioned popover content associated with an external trigger element.

## When to use
Use Popover for contextual content such as menus, hints, and quick actions anchored to an existing trigger.

## Class
- Primary: `FlatPack::Popover::Component`

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `trigger_id` | String | `nil` | yes | DOM id of the trigger element that controls/anchors the popover. |
| `placement` | Symbol | `:bottom` | no | Positioning hint: `:top`, `:bottom`, `:left`, `:right`. |
| `gap` | Integer | `12` | no | Pixels between the trigger and the panel. `0` is allowed. A negative number, a float, or a string raises `ArgumentError`. |
| `max_height` | String or nil | `nil` | no | CSS length such as `"9rem"`. Sets inline `max-height` and `overflow-y-auto` on the shell. Omit it and the panel is uncapped. `%` is rejected. A class name, a blank string, or anything that is not a plain length raises `ArgumentError`. |
| `close_on_navigate` | Boolean | `false` | no | When `true`, a plain left-click on an `a[href]` inside the panel hides the popover immediately. Anything other than `true` or `false` raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes for popover wrapper. |

## Slots
| name | type | required | description |
|---|---|---|---|
| `popover_content` (`content`) | slot | yes | Popover body content. |

## Variants
- Placement variants: `:top`, `:bottom`, `:left`, `:right`.

## Example
```erb
<button id="account-trigger" type="button">Account</button>

<%= render FlatPack::Popover::Component.new(trigger_id: "account-trigger", placement: :bottom) do |popover| %>
  <% popover.popover_content do %>
    <div class="space-y-2">
      <%= render FlatPack::Link::Component.new(href: "/profile") { "Profile" } %>
      <%= render FlatPack::Link::Component.new(href: "/settings") { "Settings" } %>
    </div>
  <% end %>
<% end %>
```

## Accessibility
- Popover content wrapper is initialized hidden (`aria-hidden="true"`).
- Ensure trigger is keyboard-focusable and has accessible labeling.
- Open/close uses `--duration-base` with `--easing-enter` / `--easing-exit`, a few pixels of offset, and origin from the trigger. A close in flight can reverse. Escape, an outside click, and a second trigger click use that exit.
- `close_on_navigate: true` hides the panel immediately on a plain unmodified left-click of an `a[href]` inside the panel. The click listener sits on the popover element, so a host can move that element to `document.body` while it is open. Buttons, modified clicks, middle clicks, `target` other than empty or `_self`, `download`, same-page `#` links, and `data-turbo-frame` pointing at a `<turbo-frame>` inside the panel leave it open. A same-page `#` link is a raw `#...` href, or a same origin, path, and query URL whose hash is present and different. A same-path link with no hash still closes, even when the current URL already has a hash. The handler runs on bubble, after child handlers, so `preventDefault` from those children is visible. It does not wait for Turbo Drive on `document`. Turbo always calls `preventDefault` for a visit, and waiting would keep the panel open. A `data-turbo-confirm` click therefore hides the panel before the confirm dialog. Cancel leaves the page where it is, with the panel already closed.
- `turbo:before-cache` and `pagehide` hide an open panel immediately, and they also finish a close that still has a pending timeout. Back navigation and bfcache then restore a closed panel. `open()` after that reset still runs the enter transition.
- The open panel is `position: fixed`. `place` in `flat_pack/positioning.js` uses the `placement` hint (`top`, `bottom`, `left`, `right`), flips to the opposite side when that side does not fit, and clamps the panel to `--overlay-edge-offset`. The gap between the trigger and the panel is `gap:` (default 12px) and does not follow that token.
- `applyFixedPosition` treats `top` and `left` as viewport coordinates. When an ancestor is the fixed containing block, it subtracts that ancestor's padding edge. The ancestor counts when `transform`, `scale`, `translate`, `rotate`, `filter`, `backdrop-filter`, or `perspective` is anything other than `none`, when `contain` includes `paint`, `layout`, `strict`, or `content`, or when `will-change` names one of those. `scale: 1` counts. `scale: none` does not.
- Scroll, resize, a `ResizeObserver` on the trigger, `flat-pack--sidebar-layout:collapse`, and a modal finishing its enter transition all run the same placement while the panel is open. A closed panel waits until the next open. Disconnect removes those listeners and the observer. The panel stays in the tree so clicks reach the controller that owns it.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Stimulus controller: `flat-pack--popover`.
