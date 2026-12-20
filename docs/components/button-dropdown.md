# Button Dropdown

## Purpose
Provide a button-triggered action menu with keyboard navigation and managed open/close behavior.
The menu is floated with viewport positioning so it can escape clipped cards, panels, and sidebars.

## When to use
Use Button Dropdown when multiple related actions should be grouped behind a single trigger.

## Class
- Primary: `FlatPack::Button::Dropdown::Component`
- Related classes: `FlatPack::Button::DropdownItem::Component`, `FlatPack::Button::DropdownDivider::Component`, `FlatPack::Button::Dropdown::TriggerState`

## Props
| name | type | default | required | description |
|---|---|---|---|---|
| `text` | String | `nil` | yes | Trigger label. On `icon_only: true`, this is the accessible name (`aria-label`) and is not shown. Pass `""` when `trigger_attributes` already sets `aria-label`. On `icon_only: :below_md`, `text` is required and stays in the trigger. |
| `style` | Symbol | `:default` | no | Trigger style. Built-in button styles plus any name registered with `FlatPack::Button.register_style`. Invalid values raise `ArgumentError`. |
| `size` | Symbol | `:md` | no | Trigger size. Delegates to `FlatPack::Button::Component` (`:sm`, `:md`, `:lg`, and icon-only `:xs`). `:xs` without `icon_only: true` raises `ArgumentError`. |
| `round` | Boolean | `false` | no | `true` uses `FlatPack::Button::Component::ROUND_RADIUS_CLASS` (`--button-round-border-radius`). A label becomes a pill. `icon_only: true` also applies `ROUND_ICON_ONLY_SIZES`, so the trigger is a circle. `false` keeps `--button-border-radius`. Anything other than `true` or `false` raises `ArgumentError`. |
| `mobile_full_width` | Boolean | `true` | no | Below 768px the open menu spans the viewport minus `--overlay-edge-offset` on the left and the right. `top` and `max-height` still come from the trigger and the placement. At 768px and above the menu keeps its compact width. `false` keeps that compact width on a phone too. Anything other than `true` or `false` raises `ArgumentError`. |
| `icon` | String/Symbol | `nil` | no | Optional leading icon on the trigger, passed through to `FlatPack::Button::Component`. A trusted `<svg` string works the same as on Button. `icon_only: true` and `icon_only: :below_md` need this or a `leading` slot. Passing both `icon:` and `leading` raises `ArgumentError`. |
| `icon_variant` | Symbol, nil | `nil` | no | `:outline`, `:solid`, `:mini`, or `:micro` on the leading icon. Omit to use `default_icon_variant`. The chevron stays on that default. Unknown names raise `ArgumentError`. |
| `icon_style` | Symbol, nil | `nil` | no | `nil` inherits the trigger text. `:primary`, `:success`, `:warning`, or `:danger` colour the leading icon the same way as Button. The chevron stays the trigger text colour. Unknown names raise `ArgumentError`. |
| `icon_only` | Boolean, Symbol | `false` | no | `true` hides the label, drops the chevron, and uses Button `ICON_ONLY_SIZES`. `:sm`, `:md`, and `:lg` add `fp-hit-target`. `:xs` adds `fp-hit-slop` so the painted trigger stays about 32px and the tap stays 44px. Needs an icon or a `leading` slot, and an accessible name (`text:` or `trigger_attributes: { aria: { label: } }`). Always pass an `aria-label`. A blank name raises `ArgumentError`. Leave about 12px before the next `:xs` control or the tap areas overlap. `:below_md` is a labelled trigger from `md` up, with the chevron. Below `md` the label is `max-md:sr-only`, the chevron is `max-md:hidden`, and the trigger uses the same icon-only classes as `true` for that size, with a `max-md:` prefix. `text:` is required. `:xs` with `:below_md` raises `ArgumentError`. |
| `show_chevron` | Boolean | `nil` | no | Omitted or `nil` shows the chevron on a labeled trigger and hides it when `icon_only: true`. `icon_only: :below_md` still shows it from `md` up and hides it below `md`. `false` hides it at every width. `true` with `icon_only: true` raises `ArgumentError`. |
| `chevron` | String, Symbol | `"chevron-down"` | no | Trailing icon when the chevron is shown. It sits in Button's trailing slot (a span around the svg). The default rotates when the menu opens. Another Heroicon name sits in that same slot and does not rotate. A symbol is accepted. Anything else raises `ArgumentError`. Ignored when the chevron is hidden. |
| `disabled` | Boolean | `false` | no | Disables trigger interaction and applies disabled styling. |
| `placement` | Symbol | `:bottom_right` | no | Menu placement: `:bottom_right`, `:bottom_left`, `:top_right`, `:top_left`; invalid values raise `ArgumentError`. |
| `max_height` | String or nil | `nil` | no | CSS length such as `"384px"`. Sets `--dropdown-max-height` on the menu. Omit it and that variable is not emitted. The menu grows with its items, CSS-capped at `calc(100dvh - var(--dropdown-viewport-margin, 2rem))`, then the open controller tightens the cap to the space toward the placement (8px gap plus `--overlay-edge-offset`). Pass a length to keep a fixed cap and skip that JS cap. |
| `trigger_attributes` | Hash | `{}` | no | HTML attributes on the trigger. Use `aria: { label: }` for an icon-only name when `text` is blank. `aria-haspopup` and `aria-expanded` stay on the button. A host `style:` string, `href`, `method`, and `target` are dropped and are not copied onto the trigger. `size`, `text`, `icon`, and the other Button option keys are dropped the same way, so they do not replace the dropdown's own options. `type` and `title` still land on the button. |
| `menu_class` | String | `nil` | no | Extra classes on the menu. Kit menu classes stay. Omit it and the menu classes stay the same. |
| `menu_attributes` | Hash | `{}` | no | Extra HTML attributes on the menu. `class` and `data-controller` merge. `aria-hidden` and the Stimulus menu target stay. A pure action list stays `role="menu"`. A menu that contains `menu_form` is `role="dialog"` instead. A host `role` is dropped. In development that drop is written to the log. A host `style:` string is joined after `--dropdown-max-height` when `max_height:` is set. Omit `max_height:` and a host `style:` is the only inline style. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes for wrapper. |

