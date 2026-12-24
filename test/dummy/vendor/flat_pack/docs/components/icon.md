# Icon

Draw a Heroicon, a brand mark, or a custom icon in the page. The paths are in the HTML. The browser does not load an icon map.

## Purpose

Show a small status, action, or direction glyph inside another component.

## When to use

Use Icon when a component needs a Heroicon, a brand mark, or a custom icon. Pass `icon:` on components that already accept it. Use the `fp-red-dot` class when the glyph needs an unread mark.

## Class

- Primary: `FlatPack::Shared::IconComponent`

## Props

| name | type | default | required | description |
|---|---|---|---|---|
| `name` | String or Symbol | none | yes | Heroicons 2.2.0 name, a brand mark (`github`, `instagram`, `x`), a custom icon (`aspect-tall`, `aspect-portrait`, `aspect-square`, `aspect-landscape`), or a shorthand in `NAME_MAP` (`search` is `magnifying-glass`). Underscores become dashes. |
| `size` | Symbol | `:md` | no | One of `:sm`, `:md`, `:lg`, `:xl`. |
| `variant` | Symbol or nil | `FlatPack.configuration.default_icon_variant` (`:outline`) | no | One of `:outline`, `:solid`, `:mini`, `:micro`. Color brand marks ignore this for artwork and keep a 24×24 viewBox. |
| `color` | Boolean | `false` | no | `true` draws a brand mark in its brand colors. Heroicons and custom icons raise `ArgumentError`. Anything other than `true` or `false` raises `ArgumentError`. |
| `animate` | Symbol or nil | `nil` | no | Optional `flat-pack--svg-motion` preset. |
| `trigger` | Symbol | `:hover` | no | One of the svg-motion triggers. Used only when `animate` is set. |
| `class` | String | `nil` | no | Merged onto the SVG. `fp-red-dot` appends `circle.fp-red-dot-indicator`. |
| `optical_nudge` | Boolean | `true` | no | `true` adds `-translate-y-0.5` for names in `OPTICAL_NUDGES` so the artwork sits with adjacent text. `false` omits that class. The SVG is otherwise unchanged. Anything other than `true` or `false` raises `ArgumentError`. |
| `**system_arguments` | Hash | `{}` | no | Extra HTML attributes. `data` and `aria` merge. |

## Slots

None.

## Variants

- `:outline` is a 24×24 stroked icon (`fill="none"`, `stroke-width` from `--icon-stroke-width`).
- `:solid` is a 24×24 filled icon.
- `:mini` is a 20×20 filled icon.
- `:micro` is a 16×16 filled icon.
- Filled variants set `fill="currentColor"` and omit `stroke` and `stroke-width`.
- `color: true` is opt-in. Default icon calls stay on the monochrome variant. Color artwork is 24×24. The SVG sets `fill="none"` so each path keeps its own fill. `x`, `threads`, `github`, and the TikTok note use `currentColor`. Instagram uses a unique `linearGradient` id on every render. Pinterest, Facebook, LinkedIn, YouTube, WhatsApp, and Reddit include a white backing behind inner cutouts.

## Example

```erb
<%= render FlatPack::Shared::IconComponent.new(name: "magnifying-glass", size: :md) %>
<%= render FlatPack::Shared::IconComponent.new(name: :search, class: "fp-red-dot") %>
<%= render FlatPack::Shared::IconComponent.new(name: "star", variant: :solid) %>
<%= render FlatPack::Shared::IconComponent.new(name: "github") %>
<%= render FlatPack::Shared::IconComponent.new(name: "instagram", color: true) %>
<%= render FlatPack::Shared::IconComponent.new(name: "aspect-square") %>
```

An unknown name, after alias lookup, raises `ArgumentError` in development and test. In other environments it logs `[FlatPack] Unknown icon: "..."` and renders an empty SVG with the same size, viewBox, and variant attributes. An invalid size or variant raises in every environment.

Handle-heavy artwork (`magnifying-glass`, `magnifying-glass-plus`, `magnifying-glass-minus`, `paper-airplane`, `pencil`, `pencil-square`, `arrow-up-tray`, `arrow-down-tray`) gets `-translate-y-0.5` when `optical_nudge` is true (the default). That lift lines the glyph up with text. Omit the class with `optical_nudge: false` when the glyph sits alone, as `FlatPack::Button::Component` does for `icon_only: true` and `FlatPack::Search::Component` does for the field icon. Add other names to `OPTICAL_NUDGES` instead of per-component CSS.

Remote select items and picker items that draw an icon include `icon_svg`, the HTML from this component. A name alone does not become a glyph in the browser.

## Accessibility

The SVG is `aria-hidden="true"`. Name the control on the parent (button label, link text, or `aria-label`).

## Dependencies

- `FlatPack::Heroicons` (`lib/flat_pack/heroicons/paths.json`), generated from Heroicons 2.2.0 (MIT) with `npm run build:heroicons`.
- `FlatPack::BrandIcons` (`lib/flat_pack/brand_icons/paths.json`) for `pinterest`, `facebook`, `instagram`, `x`, `linkedin`, `threads`, `tiktok`, `youtube`, `bluesky`, `whatsapp`, `reddit`, and `github`. Each name has `:outline`, `:solid`, `:mini`, and `:micro`. A separate `color` bank is used only when `IconComponent` gets `color: true`.
- `FlatPack::CustomIcons` (`lib/flat_pack/custom_icons/paths.json`) for `aspect-tall`, `aspect-portrait`, `aspect-square`, and `aspect-landscape`. Each name has `:outline`, `:solid`, `:mini`, and `:micro`. `square` still maps to `rectangle-stack`.
- `flat-pack--svg-motion` when `animate` is set.
- No `flat-pack--icon` controller. No `flat_pack/heroicons` pin.
