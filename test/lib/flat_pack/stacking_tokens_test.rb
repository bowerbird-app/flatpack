# frozen_string_literal: true

require "test_helper"

module FlatPack
  class StackingTokensTest < ActiveSupport::TestCase
    setup do
      root = FlatPack::Engine.root
      @variables = root.join("app/assets/stylesheets/flat_pack/variables.css").read
      @application = root.join("app/assets/stylesheets/flat_pack/application.css").read
      @theme = @variables[/@theme inline \{.*?^\}/m]
      @root = @variables[/^:root,\s*\[data-theme\]\s*\{.*?^\}/m]
    end

    test "the page scale is declared once and registered for Tailwind" do
      scale = {
        "--z-overlay" => "1",
        "--z-top-nav" => "20",
        "--z-dropdown" => "40",
        "--z-scrim" => "48",
        "--z-fab" => "45",
        "--z-modal" => "50",
        "--z-toast" => "60",
        "--z-drawer" => "70",
        "--z-skip-link" => "100"
      }

      scale.each do |name, value|
        assert_includes @theme, "#{name}: var(#{name});", name
        assert_includes @root, "#{name}: #{value};", name
      end

      refute_match(/--fab-z-index\s*:/, @variables)
      refute_match(/var\(--fab-z-index\)/, @variables)
      refute_match(/var\(--fab-z-index\)/, @application)
    end

    test "kit CSS points shell layers at the scale" do
      assert_includes @application, ".fp-overlay {\n  isolation: isolate;\n}"
      assert_includes @application, "z-index: var(--z-top-nav);"
      assert_equal 2, @application.scan("z-index: calc(var(--z-top-nav) + 10);").size
      assert_includes @application, "z-index: var(--z-scrim);"
      assert_includes @application, "z-index: var(--z-fab);"
      assert_includes @application, "z-index: var(--z-skip-link);"
      assert_includes @application, "z-index: var(--z-drawer);"
      assert_includes @application, "z-index: calc(var(--z-fab) + 1);"
      assert_includes @application, ".fp-button-dropdown__menu {\n  z-index: var(--z-modal);"
      assert_includes @application, ".fp-button-group-menu[data-open=\"true\"] > .fp-button-group-menu__panel {\n  position: absolute;\n  z-index: var(--z-modal);"
    end

    test "listed components use the matching token class" do
      expectations = {
        "app/components/flat_pack/overlay/item.rb" => "z-[var(--z-overlay)]",
        "app/components/flat_pack/search/component.rb" => "z-[var(--z-dropdown)]",
        "app/components/flat_pack/popover/component.rb" => "z-[var(--z-dropdown)]",
        "app/components/flat_pack/combobox/component.rb" => "z-[var(--z-dropdown)]",
        "app/components/flat_pack/bottom_nav/component.rb" => "z-[var(--z-dropdown)]",
        "app/components/flat_pack/sidebar_layout/component.rb" => "z-[var(--z-scrim)]",
        "app/components/flat_pack/sidebar_layout/panel.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/modal/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/tooltip/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/sidebar/item/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/sidebar/group/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/sidebar/section_title/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/command_palette/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/lightbox/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/button/dropdown/component.rb" => "z-[var(--z-modal)]",
        "app/components/flat_pack/toast/component.rb" => "z-[var(--z-toast)]",
        "app/components/flat_pack/toasts/region/component.rb" => "z-[var(--z-toast)]",
        "app/components/flat_pack/drawer/component.rb" => "z-[var(--z-drawer)]",
        "app/components/flat_pack/skip_link/component.rb" => "z-[var(--z-skip-link)]",
        "app/javascript/flat_pack/controllers/toasts_region_controller.js" => "z-[var(--z-toast)]"
      }

      expectations.each do |relative, token_class|
        source = FlatPack::Engine.root.join(relative).read

        assert_includes source, token_class, relative
      end

      overlay = FlatPack::Engine.root.join("app/components/flat_pack/overlay/item.rb").read
      select = FlatPack::Engine.root.join("app/components/flat_pack/select/component.rb").read
      search = FlatPack::Engine.root.join("app/components/flat_pack/search/component.rb").read

      refute_includes overlay, "z-10"
      refute_includes select, "z-10"
      refute_includes select, "z-[var(--z-dropdown)]"
      assert_includes select, 'popover: "manual"'
      refute_includes search, "z-20"
    end
  end
end
