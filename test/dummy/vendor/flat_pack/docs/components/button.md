# Button

## Purpose
Render a button or link with FlatPack styles, validation, and loading/icon states.

## When to use
Use this for primary and secondary actions in forms, toolbars, dialogs, and list rows.

## Class
- `FlatPack::Button::Component`
- `FlatPack::Button::Pill::Component`

## Props
| name | type | default | required | description |
| --- | --- | --- | --- | --- |
| `text` | String, nil | `nil` | no | Visible label text. Required unless `icon` is provided. On `icon_only: true`, `text` is the accessible name (`aria-label`) and is not shown. On `icon_only: :below_md`, `text` is required. It stays in the button and is visually hidden below the `md` breakpoint. |
| `style` | Symbol | `:default` | no | Built-in: `:default`, `:primary`, `:secondary`, `:ghost`, `:success`, `:warning`, `:danger`. Hosts and gems may register more names with `FlatPack::Button.register_style`. Unknown names raise `ArgumentError`. |
| `size` | Symbol | `:md` | no | `:sm`, `:md`, `:lg`, or icon-only `:xs`. `:xs` with a label raises `ArgumentError`. `:xs` stays out of `SIZES`, so SegmentedButtons, Tabs, and Button::Pill do not accept it. A single-line form field of the same `size` matches this height. Both read `--control-padding-x-*`, `--control-padding-y-*`, and `--control-font-size-*`. `:sm` is `--space-3` / `--space-1` and `--text-xs`. `:md` is `--space-4` / `--space-2` and `--text-sm`. `:lg` is `--space-5` / `--space-3` and `--text-base`. Icon-only padding stays `--button-icon-only-padding-*`. |
| `round` | Boolean | `false` | no | `true` uses `--button-round-border-radius` (`--radius-full` on every theme). A label becomes a pill. `icon_only: true` also sets an equal width and height (`--button-round-size-sm`, `--button-round-size-md`, `--button-round-size-lg`, `--button-round-size-xs`) so the control is a circle at every size. `:xs` is `2rem` with no hit-target floor. `false` keeps `--button-border-radius`. Anything other than `true` or `false` raises `ArgumentError`. A host `rounded-*` class still replaces the radius. |
| `href` | String, nil | `nil` | no | When present, renders an `<a>` via `link_to`. Navigation only. Mutually exclusive with `url`. |
| `url` | String, nil | `nil` | no | Form action. Renders a `<form class="contents">` and one submit button with the usual styles, sizes, and icons. Same allowlist as `href` (`http`, `https`, `mailto`, `tel`, relative). Mutually exclusive with `href`. |
| `method` | Symbol, nil | `nil` | no | On a link, passed to `link_to`. On a form (`url:`), the verb. Defaults to `:post` when `url:` is set and `method:` is omitted. Form verbs: `:get`, `:post`, `:put`, `:patch`, `:delete`. The form `method` attribute is `get` or `post`. Other verbs add a `_method` hidden field. |
| `params` | Hash, nil | `nil` | no | Hidden fields for a form. Keys become input names. Nested hashes use `name[key]`. Arrays use `name[]`. Needs `url:`. |
| `turbo` | Boolean | `true` | no | Sets `data-turbo` on the form, the same flag TrashButton sets. `false` is a full-page submit. Anything other than `true` or `false` raises `ArgumentError`. |
| `target` | String, nil | `nil` | no | Link target, for example `"_blank"`. |
| `icon` | String, nil | `nil` | no | Leading mark, before text (or alone with `icon_only`). A Heroicons v2 name such as `"magnifying-glass"`, `"plus"`, or `"trash"`, a brand mark such as `"github"` or `"instagram"`, including legacy short aliases. A String that starts with `<svg` (after leading whitespace) is painted as markup, the same way `FlatPack::List::Item` does. That string must be trusted host markup, not user input. The kit puts it in a Heroicon-sized box (`w-5 h-5` at `:md`, `w-4 h-4` at `:sm` and icon-only `:xs`, `w-6 h-6` at `:lg`). `icon_variant` and `icon_style` apply to Heroicon and brand-mark names. Do not pass `icon:` when the `leading` slot is set. |
| `icon_variant` | Symbol, nil | `nil` | no | `:outline`, `:solid`, `:mini`, or `:micro`. Omit to use `FlatPack.configuration.default_icon_variant` (`:outline` unless the host changed it). Passed to `FlatPack::Shared::IconComponent` `variant:`. Unknown names raise `ArgumentError`. |
| `icon_style` | Symbol, nil | `nil` | no | `nil` inherits the button text through `currentColor`. `:primary`, `:success`, `:warning`, or `:danger` paint the glyph from `--button-icon-primary-color`, `--button-icon-success-color`, `--button-icon-warning-color`, and `--button-icon-danger-color`. The class mixes that token toward `--fp-button-text` so it stays readable on every button `style`. When `icon_style` matches `style`, the glyph uses the button text colour. Disabled buttons still mute it with `--button-disabled-opacity`. Unknown names raise `ArgumentError`. There is no `icon_class`. |
| `icon_only` | Boolean, Symbol | `false` | no | `true` uses compact icon-only padding and hides visible text. `:sm`, `:md`, and `:lg` grow the painted box with `.fp-hit-target` (44px). `:xs` paints about 32px (`--button-icon-only-padding-xs`, a 1rem icon) and keeps the 44px tap on `.fp-hit-slop`. Requires `text:` or `aria: { label: "…" }`. Always pass an `aria-label`. Adjacent `:xs` buttons need about 12px between them or the 44px tap areas overlap. `:below_md` is a normal labelled button from the `md` breakpoint up. Below `md` the label stays in the button with `max-md:sr-only` (it is not removed and it is not copied to `aria-label`), the trailing slot is `max-md:hidden`, and the control uses the same icon-only padding, hit floor, and circle size as `icon_only: true` for that `size`, written as `max-md:` utilities. `text:` is required. An `icon:` or a `leading` slot is required. `:xs` with `:below_md` raises `ArgumentError`. Anything other than `true`, `false`, or `:below_md` raises `ArgumentError`. |
| `loading` | Boolean | `false` | no | Disables button and shows spinner; text becomes `Loading` when not icon-only. |
| `disabled` | Boolean | `false` | no | Disables a `<button>` without the spinner. `true` sets the `disabled` attribute and uses the same muted opacity as loading. `nil` and `false` leave the control enabled. A link with `href` keeps its `href`. |
| `type` | String | `"button"` | no | Native button type for button mode: `button`, `submit`, `reset`. Form mode (`url:`) always uses `submit`. |
| `align` | Symbol | `:center` | no | `:center` keeps the label in the middle. `:start` left-aligns it and lets the label fill the remaining space (`flex-1 min-w-0`). |
| `lines` | Integer | `1` | no | `1` or `2`. Clamps the label with an ellipsis. `2` top-aligns the row so a wrapped label and the trailing slot share the first line. |
| `cross_align` | Symbol, nil | `nil` | no | Omit it and the row stays as it is today: centred on one line, top-aligned when `lines` is `2`. `:center` centres the icon, the label, and the trailing slot. A long label still wraps to two lines. Anything else raises `ArgumentError`. |
| `current` | Boolean | `false` | no | Marks the control with the neutral active surface (`.fp-button-current`), including a primary button. On a link, also sets `aria-current="page"`. |
| `title` | String, nil | `nil` | no | Full label for the tooltip when `lines` clamps the visible text. |
| `badge` | String, Integer, nil | `nil` | no | A count or short text, drawn as `FlatPack::Badge::Component` at `size: :sm` after the label. `8` and `"New"` both work. `0` is `"0"`. A blank string raises `ArgumentError`. Omit it and the button markup is unchanged. The same chip is in `menu_row`. A trailing slot is still left out of `menu_row`. |
| `badge_label` | String, nil | `nil` | no | Screen-reader text that replaces the bare count, such as `"8 pending"`. Omit it and the badge text is part of the button name (`Access requests, 8`). Pass it and that phrase is the name once. The visible chip stays the count. Needs `badge:`. |
| `badge_style` | Symbol, nil | `:default` | no | A `FlatPack::Badge` style: `:default`, `:primary`, `:success`, `:warning`, `:danger`, or `:info`. `:default` is the neutral chip. Needs `badge:`. Anything else raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | Forwarded HTML attributes/classes/data/aria. |

