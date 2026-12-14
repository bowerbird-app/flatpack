# frozen_string_literal: true

module FlatPack
  module PasswordInput
    class Component < FlatPack::BaseComponent
      include FlatPack::FormField::ControlStyles

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "text-[var(--color-error)]" "border-[var(--color-error)]"

      def initialize(
        name:,
        value: nil,
        placeholder: nil,
        disabled: false,
        required: false,
        label: nil,
        error: nil,
        help_text: nil,
        chrome: :field,
        round: false,
        size: :md,
        **system_arguments
      )
        assign_control_chrome!(chrome)
        assign_control_round!(round)
        assign_control_size!(size)
        @custom_class = system_arguments[:class]
        super(**system_arguments)
        @name = name
        @value = value
        @placeholder = placeholder
        @disabled = disabled
        @required = required
        @label = label
        @error = error
        @help_text = normalize_help_text!(help_text)

        validate_name!
      end

      def call
        render FlatPack::FormField::Component.new(
          label: @label,
          error: @error,
          help_text: @help_text,
          field_id: input_id,
          class: wrapper_classes
        ) do |field|
          field.with_control { render_input_wrapper }
        end
      end

      private

      def render_input_wrapper
        content_tag(:div, class: "relative", data: {controller: "flat-pack--password-input"}) do
          safe_join([
            render_input,
            render_toggle_button
          ])
        end
      end

      def render_input
        tag.input(**input_attributes)
      end

      def render_toggle_button
        content_tag(:button,
          type: "button",
          class: toggle_button_classes,
          data: {
            action: "flat-pack--password-input#toggle",
            flat_pack__password_input_target: "toggle"
          },
          aria: {label: fp_t("password.show"), pressed: false}) do
          content_tag(:span, class: "fp-password-toggle-icons") do
            safe_join([
              render_eye_icon,
              render_eye_off_icon
            ])
          end
        end
      end

      def render_eye_icon
        render FlatPack::Shared::IconComponent.new(
          name: "eye",
          size: control_icon_size,
          data: {flat_pack__password_input_target: "eyeIcon"}
        )
      end

      def render_eye_off_icon
        render FlatPack::Shared::IconComponent.new(
          name: "eye-slash",
          size: control_icon_size,
          data: {flat_pack__password_input_target: "eyeOffIcon"}
        )
      end

      def input_attributes
        attrs = {
          type: "password",
          name: @name,
          id: input_id,
          value: @value,
          placeholder: @placeholder,
          disabled: @disabled,
          required: @required,
          class: input_classes,
          data: {
            flat_pack__password_input_target: "input"
          }
        }

        describedby = describedby_tokens((help_text_id if @help_text), (error_id if @error))
        attrs[:aria] = describedby.present? ? {describedby: describedby} : {}
        attrs[:aria][:invalid] = "true" if @error

        merge_attributes(**apply_default_validation(attrs.compact, error_id: error_id, has_error: @error.present?))
      end

      def wrapper_classes
        "flat-pack-input-wrapper"
      end

      def input_classes
        form_control_classes(
          error: @error,
          custom_class: @custom_class,
          extra: [control_trailing_padding_class]
        )
      end

      def toggle_button_classes
        "fp-password-toggle absolute #{control_trailing_inset_class} top-1/2 -translate-y-1/2 text-[var(--surface-muted-content-color)] hover:text-[var(--surface-content-color)] transition-colors"
      end

      def input_id
        @input_id ||= @system_arguments[:id] || "#{@name.to_s.gsub(/[^a-zA-Z0-9_-]/, "_")}_#{SecureRandom.hex(4)}"
      end

      def error_id
        "#{input_id}_error"
      end

      def help_text_id
        "#{input_id}_help_text"
      end

      def validate_name!
        raise ArgumentError, "name is required" if @name.nil? || @name.to_s.strip.empty?
      end
    end
  end
end
