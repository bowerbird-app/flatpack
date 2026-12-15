# Engine Architecture

FlatPack is built as a Rails Engine using the `isolate_namespace` pattern for maximum compatibility with host applications.

## Overview

```
flat_pack/
├── lib/flat_pack/engine.rb    # Engine configuration
├── app/components/             # ViewComponents
├── app/assets/                 # Stylesheets
├── app/javascript/             # Stimulus controllers
└── config/                     # Routes and importmap
```

## Engine Configuration

### Namespace Isolation

```ruby
module FlatPack
  class Engine < ::Rails::Engine
    isolate_namespace FlatPack
  end
end
```

Benefits:
- No naming conflicts with host app
- Clean module structure
- Easy to reason about dependencies

### Autoload Paths

```ruby
config.autoload_paths << root.join("app/components")
```

Ensures Zeitwerk can load `FlatPack::Button::Component`.

### ViewComponent Configuration

```ruby
config.view_component.view_component_path = root.join("app/components")
```

Tells ViewComponent where to find component classes and templates.

## Component Architecture

### Base Component

All components inherit from `FlatPack::BaseComponent`:

```ruby
module FlatPack
  class BaseComponent < ViewComponent::Base
    def initialize(**system_arguments)
      @system_arguments = sanitize_args(system_arguments)
    end
  end
end
```

Provides:
- System arguments pattern
- TailwindMerge integration
- Consistent API across components

### Component Structure

```
app/components/flat_pack/button/
├── component.rb          # Component logic
└── component.html.erb    # Component template
```

Or for simple components, template can be omitted and `#call` method used.

## Integration Points

### With Host Application

The engine integrates via:

1. **Stylesheet Link Tags** (in `app/views/layouts/application.html.erb`)
   ```erb
   <%= stylesheet_link_tag "flat_pack/variables", "data-turbo-track": "reload" %>
   <%= stylesheet_link_tag "flat_pack/application", "data-turbo-track": "reload" %>
   <%= stylesheet_link_tag "flat_pack/rich_text", "data-turbo-track": "reload" %>
   <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
   ```
   `application.css` imports `content_editor.css` and `inline_edit.css` with `@import url(...)`. The extra `variables` and `rich_text` tags repeat those imports. The repeat is harmless.
   Load the host stylesheet last so brand primitives / named-theme overrides win.

2. **Component Rendering**
   ```erb
   <%= render FlatPack::Button::Component.new(...) %>
   ```

3. **Stimulus Controllers**
   ```js
   // Auto-registered via importmap
   import { Controller } from "@hotwired/stimulus"
   ```

### Asset Pipeline (Propshaft)

```ruby
initializer "flat_pack.assets" do |app|
  app.config.assets.paths << root.join("app/assets/stylesheets")
  app.config.assets.paths << root.join("app/javascript")
end
```

Propshaft automatically serves assets from these paths.

### Importmap

```ruby
initializer "flat_pack.importmap", before: "importmap" do |app|
  app.config.importmap.paths << root.join("config/importmap.rb")
end
```

Registers FlatPack's JavaScript modules.

### Locales

Rails loads `config/locales/flatpack.en.yml` from the engine. That file is English only, under `flatpack.*`. Hosts override keys in their own `config/locales` files. The gem does not ship other languages.

`flat_pack.copy_helper` includes `FlatPack::CopyHelper` so layouts can set `data-fp-copy` from `flat_pack_copy_data`. The same initializer includes `FlatPack::ModalHelper`, `FlatPack::LightboxHelper`, and `FlatPack::PageNavHelper`.

## Design Patterns

### System Arguments

Consistent interface for HTML attributes:

```ruby
FlatPack::Button::Component.new(
  text: "Click me",
  class: "mt-4",
  data: { action: "click" },
  aria: { label: "Custom" }
)
```

### Tailwind Merge

`FlatPack::ClassMerger` holds one `TailwindMerge::Merger` for the process. The first call builds the Tailwind class-group trie. Later calls reuse that trie and the gem's LRU cache. `tailwind_merge` 1.5.2 makes that cache safe to share across threads.