## Slots
| name | description |
| --- | --- |
| `leading` | Content where the leading icon sits. Set with `with_leading`. The slot uses the Avatar box for that button size (`h-6 w-6` at `:sm`, the same as Avatar `:xs`; `h-8 w-8` at `:md`, Avatar `:sm`; `h-10 w-10` at `:lg`, Avatar `:md`). The first child is stretched to that box and its type scales with it (`36cqi`), so an Avatar's own size and `text-sm` do not win. Two-letter initials, including wide pairs such as `MW`, stay inside the circle. Pass `show_tooltip: false` on an Avatar. The slot is `aria-hidden`. With `icon_only: true`, or below `md` when `icon_only: :below_md`, the slot is `absolute inset-0` and fills the round control. `menu_row` uses the same slot in an icon-sized box (`w-4 h-4` at `:sm` and icon-only `:xs`, `w-5 h-5` at `:md`, `w-6 h-6` at `:lg`) so it lines up with other menu-row icons. `icon:` and `leading` together raise `ArgumentError`. The leading slot replaces the icon. | 
| `trailing` | Fixed-width content at the end of the button (`shrink-0`). A `FlatPack::Badge::Component` with `size: :sm`, or an icon. Set with `with_trailing`. Not supported on `icon_only: true`. With `icon_only: :below_md` the slot stays and is hidden below `md`. |

