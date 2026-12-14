# frozen_string_literal: true

require "test_helper"

module FlatPack
  module FormField
    class ComponentTest < ViewComponent::TestCase
      def test_renders_label_control_help_and_error
        render_inline(
          Component.new(
            label: "Email",
            error: "Required",
            help_text: "Work email preferred",
            field_id: "user_email",
            class: "flat-pack-input-wrapper"
          )
        ) do |field|
          field.with_control { "<input id='user_email' type='email' class='flat-pack-input'>".html_safe }
        end

        assert_selector ".flat-pack-input-wrapper"
        assert_selector "label[for='user_email']", text: "Email"
        assert_selector "input#user_email[type='email']"
        assert_selector "p#user_email_help_text", text: "Work email preferred"
        assert_selector "p#user_email_error", text: "Required"
      end

      def test_renders_after_help_slot_between_help_and_error
        render_inline(
          Component.new(
            help_text: "Help",
            error: "Error",
            field_id: "title",
            class: "flat-pack-input-wrapper"
          )
        ) do |field|
          field.with_control { "<input id='title'>".html_safe }
          field.with_after_help { "<p id='title_character_count'>0 characters</p>".html_safe }
        end

        html = page.native.to_html
        help_index = html.index("title_help_text")
        count_index = html.index("title_character_count")
        error_index = html.index("title_error")

        assert help_index
        assert count_index
        assert error_index
        assert_operator help_index, :<, count_index
        assert_operator count_index, :<, error_index
      end

      def test_select_wrapper_class_supported
        render_inline(
          Component.new(
            label: "Country",
            field_id: "country",
            class: "flat-pack-select-wrapper"
          )
        ) do |field|
          field.with_control { "<select id='country'></select>".html_safe }
        end

        assert_selector ".flat-pack-select-wrapper"
        assert_selector "label[for='country']", text: "Country"
      end

      def test_custom_help_text_class_without_default_margin
        render_inline(
          Component.new(
            help_text: "Plain help",
            field_id: "notes",
            help_text_class: "text-xs text-[var(--surface-muted-content-color)]"
          )
        ) do |field|
          field.with_control { "<textarea id='notes'></textarea>".html_safe }
        end

        help = page.find("p#notes_help_text")
        assert_includes help[:class], "text-xs"
        refute_includes help[:class].split, "mt-1"
      end
    end

    class ControlStylesTest < ViewComponent::TestCase
      class Probe < FlatPack::BaseComponent
        include FlatPack::FormField::ControlStyles

        def initialize(error: false, custom_class: nil, chrome: :field, round: false, size: :md, **kwargs)
          assign_control_chrome!(chrome)
          assign_control_round!(round)
          assign_control_size!(size)
          @error = error
          @custom_class = custom_class
          super(**kwargs)
        end

        def call
          content_tag(:div, class: form_control_classes(error: @error, custom_class: @custom_class))
        end
      end

      def test_shared_box_classes_use_form_control_padding_token
        render_inline(Probe.new)

        html = page.native.to_html
        assert_includes html, "flat-pack-input"
        assert_includes html, "px-[var(--form-control-padding-x)]"
        assert_includes html, "py-[var(--form-control-padding-y)]"
        assert_includes html, "border-[var(--surface-border-color)]"
        assert_match(/(?<=\s|")border(?=\s|")/, html)
      end

      def test_error_uses_error_border_token
        render_inline(Probe.new(error: true))

        html = page.native.to_html
        assert_includes html, "border-[var(--color-error)]"
        assert_match(/(?<=\s|")border(?=\s|")/, html)
      end

      def test_form_control_border_classes_match_plain_and_rich_text_chrome
        probe = Probe.new
        assert_equal(
          ["border", "border-[var(--surface-border-color)]"],
          probe.form_control_border_classes(error: false)
        )
        assert_equal(
          ["border", "border-[var(--color-error)]"],
          probe.form_control_border_classes(error: true)
        )
        assert_equal(
          ["px-[var(--form-control-padding-x)]", "py-[var(--form-control-padding-y)]"],
          probe.form_control_padding_classes
        )
      end

      def test_cell_chrome_drops_the_control_border_and_keeps_padding
        render_inline(Probe.new(chrome: :cell, error: true))

        html = page.native.to_html
        assert_includes html, "border-0"
        assert_includes html, "bg-transparent"
        assert_includes html, "rounded-none"
        assert_includes html, "focus:ring-0"
        assert_includes html, "px-[var(--form-control-padding-x)]"
        assert_includes html, "py-[var(--form-control-padding-y)]"
        refute_includes html, "border-[var(--surface-border-color)]"
        refute_includes html, "border-[var(--color-error)]"
        refute_includes html, "focus:ring-2"
        refute_includes html, "chrome="
      end

      def test_unknown_chrome_raises
        error = assert_raises(ArgumentError) { Probe.new(chrome: :grid) }
        assert_match(/chrome must be :field or :cell/, error.message)
      end

      def test_text_input_cell_chrome_is_not_an_attribute
        render_inline(FlatPack::TextInput::Component.new(name: "role", label: "Role", chrome: :cell))

        input = page.find("input")
        assert_includes input[:class], "border-0"
        assert_includes input[:class], "bg-transparent"
        refute_includes input[:class], "border-[var(--surface-border-color)]"
        refute_includes page.native.to_html, "chrome="
      end

      def test_select_cell_chrome_leaves_the_menu_bordered
        render_inline(FlatPack::Select::Component.new(
          name: "role",
          label: "Role",
          options: ["Designer"],
          searchable: true,
          chrome: :cell
        ))

        trigger = page.find("button.flat-pack-select-trigger")
        assert_includes trigger[:class], "border-0"
        refute_includes trigger[:class], "border-[var(--surface-border-color)]"
        assert_includes page.native.to_html, "border border-[var(--surface-border-color)]"
      end

      def test_default_text_input_keeps_the_field_border
        render_inline(FlatPack::TextInput::Component.new(name: "role", label: "Role"))

        input = page.find("input")
        assert_includes input[:class], "border-[var(--surface-border-color)]"
        refute_includes input[:class], "border-0"
      end

      def test_default_radius_class_is_the_field_token
        render_inline(Probe.new)

        html = page.native.to_html
        assert_includes html, "rounded-[var(--form-control-radius)]"
        refute_includes html, "rounded-[var(--form-control-round-radius)]"
      end

      def test_round_uses_the_pill_token
        render_inline(Probe.new(round: true))

        html = page.native.to_html
        assert_includes html, "rounded-[var(--form-control-round-radius)]"
        refute_includes html, "rounded-[var(--form-control-radius)]"
      end

      def test_round_with_cell_chrome_stays_square
        render_inline(Probe.new(chrome: :cell, round: true))

        html = page.native.to_html
        assert_includes html, "rounded-none"
        refute_includes html, "rounded-[var(--form-control-round-radius)]"
        refute_includes html, "rounded-[var(--form-control-radius)]"
      end

      def test_md_classes_match_the_unsized_field
        render_inline(Probe.new)

        html = page.native.to_html
        assert_includes html, "px-[var(--form-control-padding-x)]"
        assert_includes html, "py-[var(--form-control-padding-y)]"
        assert_includes html, "fp-type-control"
        refute_includes html, "fp-type-size-sm"
        refute_includes html, "fp-type-size-lg"
        refute_includes html, "form-control-padding-x-sm"
        refute_includes html, "form-control-padding-y-lg"
      end

      def test_sm_and_lg_follow_the_button_steps
        render_inline(Probe.new(size: :sm))
        small = page.native.to_html
        assert_includes small, "px-[var(--form-control-padding-x-sm)]"
        assert_includes small, "py-[var(--form-control-padding-y-sm)]"
        assert_includes small, "fp-type-control"
        assert_includes small, "fp-type-size-sm"
        refute_includes small, "px-[var(--form-control-padding-x)]"
        refute_includes small, "fp-type-size-lg"

        render_inline(Probe.new(size: :lg))
        large = page.native.to_html
        assert_includes large, "px-[var(--form-control-padding-x-lg)]"
        assert_includes large, "py-[var(--form-control-padding-y-lg)]"
        assert_includes large, "fp-type-control"
        assert_includes large, "fp-type-size-lg"
        refute_includes large, "px-[var(--form-control-padding-x)]"
        refute_includes large, "fp-type-size-sm"
      end

      def test_invalid_size_raises
        error = assert_raises(ArgumentError) { Probe.new(size: :xl) }
        assert_equal "Invalid size: :xl. Must be one of: sm, md, lg", error.message

        error = assert_raises(ArgumentError) { Probe.new(size: nil) }
        assert_equal "Invalid size: nil. Must be one of: sm, md, lg", error.message
      end

      def test_email_and_password_forward_size_and_keep_the_label
        render_inline(FlatPack::EmailInput::Component.new(
          name: "email",
          label: "Email",
          help_text: "Work address",
          error: "Use a work address",
          size: :lg
        ))

        input = page.find("input")
        assert_includes input[:class], "py-[var(--form-control-padding-y-lg)]"
        assert_includes input[:class], "fp-type-size-lg"
        label = page.find("label")
        refute_includes label[:class], "fp-type-size-lg"
        help = page.find("p", text: "Work address")
        refute_includes help[:class], "fp-type-size-lg"
        error = page.find("p", text: "Use a work address")
        refute_includes error[:class], "fp-type-size-lg"

        render_inline(FlatPack::PasswordInput::Component.new(name: "secret", size: :lg))
        assert_includes page.find("input")[:class], "fp-type-size-lg"
        assert_includes page.find("input")[:class], "pr-12"
        assert_includes page.native.to_html, "right-4"
        assert_includes page.native.to_html, "w-5"
      end

      def test_password_md_keeps_the_inset
        render_inline(FlatPack::PasswordInput::Component.new(name: "secret"))

        assert_includes page.find("input")[:class], "pr-10"
        assert_includes page.find("input")[:class], "py-[var(--form-control-padding-y)]"
        refute_includes page.find("input")[:class], "fp-type-size-lg"
        assert_includes page.native.to_html, "right-3"
        refute_includes page.native.to_html, "right-4"
      end

      def test_select_search_row_follows_size
        render_inline(FlatPack::Select::Component.new(
          name: "role",
          options: ["Designer"],
          searchable: true,
          size: :lg
        ))

        trigger = page.find("button.flat-pack-select-trigger")
        assert_includes trigger[:class], "py-[var(--form-control-padding-y-lg)]"
        assert_includes trigger[:class], "fp-type-size-lg"
        search = page.find("[data-flat-pack--select-target='searchInput']", visible: :all)
        assert_includes search[:class], "px-[var(--form-control-padding-x-lg)]"
        assert_includes search[:class], "py-[var(--form-control-padding-y-lg)]"
        assert_includes search[:class], "fp-type-size-lg"
        refute_includes search[:class], "text-sm"
        refute_includes search[:class], "pl-10"
        refute_includes search[:class], "pl-12"

        icon = page.find("[data-flat-pack--select-target='valueIcon']", visible: :all)
        assert_includes icon[:class], "hidden"
        refute_includes icon[:class], "inline-flex"
      end

      def test_select_empty_icon_slot_keeps_the_medium_inset
        render_inline(FlatPack::Select::Component.new(
          name: "role",
          options: ["Designer"],
          searchable: true,
          size: :sm
        ))
        small = page.find("[data-flat-pack--select-target='valueIcon']", visible: :all)
        refute_includes small[:class], "inline-flex"

        render_inline(FlatPack::Select::Component.new(
          name: "role",
          options: ["Designer"],
          searchable: true
        ))
        medium = page.find("[data-flat-pack--select-target='valueIcon']", visible: :all)
        assert_includes medium[:class], "inline-flex"
        assert_includes medium[:class], "hidden"

        render_inline(FlatPack::Select::Component.new(
          name: "role",
          options: [{label: "High", value: "high", icon: "arrow-up"}],
          value: "high",
          searchable: true,
          size: :lg
        ))
        chosen = page.find("[data-flat-pack--select-target='valueIcon']", visible: :all)
        assert_includes chosen[:class], "inline-flex"
        refute_includes chosen[:class], "hidden"
      end

      def test_combobox_and_date_range_use_the_shared_size
        render_inline(FlatPack::Combobox::Component.new(
          name: "city",
          options: ["Melbourne"],
          size: :lg
        ))
        assert_includes page.find("input[role='combobox']")[:class], "fp-type-size-lg"
        assert_includes page.native.to_html, "py-[var(--form-control-padding-y-lg)]"

        render_inline(FlatPack::DateRangeInput::Component.new(
          start_name: "from",
          end_name: "to",
          size: :sm
        ))
        field = page.find("input[readonly]")
        assert_includes field[:class], "py-[var(--form-control-padding-y-sm)]"
        assert_includes field[:class], "fp-type-size-sm"
        assert_includes field[:class], "fp-type-control"
      end

      def test_select_rejects_an_unknown_size
        error = assert_raises(ArgumentError) do
          FlatPack::Select::Component.new(name: "role", options: ["Designer"], size: :xs)
        end
        assert_equal "Invalid size: :xs. Must be one of: sm, md, lg", error.message
      end

      def test_text_area_does_not_accept_size
        error = assert_raises(ArgumentError) { FlatPack::TextArea::Component.new(name: "notes", size: :lg) }
        assert_equal "TextArea does not accept size:", error.message

        names = FlatPack::TextArea::Component.instance_method(:initialize).parameters.map(&:last)
        refute_includes names, :size
      end

      def test_invalid_round_raises
        error = assert_raises(ArgumentError) { Probe.new(round: :pill) }
        assert_equal "Invalid round: :pill. Must be true or false.", error.message

        error = assert_raises(ArgumentError) { Probe.new(round: nil) }
        assert_equal "Invalid round: nil. Must be true or false.", error.message
      end

      def test_single_line_controls_emit_the_pill_radius
        single_line_controls.each do |component_class, kwargs, selector|
          render_inline(component_class.new(**kwargs))
          control = page.find(selector)
          assert_includes control[:class], "rounded-[var(--form-control-radius)]", component_class.name
          refute_includes control[:class], "rounded-[var(--form-control-round-radius)]", component_class.name

          render_inline(component_class.new(**kwargs, round: true))
          control = page.find(selector)
          assert_includes control[:class], "rounded-[var(--form-control-round-radius)]", component_class.name
          refute_includes control[:class], "rounded-[var(--form-control-radius)]", component_class.name
        end
      end

      def test_round_cell_chrome_on_a_text_input_stays_square
        render_inline(FlatPack::TextInput::Component.new(name: "role", chrome: :cell, round: true))

        input = page.find("input")
        assert_includes input[:class], "rounded-none"
        refute_includes input[:class], "form-control-round-radius"
      end

      def test_searchable_select_trigger_uses_the_pill_radius
        render_inline(FlatPack::Select::Component.new(
          name: "role",
          options: ["Designer"],
          searchable: true,
          round: true
        ))

        trigger = page.find("button.flat-pack-select-trigger")
        assert_includes trigger[:class], "rounded-[var(--form-control-round-radius)]"
        search = page.find("[data-flat-pack--select-target='searchInput']")
        assert_includes search[:class], "rounded-[var(--form-control-radius)]"
        refute_includes search[:class], "rounded-[var(--form-control-round-radius)]"
      end

      def test_date_picker_trigger_uses_the_pill_radius
        render_inline(FlatPack::DateInput::Component.new(
          name: "on",
          picker: :flatpack_date_picker,
          round: true
        ))

        trigger = page.find("input[readonly]")
        assert_includes trigger[:class], "rounded-[var(--form-control-round-radius)]"
      end

      def test_text_area_does_not_accept_round
        error = assert_raises(ArgumentError) { FlatPack::TextArea::Component.new(name: "notes", round: true) }
        assert_equal "TextArea does not accept round:", error.message

        error = assert_raises(ArgumentError) { FlatPack::TextArea::Component.new(name: "notes", round: false) }
        assert_equal "TextArea does not accept round:", error.message

        names = FlatPack::TextArea::Component.instance_method(:initialize).parameters.map(&:last)
        refute_includes names, :round
      end

      def single_line_controls
        [
          [FlatPack::TextInput::Component, {name: "title"}, "input"],
          [FlatPack::EmailInput::Component, {name: "email"}, "input"],
          [FlatPack::PhoneInput::Component, {name: "phone"}, "input"],
          [FlatPack::UrlInput::Component, {name: "site"}, "input"],
          [FlatPack::NumberInput::Component, {name: "qty"}, "input"],
          [FlatPack::PasswordInput::Component, {name: "secret"}, "input"],
          [FlatPack::SearchInput::Component, {name: "q"}, "input"],
          [FlatPack::DateInput::Component, {name: "on"}, "input[type='date']"],
          [FlatPack::TimeInput::Component, {name: "at"}, "input"],
          [FlatPack::DateTimeInput::Component, {name: "when"}, "input"],
          [FlatPack::Select::Component, {name: "role", options: ["Designer"]}, "select"],
          [FlatPack::IconPicker::Component, {name: "icon", icons: %w[star]}, "button.fp-icon-picker__trigger"]
        ]
      end
    end

    class CompositionTest < ViewComponent::TestCase
      COMPONENTS = [
        FlatPack::TextInput::Component,
        FlatPack::EmailInput::Component,
        FlatPack::PhoneInput::Component,
        FlatPack::UrlInput::Component,
        FlatPack::NumberInput::Component,
        FlatPack::PasswordInput::Component,
        FlatPack::SearchInput::Component,
        FlatPack::TextArea::Component,
        FlatPack::Select::Component,
        FlatPack::DateInput::Component,
        FlatPack::TimeInput::Component,
        FlatPack::DateTimeInput::Component
      ].freeze

      def test_listed_inputs_include_control_styles
        COMPONENTS.each do |component_class|
          assert_includes component_class.included_modules, FlatPack::FormField::ControlStyles,
            "#{component_class} should include FormField::ControlStyles"
        end
      end

      def test_listed_inputs_compose_form_field_in_call
        COMPONENTS.each do |component_class|
          source = File.read(component_class.instance_method(:call).source_location.first)
          assert_includes source, "FlatPack::FormField::Component",
            "#{component_class} should compose FormField::Component"
        end
      end

      def test_email_public_api_kwargs_unchanged
        kwargs = FlatPack::EmailInput::Component.instance_method(:initialize).parameters
        names = kwargs.map(&:last)
        assert_includes names, :name
        assert_includes names, :value
        assert_includes names, :placeholder
        assert_includes names, :disabled
        assert_includes names, :required
        assert_includes names, :label
        assert_includes names, :error
        assert_includes names, :help_text
        assert_includes names, :system_arguments
      end

      def test_select_public_api_kwargs_unchanged
        names = FlatPack::Select::Component.instance_method(:initialize).parameters.map(&:last)
        %i[
          name options value label placeholder disabled required searchable
          search_mode search_endpoint search_param min_search_length multiple
          error help_text system_arguments
        ].each do |expected|
          assert_includes names, expected
        end
      end
    end
  end
end
