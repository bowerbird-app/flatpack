# frozen_string_literal: true

module FlatPack
  module Checkbox
    class Component < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "text-[var(--color-error)]" "h-[var(--checkbox-size)]" "w-[var(--checkbox-size)]" "rounded-[var(--checkbox-radius)]" "focus:outline-none" "focus-visible:ring-2" "focus-visible:ring-ring" "focus:rounded-[var(--checkbox-radius)]" "ml-[var(--checkbox-label-gap)]" "shrink-0" "mt-[calc((1.25rem-var(--checkbox-size))/2)]"

      SIZES = FlatPack::Shared::ControlSize::SIZES

      def initialize(
        name:,
        value: "1",
        checked: false,
        label: nil,
        disabled: false,
        required: false,
        error: nil,
        help_text: nil,
        size: :md,
        **system_arguments
      )
        @custom_class = system_arguments[:class]
        super(**system_arguments)
        @name = name
        @value = value
        @checked = checked
        @label = label
        @disabled = disabled
        @required = required
        @error = error
        @help_text = normalize_help_text!(help_text)
        @size = FlatPack::Shared::ControlSize.normalize!(size)

        validate_name!
      end

      def call
        content_tag(:div, class: wrapper_classes) do
          safe_join([
            render_input,
            render_copy_column
          ].compact)
        end
      end

      private

      def render_copy_column
        return unless @label || @help_text || @error

        content_tag(:div, class: copy_column_classes) do
          safe_join([
            render_label,
            render_help_text,
            render_error
          ].compact)
        end
      end

      def render_input
        tag.input(**input_attributes)
      end

      def render_label
        return unless @label

        label_tag(input_id, @label, class: label_classes)
      end

      def render_error
        return unless @error

        content_tag(:p, @error, class: error_classes, id: error_id)
      end

      def input_attributes
        attrs = {
          type: "checkbox",
          name: @name,
          id: input_id,
          value: @value,
          checked: @checked,
          disabled: @disabled,
          required: @required,
          class: input_classes,
          style: size_style
        }

        describedby = describedby_tokens((help_text_id if @help_text), (error_id if @error))
        attrs[:aria] = describedby.present? ? {describedby: describedby} : {}
        attrs[:aria][:invalid] = "true" if @error

        merge_attributes(**apply_default_validation(attrs.compact, error_id: error_id, has_error: @error.present?))
      end

      def size_style
        declaration = FlatPack::Shared::ControlSize.css_var_declaration(@size)
        existing = @system_arguments[:style] || @system_arguments["style"]
        return declaration unless existing.present?

        "#{existing.to_s.rstrip.sub(/;+\z/, "")}; #{declaration}"
      end

      def wrapper_classes
        "flat-pack-checkbox-wrapper flex items-start"
      end

      def copy_column_classes
        "flat-pack-checkbox-copy ml-[var(--checkbox-label-gap)] flex min-w-0 flex-1 flex-col"
      end

      def label_classes
        classes(
          "text-sm font-medium text-[var(--surface-content-color)]",
          @disabled ? "opacity-50 cursor-not-allowed" : "cursor-pointer"
        )
      end

      def input_classes
        base_classes = [
          "flat-pack-checkbox",
          "h-[var(--checkbox-size)] w-[var(--checkbox-size)]",
          "mt-[calc((1.25rem-var(--checkbox-size))/2)]",
          "rounded-[var(--checkbox-radius)]",
          "border",
          "bg-[var(--surface-background-color)]",
          "accent-[var(--color-primary)]",
          "checked:text-[var(--color-primary-text)]",
          "checked:bg-[var(--color-primary)] checked:border-[var(--color-primary)]",
          "shrink-0",
          "transition-colors duration-base",
          "focus:outline-none focus-visible:ring-2 focus-visible:ring-ring focus:rounded-[var(--checkbox-radius)]",
          "cursor-pointer",
          "disabled:opacity-50 disabled:cursor-not-allowed"
        ]

        base_classes << if @error
          "border-[var(--color-error)]"
        else
          "border-[var(--surface-border-color)]"
        end

        classes(*base_classes, @custom_class)
      end

      def error_classes
        "mt-1 text-sm text-[var(--color-error)]"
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
