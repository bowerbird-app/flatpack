# frozen_string_literal: true

require "test_helper"

module FlatPack
  class ResponsiveClassLiteralsTest < ActiveSupport::TestCase
    PREFIXES = {
      base: "",
      sm: "sm:",
      md: "md:",
      lg: "lg:",
      xl: "xl:"
    }.freeze

    test "every responsive column and span class is a complete string in the component source" do
      masonry = source_without_comments("app/components/flat_pack/masonry/component.rb")
      grid = source_without_comments("app/components/flat_pack/grid/component.rb")
      item = source_without_comments("app/components/flat_pack/grid/item.rb")

      FlatPack::Shared::Breakpoints::NAMES.each do |breakpoint|
        prefix = PREFIXES.fetch(breakpoint)

        (1..6).each do |count|
          assert_quoted masonry, "#{prefix}columns-#{count}"
          assert_quoted masonry, "#{prefix}grid-cols-#{count}"
        end

        (1..12).each do |count|
          assert_quoted item, "#{prefix}col-span-#{count}"
        end
        assert_quoted item, "#{prefix}col-span-full"
      end

      FlatPack::Grid::Component::COLUMN_PRESETS.each_value do |preset|
        preset.each do |breakpoint, count|
          assert_quoted grid, "#{PREFIXES.fetch(breakpoint)}grid-cols-#{count}"
        end
      end

      refute_match(/columns-\#\{/, masonry)
      refute_match(/grid-cols-\#\{/, masonry)
      refute_match(/grid-cols-\#\{/, grid)
      refute_match(/col-span-\#\{/, item)
      refute_match(/def utility/, source_without_comments("app/components/flat_pack/shared/breakpoints.rb"))
    end

    private

    def assert_quoted(source, class_name)
      assert_includes source, %("#{class_name}"), "#{class_name} must be a complete quoted string"
    end

    def source_without_comments(relative_path)
      FlatPack::Engine.root.join(relative_path).readlines.reject { |line|
        line.lstrip.start_with?("#")
      }.join
    end
  end
end