## Variants
- Built-in styles: `:default`, `:primary`, `:secondary`, `:ghost`, `:success`, `:warning`, `:danger`
- Host-registered styles: any name added with `FlatPack::Button.register_style`
- Sizes: `:sm`, `:md`, `:lg`. Icon-only also accepts `:xs`.
- Round: `round: true` for a pill label or a circular icon-only button. Omit it for the theme corner.
- Render modes: button mode (`type`), link mode (`href`, optional `method`, optional `target`), and form mode (`url`, optional `method`, `params`, `turbo`)
- States: loading, disabled (`disabled: true`), icon + text, icon-only, current (`current: true`)
- `icon_only`: `false` (default), `true`, or `:below_md`
- Icon artwork: a Heroicon name (omit `icon_variant` for the host default, or `:outline`, `:solid`, `:mini`, `:micro`), or a trusted `<svg` string
- Icon colour: omit `icon_style` (button text), or `:primary`, `:success`, `:warning`, `:danger`
- Label alignment: `:center` (default), `:start`
- Label lines: `1` (default), `2`
- Cross alignment: omit it, or `:center`

## Host-registered styles
The seven built-in styles are kit-owned. Do not override `--color-primary` (or other theme tokens) to recolour one button. Register a style to recolour one button. A host or third-party gem registers a named colourway, then paints it with local `--fp-button-*` tokens.

A wrapper is a region brand. Set `--color-primary` and `--color-primary-text` on it. Primary button rest, text, border, hover, and pressed follow. Hover mixes that colour 88% toward black on a light page, and toward white in dark. Pressed mixes at 80%. Saturated colours also lose chroma. `--button-primary-hover-background-color` wins when it is set. Then `--color-primary-hover`. Then the mix. Ocean keeps hover at `oklch(0.42 0.18 220)` unless the wrapper sets `--color-primary-hover`. Set `--color-primary-text` with the brand colour and check AA contrast. White text fails on a light brand such as yellow. CSS cannot pick the text colour. The focus ring stays `--color-ring`, which follows the page `--color-primary` and does not follow the wrapper.

Ruby (initializer or gem engine):

```ruby
FlatPack::Button.register_style(:partner, press: :raised)
```

`press:` is `:raised` (default, shadowed like primary) or `:flat` (inset press like ghost and secondary). Size, radius, focus ring, disabled opacity, and loading stay kit.

CSS loaded after `flat_pack/application`:

```css
[data-fp-style="partner"] {
  --fp-button-background: #635bff;
  --fp-button-hover-background: #0a2540;
  --fp-button-text: #ffffff;
  --fp-button-border: #635bff;
}
```

```erb
<%= render FlatPack::Button::Component.new(text: "Manage billing", style: :partner) %>
```

