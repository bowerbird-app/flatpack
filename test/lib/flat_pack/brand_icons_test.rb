# frozen_string_literal: true

require "test_helper"

module FlatPack
  class BrandIconsTest < ActiveSupport::TestCase
    NAMES = %w[pinterest facebook instagram x linkedin threads tiktok youtube bluesky whatsapp reddit github].freeze

    test "ships the twelve brand marks in every variant" do
      BrandIcons::VARIANTS.each do |variant|
        assert_equal NAMES, BrandIcons.names(variant)
        NAMES.each do |name|
          markup = BrandIcons.fetch(variant, name)
          assert_predicate markup, :present?, "#{variant} #{name}"
        end
      end
    end

    test "does not collide with Heroicons names" do
      BrandIcons::VARIANTS.each do |variant|
        overlap = BrandIcons.names(variant) & Heroicons.names(variant)
        assert_empty overlap, variant
      end
    end

    test "outline markup is stroked and filled variants are paths" do
      NAMES.each do |name|
        outline = BrandIcons.fetch("outline", name)
        assert_includes outline, 'stroke-linecap="round"'
        assert_includes outline, "stroke-linejoin=\"round\""

        %w[solid mini micro].each do |variant|
          filled = BrandIcons.fetch(variant, name)
          assert_includes filled, "<path "
          refute_includes filled, "stroke-linecap"
        end
      end
    end

    test "fetch returns nil for an unknown name" do
      assert_nil BrandIcons.fetch("outline", "not-a-brand")
    end
  end
end
