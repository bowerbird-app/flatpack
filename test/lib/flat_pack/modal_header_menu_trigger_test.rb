# frozen_string_literal: true

require "test_helper"

module FlatPack
  class ModalHeaderMenuTriggerTest < ActiveSupport::TestCase
    test "dialog header menu trigger uses surface and primary tokens" do
      css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
      rule = css[/\/\* Secondary fill is a pale block beside the ghost close control\. \*\/.*?\.fp-button-group-menu__trigger:focus-visible \{[^}]+\}/m]

      assert rule
      assert_includes rule, ".flat-pack-modal__header .fp-modal__header-actions .fp-button-group-menu__trigger"
      refute_includes rule, "data-flat-pack--navigable-target"
      assert_includes rule, "--button-secondary-background-color: transparent;"
      assert_includes rule, "--button-secondary-text-color: var(--surface-muted-content-color);"
      assert_includes rule, "--button-secondary-hover-background-color: transparent;"
      assert_includes rule, "background-color: transparent;"
      assert_includes rule, "--button-focus-ring-color: var(--color-primary);"
      assert_includes rule, "color: var(--surface-content-color);"
      assert_includes rule, "box-shadow: inset 0 0 0 2px var(--color-primary);"
      refute_match(/#[0-9a-fA-F]{3,8}/, rule)
    end
  end
end