The button sets `data-fp-style` to the style name. Slot assignment is `[data-fp-style]`. `.fp-button` is still the chrome. Built-in primary reads `--button-primary-*` when a host or the hero overlay sets those pins, and otherwise follows the wrapper `--color-primary` and `--color-primary-text`. Hero press uses the hero hover token. A registered style sets `--fp-button-*` directly and does not change the page theme.

A pill group uses the same `[data-fp-style]` rule. Omitting `style:` leaves the active pill on `--tabs-pill-active-*` (the neutral active surface, no shadow) and does not set `data-fp-style`. Any named style, including `:primary`, adds `fp-pill-button-slots`. That class copies the button slots onto the active pill and restores `--tabs-pill-active-shadow` to `--shadow-md`. A selector that only matches `.fp-button[data-fp-style="partner"]` still paints buttons. Those pill groups need the slots class, which a named pill `style:` adds.

Do not register over a built-in name. Names are a lowercase letter, then letters, numbers, or underscores. Vendor colours (Stripe, Paddle, and the rest) belong in the host or billing gem CSS, not in FlatPack.

The dummy demo registers `:partner` in `config/initializers/flat_pack.rb` and paints it in the host stylesheet. See `/demo/buttons`.

## Pill Group Variant
Use `FlatPack::Button::Pill::Component` when you need the rounded pills styling from the tabs demo as a grouped set of plain link controls for filters, view switches, or segmented navigation outside a tablist.

### Pill Group Props
| name | type | default | required | description |
| --- | --- | --- | --- | --- |
| `items` | Array<Hash> | none | yes | One or more pill definitions. Each item requires `text` and `href`, and may include `id`, `active`, `target`, `class`, `data`, and `aria`. |
| `size` | Symbol | `:md` | no | Padding/text density: `:sm`, `:md`, `:lg` (shared with Tabs via Button size tokens). |
| `style` | Symbol | omitted | no | Active pill colour. Same names as Button `style` above. Omit it for the neutral active surface. `:primary` and every other name use that button colour on the active pill. |
| `indicator` | Symbol | `nil` | no | Omit for today’s instant active swap. `:slide` renders one filled marker that follows the active pill, then follows the link. Unknown names raise `ArgumentError`. |
| `track` | Boolean | `false` | no | `true` draws a group border (`--tabs-pill-list-border-color`), a track fill (`--tabs-pill-list-background-color`, transparent), and inner padding (`--pill-padding`). The corner stays `--tabs-pill-corner-radius`. Omit it and the row is flush with the content. Anything other than `true` or `false` raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | Forwarded HTML attributes/classes/data/aria for the outer group wrapper. |

```erb
<%= render FlatPack::Button::Pill::Component.new(
  items: [
    {text: "All products", href: products_path, active: true, id: "products-pill"},
    {text: "On sale", href: sale_products_path}
  ]
) %>
```

The active pill is the neutral active surface until you pass `style:`. Pass `style: :primary` for a brand fill, or another Button style for that colour.

```erb
<%= render FlatPack::Button::Pill::Component.new(
  style: :default,
  items: [
    {text: "All products", href: products_path, active: true},
    {text: "On sale", href: sale_products_path}
  ]
) %>
```

Pass `indicator: :slide` for a sliding fill. Items keep text colour. A normal left click slides first (~200ms), then visits with `Turbo.visit` when Turbo is present. Modifier clicks, middle-click, and `target: :_blank` go straight to the link. `prefers-reduced-motion` skips the wait. The marker measures from inside the group border, so it still sits on the active pill when `track: true`.

Pass `track: true` when the row should read as a bordered group. The default is flush: no group padding, no border, and no track fill.

```erb
<%= render FlatPack::Button::Pill::Component.new(
  indicator: :slide,
  items: [
    {text: "All products", href: products_path, active: true},
    {text: "On sale", href: sale_products_path}
  ]
) %>
```

```erb
<%= render FlatPack::Button::Pill::Component.new(
  track: true,
  indicator: :slide,
  items: [
    {text: "All products", href: products_path, active: true},
    {text: "On sale", href: sale_products_path}
  ]
) %>
```