## Slots
Use `menu_item` and `menu_divider` as the slot builders (without a `with_` prefix).

| name | type | required | description |
|---|---|---|---|
| `leading` | slot | no | `with_leading`. Forwarded to the trigger Button as its `leading` slot. Use it for an Avatar. It replaces `icon:`. The slot sizes the avatar and scales its type with the box, so two-letter initials stay inside the circle. Below `md` when `icon_only: :below_md`, and whenever `icon_only: true`, it fills the round trigger. Pass `show_tooltip: false` on the Avatar. |
| `trigger_label` | slot | no | A `renders_one` slot. Replaces the visible trigger label in place (`with_trigger_label`). The trigger stays a Button. `text:` stays the accessible name when `icon_only: true`, and the collapse header. Omit the slot and the trigger shows `text:`. |
| `trigger_state` | slot | no | `with_trigger_state(id:, style:, label:, press: nil)`. Renders a hidden node inside the dropdown root (not in the menu) with `data-style`, `data-press`, `data-label`, and the `triggerState` target. `press` comes from `FlatPack::Button::StyleRegistry` unless you pass `press:` (`:flat` or `:raised`). An unknown style or press raises `ArgumentError`. `with_trigger_label` stays the label slot. Pass the same initial `style:` and `text:` as this node so the first paint matches. |
| `menu_item` | slot | no | Adds `FlatPack::Button::DropdownItem::Component` entries. |
| `menu_divider` | slot | no | Adds `FlatPack::Button::DropdownDivider::Component` separators. |
| `menu_html` | method | no | Places already-rendered HTML in the menu, in call order with `menu_item`, `menu_divider`, and `menu_form`. Button Group uses it for each overflow child's `menu_row`. A hand-written `role="menuitem"` in that HTML still runs its outer `data-action` after the menu moves to `document.body`, even without `data-flat-pack-dropdown-item`. |
| `menu_form` | slot | no | Places a form in the menu. The panel becomes `role="dialog"` (not `role="menu"`), and items are not `menuitem`. Each item has `data-flat-pack-dropdown-item`, so an outer `data-action` still runs. The form wrapper has no `menu`, `menuitem`, or `none` role. Clicks, Tab, and focus inside that wrapper do not close the menu. Escape still closes. A nested Dropdown inside the form keeps its own menu roles. A `form` in `menu_html` closes the menu unless it sets `data-flat-pack-dropdown-keep-open`. |

