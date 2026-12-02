# frozen_string_literal: true

require "test_helper"

module FlatPack
  class OverlayContainmentTest < ActiveSupport::TestCase
    test "kit CSS contains overlay scroll, touch, and safe-area rules" do
      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read

      assert_includes css, "touch-action: manipulation"
      assert_includes css, ".fp-touch-manipulation"
      assert_includes css, ".fp-hit-slop"
      assert_includes css, ".fp-hit-slop::after"
      assert_includes css, ".fp-overlay-pad"
      assert_includes css, ".fp-top-nav"
      assert_top_nav_padding_is_unlayered(css)
      assert_includes css, "--top-nav-height"
      assert_includes css, 'html:has(.fp-top-nav[data-fp-top-nav-size="lg"])'
      assert_includes css, "--hero-overlay-copy-padding-top: calc(var(--top-nav-height) + env(safe-area-inset-top, 0px) + 2rem);"
      assert_includes css, '.fp-top-nav[data-fp-top-nav-size="lg"]'
      assert_includes css, "--top-nav-height: 96px;"
      assert_includes css, "--top-nav-backdrop-blur"
      assert_includes css, "[data-scrolled=\"true\"]"
      assert_includes css, ".fp-hero-overlay"
      assert_includes css, "--hero-overlay-min-height"
      assert_includes css, "--hero-overlay-copy-padding-top"
      assert_includes css, ".fp-toast-region"
      assert_includes css, ".fp-bottom-nav"
      assert_includes css, ".fp-fab"
      assert_includes css, ".fp-fab--contained"
      assert_includes css, "position: absolute"
      assert_includes css, "--z-fab"
      assert_includes css, "--fab-size-sm"
      assert_includes css, '[data-fp-size="sm"] .fp-fab__trigger--extended'
      assert_includes css, "env(safe-area-inset-bottom, 0px)"
      assert_includes css, "--fp-fab-nav-offset"
      assert_includes css, '[data-fp-position="top_right"] .fp-fab__cluster'
      assert_includes css, '.fp-fab__action[data-fp-style="danger"]'
      assert_includes css, ".fp-sidebar-drawer"
      assert_includes css, "overscroll-behavior: contain"
      assert_includes css, "env(safe-area-inset-top, 0px)"
      assert_includes css, "env(safe-area-inset-right, 0px)"
      assert_includes css, "env(safe-area-inset-bottom, 0px)"
      assert_includes css, "env(safe-area-inset-left, 0px)"
      assert_includes css, "[data-controller~=\"flat-pack--modal\"]"
      assert_includes css, "[data-controller~=\"flat-pack--drawer\"]"
      assert_includes css, "[data-controller~=\"flat-pack--navigable\"]"
      assert_includes css, "[data-fp-navigable-busy]"
      assert_includes css, "[data-controller~=\"flat-pack--command-palette\"]"
      assert_includes css, ".fp-drawer-body"
      assert_includes css, ".fp-progress-fill"
      assert_includes css, ".fp-stepper-marker"
      assert_includes css, ".fp-range-input"
      assert_includes css, ".fp-range-input-ends"
      assert_includes css, ".fp-range-input-glyph"
      assert_includes css, ".fp-range-input-preview"
      assert_includes css, ".fp-range-input-ticks"
      assert_includes css, ".fp-range-input-sample"
      assert_includes css, "::-webkit-slider-thumb"
      assert_includes css, "::-moz-range-thumb"
      assert_includes css, "::-moz-range-progress"
      assert_includes css, "--range-progress"
      assert_includes css, "var(--range-thumb-color)"
      assert_includes css, "var(--range-thumb-border-color)"
      assert_includes css, ".flat-pack-list-item-icon"
      assert_includes css, ".fp-skip-link"
      assert_includes css, "transform: translateY(calc(-100% - 2rem));"
      assert_includes css, "[data-controller~=\"flat-pack--lightbox\"]"
      assert_includes css, ".flat-pack-modal__body"
    end

    def assert_page_scroll_overlay_grows_past_end_padding(css, layer_end)
      rule_at = css.index('[data-fp-modal-scroll="page"].flex {')

      refute_nil rule_at
      assert_operator rule_at, :>, layer_end
      assert_includes css[rule_at, 80], "display: block;"
      refute_includes css, '[data-fp-modal-scroll="body"].flex'
    end

    def assert_top_nav_padding_is_unlayered(css)
      layer_end = layered_components_end_index(css)
      rule_at = css.index(/^\.fp-top-nav \{/)

      refute_nil rule_at
      assert_operator rule_at, :>, layer_end
      assert_includes css[rule_at, 700], "padding-left: max(var(--top-nav-padding-inline), env(safe-area-inset-left, 0px));"
      assert_includes css[rule_at, 700], "padding-right: max(var(--top-nav-padding-inline), env(safe-area-inset-right, 0px));"
    end

    test "overlay pad and modal viewport caps are unlayered and use dvh" do
      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      layer_end = layered_components_end_index(css)
      pad_at = css.index(/^\.fp-overlay-pad \{/)

      refute_nil pad_at
      assert_operator pad_at, :>, layer_end
      assert_includes css, ".fp-modal-overlay-min"
      assert_page_scroll_overlay_grows_past_end_padding(css, layer_end)
      assert_includes css, ".fp-modal-dialog-cap"
      assert_includes css, ".fp-modal-page-sticky"
      assert_includes css, ".fp-modal-sticky-footer"
      assert_includes css, ".fp-modal-sticky-header"
      assert_includes css, "min-height: 100vh;"
      assert_includes css, "min-height: 100dvh;"
      assert_includes css, "max-height: calc(100vh - 2rem);"
      assert_includes css, "max-height: calc(100dvh - 2rem);"
    end

    def layered_components_end_index(css)
      start = css.index("@layer components")
      raise "missing @layer components" unless start

      open_at = css.index("{", start)
      depth = 0
      css.each_char.with_index do |char, index|
        next if index < open_at

        depth += 1 if char == "{"
        depth -= 1 if char == "}"
        return index if depth.zero?
      end

      raise "unclosed @layer components"
    end

    test "drawer and command palette animate Tailwind v4 translate and scale" do
      drawer = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/drawer_controller.js").read
      palette = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/command_palette_controller.js").read
      modal = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/modal_controller.js").read

      assert_includes drawer, "style.translate"
      assert_includes drawer, "closedTranslate"
      assert_includes drawer, "document.body.appendChild"
      assert_includes drawer, "ensureInBody"
      assert_includes drawer, "restorePosition"
      assert_includes drawer, "data-fp-drawer-slot"
      refute_includes drawer, "style.transform"
      assert_includes palette, "style.scale"
      refute_includes palette, "style.transform"
      assert_includes modal, "style.scale"
      assert_includes modal, "this.element.scrollTop = 0"
      refute_includes modal, "style.transform"

      helper = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/trigger_origin.js").read
      assert_includes helper, "style.transform"
      assert_includes helper, "translate("
    end

    test "modal body lock also sets overscroll-behavior none" do
      js = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/modal_controller.js").read

      assert_includes js, 'document.body.style.overscrollBehavior = "none"'
      assert_includes js, 'document.body.style.removeProperty("overscroll-behavior")'
    end

    test "toast fallback container uses the toast region class instead of inline offsets" do
      js = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/toasts_region_controller.js").read

      assert_includes js, "fp-toast-region"
      refute_includes js, "container.style.top"
      refute_includes js, "container.style.right"
    end

    test "layout generator and dummy layouts set viewport-fit cover" do
      paths = [
        "lib/generators/flat_pack/templates/layout/sidebar_layout.html.erb.tt",
        "test/dummy/app/views/layouts/application.html.erb",
        "test/dummy/app/views/layouts/mobile.html.erb",
        "test/dummy/app/views/layouts/devise.html.erb",
        "test/dummy/app/views/layouts/fullpage.html.erb"
      ]

      paths.each do |relative|
        content = FlatPack::Engine.root.join(relative).read

        assert_includes content, "viewport-fit=cover", relative
      end
    end
  end
end
