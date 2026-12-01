# frozen_string_literal: true

require "test_helper"

module FlatPack
  class TailwindSourceTest < ActiveSupport::TestCase
    SELF_REFERENTIAL_VARIABLE_PATTERN = /--([a-zA-Z][\w-]*):\s*var\(--\1\)/
    TEMPLATE_PATH = FlatPack::Engine.root.join("lib/generators/flat_pack/templates/tailwind_config.css.tt")
    DUMMY_TAILWIND_PATH = Rails.root.join("app/assets/stylesheets/application.tailwind.css")
    VARIABLES_PATH = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css")
    INSTALL_GENERATOR_PATH = FlatPack::Engine.root.join("lib/generators/flat_pack/install_generator.rb")
    AI_README_PATH = FlatPack::Engine.root.join("docs/ai/README.md")
    COMPILED_DUMMY_CSS_PATH = Rails.root.join("app/assets/builds/application.css")
    RADIUS_LITERAL = /--radius-[a-z0-9-]+:\s*+(?!var\()[^;]+;/

    test "generator tailwind template avoids self referential css variable mappings" do
      content = TEMPLATE_PATH.read

      assert_no_match SELF_REFERENTIAL_VARIABLE_PATTERN, content
    end

    test "dummy tailwind scaffold avoids self referential css variable mappings" do
      content = DUMMY_TAILWIND_PATH.read

      assert_no_match SELF_REFERENTIAL_VARIABLE_PATTERN, content
    end

    test "dummy host stylesheet re-sets kit radii on unlayered :root" do
      content = DUMMY_TAILWIND_PATH.read
      root_block = content[/^:root \{.*?^\}/m]

      refute_nil root_block, "expected an unlayered :root block in dummy application.tailwind.css"
      assert_includes root_block, "--radius-xs: 0.125rem;"
      assert_includes root_block, "--radius-sm: 0.25rem;"
      assert_includes root_block, "--radius-md: 0.5rem;"
      assert_includes root_block, "--radius-lg: 0.75rem;"
      assert_includes root_block, "--radius-xl: 1.25rem;"
      assert_includes root_block, "--radius-xxl: 2rem;"
      assert_includes root_block, "--radius-xxxl: 2.5rem;"
      assert_includes root_block, "--radius-full: 9999px;"
      refute_includes root_block, "@layer"
    end

    test "install generator template re-sets kit radii on unlayered :root" do
      content = TEMPLATE_PATH.read
      root_block = content[/^:root \{.*?^\}/m]

      refute_nil root_block, "expected an unlayered :root block in tailwind_config.css.tt"
      assert_includes root_block, "--radius-xs: 0.125rem;"
      assert_includes root_block, "--radius-sm: 0.25rem;"
      assert_includes root_block, "--radius-md: 0.5rem;"
      assert_includes root_block, "--radius-lg: 0.75rem;"
      assert_includes root_block, "--radius-xl: 1.25rem;"
      assert_includes root_block, "--radius-xxl: 2rem;"
      assert_includes root_block, "--radius-xxxl: 2.5rem;"
      assert_includes root_block, "--radius-full: 9999px;"
      assert_no_match SELF_REFERENTIAL_VARIABLE_PATTERN, content
    end

    test "compiled dummy CSS keeps kit radii outside @layer theme" do
      compiled = Rails.root.join("app/assets/builds/application.css").read
      layered_defaults = compiled[/@layer theme \{.*?--radius-md:\s*0\.375rem;.*?^\}/m]
      unlayered_root = compiled.scan(/^:root \{.*?^\}/m).find { |block| block.include?("--radius-md: 0.5rem;") }

      refute_nil layered_defaults, "expected Tailwind @layer theme to still emit --radius-md: 0.375rem"
      refute_nil unlayered_root, "expected compiled dummy CSS to re-set --radius-md: 0.5rem on unlayered :root"
      assert_includes unlayered_root, "--radius-xs: 0.125rem;"
      assert_includes unlayered_root, "--radius-sm: 0.25rem;"
      assert_includes unlayered_root, "--radius-lg: 0.75rem;"
      assert_includes unlayered_root, "--radius-xl: 1.25rem;"
      assert_includes unlayered_root, "--radius-xxl: 2rem;"
      assert_includes unlayered_root, "--radius-xxxl: 2.5rem;"
      assert_includes unlayered_root, "--radius-full: 9999px;"
    end

    test "unlayered radius scale stays in sync with variables.css" do
      variables_root = unlayered_radius_root(VARIABLES_PATH.read)

      refute_nil variables_root, "expected variables.css to declare the radius scale on :root"
      expected = radius_literals(variables_root)

      assert expected.any? { |declaration| declaration.start_with?("--radius-xxl:") }
      assert expected.any? { |declaration| declaration.start_with?("--radius-xxxl:") }
      assert_equal expected, radius_literals(unlayered_radius_root(TEMPLATE_PATH.read))
      assert_equal expected, radius_literals(unlayered_radius_root(DUMMY_TAILWIND_PATH.read))
      assert_equal expected, radius_literals(INSTALL_GENERATOR_PATH.read)
      assert_equal expected, radius_literals(AI_README_PATH.read)
      assert_equal expected, radius_literals(unlayered_radius_root(COMPILED_DUMMY_CSS_PATH.read))

      theme = VARIABLES_PATH.read[/@theme inline \{.*?\n\}/m]

      refute_nil theme, "expected @theme inline to register radius names"
      refute_match RADIUS_LITERAL, theme
      assert_equal radius_names(expected), theme.scan(/--(radius-[a-z0-9-]+):\s*var\(--\1\);/).flatten

      [TEMPLATE_PATH.read, DUMMY_TAILWIND_PATH.read].each do |css|
        host_theme = css[/^@theme\b[^{]*\{.*?\n\}/m]
        next unless host_theme

        refute_match RADIUS_LITERAL, host_theme
      end
    end

    private

    def unlayered_radius_root(css)
      css.scan(/^:root \{.*?^\}/m).find { |block| block.match?(RADIUS_LITERAL) }
    end

    def radius_literals(text)
      text.to_s.scan(RADIUS_LITERAL).map { |declaration| declaration.gsub(/\s+/, "") }
    end

    def radius_names(declarations)
      declarations.map { |declaration| declaration.split(":").first.delete_prefix("--") }
    end
  end
end
