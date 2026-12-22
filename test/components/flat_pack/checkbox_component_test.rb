# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Checkbox
    class ComponentTest < ViewComponent::TestCase
      def test_renders_checkbox_with_name
        render_inline(Component.new(name: "agree"))

        assert_selector "input[type='checkbox'][name='agree']"
      end

      def test_renders_with_value
        render_inline(Component.new(name: "agree", value: "yes"))

        assert_selector "input[value='yes']"
      end

      def test_renders_checked
        render_inline(Component.new(name: "agree", checked: true))

        assert_selector "input[checked]"
      end

      def test_renders_unchecked_by_default
        render_inline(Component.new(name: "agree"))

        refute_selector "input[checked]"
      end

      def test_renders_with_label
        render_inline(Component.new(name: "agree", label: "I agree to terms"))

        assert_selector "label", text: "I agree to terms"
        assert_selector "input[type='checkbox']"
      end

      def test_renders_help_text
        render_inline(Component.new(name: "agree", id: "agree", help_text: "Required before creating your account."))

        assert_selector "p#agree_help_text", text: "Required before creating your account."
        assert_selector "input[aria-describedby='agree_help_text']"
      end

      def test_label_for_attribute_matches_input_id
        render_inline(Component.new(name: "agree", label: "I agree", id: "agree-checkbox"))

        assert_selector "label[for='agree-checkbox']"
        assert_selector "input#agree-checkbox"
      end

      def test_renders_disabled_checkbox
        render_inline(Component.new(name: "agree", disabled: true))

        assert_selector "input[disabled]"
      end

      def test_renders_required_checkbox
        render_inline(Component.new(name: "agree", required: true))

        assert_selector "input[required]"
      end

      def test_renders_with_error
        render_inline(Component.new(name: "agree", error: "You must agree to continue"))

        assert_selector "p", text: "You must agree to continue"
        assert_selector "input[aria-invalid='true']"
        assert_selector "input[aria-describedby]"
      end

      def test_error_styles_applied
        render_inline(Component.new(name: "agree", error: "Invalid"))

        html = page.native.to_html
        assert_includes html, "border-[var(--color-error)]"
      end

      def test_renders_with_custom_class
        render_inline(Component.new(name: "agree", class: "custom-checkbox"))

        assert_selector "input.custom-checkbox"
      end

      def test_renders_with_data_attributes
        render_inline(Component.new(name: "agree", data: {controller: "custom"}))

        assert_selector "input[data-controller='custom']"
      end

      def test_renders_with_aria_attributes
        render_inline(Component.new(name: "agree", aria: {label: "Custom agree"}))

        assert_selector "input[aria-label='Custom agree']"
      end

      def test_renders_with_custom_id
        render_inline(Component.new(name: "agree", id: "my-custom-id"))

        assert_selector "input#my-custom-id"
      end

      def test_has_base_flat_pack_checkbox_class
        render_inline(Component.new(name: "agree"))

        assert_selector "input.flat-pack-checkbox"
      end

      def test_uses_theme_tokens_for_size_and_radius
        render_inline(Component.new(name: "agree"))

        html = page.native.to_html
        assert_includes html, "h-[var(--checkbox-size)]"
        assert_includes html, "w-[var(--checkbox-size)]"
        assert_includes html, "rounded-[var(--checkbox-radius)]"
        assert_includes html, "--checkbox-size: 1.25rem"
      end

      def test_renders_small_size
        render_inline(Component.new(name: "agree", size: :sm))

        assert_includes page.native.to_html, "--checkbox-size: 1rem"
      end

      def test_renders_medium_size
        render_inline(Component.new(name: "agree", size: :md))

        assert_includes page.native.to_html, "--checkbox-size: 1.25rem"
      end

      def test_renders_large_size
        render_inline(Component.new(name: "agree", size: :lg))

        assert_includes page.native.to_html, "--checkbox-size: 1.5rem"
      end

      def test_default_size_is_medium
        render_inline(Component.new(name: "agree"))

        assert_includes page.native.to_html, "--checkbox-size: 1.25rem"
      end

      def test_raises_error_for_invalid_size
        error = assert_raises(ArgumentError) do
          Component.new(name: "agree", size: :xl)
        end

        assert_includes error.message, "Invalid size"
      end

      def test_uses_theme_primary_css_var_classes
        render_inline(Component.new(name: "agree"))

        html = page.native.to_html
        assert_includes html, "accent-[var(--color-primary)]"
        assert_includes html, "checked:bg-[var(--color-primary)]"
        assert_includes html, "checked:border-[var(--color-primary)]"
        assert_includes html, "checked:text-[var(--color-primary-text)]"
        refute_includes html, "accent-primary"
        refute_includes html, "checked:bg-primary"
        refute_includes html, "checked:border-primary"
        refute_match(/(?:^|[\s"'])text-primary(?:[\s"']|$)/, html)
      end

      def test_uses_theme_token_for_label_gap
        render_inline(Component.new(name: "agree", label: "I agree"))

        html = page.native.to_html
        assert_includes html, "ml-[var(--checkbox-label-gap)]"
      end

      def test_has_wrapper_class
        render_inline(Component.new(name: "agree"))

        assert_selector "div.flat-pack-checkbox-wrapper"
      end

      def test_centers_the_box_on_the_first_label_line_for_every_size
        %i[sm md lg].each do |size|
          render_inline(Component.new(name: "agree_#{size}", label: "Agree", size: size))

          input_class = page.find("input.flat-pack-checkbox")[:class]
          assert_includes input_class, "mt-[calc((1.25rem-var(--checkbox-size))/2)]"
          assert_selector ".flat-pack-checkbox-wrapper.flex.items-start"
        end
      end

      def test_raises_error_without_name
        assert_raises(ArgumentError) do
          Component.new(name: nil)
        end
      end

      def test_raises_error_with_empty_name
        assert_raises(ArgumentError) do
          Component.new(name: "")
        end
      end

      def test_sanitizes_dangerous_onclick_attribute
        render_inline(Component.new(name: "agree", onclick: "alert('xss')"))

        refute_selector "input[onclick]"
      end

      def test_disabled_label_has_disabled_styles
        render_inline(Component.new(name: "agree", label: "Agree", disabled: true))

        html = page.native.to_html
        assert_includes html, "opacity-50"
        assert_includes html, "cursor-not-allowed"
      end

      def test_renders_with_all_parameters
        render_inline(Component.new(
          name: "agree",
          value: "accepted",
          checked: true,
          label: "I agree",
          disabled: false,
          required: true,
          class: "custom-class"
        ))

        assert_selector "label", text: "I agree"
        assert_selector "input[type='checkbox'][name='agree']"
        assert_selector "input[value='accepted']"
        assert_selector "input[checked]"
        assert_selector "input[required]"
        assert_selector "input.custom-class"
      end

      def test_keyboard_focus_ring_is_outset
        render_inline(Component.new(name: "agree"))

        html = page.find("input.flat-pack-checkbox")[:class]
        assert_includes html, "focus:outline-none"
        assert_includes html, "focus-visible:ring-2"
        assert_includes html, "focus-visible:ring-ring"
        refute_includes html, "focus:ring-2"
        refute_includes html, "ring-inset"
        refute_includes html, "ring-offset"
        refute_includes html, "appearance-none"
      end

      def test_help_text_and_error_sit_beside_the_control
        render_inline(Component.new(
          name: "agree",
          id: "agree",
          label: "I agree",
          help_text: "Required before creating your account.",
          error: "You must agree to continue"
        ))

        assert_selector ".flat-pack-checkbox-wrapper.flex.items-start > input#agree + .flat-pack-checkbox-copy > label[for='agree']"
        assert_selector ".flat-pack-checkbox-copy > p#agree_help_text", text: "Required before creating your account."
        assert_selector ".flat-pack-checkbox-copy > p#agree_error", text: "You must agree to continue"
        assert_selector "input#agree[aria-describedby='agree_help_text agree_error'][aria-invalid='true']"
        refute_selector ".flat-pack-checkbox-wrapper > p"
      end

      def test_help_text_without_label_stays_beside_the_control
        render_inline(Component.new(name: "agree", id: "agree", help_text: "Required."))

        assert_selector ".flat-pack-checkbox-wrapper > input#agree + .flat-pack-checkbox-copy > p#agree_help_text"
        refute_selector ".flat-pack-checkbox-wrapper > p"
      end
    end
  end
end