```ruby
def classes(*additional_classes)
  base_classes = @system_arguments.delete(:class) || ""
  FlatPack::ClassMerger.merge([base_classes, *additional_classes].compact.join(" "))
end
```

A later utility in the same group wins, so a host class can override a kit class without `!important`.

### Composition with Slots

```erb
<%= render FlatPack::Table::Component.new(data: @users) do |table| %>
  <% table.column(title: "Name", html: ->(row) { row.name }) %>
<% end %>
```

Uses ViewComponent's `renders_many` for flexible composition.

## Testing Strategy

### Component Tests

```ruby
class ComponentTest < ViewComponent::TestCase
  def test_renders_button
    render_inline FlatPack::Button::Component.new(text: "Test")
    assert_selector "button", text: "Test"
  end
end
```

### Dummy Application

Located in `test/dummy`, provides:
- Integration testing environment
- Component previews
- Development server

## Configuration Options

### Engine-level Configuration

```ruby
FlatPack.configure do |config|
  config.default_theme = :light
  config.default_icon_variant = :outline
  config.page_nav_close_from_return_to = true
end
```

`page_nav_close_from_return_to` defaults to `true`. Set it to `false` so a request `return_to` does not become the page nav close control. See [Page nav](../components/page-nav.md).

### Button style registration

Built-in button styles stay kit-owned. A host or gem adds a named colourway without changing `--color-primary`:

```ruby
FlatPack::Button.register_style(:partner, press: :raised)
```

Then paint it in host CSS loaded after `flat_pack/application`. Slot assignment is `[data-fp-style]`. `.fp-button` is still the chrome.

```css
[data-fp-style="partner"] {
  --fp-button-background: #635bff;
  --fp-button-hover-background: #0a2540;
  --fp-button-text: #ffffff;
  --fp-button-border: #635bff;
}
```

See [Button](../components/button.md).

### Component-level Configuration

Via CSS variables in the host application (after `flat_pack/variables`):

```css
:root {
  --brand-hue: 270;
  --brand-chroma: 0.22;
  --brand-lightness: 0.52;
}
```

## Loading Order

1. Rails loads engine gem
2. Engine initializers run
3. Asset paths registered with Propshaft
4. Importmap paths registered
5. ViewComponent discovers components
6. Host application can render components

## Namespace Conventions

All code is namespaced under `FlatPack`:

```ruby
FlatPack::Button::Component
FlatPack::Table::Component
FlatPack::Table::Column::Component
FlatPack::Shared::IconComponent
```

`IconComponent` renders SVGs as `block shrink-0`. Outline stroke is `--icon-stroke-width` (Heroicons `1.5`). Handle-heavy names in `OPTICAL_NUDGES` get a 2px optical lift so they sit evenly next to text. `optical_nudge: false` skips that lift. Icon-only buttons pass false. Left/right travel glyphs get `fp-icon-directional` and flip in RTL; chat-bubble tails stay put.

Database tables would be prefixed (if any):
```ruby
flat_pack_error_logs
flat_pack_audit_trails
```

## Upgrade Strategy

### Backward Compatibility

- Semantic versioning (MAJOR.MINOR.PATCH)
- Deprecation warnings before removal
- Migration guides in CHANGELOG.md

### Breaking Changes

Documented clearly:

```markdown
## [2.0.0] - Breaking Changes

### Button Component
- Removed `size` prop (use `class` instead)
- Renamed `variant` to `scheme`
```

## Performance Considerations

### ViewComponent Benefits

- Server-side rendering (no hydration cost)
- Caching support
- Ruby performance

### CSS Variables

- No runtime recalculation
- Browser-optimized
- Cascade properly

### Minimal JavaScript

- Only where needed (table interactions)
- Progressive enhancement
- Degrades gracefully

## Security

### No Business Logic

Components are presentation-only:
- No database queries
- No authorization checks
- No data mutations

### Safe Defaults

- Attributes are escaped by Rails
- No unsafe HTML rendering
- CSRF protection via Rails

## Next Steps

- [Asset Pipeline](assets.md)
- [Tailwind CSS 4 Integration](tailwind_4.md)
- [Contributing Guide](../../README.md#contributing)