## Example
```erb
<%= render FlatPack::Button::Component.new(
  text: "Delete",
  style: :danger,
  size: :sm,
  href: post_path(@post),
  method: :delete,
  data: { turbo_confirm: "Delete this post?" }
) %>
```

`url:` submits a real form. The button keeps its style, size, and icon. The form is `class="contents"` with `data-turbo="true"`, a CSRF token, and a `_method` field when the verb is not POST or GET. Pass `href:` or `url:`, not both.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Archive",
  style: :primary,
  url: archive_post_path(@post),
  method: :patch,
  params: { reason: "stale" }
) %>
```

```erb
<%= render FlatPack::Button::Component.new(
  icon: "magnifying-glass",
  icon_only: true,
  aria: { label: "Search" }
) %>
```

Below `md` this is a round avatar. From `md` up the name sits beside it. `text:` is the accessible name at both widths. `style: :ghost` keeps the chrome quiet.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Northwind",
  icon_only: :below_md,
  round: true,
  style: :ghost
) do |button| %>
  <% button.with_leading do %>
    <%= render FlatPack::Avatar::Component.new(initials: "NW", alt: "", show_tooltip: false) %>
  <% end %>
<% end %>
```

```erb
<%= render FlatPack::Button::Component.new(
  text: "Save",
  style: :primary,
  disabled: true
) %>
```

```erb
<%= render FlatPack::Button::Component.new(
  text: "Open",
  href: post_path(@post),
  disabled: true
) %>
```

A host logo belongs in `icon:` as trusted SVG, not in the trailing slot.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Google",
  icon: %(<svg viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="12" r="8"></circle></svg>)
) %>
```

`:xs` is the press-kit overlay size. The glyph stays 1rem. The painted control is about 32px. The tap target stays 44px. Leave about 12px between two of them.

```erb
<%= render FlatPack::Button::Component.new(
  icon: "heart",
  icon_only: true,
  round: true,
  size: :xs,
  aria: { label: "Save" }
) %>
```

A default button can carry a solid status glyph. The green comes from `--button-icon-success-color`. It still follows the label when the button itself is `:success`, and a disabled button fades the icon with the label.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Published",
  icon: "check-circle",
  icon_variant: :solid,
  icon_style: :success
) %>
```

A menu row leaves the label at the start, clamps it to two lines, and parks a count at the end. `current: true` on a link sets `aria-current="page"`. See [Collection](collection.md) for the press-kit grid.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Logos and lockups for print, screen, and social",
  title: "Logos and lockups for print, screen, and social",
  href: "/press/logos",
  icon: "swatch",
  align: :start,
  lines: 2,
  current: true
) do |button| %>
  <% button.with_trailing do %>
    <%= render FlatPack::Badge::Component.new(text: "12", size: :sm) %>
  <% end %>
<% end %>
```

`badge:` is the count that also survives `menu_row`. `badge_label:` is what a screen reader says instead of the bare number. A trailing slot is a different slot. It still stays off `menu_row`.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Requests",
  href: press_kit_requests_path,
  style: :primary,
  icon: :inbox,
  badge: 8,
  badge_label: "8 pending"
) %>
```

Pass `cross_align: :center` when the icon, the wrapped label, and the count should share a midline. `shape: :circle` on the count makes one digit a circle. Omit both and the row stays top-aligned, with the count as a pill.

```erb
<%= render FlatPack::Button::Component.new(
  text: "Logos and lockups for print, screen, and social",
  icon: "swatch",
  align: :start,
  lines: 2,
  cross_align: :center
) do |button| %>
  <% button.with_trailing do %>
    <%= render FlatPack::Badge::Component.new(text: "8", size: :sm, shape: :circle) %>
  <% end %>
<% end %>
```

## Collapsing button group
`menu_row` is the menu form used by [Button Group](button-group.md). `collapse: :menu` uses it in the phone menu. An overflow menu uses it for each child that did not stay in the row. It is a plain left-aligned row with the label, `href`, and the leading mark. A `leading` slot replaces `icon:` there, in an icon-sized `.fp-button__leading` box. `badge:` is the count after that label, pinned to the end of the row. A trailing slot is not drawn here. `style: :danger` is red text, not a red fill. Other styles drop their fill. The wide control is still `call`, and it keeps `id` and `class`. `menu_row` forwards other attributes, including `data` and `aria`, and omits `id`.

