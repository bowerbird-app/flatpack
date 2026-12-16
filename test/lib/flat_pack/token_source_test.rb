# frozen_string_literal: true

require "test_helper"

module FlatPack
  class TokenSourceTest < ActiveSupport::TestCase
    setup do
      @css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css").read
    end

    test "named themes use word match and the default base stays an attribute presence selector" do
      assert_includes @css, '[data-theme~="dark"]'
      assert_includes @css, '[data-theme~="ocean"]'
      assert_includes @css, '[data-theme~="rounded"]'
      refute_includes @css, '[data-theme="dark"]'
      refute_includes @css, '[data-theme="ocean"]'
      refute_includes @css, '[data-theme="rounded"]'
      assert_match(/^:root,\s*\[data-theme\]\s*\{/, @css)
    end

    test "kit stylesheets do not use exact named-theme selectors" do
      root = FlatPack::Engine.root
      offenders = Dir[root.join("app/assets/stylesheets/**/*.css").to_s].flat_map do |path|
        File.readlines(path).filter_map.with_index(1) do |line, number|
          next unless line.include?('[data-theme="')

          "#{Pathname.new(path).relative_path_from(root)}:#{number}: #{line.strip}"
        end
      end

      assert_empty offenders
    end

    test "theme inventory is @theme inline pointing at :root names" do
      theme_block = @css[/@theme inline \{.*?^\}/m]

      refute_nil theme_block, "expected an @theme inline block in variables.css"
      refute_match(/^@theme \{/, @css)
      refute_includes theme_block, "oklch("
      refute_includes theme_block, "#fff"
      theme_block.scan(/^\s*(--[a-z0-9-]+)\s*:\s*(.+);$/).each do |name, value|
        assert_equal "var(#{name})", value, "#{name} in @theme inline must point at itself so Tailwind does not emit a second value"
      end
    end

    test ":root holds concrete values and does not circular-map tokens" do
      refute_nil root_block, "expected a :root, [data-theme] block in variables.css"
      assert_match(/--color-primary:\s*oklch\(/, root_block)
      assert_match(/--font-sans:\s*system-ui/, root_block)
      assert_match(/--duration-fast:\s*150ms/, root_block)
      assert_match(/--easing-standard:\s*cubic-bezier/, root_block)
      assert_match(/--control-padding-x-md:\s*round\(nearest, calc\(var\(--space-4\) \* var\(--density\)\), 1px\)/, root_block)
      assert_match(/--control-padding-y-sm:\s*round\(nearest, calc\(var\(--space-1\) \* var\(--density\)\), 1px\)/, root_block)
      assert_match(/--control-padding-y-md:\s*round\(nearest, calc\(var\(--space-2\) \* var\(--density\)\), 1px\)/, root_block)
      assert_match(/--control-padding-y-lg:\s*round\(nearest, calc\(var\(--space-3\) \* var\(--density\)\), 1px\)/, root_block)
      assert_match(/--control-font-size-sm:\s*var\(--text-xs\)/, root_block)
      assert_match(/--control-font-size-md:\s*var\(--text-sm\)/, root_block)
      assert_match(/--control-font-size-lg:\s*var\(--text-base\)/, root_block)
      assert_match(/--control-line-height:\s*var\(--type-control-leading\)/, root_block)
      assert_match(/--form-control-padding-x:\s*var\(--control-padding-x-md\)/, root_block)
      assert_match(/--form-control-padding-y:\s*var\(--control-padding-y-md\)/, root_block)
      refute_match(/--button-padding-[xy]-(?:sm|md|lg):/, @css)
      refute_match(/--form-control-padding-[xy]-(?:sm|lg):/, @css)
      refute_match(/--form-control-padding-y:/, rounded_body)
      refute_match(/--control-padding-y-md:/, rounded_body)
      refute_includes root_block, "--space-1:"
      refute_includes root_block, "--density:"
      refute_includes root_block, "--dropdown-padding:"
      refute_includes root_block, "--button-padding-x-xs"
      assert_match(/--carousel-caption-below-text-color:\s*var\(--surface-muted-content-color\)/, root_block)
      assert_match(/--hero-overlay-background-color:\s*rgb\(0 0 0 \/ 0\.6\)/, root_block)
      assert_match(/--hero-overlay-left-background:\s*linear-gradient/, root_block)
      assert_match(/--hero-overlay-button-primary-background-color:\s*oklch\(1 0 0\)/, root_block)
      assert_match(/--hero-overlay-on-light-background-color:\s*rgb\(255 255 255 \/ 0\.62\)/, root_block)
      assert_match(/--hero-overlay-on-light-text-color:\s*oklch\(0\.22 0 0\)/, root_block)
      assert_match(/--hero-overlay-min-height:\s*560px/, root_block)
      assert_match(/--hero-overlay-copy-padding-top:\s*calc\(var\(--top-nav-height\)/, root_block)
      assert_match(/--top-nav-height:\s*72px/, root_block)
      assert_match(/--top-nav-backdrop-blur:\s*16px/, root_block)
      assert_match(/--carousel-media-background-color:\s*oklch\(0 0 0\)/, root_block)
      assert_match(/--carousel-lightbox-image-background-color:\s*rgb\(0 0 0 \/ 0\.2\)/, root_block)
      assert_match(/--badge-remove-hover-background-color:\s*var\(--chip-remove-hover-background-color\)/, root_block)
      assert_match(/--picker-badge-background-color:\s*rgb\(0 0 0 \/ 0\.55\)/, root_block)
      assert_match(/--icon-stroke-width:\s*1\.5/, root_block)
      assert_match(/--surface-border-color:\s*#d1d5db/, root_block)
      assert_match(/--sidebar-border-color:\s*var\(--surface-border-color\)/, root_block)
      assert_match(/--sidebar-width:\s*16rem/, root_block)
      assert_match(/--sidebar-collapsed-width:\s*4rem/, root_block)
      assert_match(/--sidebar-content-min-width:\s*12rem/, root_block)
      assert_match(/--sidebar-content-max-width:\s*20rem/, root_block)
      assert_match(/--sidebar-background-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--sidebar-float-inset:\s*1rem/, root_block)
      assert_match(/--sidebar-float-background-color:\s*#fff/, root_block)
      assert_match(/--sidebar-float-radius:\s*var\(--radius-lg\)/, root_block)
      refute_includes root_block, "--top-nav-float-"
      assert_match(/--layout-content-inset:\s*1rem/, root_block)
      assert_match(/--layout-content-max-width:\s*100%/, root_block)
      assert_match(/@media \(min-width: 640px\) \{\s*:root,\s*\[data-theme\] \{\s*--layout-content-inset:\s*2rem;/, @css)
      assert_match(/--backdrop-blur:\s*40px/, root_block)
      assert_match(/--backdrop-tint-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--backdrop-tint-opacity:\s*0\.55/, root_block)
      refute_match(/--sidebar-background-color:\s*oklch\(1\.0 0 0\)/, root_block)
      assert_match(/--fp-button-background:\s*var\(--button-default-background-color\)/, root_block)

      root_block.scan(/^\s*(--[a-z0-9-]+)\s*:\s*(.+);$/).each do |name, value|
        refute_equal "var(#{name})", value, "#{name} on :root must not be a circular self-reference"
      end
    end

    test ":root --color-primary follows brand primitives" do
      refute_nil root_block, "expected a :root, [data-theme] block in variables.css"
      assert_match(
        /--color-primary:\s*oklch\(var\(--brand-lightness\)\s+var\(--brand-chroma\)\s+var\(--brand-hue\)\);/,
        root_block
      )
      refute_match(/--color-primary-hover\s*:/, root_block)
      refute_match(/--color-primary:\s*oklch\(0\.3211 0 0\);/, root_block)
      refute_includes root_block, "calc(var(--brand-chroma) - 0.02)"
    end

    test "primary hover is a pin except on ocean" do
      refute_match(/--color-primary-hover\s*:/, root_block)
      refute_match(/--color-primary-hover\s*:/, scale_block)

      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]

      refute_match(/--color-primary-hover\s*:/, dark_block)
      assert_match(/--primary-shade-mix-target:\s*white;/, dark_block)
      assert_match(/--bottom-nav-item-active-color:\s*oklch\(0\.72 0\.15 250\);/, dark_block)
      assert_match(/--color-primary-hover:\s*oklch\(0\.42 0\.18 220\);/, ocean_block)
      assert_match(/--primary-shade-mix-target:\s*black;/, ocean_block)
      assert_match(/--primary-shade-mix-target:\s*black;/, scale_block)

      kit_css = Dir[FlatPack::Engine.root.join("app/assets/stylesheets/**/*.css").to_s].map { |path| File.read(path) }.join
      refute_includes kit_css, "oklch(from"
      assert_equal 1, kit_css.scan("var(--color-primary) 88%").size
      assert_equal 1, kit_css.scan("var(--color-primary) 80%").size
    end

    test "dummy sunrise theme sets brand lightness so primary recolors" do
      css = Rails.root.join("app/assets/stylesheets/application.tailwind.css").read
      sunrise = css[/\[data-theme~="sunrise"\]\s*\{[^}]*--brand-hue:[^}]*\}/m]

      refute_nil sunrise, "expected a [data-theme~=\"sunrise\"] block"
      assert_includes sunrise, "--brand-hue: 35"
      assert_includes sunrise, "--brand-chroma: 0.19"
      assert_includes sunrise, "--brand-lightness: 0.52"
    end

    test "dummy featured-in themes set only semantic tokens" do
      css = Rails.root.join("app/assets/stylesheets/application.tailwind.css").read
      light = css[/\[data-theme~="featured-in"\]\s*\{([^}]*--color-primary:[^}]*)\}/m, 1]
      dark = css[/\[data-theme~="featured-in-dark"\]\s*\{([^}]*--color-primary:[^}]*)\}/m, 1]

      refute_nil light, "expected a [data-theme~=\"featured-in\"] block with --color-primary"
      refute_nil dark, "expected a [data-theme~=\"featured-in-dark\"] block with --color-primary"
      assert_includes light, "--color-primary:"
      refute_includes light, "--color-primary-hover"
      refute_includes light, "--color-ghost-text"
      refute_includes light, "--button-"
      assert_includes dark, "--surface-content-color"
      refute_includes dark, "--color-primary-hover"
      refute_includes dark, "--color-ghost-text"
      refute_includes dark, "--button-"
      refute_includes dark, "--list-item-hover-background-color"
    end

    test "dummy harbor theme is a semantic override that can stack on rounded" do
      css = Rails.root.join("app/assets/stylesheets/application.tailwind.css").read
      harbor = css[/\[data-theme~="harbor"\]\s*\{([^}]*)\}/m, 1]

      refute_nil harbor, "expected a [data-theme~=\"harbor\"] block"
      assert_includes harbor, "--color-primary:"
      refute_includes harbor, "--button-"
      refute_includes harbor, "--space-"
      refute_includes harbor, "--radius-"
      refute_includes harbor, "--card-radius"
    end

    test "shared theme selector does not restate radii a nested color theme would inherit" do
      %w[
        --button-border-radius
        --button-group-radius
        --form-control-radius
        --chip-border-radius
        --badge-radius
        --tabs-pill-corner-radius
        --card-radius
        --menu-radius
        --popover-radius
        --modal-radius
        --alert-border-radius
        --toast-border-radius
        --chat-composer-radius
        --chat-message-radius
        --chat-message-padding-x
        --chat-message-padding-y
        --sidebar-item-radius
        --dropdown-item-radius
        --inline-edit-radius
      ].each do |token|
        refute_match(
          /#{Regexp.escape(token)}\s*:/,
          root_block,
          "#{token} on :root, [data-theme] would snap a nested data-theme=\"harbor\" inside rounded back to the moderate shape"
        )
      end
    end

    test "@theme inline names match :root custom properties" do
      theme_block = @css[/@theme inline \{.*?^\}/m]
      theme_names = token_names(theme_block)
      root_names = (token_names(root_block) + token_names(scale_block)).uniq

      unset_pins = %w[
        --color-primary-hover
        --button-primary-background-color
        --button-primary-hover-background-color
        --button-primary-text-color
        --button-primary-border-color
        --button-primary-active-background-color
        --fab-background-color
        --fab-text-color
        --fab-hover-background-color
        --chat-send-button-background-color
        --chat-send-button-text-color
        --chat-send-button-hover-background-color
        --comments-composer-submit-background-color
        --comments-composer-submit-text-color
        --comments-composer-submit-hover-background-color
        --comments-replies-toggle-color
        --comments-replies-toggle-hover-color
      ]

      assert_equal unset_pins.sort, (theme_names - root_names).sort
      assert_equal ["--primary-shade-mix-target"], (root_names - theme_names).sort
      refute_includes theme_block, "--primary-shade-mix-target"
      refute_match(/--button-primary-active-background-color:\s*var\(--color-/, root_block)
      refute_match(/--button-primary-active-background-color:\s*oklch/, @css)
    end

    test "spacing scale lives on bare :root and rounded shifts steps 2 through 6" do
      assert_match(/--space-1:\s*0\.25rem/, scale_block)
      assert_match(/--space-2:\s*0\.5rem/, scale_block)
      assert_match(/--space-6:\s*2rem/, scale_block)
      assert_match(/--density:\s*1;/, scale_block)
      assert_match(/--dropdown-padding:\s*round\(nearest, calc\(var\(--space-1\) \* var\(--density\)\), 1px\)/, scale_block)
      assert_match(/--search-menu-padding:\s*0px/, scale_block)
      assert_match(/--search-result-padding-y:\s*round\(nearest, calc\(var\(--space-4\) \* var\(--density\)\), 1px\)/, scale_block)

      rounded_block = rounded_body
      assert_match(/--space-1:\s*0\.25rem/, rounded_block)
      assert_match(/--space-2:\s*0\.75rem/, rounded_block)
      assert_match(/--space-3:\s*1rem/, rounded_block)
      assert_match(/--space-4:\s*1\.25rem/, rounded_block)
      assert_match(/--space-5:\s*1\.75rem/, rounded_block)
      assert_match(/--space-6:\s*2\.5rem/, rounded_block)
      assert_match(/--density:\s*1;/, rounded_block)
      assert_match(/--dropdown-padding:\s*round\(nearest, calc\(var\(--space-2\) \* var\(--density\)\), 1px\)/, rounded_block)
      assert_match(/--search-menu-padding:\s*round\(nearest, calc\(var\(--space-2\) \* var\(--density\)\), 1px\)/, rounded_block)
      assert_match(/--search-result-padding-y:\s*round\(nearest, calc\(var\(--space-3\) \* var\(--density\)\), 1px\)/, rounded_block)
      assert_match(/--radius-xs:\s*0\.125rem/, scale_block)
      assert_match(/--radius-sm:\s*0\.25rem/, scale_block)
      assert_match(/--radius-md:\s*0\.5rem/, scale_block)
      assert_match(/--radius-lg:\s*0\.75rem/, scale_block)
      assert_match(/--radius-xl:\s*1\.25rem/, scale_block)
      assert_match(/--radius-xxl:\s*2rem/, scale_block)
      assert_match(/--radius-xxxl:\s*2\.5rem/, scale_block)
      assert_match(/--radius-full:\s*9999px/, scale_block)
      assert_match(/--chat-message-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--chat-message-padding-x:\s*1rem/, scale_block)
      assert_match(/--chat-message-padding-y:\s*0\.5rem/, scale_block)
      refute_includes root_block, "--chat-message-radius:"
      refute_includes root_block, "--chat-message-padding-x:"
      refute_includes root_block, "--chat-message-padding-y:"
      assert_match(/--chat-link-card-radius:\s*var\(--chat-message-radius\)/, root_block)
      assert_match(/--chat-link-card-padding-x:\s*var\(--chat-message-padding-x\)/, root_block)
      assert_match(/--chat-link-card-padding-y:\s*var\(--chat-message-padding-y\)/, root_block)
      assert_match(/--chat-link-card-gap:\s*var\(--space-2\)/, root_block)
      refute_includes scale_block, "--chat-link-card-radius:"
      refute_includes scale_block, "--chat-link-card-padding-x:"
      refute_includes scale_block, "--chat-link-card-padding-y:"
      refute_includes scale_block, "--chat-link-card-gap:"
      assert_match(/--button-border-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--button-group-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--button-round-border-radius:\s*var\(--radius-full\)/, scale_block)
      assert_match(/--form-control-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--form-control-round-radius:\s*var\(--radius-full\)/, scale_block)
      assert_match(/--search-input-radius:\s*var\(--form-control-radius\)/, root_block)
      refute_includes scale_block, "--search-input-radius:"
      assert_match(/--chip-border-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--sidebar-item-radius:\s*var\(--radius-lg\)/, scale_block)
      assert_match(/--dropdown-item-radius:\s*var\(--radius-sm\)/, scale_block)
      assert_match(/--badge-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--tabs-pill-corner-radius:\s*var\(--radius-md\)/, scale_block)
      assert_match(/--card-radius:\s*var\(--radius-lg\)/, scale_block)
      assert_match(/--inline-edit-radius:\s*var\(--radius-sm\)/, scale_block)
      assert_match(/--card-border-width:\s*1px/, scale_block)
      assert_match(/--card-shadow:\s*none/, scale_block)
      refute_includes root_block, "--card-border-width:"
      refute_includes root_block, "--card-shadow:"
      assert_match(/--menu-radius:\s*var\(--radius-lg\)/, scale_block)
      assert_match(/--modal-radius:\s*var\(--radius-lg\)/, scale_block)
      refute_includes root_block, "--radius-md:"
      refute_includes root_block, "--button-border-radius:"
      refute_includes root_block, "--button-group-radius:"
      refute_includes root_block, "--button-round-border-radius:"
      refute_includes root_block, "--form-control-round-radius:"
      assert_match(/--button-round-size-sm:\s*max\(var\(--hit-target-min\), calc\(\(var\(--button-icon-only-padding-sm\) \* 2\) \+ 1rem \+ 2px\)\)/, root_block)
      assert_match(/--button-round-size-md:\s*max\(var\(--hit-target-min\), calc\(\(var\(--button-icon-only-padding-md\) \* 2\) \+ 1\.25rem \+ 2px\)\)/, root_block)
      assert_match(/--button-round-size-lg:\s*3rem/, root_block)
      refute_match(/--button-round-size-lg:\s*calc\(/, root_block)
      assert_match(/--button-icon-only-padding-xs:\s*round\(nearest, calc\(\(2rem - 1rem - 2px\) \/ 2\), 1px\)/, root_block)
      assert_match(/--button-round-size-xs:\s*2rem/, root_block)
      refute_match(/--button-round-size-xs:\s*max\(var\(--hit-target-min\)/, root_block)
    end

    test "rounded shifts spacing and does not restate the default palette" do
      rounded_block = rounded_body

      refute_nil rounded_block
      refute_includes rounded_block, "--color-primary"
      refute_match(/--radius-(?:xs|sm|md|lg|xl|xxl|xxxl|full)\s*:/, rounded_block)
      refute_includes rounded_block, "--top-nav-float-"
      assert_match(/--sidebar-float-radius:\s*var\(--radius-xxxl\)/, rounded_block)
      assert_match(/--button-border-radius:\s*var\(--radius-full\)/, rounded_block)
      assert_match(/--button-group-radius:\s*var\(--radius-full\)/, rounded_block)
      refute_includes rounded_block, "--button-round-border-radius"
      refute_includes rounded_block, "--button-round-size-sm"
      refute_includes rounded_block, "--button-round-size-md"
      refute_includes rounded_block, "--button-round-size-lg"
      refute_includes rounded_block, "--form-control-round-radius"
      assert_match(/--form-control-radius:\s*1rem/, rounded_block)
      assert_match(/--chat-message-radius:\s*1\.125rem/, rounded_block)
      assert_match(/--chat-message-padding-x:\s*0\.875rem/, rounded_block)
      assert_match(/--chat-message-padding-y:\s*0\.625rem/, rounded_block)
      refute_includes rounded_block, "--chat-link-card-radius:"
      refute_includes rounded_block, "--chat-link-card-padding-x:"
      refute_includes rounded_block, "--chat-link-card-padding-y:"
      refute_includes rounded_block, "--chat-link-card-gap:"
      refute_match(/--chat-message-radius:\s*var\(--radius-full\)/, rounded_block)
      refute_match(/--form-control-radius:\s*var\(--radius-full\)/, rounded_block)
      assert_match(/--search-input-radius:\s*var\(--radius-full\)/, rounded_block)
      assert_match(/--chip-border-radius:\s*var\(--radius-md\)/, rounded_block)
      assert_match(/--sidebar-item-radius:\s*var\(--radius-md\)/, rounded_block)
      assert_match(/--dropdown-item-radius:\s*var\(--radius-md\)/, rounded_block)
      refute_match(/--chip-border-radius:\s*var\(--radius-full\)/, rounded_block)
      assert_match(/--card-radius:\s*var\(--radius-xl\)/, rounded_block)
      assert_match(/--inline-edit-radius:\s*var\(--radius-xl\)/, rounded_block)
      assert_match(/--card-border-width:\s*0;/, rounded_block)
      assert_match(/--card-shadow:\s*var\(--shadow-sm\)/, rounded_block)
      assert_match(/--menu-radius:\s*var\(--radius-xl\)/, rounded_block)
      assert_match(/--modal-radius:\s*var\(--radius-xl\)/, rounded_block)
      refute_match(/^\s*--shadow-/m, rounded_block)
      refute_includes rounded_block, "--button-padding"
      rounded_block.scan(/^\s*(--[a-z0-9-]+)\s*:\s*(.+);$/).each do |name, value|
        refute_equal "var(#{name})", value.strip, "[data-theme=rounded] #{name} must not be a circular self-reference"
      end
    end

    test "rounded sidebar item highlight stays a soft corner and the panel stays large" do
      rounded_block = rounded_body

      assert_match(/--sidebar-item-radius:\s*var\(--radius-md\)/, rounded_block)
      assert_match(/--sidebar-float-radius:\s*var\(--radius-xxxl\)/, rounded_block)
      refute_match(/--sidebar-item-radius:\s*max\(/, rounded_block)
    end

    test "named theme blocks do not circular-map tokens" do
      @css.scan(/\[data-theme~="([^"]+)"\]\s*\{(.*?)\}/m).each do |theme, body|
        body.scan(/^\s*(--[a-z0-9-]+)\s*:\s*(.+);$/).each do |name, value|
          refute_equal "var(#{name})", value.strip, "[data-theme=#{theme}] #{name} must not be a circular self-reference"
        end
      end
    end

    test "dark and ocean stay override-only" do
      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]

      refute_includes dark_block, "--button-primary-background-color"
      refute_includes ocean_block, "--button-primary-background-color"
      refute_includes dark_block, "--space-"
      refute_includes dark_block, "--density"
      refute_includes ocean_block, "--space-"
      refute_includes ocean_block, "--density"
      assert_includes dark_block, "--color-primary"
      assert_includes ocean_block, "--color-primary"
      assert_match(/--sidebar-background-color:\s*oklch\(0\.14 0\.012 250\)/, dark_block)
      assert_match(/--sidebar-float-background-color:\s*oklch\(0\.23 0\.02 250\)/, dark_block)
      assert_match(/--backdrop-tint-opacity:\s*0\.78/, dark_block)
      assert_match(/--sidebar-background-color:\s*oklch\(0\.96 0\.02 220\)/, ocean_block)
    end

    test "secondary ghost chip and overlay paints derive from semantic tokens" do
      {
        "--color-secondary" => "color-mix(in oklab, var(--surface-muted-background-color) 18%, var(--surface-background-color))",
        "--color-secondary-hover" => "color-mix(in oklab, var(--surface-muted-background-color) 70%, var(--surface-background-color))",
        "--color-secondary-text" => "var(--surface-content-color)",
        "--color-ghost-hover" => "color-mix(in oklab, var(--surface-muted-background-color) 35%, var(--surface-background-color))",
        "--color-ghost-text" => "var(--surface-content-color)",
        "--chip-remove-hover-background-color" => "color-mix(in oklab, var(--surface-content-color) 10%, transparent)",
        "--modal-backdrop-color" => "var(--overlay-backdrop-color)",
        "--carousel-chevron-background-color" => "var(--overlay-scrim-color)",
        "--overlay-backdrop-color" => "rgb(0 0 0 / 0.5)",
        "--overlay-scrim-color" => "rgb(31 41 55 / 0.68)",
        "--overlay-edge-offset" => "8px",
        "--dropdown-viewport-margin" => "2rem"
      }.each do |token, value|
        assert_match(/#{Regexp.escape(token)}:\s*#{Regexp.escape(value)}/, root_block)
      end

      theme_block = @css[/@theme inline \{.*?^\}/m]
      assert_match(/--overlay-edge-offset:\s*var\(--overlay-edge-offset\)/, theme_block)
      assert_match(/--dropdown-viewport-margin:\s*var\(--dropdown-viewport-margin\)/, theme_block)

      refute_match(/--color-ghost-text:\s*#333/, root_block)
      refute_match(/--color-secondary:\s*#f5f5f5/, root_block)
      refute_match(/--chip-remove-hover-background-color:\s*rgb\(0 0 0 \/ 0\.1\)/, root_block)
    end

    test "overlay item insets resolve on the item so a parent edge offset cascades" do
      refute_match(/--overlay-inset-(?:sm|md|lg):\s*(?!var\(--overlay-inset-)/, root_block)

      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      item = FlatPack::Engine.root.join("app/components/flat_pack/overlay/item.rb").read

      {
        "sm" => "var(--overlay-inset-sm, var(--overlay-edge-offset))",
        "md" => "var(--overlay-inset-md, calc(var(--overlay-edge-offset) * 2))",
        "lg" => "var(--overlay-inset-lg, calc(var(--overlay-edge-offset) * 3))"
      }.each do |size, value|
        assert_includes css, %([data-fp-inset="#{size}"] {\n  --fp-overlay-item-inset: #{value};)
        refute_includes css, "--overlay-inset-#{size}:"
      end

      assert_includes item, "top-[var(--fp-overlay-item-inset)]"
      assert_includes item, "left-[var(--fp-overlay-item-inset)]"
      refute_match(/--overlay-inset-(?:sm|md|lg):/, item)
      refute_match(/--overlay-edge-offset:/, item)
    end

    test "dark block no longer restates derived component colours" do
      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]

      %w[
        --color-secondary
        --color-secondary-hover
        --color-secondary-text
        --color-ghost-hover
        --color-ghost-text
        --carousel-chevron-background-color
        --switch-track-background-color
        --comments-inline-input-radius
        --search-input-radius
        --modal-backdrop-color
        --list-item-hover-background-color
        --list-item-active-background-color
        --chip-remove-hover-background-color
      ].each do |token|
        refute_includes dark_block, "#{token}:", "dark should not override #{token}; it should follow :root wiring"
      end

      assert_match(/--modal-backdrop-blur:\s*3px/, dark_block)
      assert_match(/--overlay-backdrop-color:\s*rgb\(0 0 0 \/ 0\.65\)/, dark_block)
      assert_match(/--overlay-scrim-color:\s*rgb\(15 20 36 \/ 0\.72\)/, dark_block)
      refute_includes dark_block, "--color-primary-hover"
      assert_includes dark_block, "--primary-shade-mix-target: white"
      assert_includes dark_block, "--shadow-sm"
      assert_includes dark_block, "--bottom-nav-background-color"
      assert_includes dark_block, "--top-nav-background-color"
      assert_includes dark_block, "--sidebar-background-color"
    end

    test "chrome greys alias surface tokens so named themes inherit" do
      {
        "--tabs-pill-inactive-text-color" => "var(--surface-muted-content-color)",
        "--tabs-pill-inactive-hover-background-color" => "var(--surface-hover-background-color)",
        "--tabs-pill-inactive-hover-text-color" => "var(--surface-content-color)",
        "--sidebar-item-hover-background-color" => "var(--surface-hover-background-color)",
        "--top-nav-item-hover-background-color" => "var(--surface-hover-background-color)",
        "--list-item-hover-background-color" => "var(--surface-hover-background-color)",
        "--list-item-active-background-color" => "var(--surface-active-background-color)",
        "--list-marker-color" => "var(--surface-muted-content-color)",
        "--chat-message-incoming-background-color" => "var(--surface-muted-background-color)",
        "--chat-message-incoming-text-color" => "var(--surface-content-color)",
        "--chat-message-incoming-meta-color" => "var(--surface-muted-content-color)",
        "--chat-message-outgoing-background-color" => "var(--surface-hover-background-color)",
        "--chat-message-outgoing-text-color" => "var(--surface-content-color)",
        "--chat-message-outgoing-meta-color" => "var(--surface-muted-content-color)",
        "--chat-message-outgoing-read-receipt-color" => "var(--surface-muted-content-color)",
        "--avatar-background-color" => "var(--surface-muted-background-color)",
        "--avatar-text-color" => "var(--surface-content-color)",
        "--avatar-background-surface-color" => "var(--surface-background-color)",
        "--avatar-text-surface-color" => "var(--surface-content-color)",
        "--avatar-background-primary-color" => "color-mix(in oklab, var(--color-primary) 18%, var(--surface-background-color))",
        "--avatar-text-primary-color" => "color-mix(in oklab, var(--color-primary) 55%, var(--surface-content-color))",
        "--search-input-background-color" => "var(--surface-background-color)"
      }.each do |token, value|
        assert_match(/#{Regexp.escape(token)}:\s*#{Regexp.escape(value)}/, root_block)
      end

      %w[#4b5563 #dfe5ec #f7f7f7 #e5e7eb #ececec #e6e6e6 #1f2937].each do |hex|
        refute_includes root_block, hex
      end

      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      refute_includes dark_block, "--tabs-pill-inactive-text-color"
      refute_includes dark_block, "--sidebar-item-hover-background-color"
      refute_includes dark_block, "--chat-message-incoming-background-color"
      refute_includes dark_block, "--avatar-background-color"
      refute_includes dark_block, "--avatar-background-surface-color"
      refute_includes dark_block, "--avatar-text-surface-color"
      refute_includes dark_block, "--avatar-background-primary-color"
      refute_includes dark_block, "--avatar-text-primary-color"
    end

    test "outgoing chat is a neutral surface and dark and ocean keep it apart from incoming" do
      refute_match(/--chat-message-outgoing-background-color:\s*var\(--color-primary\)/, root_block)
      refute_match(/--chat-message-outgoing-text-color:\s*var\(--color-primary-text\)/, root_block)

      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]

      assert_match(/--chat-message-outgoing-background-color:\s*oklch\(0\.36 0\.015 250\)/, dark_block)
      assert_match(/--chat-message-outgoing-background-color:\s*oklch\(0\.90 0\.025 220\)/, ocean_block)
      refute_includes dark_block, "--chat-message-outgoing-text-color"
      refute_includes ocean_block, "--chat-message-outgoing-text-color"
      refute_includes dark_block, "--chat-message-incoming-background-color"
      refute_includes ocean_block, "--chat-message-incoming-background-color"
    end

    test "alerts and toasts wash status colour instead of filling like buttons" do
      refute_nil root_block, "expected a :root, [data-theme] block in variables.css"

      {
        "--alert-success-background-color" => "color-mix(in oklab, var(--color-success-background-color) 18%, var(--surface-background-color))",
        "--alert-success-border-color" => "color-mix(in oklab, var(--color-success-background-color) 42%, var(--surface-border-color))",
        "--alert-success-text-color" => "var(--surface-content-color)",
        "--alert-success-icon-color" => "color-mix(in oklab, var(--color-success-background-color) 78%, black)",
        "--alert-warning-background-color" => "color-mix(in oklab, var(--color-warning-background-color) 18%, var(--surface-background-color))",
        "--alert-warning-text-color" => "var(--surface-content-color)",
        "--alert-danger-background-color" => "color-mix(in oklab, var(--color-danger-background-color) 18%, var(--surface-background-color))",
        "--alert-danger-text-color" => "var(--surface-content-color)",
        "--toast-info-background-color" => "var(--alert-info-background-color)",
        "--toast-info-border-color" => "var(--alert-info-border-color)",
        "--toast-info-text-color" => "var(--alert-info-text-color)",
        "--toast-info-icon-color" => "var(--alert-info-icon-color)",
        "--toast-success-border-color" => "var(--alert-success-border-color)",
        "--button-success-background-color" => "var(--color-success-background-color)",
        "--badge-success-background-color" => "var(--color-success-background-color)",
        "--button-icon-primary-color" => "var(--color-primary)",
        "--button-icon-success-color" => "var(--color-success-background-color)",
        "--button-icon-warning-color" => "var(--color-warning)",
        "--button-icon-danger-color" => "var(--color-danger-background-color)"
      }.each do |token, value|
        assert_match(/#{Regexp.escape(token)}:\s*#{Regexp.escape(value)}/, root_block)
      end

      refute_match(/--alert-success-background-color:\s*var\(--color-success-background-color\)/, root_block)
      refute_match(/--toast-info-background-color:\s*var\(--color-primary\)/, root_block)
      assert_match(
        /--toast-dismiss-text-color:\s*var\(--surface-muted-content-color\)/,
        root_block
      )
      assert_match(
        /--toast-dismiss-hover-background-color:\s*color-mix\(in oklab, currentColor 8%, transparent\)/,
        root_block
      )
      refute_match(
        /--toast-danger-dismiss-background-color:\s*color-mix\(in oklab, var\(--toast-danger-text-color\)/,
        root_block
      )
    end

    test "rounded toasts use a neutral shell and the status fill on the icon" do
      rounded_block = rounded_body

      refute_nil rounded_block
      {
        "--toast-info-background-color" => "var(--surface-background-color)",
        "--toast-info-border-color" => "var(--surface-border-color)",
        "--toast-info-icon-color" => "var(--surface-muted-content-color)",
        "--toast-success-background-color" => "var(--surface-background-color)",
        "--toast-success-border-color" => "var(--surface-border-color)",
        "--toast-success-icon-color" => "var(--color-success-background-color)",
        "--toast-warning-background-color" => "var(--surface-background-color)",
        "--toast-warning-border-color" => "var(--surface-border-color)",
        "--toast-warning-icon-color" => "var(--color-warning-background-color)",
        "--toast-danger-background-color" => "var(--surface-background-color)",
        "--toast-danger-border-color" => "var(--surface-border-color)",
        "--toast-danger-icon-color" => "var(--color-danger-background-color)"
      }.each do |token, value|
        assert_match(/#{Regexp.escape(token)}:\s*#{Regexp.escape(value)}/, rounded_block)
      end

      refute_includes rounded_block, "78%, black"
      refute_includes rounded_block, "--toast-info-text-color"
      refute_includes rounded_block, "--toast-success-text-color"
      refute_includes rounded_block, "--alert-success-"
      refute_includes rounded_block, "--alert-info-"
      refute_match(/--toast-success-icon-color:\s*var\(--color-success-background-color\)/, root_block)
    end

    test "active pill colours alias the neutral active surface" do
      assert_match(/--tabs-pill-active-background-color:\s*var\(--surface-active-background-color\)/, root_block)
      assert_match(/--tabs-pill-active-border-color:\s*var\(--surface-active-border-color\)/, root_block)
      assert_match(/--tabs-pill-active-text-color:\s*var\(--surface-active-text-color\)/, root_block)
      assert_match(/--tabs-pill-active-shadow:\s*none/, root_block)
      assert_match(/--tabs-stacked-pill-list-background-color:\s*var\(--surface-hover-background-color\)/, root_block)
      refute_match(/--tabs-pill-active-shadow:\s*var\(--shadow-md\)/, root_block)

      application = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      assert_includes application, ".fp-pill-button-slots {"
      assert_includes application, "--tabs-pill-active-background-color: var(--fp-button-background);"
      assert_includes application, "--tabs-pill-active-shadow: var(--shadow-md);"
      refute_includes application, ":not([data-fp-style=\"primary\"])"
      refute_includes application, "--tabs-pill-default-background-color"
    end

    test "range thumb fill follows --color-primary with a surface ring" do
      refute_nil root_block, "expected a :root, [data-theme] block in variables.css"
      assert_match(/--range-fill-color:\s*var\(--color-primary\)/, root_block)
      assert_match(/--range-thumb-color:\s*var\(--color-primary\)/, root_block)
      assert_match(/--range-thumb-border-color:\s*var\(--surface-page-background-color\)/, root_block)
      refute_match(/--range-thumb-color:\s*var\(--surface-background-color\)/, root_block)

      application = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      assert_includes application, "background: var(--range-thumb-color);"
      assert_includes application, "border: 2px solid var(--range-thumb-border-color);"
      assert_includes application, "::-webkit-slider-thumb"
      assert_includes application, "::-moz-range-thumb"
      assert_includes application, ".fp-range-input:disabled"
      assert_includes application, ".fp-range-input:focus-visible"
      assert_includes application, ".fp-range-input-ends"
      assert_includes application, ".fp-range-input-glyph--start"
      assert_includes application, ".fp-range-input-glyph--end"
      assert_includes application, ".fp-range-input-ticks"
      assert_includes application, ".fp-range-input-sample"
      assert_includes application, "font-family: var(--font-sans)"

      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]
      refute_includes dark_block, "--range-thumb-color"
      refute_includes ocean_block, "--range-thumb-color"
      refute_includes dark_block, "--range-thumb-border-color"
      refute_includes ocean_block, "--range-thumb-border-color"
    end

    test "focus ring follows --color-primary and active nav fills follow the active surface" do
      {
        "--color-ring" => "var(--color-primary)",
        "--sidebar-item-active-background-color" => "var(--surface-active-background-color)",
        "--top-nav-item-active-background-color" => "var(--surface-active-background-color)",
        "--sidebar-item-active-text-color" => "var(--surface-active-text-color)",
        "--sidebar-item-active-icon-color" => "var(--surface-active-icon-color)",
        "--top-nav-item-active-text-color" => "var(--surface-active-text-color)",
        "--top-nav-item-active-icon-color" => "var(--surface-active-icon-color)"
      }.each do |token, value|
        assert_match(/#{Regexp.escape(token)}:\s*#{Regexp.escape(value)}/, root_block)
      end

      refute_match(/--color-ring:\s*#333/, root_block)
      refute_match(/--sidebar-item-active-background-color:\s*var\(--color-primary\)/, root_block)
      refute_match(/--top-nav-item-active-background-color:\s*var\(--color-primary\)/, root_block)
    end

    test "hover and active surfaces are one semantic pair" do
      {
        "--surface-hover-background-color" => "#f0f0f0",
        "--surface-active-background-color" => "#e4e4e4",
        "--surface-active-text-color" => "var(--surface-content-color)",
        "--surface-active-icon-color" => "var(--surface-active-text-color)",
        "--surface-active-border-color" => "transparent",
        "--table-row-hover-background-color" => "var(--surface-hover-background-color)",
        "--table-row-selected-background-color" => "var(--surface-active-background-color)",
        "--pagination-current-background-color" => "var(--surface-active-background-color)",
        "--pagination-current-text-color" => "var(--surface-active-text-color)"
      }.each do |token, value|
        assert_match(/#{Regexp.escape(token)}:\s*#{Regexp.escape(value)}/, root_block)
      end

      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]
      assert_match(/--surface-hover-background-color:\s*oklch\(0\.26 0\.02 250\)/, dark_block)
      assert_match(/--surface-active-background-color:\s*oklch\(0\.32 0\.02 250\)/, dark_block)
      assert_match(/--surface-hover-background-color:\s*oklch\(0\.92 0\.03 220\)/, ocean_block)
      assert_match(/--surface-active-background-color:\s*oklch\(0\.88 0\.04 220\)/, ocean_block)
      refute_includes dark_block, "--list-item-hover-background-color"
      refute_includes dark_block, "--sidebar-item-active-background-color"
      refute_includes ocean_block, "--list-item-hover-background-color"
      refute_includes ocean_block, "--list-item-active-background-color"
      refute_includes ocean_block, "--sidebar-item-active-background-color"
    end

    test "default palette re-declares on [data-theme] so descendant themes re-resolve" do
      assert_match(/^:root,\s*\[data-theme\]\s*\{/, @css)
    end

    test "dark and ocean do not freeze --color-ring; they follow --color-primary" do
      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]

      refute_includes dark_block, "--color-ring"
      refute_includes ocean_block, "--color-ring"
    end

    test "bottom nav bar stays a surface, not a brand fill" do
      assert_match(/--bottom-nav-background-color:\s*#2f2f2f/, root_block)
      refute_match(/--bottom-nav-background-color:\s*var\(--color-primary\)/, root_block)
    end

    test "primary painters mix the wrapper colour and a host pin wins" do
      application = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      painter = application[/\[data-fp-style="primary"\],\s*\.fp-fab__trigger,.*?\}/m]

      refute_nil painter, "expected the primary shade recipe on the painters"
      assert_includes painter, "--fp-primary-hover-fill: var(--color-primary-hover, color-mix(in oklab, var(--color-primary) 88%, var(--primary-shade-mix-target, black)))"
      assert_includes painter, "--fp-primary-pressed-fill: var(--button-primary-active-background-color, color-mix(in oklab, var(--color-primary) 80%, var(--primary-shade-mix-target, black)))"
      refute_includes painter, ".flat-pack-comments-composer-input > button[type=\"submit\"]"
      assert_includes painter, ".fp-comments-replies-toggle"
      assert_includes painter, "[data-flat-pack-date-picker-command=\"preset\"]"
      assert_includes painter, "[data-flat-pack-date-picker-command=\"show-calendar\"]"

      primary = application[/\[data-fp-style="primary"\] \{\s*--fp-button-background:.*?\}/m]
      assert_match(
        /--fp-button-hover-background:\s*var\(--button-primary-hover-background-color,/,
        primary
      )
      assert_match(
        /--fp-button-background:\s*var\(--button-primary-background-color,\s*var\(--color-primary\)\)/,
        primary
      )

      assert_includes application, ".fp-button:active:not(:disabled)"
      assert_includes application, "transform: translateY(1px);"
      assert_includes application, "--button-primary-active-background-color: var(--hero-overlay-button-primary-hover-background-color);"
      assert_includes application, "background-color: var(--fab-hover-background-color, var(--fp-primary-hover-fill));"
      assert_includes application, "background-color: var(--fab-background-color, var(--color-primary));"
      assert_includes application, ".fp-button[data-fp-style=\"primary\"]:active:not(:disabled):not(.fp-button-current):not(:has(:checked))"
      assert_includes application, ".flat-pack-radio-group-wrapper label.fp-button:has(:checked):active"
      assert_includes application, "--button-primary-background-color: var(--comments-composer-submit-background-color, var(--color-primary));"
      assert_includes application, "--button-primary-hover-background-color: var(--comments-composer-submit-hover-background-color, var(--fp-primary-hover-fill));"
      assert_includes application, "--button-shadow: var(--comments-composer-submit-shadow);"
      refute_includes application, "--button-primary-background-color: var(--comments-composer-submit-background-color, var(--button-primary-background-color));"
      refute_match(/^\s*background-color:\s*var\(--comments-composer-submit-background-color,\s*var\(--color-primary\)\);/, application)
      assert_includes application, "[data-flat-pack-date-picker-command=\"day\"].bg-\\[var\\(--button-primary-background-color\\)\\]"
      assert_includes application, "[data-flat-pack-date-picker-command=\"day\"].bg-\\[var\\(--button-primary-background-color\\)\\]\\/20"
      refute_includes painter, "[data-flat-pack-date-picker-command=\"day\"]"

      fab_active = application[/\.fp-fab__trigger:active \{.*?\}/m]
      refute_includes fab_active, "background-color"
      refute_includes fab_active, "--fp-primary-pressed-fill"
      assert_includes fab_active, "translateY(1px)"

      rich_text = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/rich_text.css").read
      assert_includes rich_text, "background-color: var(--fp-primary-hover-fill);"
      assert_includes rich_text, "border-color: var(--fp-primary-hover-fill);"
      assert_includes rich_text, "border-radius: calc(var(--form-control-radius, var(--radius-md, 0.5rem)) - 1px);"
      assert_includes rich_text, "border-radius: 0 0 calc(var(--form-control-radius, var(--radius-md, 0.5rem)) - 1px) calc(var(--form-control-radius, var(--radius-md, 0.5rem)) - 1px);"
      refute_includes application, "color-mix(in oklab, var(--color-primary) 90%, black)"
      refute_includes @css, "color-mix(in oklab, var(--color-primary) 90%, black)"
    end

    test "inline radio selection tints primary instead of the active surface" do
      application = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      start = application.index(".flat-pack-radio-group-wrapper label.fp-button:has(:checked)")
      rule = application[start, 900]

      refute_nil start
      assert_includes rule, "color-mix(in oklab, var(--color-primary) 12%, var(--surface-background-color))"
      assert_includes rule, "--fp-button-text: var(--color-primary);"
      assert_includes rule, "--fp-button-border: var(--color-primary);"
      assert_includes rule, ".flat-pack-radio-group-wrapper label.fp-button:has(:checked):hover"
      assert_includes rule, ".flat-pack-radio-group-wrapper label.fp-button:has(:checked):active"
      refute_includes rule, "20%"
      refute_includes rule, "--surface-active-"
      refute_includes rule, "--button-shadow"
      refute_includes rule, "background-color: var(--color-primary)"
    end

    test "aside widths are theme tokens beside the sidebar widths" do
      theme_block = @css[/@theme inline \{.*?^\}/m]
      assert_match(/--aside-width:\s*var\(--aside-width\);/, theme_block)
      assert_match(/--aside-min-width:\s*var\(--aside-min-width\);/, theme_block)
      assert_match(/--aside-max-width:\s*var\(--aside-max-width\);/, theme_block)
      assert_match(/--aside-width:\s*20rem/, root_block)
      assert_match(/--aside-min-width:\s*16rem/, root_block)
      assert_match(/--aside-max-width:\s*32rem/, root_block)
      refute_includes root_block, "--fp-panel-width"
      refute_includes root_block, "--fp-panel-min"
    end

    test "resize handle colors are theme tokens on the shared separator" do
      theme_block = @css[/@theme inline \{.*?^\}/m]
      assert_match(/--resize-handle-color:\s*var\(--resize-handle-color\);/, theme_block)
      assert_match(/--resize-handle-active-color:\s*var\(--resize-handle-active-color\);/, theme_block)
      assert_match(/--resize-handle-color:\s*var\(--surface-border-color\);/, root_block)
      assert_match(/--resize-handle-active-color:\s*var\(--surface-muted-content-color\);/, root_block)

      application = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      handle = application[/\n  \.fp-panel-resize \{.*?\n  \[data-flat-pack-sidebar-floating="true"\]:has\(> \.fp-panel-resize:focus-visible/m]
      assert_includes handle, "background-color: var(--resize-handle-color);"
      assert_includes handle, "background-color: var(--resize-handle-active-color);"
      assert_includes handle, "cursor: col-resize"
      focus = handle[/\.fp-panel-resize:focus-visible:not\(\[data-pointer-focus\]\)::after \{.*?\}/m]
      assert_includes focus, "width: 3px;"
      assert_includes focus, "background-color: var(--color-ring);"
      assert_includes focus, "box-shadow: 0 0 0 2px color-mix(in oklab, var(--color-ring) 70%, transparent);"
      assert_includes handle, "outline: none"
      refute_includes handle, "outline: 2px solid var(--color-ring)"
      refute_includes handle, "35%"
      after = handle[/\.fp-panel-resize::after \{.*?\}/m]
      refute_includes after, "opacity: 0"
    end

    test "page and surface are separate and cards take border and shadow from the theme" do
      assert_match(/--surface-background-color:\s*#fff;/, root_block)
      assert_match(/--surface-page-background-color:\s*#f8f9fa;/, root_block)

      dark_block = @css[/\[data-theme~="dark"\]\s*\{(.*?)\}/m, 1]
      ocean_block = @css[/\[data-theme~="ocean"\]\s*\{(.*?)\}/m, 1]
      assert_match(/--surface-page-background-color:\s*oklch\(0\.12 0\.01 250\)/, dark_block)
      assert_match(/--surface-background-color:\s*oklch\(0\.19 0\.015 250\)/, dark_block)
      assert_match(/--surface-muted-background-color:\s*oklch\(0\.26 0\.02 250\)/, dark_block)
      assert_match(/--surface-page-background-color:\s*oklch\(0\.96 0\.018 220\)/, ocean_block)
      assert_match(/--surface-background-color:\s*#fff;/, ocean_block)
      refute_includes dark_block, "--card-border-width"
      refute_includes ocean_block, "--card-border-width"
      refute_includes dark_block, "--card-shadow"
      refute_includes ocean_block, "--card-shadow"
      refute_match(/--surface-background-color:/, rounded_body)
      refute_match(/--surface-page-background-color:/, rounded_body)

      assert_match(/--button-focus-ring-offset-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--fab-focus-ring-offset-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--avatar-group-ring-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--color-swatch-ring-offset-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--font-swatch-ring-offset-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--range-thumb-border-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--timeline-marker-icon-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--switch-thumb-background-color:\s*var\(--surface-page-background-color\)/, root_block)
      assert_match(/--skip-link-text-color:\s*var\(--surface-background-color\)/, root_block)
      assert_match(/--sidebar-background-color:\s*var\(--surface-page-background-color\)/, root_block)

      application = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      assert_includes application, "--button-focus-ring-offset-color: var(--flat-pack-surface-fill);"
      assert_includes application, ".fp-card[data-background=\"default\"]"
      assert_includes application, "[data-flat-pack--modal-target=\"dialog\"]"
    end

    test "pill track background defaults to transparent" do
      assert_match(/--tabs-pill-list-background-color:\s*transparent/, root_block)
      assert_includes @css, "--tabs-pill-list-background-color: var(--tabs-pill-list-background-color);"
    end

    private

    def token_names(block)
      block.to_s.scan(/^\s*(--[a-z0-9-]+)\s*:/).flatten.sort
    end

    def root_block
      @css[/^:root(?:,\s*\[data-theme\])?\s*\{.*?^\}/m]
    end

    def scale_block
      @css[/^\/\* Spacing scale\..*?\n:root \{\n.*?\n\}/m]
    end

    def rounded_body
      @css[/\[data-theme~="rounded"\]\s*\{(.*?)\}/m, 1]
    end
  end
end
