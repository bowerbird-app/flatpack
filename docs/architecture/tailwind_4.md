# Tailwind CSS 4 Integration

FlatPack is built for Tailwind CSS 4, which introduces a CSS-first approach to configuration.

## What's New in Tailwind CSS 4

### CSS-First Configuration

No more `tailwind.config.js`. Everything is in CSS:

```css
/* Old way (v3) */
// tailwind.config.js
module.exports = {
  theme: {
    extend: {
      colors: {
        primary: '#3b82f6'
      }
    }
  }
}

/* New way (v4) */
@theme {
  --color-primary: #3b82f6;
}
```

### `@theme` Directive

Define theme configuration in CSS. FlatPack's inventory lives in `flat_pack/variables.css` as `@theme inline` (names only). Concrete values live on `:root` so a `stylesheet_link_tag` host still resolves tokens:

```css
@theme inline {
  --color-primary: var(--color-primary);
}

:root {
  --brand-hue: 0;
  --brand-chroma: 0;
  --brand-lightness: 0.3211;
  --color-primary: oklch(var(--brand-lightness) var(--brand-chroma) var(--brand-hue));
}
```

### `@source` Comments

Tell Tailwind where to find utility classes:

```css
/* @source "app/views/**/*.html.erb" */
/* @source "app/components/**/*.rb" */
```

## FlatPack's Tailwind Setup

### CSS Variables

FlatPack defines CSS variables in `app/assets/stylesheets/flat_pack/variables.css`:

```css
@theme inline {
  --brand-hue: var(--brand-hue);
  --brand-chroma: var(--brand-chroma);
  --brand-lightness: var(--brand-lightness);
  --color-primary: var(--color-primary);
  --color-primary-hover: var(--color-primary-hover);
  --button-primary-active-background-color: var(--button-primary-active-background-color);
}

:root {
  /* Default rounded / charcoal palette (the values browsers use) */
  --brand-hue: 0;
  --brand-chroma: 0;
  --brand-lightness: 0.3211;
  --color-primary: oklch(var(--brand-lightness) var(--brand-chroma) var(--brand-hue));
}

/* Named themes override brand/semantic tokens only */
[data-theme~="dark"] {
  --color-primary: oklch(0.70 0.20 250);
}
```

`--color-primary-hover` and `--button-primary-active-background-color` are self-maps in `@theme inline`. The palette does not assign them. The primary button mixes hover and pressed on the element that paints.

### Component Classes

Most components use CSS variables via Tailwind utilities:

```ruby
SCHEMES = {
  primary: "bg-[var(--color-primary)] hover:bg-[var(--color-primary-hover)] text-[var(--color-primary-text)]"
}
```

The `[var(--color-primary)]` syntax allows Tailwind to use CSS variables as values. Primary buttons do not use `hover:bg-[var(--color-primary-hover)]`. That token is unset until a host pins it.

Button colour is kit CSS. Slot assignment is `[data-fp-style]`. `.fp-button` is still the chrome. `[data-fp-style]` assigns local `--fp-button-*` paint tokens. Built-in styles map those from `--button-primary-*` and the other scheme tokens. Hosts register extra names with `FlatPack::Button.register_style` and paint the same tokens in host CSS. Do not add per-style Tailwind `bg-[var(--button-…)]` classes for a new colourway — Tailwind will not scan dynamically registered names.

### Safelist Comments for Ruby Constants

**Important:** Tailwind's `@source` scan only emits a class it sees as a complete string in a scanned file. A frozen hash value such as `"md:columns-3"` is one of those strings. Building the name in Ruby (`"columns-#{count}"`, or a prefix joined to a stem) is invisible, so the utility never ships. Store every class the component can emit in a frozen hash and read it back. Repeat that set in the comment above the constant so the names stay obvious. The comment is not a substitute for the string.

#### Required Format