`menu_item` props:

| name | type | default | required | description |
|---|---|---|---|---|
| `text` | String | `nil` | yes | Item label text. |
| `description` | String, nil | `nil` | no | Optional second line under the label. Muted (`--surface-muted-content-color`) and smaller (`text-xs`). The item sets `aria-describedby` to that line, including when the item is disabled or has an icon or a badge. A host `aria-describedby` is kept and this id is added. The phone and overflow collapse copies use their own description ids, and those copies point `aria-describedby` at the copy's id. Anything other than a String or `nil` raises `ArgumentError`. |
| `icon` | String/Symbol | `nil` | no | Optional leading Heroicon name. Menu items do not paint a raw `<svg` string; the trigger does, through Button. |
| `icon_position` | Symbol | `:start` | no | `:start` paints the icon before the label. `:end` renders the icon after the label and pushes it to the trailing edge with `ms-auto` (one class, so a host class on that icon wins). Unknown names raise `ArgumentError`. |
| `keep_open` | Boolean | `false` | no | `true` keeps the menu open when this item is used, including when the item submits `url:`. The item stays `role="menuitem"`. Anything other than `true` or `false` raises `ArgumentError`. |
| `icon_variant` | Symbol, nil | `nil` | no | `:outline`, `:solid`, `:mini`, or `:micro` on that icon. Omit to use `default_icon_variant`. Unknown names raise `ArgumentError`. |
| `icon_style` | Symbol, nil | `nil` | no | `nil` inherits the item text. `:primary`, `:success`, `:warning`, or `:danger` use the button icon tokens. Unknown names raise `ArgumentError`. |
| `badge` | String | `nil` | no | Optional badge content. |
| `badge_style` | Symbol | `:primary` | no | Badge style: `:default`, `:primary`, `:secondary`, `:success`, `:warning`, `:danger`, `:info`; invalid values raise `ArgumentError` when badge is present. |
| `href` | String | `nil` | no | Link destination. Sanitized via `FlatPack::AttributeSanitizer`; unsafe URLs raise `ArgumentError`. Pass `href:` or `url:`, not both. |
| `target` | String | `nil` | no | Link `target`. Forwarded on the desktop item and on the phone or overflow collapse copy. |
| `rel` | String | `nil` | no | Link `rel`. When `target` is `_blank` and `rel` is omitted, both copies use `noopener noreferrer`. |
| `copy_text` | String | `nil` | no | Copies this string with `flat-pack--clipboard` and toast feedback. The item is a button. Combining `copy_text:` with `href:` or `url:` raises `ArgumentError`. Desktop and collapse copies both get the clipboard controller. |
| `url` | String | `nil` | no | Form action. Same allowlist as `href`. The item stays a submit button with the menu-item classes, `role="menuitem"`, and `data-flat-pack-dropdown-item`. The form is `class="contents"` with `data-turbo`. Unsafe URLs raise `ArgumentError`. |
| `method` | Symbol, nil | `nil` | no | Form verb when `url:` is set. Defaults to `:post`. `:get`, `:post`, `:put`, `:patch`, `:delete`. The form `method` is `get` or `post`. Other verbs add a `_method` field. `:get` skips the CSRF token and the override. Without `url:`, `method:` raises `ArgumentError`. |
| `params` | Hash, nil | `nil` | no | Hidden fields for `url:`. Keys become input names. Nested hashes use `name[key]`. Arrays use `name[]`. Needs `url:`. |
| `turbo` | Boolean | `true` | no | Sets `data-turbo` on the form. `false` sets `data-turbo="false"`. Anything other than `true` or `false` raises `ArgumentError`. |
| `disabled` | Boolean | `false` | no | Makes item non-focusable and non-interactive. A disabled `url:` item is a disabled submit button. |
| `destructive` | Boolean | `false` | no | Applies destructive visual treatment. |
| `**system_arguments` | Hash | `{}` | no | HTML attributes for item element. Custom `data` attributes stay on the desktop item and on the collapse copy. Collapse copies do not add `data-flat-pack-dropdown-item`. |

