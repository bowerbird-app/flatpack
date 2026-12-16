# Dark Mode Guide

FlatPack ships a rounded / charcoal light palette by default and supports dark or custom theme variants through CSS variables and `data-theme` selectors.

## Overview

FlatPack theme behavior is split into two layers:

- **CSS defaults** - `:root, [data-theme] {}` in `flat_pack/variables.css` provides the default rounded / charcoal palette, including `--brand-hue` / `--brand-chroma` / `--brand-lightness` and component aliases that map once to semantic tokens. Repeating the wiring on `[data-theme]` re-resolves those aliases when the attribute is on `<body>` or another descendant. `:root` also sets `color-scheme: light`.
- **Theme variants** - selectors such as `[data-theme~="dark"]` and `[data-theme~="ocean"]` override only tokens that differ from the default. `[data-theme~="dark"]` sets `color-scheme: dark` and uses slightly lifted shadows (a faint white hairline plus the usual drop) so cards read against near-black surfaces. The dark page is `oklch(0.12 0.01 250)` and the dark surface is `oklch(0.19 0.015 250)`. Both inherit `--space-*` and `--density`. `[data-theme~="rounded"]` shifts spacing steps 2–6, sets `--card-border-width: 0px` and `--card-shadow: var(--shadow-sm)`, and sets the backdrop edge to `#2f2f2f` with a black tint at `0.18`. That block is later than dark, so a combined `rounded dark` attribute keeps `0.18` and the borderless card. Focus rings and active nav fills follow `--color-primary`. Component aliases re-resolve unless you override them. A dark region nested inside rounded keeps the generous scale and the borderless card, because those tokens are not restated on `[data-theme]`. A color-only region such as `data-theme="harbor"` nested inside rounded keeps the pill buttons, the 16px form controls, and `--card-radius` too. The moderate shape is that name on the root, with no `rounded` ancestor.
- **Optional controller support** - the `flat-pack--theme` Stimulus controller can switch between `system`, `light`, `dark`, and custom variants while persisting the choice in `localStorage` under `flatpack-theme`.

## How It Works

If no theme attribute is present, FlatPack stays on the default rounded / charcoal palette.

```html
<html lang="en">
```

To force a built-in variant, set `data-theme` on the root element:

```html
<html data-theme="dark" lang="en">
```

Supported built-in values documented by the install guide are:

- `light` - same as omitting the attribute (charcoal palette, compact spacing, moderate corners)
- `dark`
- `ocean`
- `rounded` - charcoal palette with generous spacing, pill buttons, and 16px form controls

## System Mode

When you use the optional `flat-pack--theme` controller, selecting `system` checks `prefers-color-scheme: dark` and then either:

- clears owned base names for the default palette, removing `data-theme` when no custom name remains, or
- sets the base to `dark` when the OS prefers dark mode

A custom name already on the element stays. `data-theme="rounded featured-in"` becomes `featured-in` in light and `dark featured-in` in dark. Dark detection looks for the whole name `dark`.

That controller also keeps `dark` and `light` classes in sync on `<html>` for legacy selectors.

## Customizing Dark Theme Tokens

Override FlatPack variables in your application stylesheet after the FlatPack link tags have loaded:

```css
/* app/assets/stylesheets/application.css */

[data-theme~="dark"] {
  --color-primary: oklch(0.70 0.20 250);
  --surface-page-background-color: oklch(0.12 0.01 250);
  --surface-background-color: oklch(0.19 0.015 250);
  --surface-content-color: oklch(0.95 0.01 250);
  --surface-border-color: oklch(0.34 0.02 250);
}
```

Shipped dark does not set `--color-primary-hover`. Primary hover mixes 88% toward white. `--bottom-nav-item-active-color` on dark is `oklch(0.72 0.15 250)`. Set `--color-primary-hover` on your own theme only when hover should be a fixed colour. Ocean keeps `--color-primary-hover: oklch(0.42 0.18 220)`.

You can define additional custom themes the same way. Prefer brand primitives when you only need a recolor:

```css
[data-theme~="forest"] {
  --brand-hue: 155;
  --brand-chroma: 0.18;
  --brand-lightness: 0.52;
}
```

Override semantic tokens (`--color-primary`, `--surface-*`) only when a named theme should diverge from the brand kit.

A brand dark theme does not copy `[data-theme~="dark"]`. Set `color-scheme: dark` and the surface / primary tokens; ghost buttons, secondary, list hover, chip remove, and switch track follow those semantics. Optional extras: `--overlay-backdrop-color`, `--overlay-scrim-color`, `--shadow-*`, `--bottom-nav-*`, `--top-nav-background-color`, `--sidebar-background-color`. Outgoing chat follows the hover surface with normal foreground text. The shipped dark theme sets `--chat-message-outgoing-background-color` to `oklch(0.36 0.015 250)` because dark hover and muted are the same lightness. Ocean sets `oklch(0.90 0.025 220)` so the sent bubble does not sit on the muted incoming fill. If your hover and muted surfaces match, set that token or the two bubbles match. See [Custom Theming](custom_theming.md#minimal-brand-themes) for the minimal token list and a `[data-theme~="featured-in-dark"]` example. `data-theme` on `<body>` works because component aliases are declared on `:root, [data-theme]`.

For a complete copy-pasteable selector with the full current FlatPack variable set, use the [Custom Theming Guide](custom_theming.md).

## Testing Themes

### Explicit theme variants

Set the root attribute in the browser console:

```javascript
document.documentElement.setAttribute("data-theme", "dark")
```

Reset to the default light palette:

```javascript
document.documentElement.removeAttribute("data-theme")
```

### System mode

When testing `system` mode, use your browser's `prefers-color-scheme` emulation and verify that the theme controller updates the root attribute as expected.

## Troubleshooting

### Dark theme not appearing

1. Confirm `flat_pack/variables` is linked in your layout.
2. Check whether `<html>` has the expected `data-theme` attribute.
3. If you use the theme controller, inspect `localStorage.getItem("flatpack-theme")`.

### Wrong colors after overriding

1. Make sure your stylesheet loads after FlatPack's stylesheet tags.
2. Override concrete variable values, not self-referential mappings such as `--radius-md: var(--radius-md)`.
3. Verify your selector matches the active theme, for example `[data-theme~="dark"]`.

### Flash of the light theme

If you rely on the optional JS controller to restore a saved theme, the page may paint the default light palette before JavaScript runs. To avoid that, render the expected `data-theme` attribute server-side.

## Next Steps

- [Theming Guide](theming.md)
- [Custom Theming Guide](custom_theming.md)
- [Installation Guide](installation.md)
- [Architecture: Tailwind 4](architecture/tailwind_4.md)
