# frozen_string_literal: true

require "test_helper"

module FlatPack
  class MasonryColumnsTest < ActiveSupport::TestCase
    setup do
      @css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
    end

    test "column items are blocks so Chrome fills every column" do
      columns = rule(".fp-masonry--columns > *")
      fallback = rule(".fp-masonry--rows:not([data-fp-masonry-ready]) > *")

      [columns, fallback].each do |block|
        assert_match(/display:\s*block;/, block)
        refute_match(/display:\s*inline-block;/, block)
        assert_includes block, "break-inside: avoid;"
        assert_includes block, "width: 100%;"
        assert_includes block, "margin: 0 0 var(--fp-masonry-gap);"
      end
    end

    test "measured rows layout still clears the column margin" do
      ready = rule(".fp-masonry--rows[data-fp-masonry-ready] > *")

      assert_includes ready, "display: block;"
      assert_includes ready, "margin-bottom: 0;"
      refute_includes ready, "inline-block"
    end

    private

    def rule(selector)
      block = @css[/\A#{Regexp.escape(selector)} \{([^}]+)\}/m, 1] ||
        @css[/#{Regexp.escape(selector)} \{([^}]+)\}/m, 1]

      assert block, "missing rule #{selector}"
      block
    end
  end
end