## Variants
- Position variants: `:bottom_right`, `:bottom_left`, `:top_right`, `:top_left`. The menu is `fixed` and positioned from the trigger rectangle, including a small icon-only trigger. `place` in `flat_pack/positioning.js` keeps the requested corner (`flip: false`). The gap is 8px. The viewport clamp reads `--overlay-edge-offset`, and an oversized menu sticks to that edge. Below 768px, `mobile_full_width: true` (the default) sets `left` to that edge and `width` to the viewport minus the edge on both sides. `top_*` and `bottom_*` still set `top` and `max-height` from the trigger. Resize to 768px or above clears the inline width. `mobile_full_width: false` leaves the compact width at every viewport. Without `max_height:`, the controller also sets `max-height` to the space on that side so the menu scrolls instead of running off-screen. `--dropdown-viewport-margin` (default `2rem`) is the CSS fallback before JS measures. Scroll and resize while open run the same placement. Disconnect removes those listeners.
- Trigger visual variants come from button `style`, `size`, `round`, and `icon_only`, including host-registered button styles.
- A later restyle replaces the `trigger_state` node. The controller sets `data-fp-style` on the existing trigger, swaps `fp-button-flat` / `fp-button-raised` from `data-press`, writes the visible label, and sets `aria-label` on the trigger. A `role="dialog"` menu gets that `aria-label` too. A missing or unknown `data-style` or `data-press` is left alone. The controller does not derive press from the style name. The trigger element is not replaced, so a menu portaled to `document.body` stays open and focus stays where it is.

## Example
```erb
<%= render FlatPack::Button::Dropdown::Component.new(text: "Actions", placement: :bottom_right) do |dropdown| %>
  <% dropdown.menu_item(text: "Edit", href: edit_post_path(@post)) %>
  <% dropdown.menu_divider %>
  <% dropdown.menu_item(text: "Delete", destructive: true) %>
<% end %>
```

Publish and unpublish post. `keep_open: true` leaves the menu open. The phone menu from `menu_row` submits the same form.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(text: "Actions") do |dropdown| %>
  <% dropdown.menu_item(
    text: "Publish",
    icon: "check-circle",
    url: publish_post_path(@post),
    method: :patch,
    params: { state: "live" },
    keep_open: true
  ) %>
  <% dropdown.menu_item(
    text: "Unpublish",
    icon: "x-circle",
    url: unpublish_post_path(@post),
    method: :patch,
    destructive: true,
    keep_open: true
  ) %>
<% end %>
```

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Publish",
  icon: "check-circle",
  icon_variant: :solid,
  icon_style: :success
) do |dropdown| %>
  <% dropdown.menu_item(text: "Publish now", icon: "check-circle", icon_variant: :solid, icon_style: :success, href: "#") %>
  <% dropdown.menu_item(text: "Unpublish", icon: "x-circle", icon_style: :danger, href: "#") %>
<% end %>
```

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "",
  icon: "ellipsis-vertical",
  style: :ghost,
  size: :sm,
  show_chevron: false,
  trigger_attributes: {
    title: "Conversation actions",
    aria: { label: "Conversation actions" }
  }
) do |dropdown| %>
  <% dropdown.menu_item(text: "Search conversation", icon: "magnifying-glass", href: "#") %>
  <% dropdown.menu_item(text: "Archive", icon: "folder", href: "#") %>
<% end %>
```

A round heart on a photo. `text` is the accessible name. The chevron stays off.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Add to list",
  icon: "heart",
  icon_only: true,
  round: true,
  size: :lg,
  style: :primary
) do |dropdown| %>
  <% dropdown.menu_item(text: "Favorites", icon: "heart", href: "#") %>
  <% dropdown.menu_item(text: "Weekend", icon: "calendar", href: "#") %>
<% end %>
```