```ruby
# Tailwind CSS scanning requires these classes to be present as string literals.
# DO NOT REMOVE - These duplicates ensure CSS generation:
# "class1" "class2" "class3" ...
CONSTANT_NAME = {
  key: "class1 class2 class3",
  # ...
}.freeze
```

#### Guidelines for Safelist Comments

1. **Extract all unique classes** - Include every class from all values in the constant
2. **Format as individual quoted strings** - Each class should be `"class-name"`, not `"class1 class2"`
3. **Include complete modifiers** - Keep modifiers intact: `"hover:bg-blue-500"` not `"hover:"` and `"bg-blue-500"`
4. **Preserve arbitrary values** - Include brackets: `"bg-[var(--color-primary)]"`
5. **Place immediately above constant** - No blank line between comment and constant
6. **Use consistent warning** - Always include "DO NOT REMOVE" to prevent accidental deletion

#### Example: Button Component

```ruby
# app/components/flat_pack/button/component.rb
module FlatPack
  module Button
    class Component < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "bg-[var(--color-default)]" "hover:bg-[var(--color-default-hover)]" "text-[var(--color-default-text)]" "border" "border-[var(--color-default-border)]" "bg-[var(--color-primary)]" "hover:bg-[var(--color-primary-hover)]" "text-[var(--color-primary-text)]" "shadow-[var(--shadow-sm)]" "bg-[var(--color-secondary)]" "hover:bg-[var(--color-secondary-hover)]" "text-[var(--color-secondary-text)]" "border-[var(--surface-border-color)]"
      SCHEMES = {
        default: "bg-[var(--color-default)] hover:bg-[var(--color-default-hover)] text-[var(--color-default-text)] border border-[var(--color-default-border)]",
        primary: "bg-[var(--color-primary)] hover:bg-[var(--color-primary-hover)] text-[var(--color-primary-text)] shadow-[var(--shadow-sm)]",
        secondary: "bg-[var(--color-secondary)] hover:bg-[var(--color-secondary-hover)] text-[var(--color-secondary-text)] border border-[var(--surface-border-color)]"
      }.freeze
      
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "px-3" "py-1.5" "text-xs" "px-4" "py-2" "text-sm" "px-6" "py-3" "text-base"
      SIZES = {
        sm: "px-3 py-1.5 text-xs",
        md: "px-4 py-2 text-sm",
        lg: "px-6 py-3 text-base"
      }.freeze
    end
  end
end
```

#### When to Add Safelist Comments

Add safelist comments for any constant containing Tailwind classes:
- `SCHEMES`, `SIZES`, `VARIANTS` - Common component styling constants
- `ICON_SIZES`, `SPACINGS`, `COLORS` - Any hash/array with class strings
- Method return values that build class strings dynamically

**Note:** Inline classes in methods don't need safelist comments—only constants stored as Ruby class variables or constants.

## Host Application Configuration

### 1. Install tailwindcss-rails Gem

```ruby
# Gemfile
gem 'tailwindcss-rails', '~> 4.0'
```

Then run:

```bash
bundle install
```

### 2. Set Up Application CSS

The install generator injects `@source` into your Tailwind entry. Do **not** copy FlatPack tokens into that file. Tokens load from `flat_pack/variables` via layout `stylesheet_link_tag`s.

```css
/* app/assets/stylesheets/application.tailwind.css */
@import "tailwindcss";
@source "../../../flat_pack/app/components";
```

Override brand primitives in a host stylesheet loaded **after** the gem tags:

```css
:root {
  --brand-hue: 270;
  --brand-chroma: 0.22;
  --brand-lightness: 0.52;
}
```

### 3. Configure Tailwind Content Scanning

Tailwind CSS 4 uses CSS-based scanning with `@source`. No `tailwind.config.js` is required for FlatPack.

Ensure your Tailwind entry CSS includes:

```css
@import "tailwindcss";
@source "../../../flat_pack/app/components";
```

### 4. Build CSS

Build Tailwind CSS:

```bash
bundle exec tailwindcss -i app/assets/stylesheets/application.css -o app/assets/builds/application.css --watch
```

