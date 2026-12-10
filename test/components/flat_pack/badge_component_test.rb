# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Badge
    class ComponentTest < ViewComponent::TestCase
      def test_renders_badge_with_text
        render_inline(Component.new(text: "New"))

        assert_selector "span", text: "New"
      end

      def test_renders_default_style
        render_inline(Component.new(text: "Default"))

        assert_selector "span", text: "Default"
        assert_includes page.native.to_html, "bg-[var(--badge-default-background-color)]"
      end

      def test_renders_primary_style
        render_inline(Component.new(text: "Primary", style: :primary))

        assert_selector "span", text: "Primary"
        assert_includes page.native.to_html, "bg-[var(--badge-primary-background-color)]"
      end

      def test_renders_success_style
        render_inline(Component.new(text: "Success", style: :success))

        assert_selector "span", text: "Success"
        assert_includes page.native.to_html, "bg-[var(--badge-success-background-color)]"
      end

      def test_renders_warning_style
        render_inline(Component.new(text: "Warning", style: :warning))

        assert_selector "span", text: "Warning"
        assert_includes page.native.to_html, "bg-[var(--badge-warning-background-color)]"
      end

      def test_renders_danger_style
        render_inline(Component.new(text: "Danger", style: :danger))

        assert_selector "span", text: "Danger"
        assert_includes page.native.to_html, "bg-[var(--badge-danger-background-color)]"
      end

      def test_renders_info_style
        render_inline(Component.new(text: "Info", style: :info))

        assert_selector "span", text: "Info"
        assert_includes page.native.to_html, "bg-[var(--badge-info-background-color)]"
      end

      def test_renders_small_size
        render_inline(Component.new(text: "Small", size: :sm))

        assert_selector "span", text: "Small"
        assert_includes page.native.to_html, "fp-type-size-sm"
        assert_includes page.native.to_html, "px-[var(--badge-padding-x-sm)]"
        assert_includes page.native.to_html, "fp-type-pill"
      end

      def test_renders_extra_small_size
        render_inline(Component.new(text: "Extra Small", size: :xs))

        assert_selector "span", text: "Extra Small"
        assert_includes page.native.to_html, "fp-type-size-xs"
        assert_includes page.native.to_html, "px-[var(--badge-padding-x-xs)]"
        assert_includes page.native.to_html, "fp-type-pill"
      end

      def test_small_sizes_use_a_tighter_leading_without_changing_markup
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        variables = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css").read

        assert_includes variables, "--badge-leading-xs: 1;"
        assert_includes variables, "--badge-leading-sm: 1;"
        assert_includes css, ".fp-type-size-xs.fp-type-pill.px-\\[var\\(--badge-padding-x-xs\\)\\]"
        assert_includes css, ".fp-type-size-sm.fp-type-pill.px-\\[var\\(--badge-padding-x-sm\\)\\]"
        assert_includes css, "line-height: var(--badge-leading-xs);"
        assert_includes css, "line-height: var(--badge-leading-sm);"
        assert_includes css, "padding-top: calc(var(--badge-padding-y-xs) + 0.25em - 0.5px);"
        assert_includes css, "padding-bottom: calc(var(--badge-padding-y-sm) + 0.25em - 0.5px);"
        assert_includes css, "padding-top: calc(var(--badge-padding-y-md) + 0.5px);"
        refute_includes css, "line-height: var(--badge-leading-md)"
        refute_includes css, ".fp-type-pill.px-\\[var\\(--badge-padding-x-lg\\)\\]"
      end

      def test_renders_medium_size
        render_inline(Component.new(text: "Medium", size: :md))

        assert_selector "span", text: "Medium"
        assert_includes page.native.to_html, "fp-type-pill"
        refute_includes page.native.to_html, "fp-type-size-"
        assert_includes page.native.to_html, "px-[var(--badge-padding-x-md)]"
      end

      def test_renders_large_size
        render_inline(Component.new(text: "Large", size: :lg))

        assert_selector "span", text: "Large"
        assert_includes page.native.to_html, "fp-type-size-lg"
        assert_includes page.native.to_html, "px-[var(--badge-padding-x-lg)]"
      end

      def test_default_size_is_medium
        render_inline(Component.new(text: "Default"))

        assert_includes page.native.to_html, "fp-type-pill"
        refute_includes page.native.to_html, "fp-type-size-"
      end

      def test_renders_with_dot_indicator
        render_inline(Component.new(text: "Online", dot: true))

        assert_selector "span", text: "Online"
        assert_selector "span span[aria-hidden='true']"
      end

      def test_renders_without_dot_by_default
        render_inline(Component.new(text: "Offline"))

        refute_selector "span span[aria-hidden='true']"
      end

      def test_renders_removable_badge
        render_inline(Component.new(text: "Tag", removable: true))

        assert_selector "span", text: "Tag"
        assert_selector "button[type='button'][aria-label='Remove']"
        assert_selector "button svg"
        assert_includes page.native.to_html, "hover:bg-[var(--badge-remove-hover-background-color)]"
      end

      def test_renders_non_removable_badge_by_default
        render_inline(Component.new(text: "Tag"))

        refute_selector "button[aria-label='Remove']"
      end

      def test_raises_error_for_invalid_style
        assert_raises(ArgumentError) do
          Component.new(text: "Invalid", style: :invalid)
        end
      end

      def test_raises_error_for_invalid_size
        assert_raises(ArgumentError) do
          Component.new(text: "Invalid", size: :xl)
        end
      end

      def test_default_shape_is_the_pill
        render_inline(Component.new(text: "8", size: :sm))

        html = page.native.to_html
        assert_includes html, "px-[var(--badge-padding-x-sm)]"
        assert_includes html, "py-[var(--badge-padding-y-sm)]"
        refute_includes html, "fp-badge-circle"
      end

      def test_pill_shape_matches_the_default_markup
        render_inline(Component.new(text: "8", size: :sm))
        default_html = page.native.to_html

        render_inline(Component.new(text: "8", size: :sm, shape: :pill))

        assert_equal default_html, page.native.to_html
      end

      def test_circle_shape_centres_a_digit_without_the_pill_padding_shift
        render_inline(Component.new(text: "8", size: :sm, shape: :circle))

        html = page.native.to_html
        assert_selector "span.fp-badge-circle.justify-center.fp-type-size-sm", text: "8"
        refute_includes html, "px-[var(--badge-padding-x-sm)]"
        refute_includes html, "py-[var(--badge-padding-y-sm)]"

        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        circle_blocks = css.scan(/\.fp-badge-circle[^{]*\{[^}]*\}/)
        assert circle_blocks.any?
        circle_blocks.each do |block|
          refute_includes block, "0.5px"
        end
        assert_includes css, "min-width: calc(((var(--badge-padding-y-sm) + 0.25em) * 2) + (1em * var(--badge-leading-sm)) + 2px);"
        assert_includes css, "height: calc(((var(--badge-padding-y-sm) + 0.25em) * 2) + (1em * var(--badge-leading-sm)) + 2px);"
        assert_includes css, "padding: 0 0.25em;"
        assert_includes css, "border-radius: var(--radius-full);"
        assert_includes css, "width: max-content;"
      end

      def test_circle_keeps_a_longer_count_in_the_badge
        render_inline(Component.new(text: "99+", size: :sm, shape: :circle))

        assert_selector "span.fp-badge-circle", text: "99+"
      end

      def test_raises_error_for_invalid_shape
        error = assert_raises(ArgumentError) do
          Component.new(text: "8", shape: :square)
        end

        assert_match(/shape/, error.message)
        assert_match(/circle/, error.message)
      end

      def test_raises_error_without_text
        assert_raises(ArgumentError) do
          Component.new
        end
      end

      def test_merges_custom_classes
        render_inline(Component.new(text: "Custom", class: "custom-class"))

        assert_selector "span.custom-class", text: "Custom"
      end

      def test_accepts_data_attributes
        render_inline(Component.new(text: "Data", data: {testid: "badge"}))

        assert_selector "span[data-testid='badge']"
      end

      def test_accepts_aria_attributes
        render_inline(Component.new(text: "Aria", aria: {label: "Status badge"}))

        assert_selector "span[aria-label='Status badge']"
      end

      def test_accepts_id_attribute
        render_inline(Component.new(text: "ID", id: "my-badge"))

        assert_selector "span#my-badge"
      end

      def test_filters_dangerous_onclick_attribute
        render_inline(Component.new(text: "Badge", onclick: "alert('xss')"))

        refute_selector "span[onclick]"
      end

      def test_colour_transition_uses_kit_duration_and_easing
        render_inline(Component.new(text: "New"))

        html = page.native.to_html
        assert_includes html, "duration-[var(--duration-fast)]"
        assert_includes html, "ease-[var(--easing-standard)]"
        refute_match(/\bduration-base\b/, html)
      end
    end
  end
end