`:xs` matches the icon-only button. The painted trigger is about 32px. The tap area stays 44px, so leave about 12px before the next control. Pass an `aria-label`.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Share",
  icon: "share",
  icon_only: true,
  round: true,
  size: :xs,
  trigger_attributes: { aria: { label: "Share" } }
) do |dropdown| %>
  <% dropdown.menu_item(text: "Copy link", href: "#") %>
<% end %>
```

A workspace switcher. Below `md` the avatar is the trigger. From `md` up the name and the chevron come back. The disabled row explains itself. `placement: :bottom_right` keeps the menu's right edge on the trigger.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Northwind",
  icon_only: :below_md,
  round: true,
  style: :ghost,
  placement: :bottom_right
) do |dropdown| %>
  <% dropdown.with_leading do %>
    <%= render FlatPack::Avatar::Component.new(initials: "NW", alt: "", show_tooltip: false) %>
  <% end %>
  <% dropdown.menu_item(text: "Northwind", href: "#") %>
  <% dropdown.menu_item(
    text: "New workspace",
    icon: "plus",
    disabled: true,
    description: "Ask an admin to add one."
  ) %>
<% end %>
```

An account menu. `icon_only: true` keeps the avatar as the whole trigger. `text:` is the accessible name. The menu is right-aligned under the trigger.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Account",
  icon_only: true,
  round: true,
  style: :ghost,
  placement: :bottom_right
) do |dropdown| %>
  <% dropdown.with_leading do %>
    <%= render FlatPack::Avatar::Component.new(initials: "AL", alt: "", show_tooltip: false) %>
  <% end %>
  <% dropdown.menu_item(text: "My profile", href: "#") %>
  <% dropdown.menu_item(text: "Sign out", url: sign_out_path, method: :delete) %>
<% end %>
```

Square icon trigger. Omit `round` and the theme corner stays.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Add",
  icon: "plus",
  icon_only: true,
  size: :lg,
  style: :secondary
) do |dropdown| %>
  <% dropdown.menu_item(text: "Photo", href: "#") %>
  <% dropdown.menu_item(text: "Note", href: "#") %>
<% end %>
```

Restyle the trigger after a submit. The response replaces the state node. The trigger stays the same element, so an open menu stays open.

```erb
<%= render FlatPack::Button::Dropdown::Component.new(text: "Draft", style: :secondary) do |dropdown| %>
  <% dropdown.with_trigger_state(id: "publish-status-state", style: :secondary, label: "Draft") %>
  <% dropdown.menu_item(text: "Published", keep_open: true) %>
<% end %>
```

```erb
<%= turbo_stream.replace "publish-status-state" do %>
  <%= render FlatPack::Button::Dropdown::TriggerState.new(
    id: "publish-status-state",
    style: :success,
    label: "Published"
  ) %>
<% end %>
```

`TriggerState` writes `data-press` from the style registry (`secondary` is `flat`, `success` is `raised`). Pass `press: :flat` or `press: :raised` to set it yourself. Give the item `keep_open: true`, or put the form in `menu_form`, so the click does not close the menu. A keep-open submit stays focused: Turbo's default submitter disables the button, and the controller turns that off so the blur does not close the menu. The demo at `/demo/buttons/dropdowns#publish-status` posts and replaces that node.

Host menu classes and a trigger label, with no subclass:

```erb
<%= render FlatPack::Button::Dropdown::Component.new(
  text: "Lists",
  placement: :bottom_left,
  menu_class: "min-w-[18rem]",
  menu_attributes: { id: "add-to-list-menu" }
) do |dropdown| %>
  <% dropdown.with_trigger_label { "Lists · 3" } %>
  <% dropdown.menu_item(text: "Favorites", icon: "heart", icon_position: :end, href: "#") %>
  <% dropdown.menu_form do %>
    <form>
      <%= render FlatPack::TextInput::Component.new(name: "name", label: "New list") %>
      <%= render FlatPack::Button::Component.new(text: "Add", size: :sm, style: :primary, type: "submit") %>
    </form>
  <% end %>
<% end %>
```

