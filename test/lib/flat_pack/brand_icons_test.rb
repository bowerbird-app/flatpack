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

    test "ships a color bank for the twelve brand marks" do
      assert_equal NAMES, BrandIcons.names("color")
      NAMES.each do |name|
        markup = BrandIcons.fetch("color", name)
        assert_predicate markup, :present?, name
        refute_equal BrandIcons.fetch("solid", name), markup
      end
    end

    test "color markup uses the approved brand fills" do
      {
        "pinterest" => "#E60023",
        "facebook" => "#0866FF",
        "linkedin" => "#0A66C2",
        "youtube" => "#FF0000",
        "bluesky" => "#0560FF",
        "whatsapp" => "#25D366",
        "reddit" => "#FF4500"
      }.each do |name, fill|
        assert_includes BrandIcons.fetch("color", name), %(fill="#{fill}"), name
      end

      instagram = BrandIcons.fetch("color", "instagram")
      %w[#FFD600 #FF7A00 #FF0069 #D300C5 #7638FA].each do |stop|
        assert_includes instagram, stop
      end
      assert_includes instagram, BrandIcons::GRADIENT_TOKEN
      assert_includes instagram, "<linearGradient"
      assert_includes instagram, "<defs>"

      tiktok = BrandIcons.fetch("color", "tiktok")
      assert_includes tiktok, "#25F4EE"
      assert_includes tiktok, "#FE2C55"
      assert_includes tiktok, 'fill="currentColor"'

      %w[x threads github].each do |name|
        markup = BrandIcons.fetch("color", name)
        assert_includes markup, 'fill="currentColor"', name
        refute_match(/#[0-9A-Fa-f]{6}/, markup, name)
      end
    end

    test "cutout brand marks paint a white backing behind the hole" do
      %w[pinterest facebook linkedin youtube whatsapp reddit].each do |name|
        assert_includes BrandIcons.fetch("color", name), 'fill="#FFFFFF"', name
      end

      youtube = BrandIcons.fetch("color", "youtube")
      assert_includes youtube, "M9.545 15.568V8.432L15.818 12l-6.273 3.568z"
    end

    test "color_markup substitutes a unique Instagram gradient id" do
      first = BrandIcons.color_markup("instagram")
      second = BrandIcons.color_markup("instagram")

      refute_includes first, BrandIcons::GRADIENT_TOKEN
      refute_includes second, BrandIcons::GRADIENT_TOKEN
      first_id = first[/id="([^"]+)"/, 1]
      second_id = second[/id="([^"]+)"/, 1]
      assert_predicate first_id, :present?
      refute_equal first_id, second_id
      assert_includes first, "url(##{first_id})"
      assert_includes second, "url(##{second_id})"
    end

    test "VARIANTS stays the four monochrome banks" do
      assert_equal %w[outline solid mini micro], BrandIcons::VARIANTS
    end
  end
end
