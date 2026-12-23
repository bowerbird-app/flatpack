# frozen_string_literal: true

require "test_helper"

module FlatPack
  class NavigableScreenSlotCssTest < ActiveSupport::TestCase
    test "kit CSS hides screen header actions and footer while they sit in the navigable frame" do
      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      rule = css[/\[data-flat-pack--navigable-target="frame"\] \[data-fp-screen-header-actions\],\s*\[data-flat-pack--navigable-target="frame"\] \[data-fp-screen-footer\] \{[^}]+\}/m]

      assert rule, "expected a navigable-frame rule for screen header actions and footer slots"
      assert_includes rule, "display: none;"
      refute_match(/\[data-fp-screen-header-actions\][^{]*\{[^}]*display:\s*none/, css.gsub(rule, ""))
      refute_match(/\[data-fp-screen-footer\][^{]*\{[^}]*display:\s*none/, css.gsub(rule, ""))
    end
  end
end