## Collapsing button group
`menu_row` is the menu form used by [Button Group](button-group.md). `collapse: :menu` uses it in the phone menu. An overflow menu uses it when this dropdown did not stay in the row. It renders this dropdown as [Menu Collapse](menu-collapse.md): `text` and `icon` are the header, and the menu items sit underneath. The header icon uses this dropdown's `icon_variant` and `icon_style`. Each item's `icon_variant` and `icon_style` paint that nested row. The collapse rows reuse each item's menu data, and a rendered item icon when that icon is already drawn. The wide control stays this dropdown. A dropdown that is the group's direct child takes the segment shape on its root. The trigger copies that box. The group does not style the trigger itself. A described item in that collapse copy gets its own description id.

An item with `url:` is a form in that phone menu too. `method:`, `params:`, and `turbo:` match the open menu. The submit button keeps `fp-menu-collapse__item`. `keep_open: true` sets `data-flat-pack-dropdown-keep-open` on that button, so the overflow menu stays open when the form submits. Link items keep `target` and `rel`. `copy_text:` items stay buttons with the clipboard controller. Custom `data` attributes merge with `fp_style` and `data-flat-pack-dropdown-keep-open`.

## Accessibility
- Trigger uses `aria-haspopup="true"` and toggles `aria-expanded`.
- When a `trigger_state` node connects, its `data-label` becomes the trigger `aria-label` and the visible label. A dialog menu (`menu_form`) gets the same `aria-label`. A `role="menu"` keeps its own name. The trigger button is not replaced.
- `icon_only: true` sets `aria-label` from `text` unless `trigger_attributes` already has one. The visible label is omitted. A blank `text` and a blank label raise `ArgumentError`. A `leading` slot does not change `aria-haspopup`, `aria-expanded`, or the trigger keydown actions.
- `icon_only: :below_md` leaves `text` in the trigger as `max-md:sr-only`. It does not set `aria-label` from that text.
- An item `description` is a second line. The item points at it with `aria-describedby`, including a disabled item. The collapse copy of that item uses a different description id and points at that copy.
- A pure action list uses `role="menu"`; items use `role="menuitem"`; the divider uses `role="separator"`.
- An item with `url:` is a form (`class="contents"`) around a submit button. The button keeps the menu-item classes, `role="menuitem"`, `data-flat-pack-dropdown-item`, and `data-flat-pack-dropdown-keep-open` when `keep_open: true`. The menu stays `role="menu"`. This is separate from `menu_form`. Submitting that button blurs it (Turbo disables the control while the request runs) and leaves focus on the document. That blur does not close the menu. Moving focus from the item to another control still does.
- A menu that contains `menu_form` uses `role="dialog"` with `aria-modal="false"` and an accessible name from `text`. When `text` and the trigger label are blank, the name is `flatpack.button_group.menu` (Menu). Items in that dialog are not `menuitem`. The form is not wrapped in `role="menu"`, `role="menuitem"`, or `role="none"`. The trigger uses `aria-haspopup="dialog"`.
- Keyboard behavior supports `Escape`, arrow navigation, `Home`, and `End`. Escape on an open menu calls `preventDefault` and `stopPropagation`, so a parent `FlatPack::Modal` stays open. `Enter` and `Space` on the trigger open the menu. The trigger's `data-action` includes `keydown.enter` and `keydown.space` beside `click`. Those keydowns cancel the button's follow-up click, and a repeated key is ignored, so the menu opens once. A later mouse click still toggles it. An action menu then focuses the first item. A dialog focuses the first visible form field (a hidden input such as `authenticity_token`, and a disabled control, are skipped), or the first item when the panel has no field. `Tab` closes a `role="menu"` and returns focus to the trigger, including when the item is `keep_open`. `Tab` in a `role="dialog"` leaves the panel open while the next stop is still inside it. Tabbing past the last stop closes the dialog and returns focus to the trigger. A keep-open control, including the form wrapper, does not close on `Tab`.
- Menu origin follows placement (`top right`, `top left`, `bottom right`, or `bottom left`). Enter/exit uses `--duration-base` with `--easing-enter` / `--easing-exit` and scale-95, not scale-0. A close in flight can reverse.

## Dependencies
- FlatPack install generator setup (`rails generate flat_pack:install`).
- Stimulus controller: `flat-pack--button-dropdown`.