Or use a Procfile.dev for development:

```yaml
web: bin/rails server -p 3000
css: bundle exec tailwindcss -i app/assets/stylesheets/application.css -o app/assets/builds/application.css --watch
```

## OKLCH Color Space

FlatPack uses OKLCH for perceptually uniform colors:

### Syntax

```
oklch(L C H)
  L = Lightness (0-1)
  C = Chroma (0-0.4)
  H = Hue (0-360)
```

### Examples

```css
@theme {
  /* Blue */
  --color-blue: oklch(0.62 0.22 250);
  
  /* Same blue, lighter */
  --color-blue-light: oklch(0.82 0.22 250);
  
  /* Same blue, darker */
  --color-blue-dark: oklch(0.42 0.22 250);
}
```

### Advantages

1. **Perceptually uniform** - Lightness changes feel consistent
2. **Wide gamut** - More vibrant colors
3. **Better than HSL** - No hue shifting with lightness changes
4. **Future-proof** - Native CSS support

### Browser Support

- Chrome 111+
- Firefox 113+
- Safari 15.4+

Fallbacks not needed as these are modern browsers.

## Dark Mode Implementation

### Default Light Palette + Theme Variants

FlatPack defines the default charcoal palette in `:root, [data-theme]` and layers additional variants on top with selectors such as `[data-theme~="dark"]`. `[data-theme~="rounded"]` shifts the spacing scale and the card border width and shadow. It does not restate that palette.

```css
:root {
  --surface-page-background-color: #f8f9fa;
  --surface-background-color: #fff;
}

[data-theme~="dark"] {
  --surface-page-background-color: oklch(0.12 0.01 250);
  --surface-background-color: oklch(0.19 0.015 250);
}
```

This keeps Tailwind token generation CSS-first while allowing the host app to choose themes declaratively.

### Optional System Mode

When the host app uses FlatPack's optional `flat-pack--theme` controller, `system` mode evaluates `prefers-color-scheme` and then switches between the default rounded / charcoal palette and `data-theme="dark"`.

### Why Not Depend on `dark:` Utilities?

Tailwind v4 still supports `dark:` prefixes, but FlatPack primarily relies on CSS variables so the same component classes can adapt across multiple variants, not just a binary light/dark toggle.

## Customization

### Override FlatPack Variables

FlatPack CSS variables are loaded in the layout via `stylesheet_link_tag`. To override them, define your own `:root` block in your application stylesheet and load it **after** the FlatPack link tags:

```css
/* app/assets/stylesheets/application.css */

:root {
  --brand-hue: 270;
  --brand-chroma: 0.22;
  --brand-lightness: 0.52;
}
```

`--color-primary` and component aliases that reference it follow. Surfaces stay independent unless you override `--surface-*`. Override a semantic token only when you need a one-off exception.

### Add New Variables

```css
/* app/assets/stylesheets/application.css */
:root {
  --my-app-accent: oklch(0.55 0.25 270);
  --spacing-custom: 2.5rem;
}
```

### Per-Component Customization

Use system arguments:

```erb
<%= render FlatPack::Button::Component.new(
  text: "Custom",
  class: "!bg-gradient-to-r from-purple-500 to-pink-500"
) %>
```

The `!` prefix (via TailwindMerge) ensures your classes win.

## Performance

### CSS File Size

FlatPack's CSS is minimal:
- Only variable definitions
- No component styles (uses utilities)
- Total: ~3KB uncompressed

### Runtime Performance

- CSS variables are fast (browser-native)
- No JavaScript for theming
- No recalculation overhead

### Build Performance

- Tailwind scans components once
- Variables are static
- No dynamic generation

## Debugging

### Variables Not Applying

