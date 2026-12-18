# frozen_string_literal: true

require "test_helper"

module FlatPack
  module PhoneInput
    class ComponentTest < ViewComponent::TestCase
      def test_renders_phone_input_with_name
        render_inline(Component.new(name: "phone"))

        assert_selector "input[type='tel'][name='phone']"
      end

      def test_renders_with_value
        render_inline(Component.new(name: "phone", value: "+1234567890"))

        assert_selector "input[value='+1234567890']"
      end

      def test_renders_with_placeholder
        render_inline(Component.new(name: "phone", placeholder: "Enter phone number"))

        assert_selector "input[placeholder='Enter phone number']"
      end

      def test_renders_with_label
        render_inline(Component.new(name: "phone", label: "Phone Number"))

        assert_selector "label", text: "Phone Number"
        assert_selector "input[type='tel']"
      end

      def test_renders_help_text
        render_inline(Component.new(name: "phone", id: "phone", help_text: "Include country code for international numbers."))

        assert_selector "p#phone_help_text", text: "Include country code for international numbers."
        assert_selector "input[aria-describedby='phone_help_text']"
      end

      def test_label_for_attribute_matches_input_id
        render_inline(Component.new(name: "phone", label: "Phone", id: "user-phone"))

        assert_selector "label[for='user-phone']"
        assert_selector "input#user-phone"
      end

      def test_renders_disabled_input
        render_inline(Component.new(name: "phone", disabled: true))

        assert_selector "input[disabled]"
      end

      def test_renders_required_input
        render_inline(Component.new(name: "phone", required: true))

        assert_selector "input[required]"
      end

      def test_renders_with_error
        render_inline(Component.new(name: "phone", error: "Phone number is invalid"))

        assert_selector "p", text: "Phone number is invalid"
        assert_selector "input[aria-invalid='true']"
        assert_selector "input[aria-describedby]"
      end

      def test_error_styles_applied
        render_inline(Component.new(name: "phone", error: "Invalid"))

        html = page.native.to_html
        assert_includes html, "border-[var(--color-error)]"
      end

      def test_renders_with_custom_class
        render_inline(Component.new(name: "phone", class: "custom-phone-class"))

        assert_selector "input.custom-phone-class"
      end

      def test_renders_with_data_attributes
        render_inline(Component.new(name: "phone", data: {format: "international"}))

        assert_selector "input[data-format='international']"
      end

      def test_renders_with_aria_attributes
        render_inline(Component.new(name: "phone", aria: {label: "Contact phone"}))

        assert_selector "input[aria-label='Contact phone']"
      end

      def test_has_base_flat_pack_input_class
        render_inline(Component.new(name: "phone"))

        assert_selector "input.flat-pack-input"
      end

      def test_has_wrapper_class
        render_inline(Component.new(name: "phone"))

        assert_selector "div.flat-pack-input-wrapper"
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

      def test_sanitizes_dangerous_attributes
        render_inline(Component.new(name: "phone", onclick: "alert('xss')"))

        refute_selector "input[onclick]"
      end

      def test_plain_mode_omits_the_country_control
        render_inline(Component.new(name: "phone", label: "Phone"))

        assert_selector "input[type='tel'][name='phone']"
        refute_selector "[data-controller='flat-pack--phone-input']"
        refute_selector "input[type='hidden']", visible: :all
        refute_selector "button"
        refute_selector "input[inputmode='tel']"
      end

      def test_international_mode_renders_the_country_group
        render_inline(Component.new(
          name: "user[phone]",
          id: "user_phone",
          label: "Mobile",
          country_name: "user[phone_country]",
          country_value: "au",
          preferred_countries: %w[AU NZ US GB]
        ))

        assert_selector "label[for='user_phone'][id='user_phone_label']", text: "Mobile"
        assert_selector "[role='group'][aria-labelledby='user_phone_label']"
        assert_selector "input[type='hidden'][name='user[phone_country]'][value='AU']", visible: :all
        assert_selector "button[aria-label='Country code: Australia +61']", text: "AU +61"
        assert_selector "button[aria-haspopup='listbox'][aria-expanded='false']"
        assert_selector "input[type='tel'][name='user[phone]'][inputmode='tel'][autocomplete='tel-national']"
        assert_selector "input.flat-pack-input.min-w-0"
        assert_selector "[role='option'][data-code='AU'][aria-selected='true']", visible: :all
        assert_includes page.native.to_html, 'popover="manual"'
        refute_includes page.native.to_html, "min-w-[18rem]"
        assert_includes page.native.to_html, "fp-phone-input__menu"
        controller = File.read(FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/phone_input_controller.js"))
        assert_includes controller, "const width = Math.min(20 * rootSize, maxWidth)"
        assert_includes controller, 'placement: "bottom_left"'
        assert_includes page.native.to_html, "fp-phone-input__search"

        codes = page.all("[role='option']", visible: :all).map { |option| option["data-code"] }
        assert_equal %w[AU NZ US GB], codes.first(4)
        assert_equal 1, codes.count("AU")
      end

      def test_default_country_fills_a_blank_value
        render_inline(Component.new(
          name: "phone",
          id: "phone",
          country_name: "phone_country",
          country_value: "",
          default_country: :nz
        ))

        assert_selector "input[type='hidden'][value='NZ']", visible: :all
        assert_selector "button", text: "NZ +64"
      end

      def test_blank_country_renders_a_neutral_trigger
        render_inline(Component.new(name: "phone", id: "phone", country_name: "phone_country"))

        assert_selector "input[type='hidden'][name='phone_country'][value='']", visible: :all
        assert_selector "button[aria-label='Country code']", text: "+"
        refute_selector "[role='option'][aria-selected='true']", visible: :all
      end

      def test_countries_override_limits_the_list
        render_inline(Component.new(
          name: "phone",
          id: "phone",
          country_name: "phone_country",
          country_value: "NZ",
          countries: [
            {code: "AU", name: "Australia", dial: "+61"},
            {"code" => "NZ", "name" => "New Zealand", "dial_code" => "64"}
          ]
        ))

        codes = page.all("[role='option']", visible: :all).map { |option| option["data-code"] }
        assert_equal %w[AU NZ], codes.sort
        assert_selector "button", text: "NZ +64"
      end

      def test_country_error_marks_the_trigger_and_phone_error_marks_the_input
        render_inline(Component.new(
          name: "phone",
          id: "phone",
          label: "Mobile",
          country_name: "phone_country",
          country_value: "AU",
          error: "Phone number is invalid",
          country_error: "Choose a country"
        ))

        assert_selector "input[type='tel'][aria-invalid='true']"
        trigger = page.find("button[aria-invalid='true']")
        assert_includes trigger[:class], "text-[var(--color-error)]"
        assert_selector "p", text: "Phone number is invalid"
        assert_selector "p", text: "Choose a country"
        assert_includes page.native.to_html, "border-[var(--color-error)]"
      end

      def test_country_error_alone_does_not_mark_the_phone_input
        render_inline(Component.new(
          name: "phone",
          id: "phone",
          country_name: "phone_country",
          country_error: "Choose a country"
        ))

        assert_selector "button[aria-invalid='true']"
        refute_selector "input[type='tel'][aria-invalid='true']"
        assert_selector "p", text: "Choose a country"
      end

      def test_international_size_and_disabled
        render_inline(Component.new(
          name: "phone",
          id: "phone",
          country_name: "phone_country",
          country_value: "AU",
          size: :lg,
          disabled: true,
          required: true,
          round: true
        ))

        group = page.find("[role='group']")
        assert_includes group[:class], "rounded-[var(--form-control-round-radius)]"
        assert_includes group[:class], "opacity-50"
        assert_includes page.find("button")[:class], "fp-control-size-lg"
        assert_includes page.find("button")[:class], "py-[var(--control-padding-y-lg)]"
        assert_selector "button[disabled]"
        assert_selector "input[type='tel'][disabled][required]"
        assert_selector "input[type='hidden'][disabled]", visible: :all
      end

      def test_international_keeps_extra_attributes_on_the_phone_input
        render_inline(Component.new(
          name: "phone",
          id: "phone",
          country_name: "phone_country",
          class: "custom-phone-class",
          data: {format: "international"}
        ))

        assert_selector "input[type='tel'].custom-phone-class[data-format='international']"
      end

      def test_rejects_a_country_code_that_is_not_two_letters
        error = assert_raises(ArgumentError) do
          Component.new(name: "phone", country_name: "phone_country", country_value: "AUS")
        end
        assert_equal "country_value must be an ISO country code", error.message
      end

      def test_renders_with_all_parameters
        render_inline(Component.new(
          name: "phone",
          value: "555-1234",
          placeholder: "123-456-7890",
          disabled: false,
          required: true,
          label: "Phone",
          class: "custom"
        ))

        assert_selector "label", text: "Phone"
        assert_selector "input[type='tel'][name='phone']"
        assert_selector "input[value='555-1234']"
        assert_selector "input[placeholder='123-456-7890']"
        assert_selector "input[required]"
        assert_selector "input.custom"
      end
    end
  end
end
