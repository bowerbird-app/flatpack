# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Avatar
    class ComponentTest < ViewComponent::TestCase
      def test_renders_avatar_with_image_src
        render_inline(Component.new(src: "https://example.com/avatar.jpg", alt: "User Avatar"))

        assert_selector "span img[src='https://example.com/avatar.jpg']"
        assert_selector "img[alt='User Avatar']"
        assert_selector "img[loading='lazy']"
        assert_selector "img[decoding='async']"
        assert_includes page.native.to_html, "block h-full w-full object-cover"
      end

      def test_wrapper_collapses_line_height_so_initials_match_image_height
        render_inline(Component.new(name: "Jane Doe"))

        wrapper = page.find("span.aspect-square")
        assert_includes wrapper[:class].split, "leading-none"
      end

      def test_renders_avatar_with_initials_from_name
        render_inline(Component.new(name: "John Doe"))

        assert_selector "span", text: "JD"
        assert_includes page.native.to_html, "uppercase"
      end

      def test_renders_avatar_with_explicit_initials
        render_inline(Component.new(name: "John Doe", initials: "AB"))

        assert_selector "span", text: "AB"
      end

      def test_renders_avatar_with_generic_icon_fallback
        render_inline(Component.new)

        assert_selector "svg"
        refute_selector "[data-controller='flat-pack--icon']"
      end

      def test_renders_named_icon_when_empty
        render_inline(Component.new(icon: "photo"))

        assert_heroicon "photo"
        refute_selector "img"
      end

      def test_renders_image_alias_as_photo_icon
        render_inline(Component.new(icon: :image))

        assert_heroicon "photo"
      end

      def test_image_src_wins_over_icon
        render_inline(Component.new(src: "https://example.com/avatar.jpg", alt: "User", icon: "photo"))

        assert_selector "img[src='https://example.com/avatar.jpg']"
        refute_selector "[data-controller='flat-pack--icon']"
      end

      def test_initials_win_over_icon
        render_inline(Component.new(name: "Jane Doe", icon: "photo"))

        assert_selector "span", text: "JD"
        refute_selector "[data-controller='flat-pack--icon']"
      end

      def test_named_icon_works_for_square_and_circle
        %i[circle square].each do |shape|
          render_inline(Component.new(icon: "photo", shape: shape, size: :lg))

          assert_heroicon "photo"
          assert_includes page.native.to_html, Component::SHAPES.fetch(shape)
        end
      end

      def test_renders_avatar_sizes
        Component::SIZES.each do |size, classes|
          render_inline(Component.new(size: size, name: "Test"))

          assert_includes page.native.to_html, classes.split.first
        end
      end

      def test_renders_avatar_shapes
        Component::SHAPES.each do |shape, class_name|
          render_inline(Component.new(shape: shape, name: "Test"))

          assert_includes page.native.to_html, class_name
        end
      end

      def test_renders_avatar_with_status_indicator
        render_inline(Component.new(name: "User", status: :online))

        assert_selector "span[aria-hidden='true']"
        assert_includes page.native.to_html, "bg-[var(--avatar-status-online-color)]"
        assert_includes page.native.to_html, "overflow-visible"
      end

      def test_renders_all_status_types
        Component::STATUS_COLORS.each do |status, _classes|
          render_inline(Component.new(name: "Test", status: status))

          assert_selector "span[aria-hidden='true']"
        end
      end

      def test_renders_avatar_without_status_by_default
        render_inline(Component.new(name: "User"))

        refute_selector "span[aria-hidden='true']"
        assert_includes page.native.to_html, "overflow-hidden"
      end

      def test_wraps_in_link_when_href_present
        render_inline(Component.new(name: "User", href: "/profile"))

        assert_selector "a[href='/profile']"
      end

      def test_wraps_in_span_when_no_href
        render_inline(Component.new(name: "User"))

        assert_selector "span.relative"
        refute_selector "a"
      end

      def test_default_size_is_md
        render_inline(Component.new(name: "Test"))

        assert_includes page.native.to_html, "h-10"
      end

      def test_default_shape_is_circle
        render_inline(Component.new(name: "Test"))

        assert_includes page.native.to_html, "rounded-[var(--avatar-radius-circle)]"
        assert_includes page.native.to_html, "aspect-square"
      end

      def test_default_background_matches_the_muted_fill
        render_inline(Component.new(name: "Test"))

        assert_includes page.native.to_html, Component::BACKGROUNDS.fetch(:muted)
        refute_includes page.native.to_html, "bg-[var(--avatar-background-surface-color)]"
        refute_includes page.native.to_html, "bg-[var(--avatar-background-primary-color)]"
      end

      def test_image_avatar_keeps_the_muted_fill_when_background_is_omitted
        render_inline(Component.new(src: "https://example.com/avatar.jpg", alt: "User"))

        assert_includes page.native.to_html, Component::BACKGROUNDS.fetch(:muted)
        assert_includes page.native.to_html, "block h-full w-full object-cover"
      end

      def test_renders_each_background_fill
        Component::BACKGROUNDS.each do |background, class_name|
          render_inline(Component.new(name: "Test", background: background))

          assert_includes page.native.to_html, class_name
        end
      end

      def test_accepts_background_as_a_string
        render_inline(Component.new(name: "Test", background: "surface"))

        assert_includes page.native.to_html, Component::BACKGROUNDS.fetch(:surface)
      end

      def test_raises_error_for_invalid_background
        error = assert_raises(ArgumentError) do
          Component.new(name: "Test", background: :invalid)
        end

        assert_includes error.message, "Invalid background: invalid"
        assert_includes error.message, "muted, surface, primary"
      end

      def test_applies_size_fallback_style_for_lg
        render_inline(Component.new(name: "Test", size: :lg))

        assert_selector "span[style*='width: 3rem'][style*='height: 3rem']"
      end

      def test_applies_size_fallback_style_for_2xl
        render_inline(Component.new(name: "Test", size: :"2xl"))

        assert_selector "span[style*='width: 6rem'][style*='height: 6rem']"
      end

      def test_accepts_2xl_size_as_string
        render_inline(Component.new(name: "Test", size: "2xl"))

        assert_includes page.native.to_html, "h-24"
      end

      def test_raises_error_for_invalid_size
        assert_raises(ArgumentError) do
          Component.new(name: "Test", size: :invalid)
        end
      end

      def test_raises_error_for_invalid_shape
        assert_raises(ArgumentError) do
          Component.new(name: "Test", shape: :invalid)
        end
      end

      def test_raises_error_for_invalid_status
        assert_raises(ArgumentError) do
          Component.new(name: "Test", status: :invalid)
        end
      end

      def test_merges_custom_classes
        render_inline(Component.new(name: "Test", class: "custom-class"))

        assert_selector "span.custom-class"
      end

      def test_accepts_data_attributes
        render_inline(Component.new(name: "Test", data: {testid: "avatar"}))

        assert_selector "span[data-testid='avatar']"
      end

      def test_accepts_aria_attributes
        render_inline(Component.new(name: "Test", aria: {label: "User avatar"}))

        assert_selector "span[aria-label='User avatar']"
      end

      def test_accepts_id_attribute
        render_inline(Component.new(name: "Test", id: "my-avatar"))

        assert_selector "span#my-avatar"
      end

      def test_filters_dangerous_onclick_attribute
        render_inline(Component.new(name: "Test", onclick: "alert('xss')"))

        refute_selector "span[onclick]"
      end

      def test_extracts_initials_from_single_word
        render_inline(Component.new(name: "John"))

        assert_selector "span", text: "Jo"
      end

      def test_extracts_initials_from_multiple_words
        render_inline(Component.new(name: "John Michael Doe"))

        assert_selector "span", text: "JM"
      end

      def test_extracts_initials_from_alt_when_name_missing
        render_inline(Component.new(alt: "Jane Smith"))

        assert_selector "span", text: "JS"
      end

      def test_renders_tooltip_when_name_present
        render_inline(Component.new(name: "Tooltip User"))

        assert_selector "div[data-controller='flat-pack--tooltip']", count: 1
        assert_selector "div[data-flat-pack--tooltip-placement-value='bottom']", count: 1
        assert_selector "div[role='tooltip']", text: "Tooltip User"
      end

      def test_does_not_render_tooltip_without_name
        render_inline(Component.new(initials: "AB"))

        refute_selector "div[data-controller='flat-pack--tooltip']"
      end

      def test_renders_tooltip_with_alt_when_name_missing
        render_inline(Component.new(alt: "Alt Tooltip User", initials: "AT"))

        assert_selector "div[data-controller='flat-pack--tooltip']", count: 1
        assert_selector "div[role='tooltip']", text: "Alt Tooltip User"
      end

      def test_does_not_render_tooltip_when_show_tooltip_false
        render_inline(Component.new(name: "Tooltip User", show_tooltip: false))

        refute_selector "div[data-controller='flat-pack--tooltip']"
      end

      def test_does_not_render_tooltip_when_show_tooltip_string_false
        render_inline(Component.new(name: "Tooltip User", show_tooltip: "false"))

        refute_selector "div[data-controller='flat-pack--tooltip']"
      end
    end
  end
end