## Touch
Buttons, links rendered as buttons, and pill items include `.fp-touch-manipulation` (`touch-action: manipulation`) so taps are not delayed by double-tap zoom. Icon-only controls also get that from `.fp-hit-target`. Kit CSS does not set a host-wide `button {}` rule.

## Accessibility
- `icon_only: true` must have an accessible name: `text:` (used as `aria-label`, not shown) or `aria: { label: "Open settings" }`. Missing a name raises `ArgumentError`. A `badge:` is part of that name (`Inbox, 8`, or `Inbox, 8 pending` when `badge_label:` is set). The chip stays visible. The square size is dropped so the count is not clipped. Without `badge:`, an icon-only control is unchanged.
- Without `badge_label:`, the badge text is read with the label (`Access requests, 8`). With `badge_label:`, that phrase replaces the bare number. It is announced once. The visible chip is `aria-hidden`.
- `icon_only: :below_md` keeps `text:` in the button. Below `md` that label is `sr-only`. It is not removed, and it is not copied to `aria-label`, so the name does not override the visible label at `md` and up.
- The `leading` slot is `aria-hidden="true"`. It does not add a second name. Do not put a link or a button in it.
- Leading Heroicons and brand marks render through `FlatPack::Shared::IconComponent` and stay `aria-hidden="true"`. `icon_variant` selects the weight. `icon_style` colours that glyph only. A trusted `<svg` string on `icon:` is painted as markup (not escaped) inside an `aria-hidden` box the same size as a Heroicon. The trailing slot is unchanged. Do not pass user input as `icon:`.
- `icon_only: true` passes `optical_nudge: false`. Handle-heavy icons such as `magnifying-glass` stay in the centre of the control and do not get `-translate-y-0.5`. A button with visible text keeps that class, including a round pill and `icon_only: :below_md`.
- Loading icon-only buttons keep that name and set `aria-busy="true"`.
- `current: true` paints `--surface-active-background-color`, `--surface-active-text-color`, and `--surface-active-border-color`, including on `style: :primary`. Hover and press stay on that fill. On a link it also sets `aria-current="page"`. A button without `href` gets the same current look and does not set `aria-current`.
- Focus ring styles stay on for keyboard navigation, including the current control. The ring is `focus-visible`, inset, and uses `--button-focus-ring-color`.
- In loading state, the button is disabled to prevent duplicate actions. The spinner is `FlatPack::Spinner::Component` with `label: nil` (decorative).
- `disabled: true` is the rest state for a native button that must not be used. It does not show the spinner. Native buttons use the `disabled` attribute and the loading muted opacity. Link buttons keep `href`. A form button stays `type="submit"` and is disabled the same way.
- Form mode (`url:`) is one form and one submit button. GET skips the CSRF token and the `_method` field. `turbo: false` sets `data-turbo="false"` on the form. Extra Turbo data (`turbo_frame`, `turbo_confirm`) still go through `data:` on the button.
- Colour, border, and shadow ease on `--duration-fast` / `--easing-standard`. Press is a 1px `translateY` on `.fp-button`, not a scale. Raised styles use `.fp-button-raised`. Ghost, secondary, and `press: :flat` use `.fp-button-flat` for an inset shadow on press. Slot assignment is `[data-fp-style]`. `.fp-button` is still the chrome. Colour does not come from per-style Tailwind background classes.

## Unsaved changes
A save button can switch between `:default` and `:primary` while the form is edited. The form controller owns that state. The button stays a normal button and only its `data-fp-style` changes. Set the form's `unsaved` value when the button should start in the unsaved style before anyone edits. See [Unsaved changes](../behaviours/unsaved-changes.md).

## Dependencies
- `FlatPack::Spinner::Component` for the loading mark.
- `FlatPack::Shared::IconComponent` for icon and spinner sizing.
- `FlatPack::AttributeSanitizer` for URL sanitization and protocol allowlisting (`http`, `https`, `mailto`, `tel`, relative URLs).
- Sliding pill groups (`indicator: :slide`) use Stimulus controller `flat-pack--slide-indicator`.
