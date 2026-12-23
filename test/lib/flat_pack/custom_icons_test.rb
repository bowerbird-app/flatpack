# frozen_string_literal: true

require "test_helper"

module FlatPack
  class CustomIconsTest < ActiveSupport::TestCase
    NAMES = %w[aspect-tall aspect-portrait aspect-square aspect-landscape].freeze

    test "ships the four aspect frames in every variant" do
      CustomIcons::VARIANTS.each do |variant|
        assert_equal NAMES, CustomIcons.names(variant)
        NAMES.each do |name|
          markup = CustomIcons.fetch(variant, name)
          assert_predicate markup, :present?, "#{variant} #{name}"
        end
      end
    end

    test "does not collide with Heroicons or BrandIcons names" do
      CustomIcons::VARIANTS.each do |variant|
        hero_overlap = CustomIcons.names(variant) & Heroicons.names(variant)
        brand_overlap = CustomIcons.names(variant) & BrandIcons.names(variant)
        assert_empty hero_overlap, variant
        assert_empty brand_overlap, variant
      end
    end

    test "outline markup is stroked and filled variants are paths" do
      NAMES.each do |name|
        outline = CustomIcons.fetch("outline", name)
        assert_includes outline, 'stroke-linecap="round"'
        assert_includes outline, 'stroke-linejoin="round"'

        %w[solid mini micro].each do |variant|
          filled = CustomIcons.fetch(variant, name)
          assert_includes filled, "<path "
          refute_includes filled, "stroke-linecap"
        end
      end
    end

    test "fetch returns nil for an unknown name" do
      assert_nil CustomIcons.fetch("outline", "not-a-custom-icon")
    end
  end
end