1. **Check that FlatPack stylesheet link tags are in your layout:**
   ```erb
   <%# app/views/layouts/application.html.erb %>
   <%= stylesheet_link_tag "flat_pack/variables", "data-turbo-track": "reload" %>
   <%= stylesheet_link_tag "flat_pack/application", "data-turbo-track": "reload" %>
   <%= stylesheet_link_tag "flat_pack/rich_text", "data-turbo-track": "reload" %>
   ```
   Load kit tokens with `stylesheet_link_tag`, not a bare `@import` in the Tailwind entry. `flat_pack/application.css` is a separate sheet. It imports its siblings with `@import url(...)`, and Propshaft rewrites those. Override `--brand-hue`, `--brand-chroma`, and `--brand-lightness` (or `--color-primary` for an exact hex) in your own stylesheet loaded after these tags.

2. **Inspect computed styles:**
   DevTools → Computed → Filter "color-primary"

3. **Verify Tailwind is running:**
   ```bash
   bin/rails tailwindcss:watch
   ```

### Classes Not Generated

1. **Check the class is a complete string:**
   If a responsive utility is missing, confirm the component stores that exact class in a frozen hash. A comment that names it, or a name built with interpolation, does not count:
   ```ruby
   # Tailwind CSS scanning requires these classes to be present as string literals.
   # DO NOT REMOVE - These duplicates ensure CSS generation:
   # "px-3" "py-1.5" "text-xs"
   SIZES = {
     sm: "px-3 py-1.5 text-xs"
   }.freeze
   ```
   See [Safelist Comments for Ruby Constants](#safelist-comments-for-ruby-constants) for details.

2. **Check @source paths:**
   ```bash
   bundle info flat_pack
   # Verify path matches @source comment
   ```

3. **Restart Tailwind:**
   Tailwind needs to detect new sources.

4. **Check for typos:**
   ```ruby
   "bg-[var(--color-primary)]"  # Correct
   "bg-[var(--color-primary]"   # Wrong - missing ]
   ```

## Best Practices

1. **Use CSS variables for colors** - Don't hardcode
2. **Namespace custom variables** - Prefix with `--my-app-*`
3. **Test in dark mode** - Always verify both modes
4. **Use OKLCH** - Better than RGB/HSL
5. **Keep specificity low** - Let Tailwind classes win
6. **Add safelist comments to constants** - Always include safelist comments above Ruby constants containing Tailwind classes to ensure CSS generation

## Component Development Guidelines

When creating new FlatPack components:

1. **Store reusable classes in constants:**
   ```ruby
   SIZES = {
     sm: "px-3 py-1.5 text-xs",
     md: "px-4 py-2 text-sm"
   }.freeze
   ```

2. **Always add safelist comments above constants:**
   ```ruby
   # Tailwind CSS scanning requires these classes to be present as string literals.
   # DO NOT REMOVE - These duplicates ensure CSS generation:
   # "px-3" "py-1.5" "text-xs" "px-4" "py-2" "text-sm"
   SIZES = { ... }.freeze
   ```

3. **Extract all unique classes** - Don't miss any classes, including modifiers and arbitrary values

4. **Test CSS generation** - After creating a component, verify all classes appear in the compiled CSS

5. **Follow naming conventions:**
   - `SCHEMES` for color/styling variations
   - `SIZES` for size variations
   - `VARIANTS` for behavioral variations
   - Constants should be frozen (`.freeze`)

## Migration Checklist

For projects upgrading to Tailwind CSS 4:

1. **Remove `tailwind.config.js`** - Not needed
2. **Convert config to `@theme`** - Move to CSS
3. **Update content paths** - Use `@source` comments
4. **Test dark mode** - May need adjustments
5. **Update plugins** - Confirm Tailwind 4 compatibility

## Resources

- [Tailwind CSS 4 Docs](https://tailwindcss.com/blog/tailwindcss-v4-alpha)
- [OKLCH Color Picker](https://oklch.com/)
- [CSS @theme MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/@theme)

## Next Steps

- [Theming Guide](../theming.md)
- [Dark Mode Guide](../dark_mode.md)
- [Asset Pipeline](assets.md)
