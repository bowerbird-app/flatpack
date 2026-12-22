# frozen_string_literal: true

require "test_helper"
require "open3"

module FlatPack
  class SidebarLayoutControllerTest < ActiveSupport::TestCase
    test "desktop collapse keeps labels in flow until width finishes" do
      test_file = FlatPack::Engine.root.join("test/javascript/sidebar_layout_controller_test.js")
      stdout, status = Open3.capture2e("node", "--test", test_file.to_s)

      assert status.success?, stdout
    end

    test "collapsed icon tooltips follow the rail instead of sr-only" do
      test_file = FlatPack::Engine.root.join("test/javascript/tooltip_controller_test.js")
      stdout, status = Open3.capture2e("node", "--test", test_file.to_s)

      assert status.success?, stdout
    end

    test "kit CSS fades sidebar labels without overlaying the hamburger" do
      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      controller = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/sidebar_layout_controller.js").read

      assert_includes css, ".fp-sidebar-label"
      assert_match(/opacity\s+var\(--duration-fast\)\s+var\(--easing-standard\)/, css)
      assert_includes css, "[data-flat-pack-sidebar-collapsed=\"true\"] .fp-sidebar .fp-sidebar-label"
      assert_includes css, ".fp-sidebar[data-flat-pack-sidebar-collapsed=\"true\"] .fp-sidebar-label"
      assert_includes css, "padding-left: var(--sidebar-item-padding-collapsed) !important"
      assert_includes css, "padding-left: 0 !important"
      assert_includes css, "gap: 0 !important"
      assert_includes css, "margin-left: calc((var(--sidebar-collapsed-width) - var(--sidebar-collapsed-frame, 1px) - (var(--sidebar-item-inset) * 2) - 1.25rem) / 2 - var(--sidebar-item-padding-collapsed)) !important"
      assert_includes css, ".fp-sidebar[data-flat-pack-sidebar-collapsed=\"true\"] [data-flat-pack-sidebar-item=\"true\"] > [data-flat-pack-sidebar-item-icon=\"true\"]"
      refute_includes css, "[data-flat-pack-sidebar-floating=\"true\"][data-flat-pack-sidebar-collapsed=\"true\"] [data-flat-pack-sidebar-item=\"true\"]"
      assert_includes css, "[data-flat-pack-sidebar-floating=\"true\"]"
      assert_includes css, "margin-top: var(--sidebar-float-inset) !important;"
      assert_includes css, "margin-left: var(--sidebar-float-inset) !important;"
      assert_includes css, "margin-right: var(--sidebar-float-inset) !important;"
      assert_includes css, "border-radius: var(--sidebar-float-radius);"
      assert_includes css, "[data-flat-pack-layout-background]"
      assert_includes css, "isolation: isolate;"
      assert_includes css, ".fp-backdrop"
      assert_includes css, "[data-flat-pack-layout-background] > .fp-backdrop"
      shell = css[/\[data-flat-pack-layout-background\] \{.*?\n\}/m]
      layer = css[/\[data-flat-pack-layout-background\] > \.fp-backdrop \{.*?\n\}/m]
      assert_includes shell, "position: relative;"
      assert_includes shell, "isolation: isolate;"
      assert_includes layer, "position: absolute;"
      assert_includes layer, "inset: 0;"
      assert_includes layer, "z-index: -1;"
      assert_includes layer, "border-radius: 0;"
      refute_includes layer, "position: fixed;"
      assert_includes css, "filter: blur(var(--backdrop-blur)) var(--backdrop-filter);"
      assert_includes css, "background-color: var(--backdrop-tint-color);"
      assert_includes css, "opacity: var(--backdrop-tint-opacity);"
      assert_includes css, "@media (prefers-reduced-transparency: reduce)"
      assert_includes css, ".fp-backdrop-media {\n    visibility: hidden;\n  }"
      assert_includes css, "@supports not ((filter: blur(1px)) or (-webkit-filter: blur(1px)))"
      refute_includes css, ".fp-layout-background"
      refute_includes css, "--layout-background-"
      assert_includes css, "--surface-page-background-color: transparent;"
      assert_includes css, "html[data-theme]:not([data-theme~=\"rounded\"]) [data-flat-pack-sidebar-floating=\"true\"]"
      refute_includes css, "[data-flat-pack-sidebar-floating=\"true\"] aside"
      assert_includes css, ".fp-sidebar-drawer[data-flat-pack-sidebar-floating=\"true\"] > :not(script):not(.fp-panel-resize)"
      assert_includes css, "[data-flat-pack-sidebar-floating=\"true\"] > .fp-panel-resize::after"
      assert_includes css, "content: none;"
      assert_includes css, "[data-flat-pack-panel-dragging=\"true\"]"
      assert_includes css, "border-color: var(--resize-handle-active-color) !important;"
      assert_includes css, "right: calc(-0.25rem - 1px);"
      assert_includes css, "left: calc(-0.25rem - 1px);"
      assert_includes css, ".fp-layout-top-nav"
      assert_includes css, ".fp-layout-top-nav::before"
      assert_includes css, "background-color: var(--top-nav-background-color);"
      refute_includes css, "box-shadow: inset 0 -1px 0 var(--top-nav-border-color);"
      assert_includes css, "bottom: calc(-1 * var(--top-nav-fade-height));"
      assert_includes css, "mask-image: linear-gradient("
      assert_includes css, ".fp-layout-top-nav[data-scrolled=\"true\"]::before"
      assert_includes css, "backdrop-filter: blur(var(--top-nav-backdrop-blur));"
      refute_match(/\.fp-layout-top-nav\s*\{[^}]*mask-image/m, css)
      refute_match(/\.fp-layout-top-nav\s*\{[^}]*overflow:\s*hidden/m, css)
      assert_includes css, "[data-flat-pack-content-scroll=\"behind\"]"
      assert_includes css, "padding-top: calc(var(--top-nav-height) + env(safe-area-inset-top, 0px));"
      assert_includes css, "scroll-padding-top: calc(var(--top-nav-height) + env(safe-area-inset-top, 0px));"
      assert_includes css, ".fp-layout-content"
      assert_includes css, "padding-inline: var(--layout-content-inset);"
      assert_includes css, ".fp-layout-column"
      assert_includes css, "max-width: var(--layout-content-max-width);"
      assert_includes css, "margin-inline: auto;"
      assert_includes css, "padding-left: max(var(--top-nav-padding-inline), env(safe-area-inset-left, 0px));"
      assert_includes css, ".fp-top-nav__section :where(input, select, textarea)"
      refute_includes css, "data-flat-pack-top-nav-floating"
      refute_includes css, "data-flat-pack-top-nav-section"
      refute_includes css, "--top-nav-float-"
      refute_includes controller, "syncFloatingTopNavClearance"
      refute_includes controller, "applyFloatingTopNavClearance"
      assert_includes css, "border-radius: var(--sidebar-float-radius);"
      desktop_rail = css[/Sidebar layout:.*?\n  \}/m]
      refute_nil desktop_rail
      assert_includes desktop_rail, "@media (min-width: 768px)"
      assert_includes desktop_rail, "width: var(--sidebar-width) !important;"
      assert_includes desktop_rail, "width: var(--sidebar-collapsed-width) !important;"
      assert_includes desktop_rail, "[data-flat-pack-sidebar-width=\"content\"] aside"
      assert_includes desktop_rail, "width: var(--sidebar-measured-width, max-content) !important;"
      assert_includes desktop_rail, "min-width: var(--sidebar-measured-width, var(--sidebar-content-min-width)) !important;"
      assert_includes desktop_rail, "max-width: var(--sidebar-measured-width, var(--sidebar-content-max-width)) !important;"
      assert_includes desktop_rail, "interpolate-size: allow-keywords;"
      assert_includes desktop_rail, ".fp-sidebar-drawer"
      assert_includes desktop_rail, "width: var(--sidebar-width) !important;"
      refute_includes css, "width: 16rem !important;"
      refute_includes css, "width: 4rem !important;"
      assert_includes controller, "var(--sidebar-width, 16rem)"
      assert_includes controller, "var(--sidebar-collapsed-width, 4rem)"
      assert_includes controller, "rememberOpenWidth"
      assert_includes controller, 'setProperty("transition-property", "none", "important")'
      refute_includes controller, 'style.width = "16rem"'
      refute_includes controller, 'style.width = "4rem"'
      assert_includes desktop_rail, "[data-flat-pack-sidebar-floating=\"true\"]"
      assert_includes desktop_rail, "[data-flat-pack-sidebar-floating=\"true\"]:not([data-flat-pack-sidebar-height=\"content\"])"
      assert_includes desktop_rail, "height: calc(100vh - (var(--sidebar-float-inset) * 2)) !important;"
      assert_includes desktop_rail, "[data-flat-pack-sidebar-floating=\"true\"][data-flat-pack-sidebar-height=\"content\"]"
      assert_includes desktop_rail, "height: auto !important;"
      assert_includes desktop_rail, "max-height: calc(100vh - (var(--sidebar-float-inset) * 2)) !important;"
      refute_includes css.sub(desktop_rail, ""), "[data-flat-pack-sidebar-height=\"content\"]"
      refute_includes css, "margin-left: calc((100% - 1.25rem) / 2)"
      refute_includes css, "justify-content: center"
      assert_includes desktop_rail, "[data-flat-pack-sidebar-collapsed=\"true\"] .fp-sidebar"
      refute_includes css, "desktopToggle"
      refute_includes controller, "delayContentReveal"
      refute_includes controller, "setDesktopExpandedContentVisible"
      refute_includes controller, "Align active navigation item to the top"
      refute_includes controller, "applyCollapsedRestState"
      refute_includes controller, "scheduleCollapsedRestState"
      assert_includes controller, "scheduleScrollRestore"
      assert_includes controller, "markItemCurrent"
      refute_includes controller, "isSectionTitleLabel"
      refute_includes controller, "labelNodes"
      refute_includes controller, 'querySelector("aside")'
      refute_includes controller, "clearCollapsedRestState"
    end

    test "phone stack uses the floating surface and drawers share the inner corner" do
      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read

      overlap = css[/\[data-flat-pack-aside-mobile="stack"\] > \[data-flat-pack--sidebar-layout-target="sidebar"\].*?grid-row: 1;\n  \}/m]
      refute_includes overlap, ".fp-backdrop"
      assert_includes css, "margin-top: var(--stack-gap-md) !important;"
      assert_includes css, "margin-bottom: var(--stack-gap-md) !important;"
      refute_includes css, "margin-block: var(--sidebar-float-inset, 1rem) !important;"
      assert_includes css, "[data-controller~=\"flat-pack--sidebar-layout\"][data-flat-pack-aside-mobile=\"stack\"] .fp-layout-column"
      assert_includes css, "padding-bottom: 0;"
      assert_includes css, "[data-flat-pack--sidebar-layout-target=\"asideToggle\"]"
      assert_includes css, "[data-action*=\"closeAside\"]"
      assert_includes css, ".fp-sidebar-drawer[data-flat-pack-panel=\"aside\"][data-flat-pack-aside-mobile=\"stack\"][data-flat-pack-sidebar-floating=\"true\"]"
      assert_includes css, "background-color: var(--sidebar-float-background-color);"
      assert_includes css, "box-shadow: var(--sidebar-float-shadow);"
      assert_includes css, "html[data-theme]:not([data-theme~=\"rounded\"]) .fp-sidebar-drawer[data-flat-pack-panel=\"aside\"][data-flat-pack-aside-mobile=\"stack\"][data-flat-pack-sidebar-floating=\"true\"]"
      assert_includes css, "html[data-theme~=\"rounded\"] .fp-sidebar-drawer[data-mobile-drawer-side=\"left\"]:not([data-flat-pack-aside-mobile=\"stack\"])"
      assert_includes css, "border-top-right-radius: var(--sidebar-float-radius);"
      assert_includes css, "border-bottom-right-radius: var(--sidebar-float-radius);"
      assert_includes css, "html[data-theme~=\"rounded\"] .fp-sidebar-drawer[data-mobile-drawer-side=\"right\"]:not([data-flat-pack-aside-mobile=\"stack\"])"
      assert_includes css, "border-top-left-radius: var(--sidebar-float-radius);"
      assert_includes css, "border-bottom-left-radius: var(--sidebar-float-radius);"
    end
  end
end
