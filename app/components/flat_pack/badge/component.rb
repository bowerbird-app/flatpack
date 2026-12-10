# frozen_string_literal: true

module FlatPack
  module Badge
    class Component < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "border" "bg-[var(--badge-default-background-color)]" "text-[var(--badge-default-text-color)]" "border-[var(--badge-default-border-color)]" "bg-[var(--badge-primary-background-color)]" "text-[var(--badge-primary-text-color)]" "border-[var(--badge-primary-border-color)]" "bg-[var(--badge-success-background-color)]" "text-[var(--badge-success-text-color)]" "border-[var(--badge-success-border-color)]" "bg-[var(--badge-warning-background-color)]" "text-[var(--badge-warning-text-color)]" "border-[var(--badge-warning-border-color)]" "bg-[var(--badge-danger-background-color)]" "text-[var(--badge-danger-text-color)]" "border-[var(--badge-danger-border-color)]" "bg-[var(--badge-info-background-color)]" "text-[var(--badge-info-text-color)]" "border-[var(--badge-info-border-color)]"
      VARIANTS = {
        default: "border bg-[var(--badge-default-background-color)] text-[var(--badge-default-text-color)] border-[var(--badge-default-border-color)]",
        primary: "border bg-[var(--badge-primary-background-color)] text-[var(--badge-primary-text-color)] border-[var(--badge-primary-border-color)]",
        success: "border bg-[var(--badge-success-background-color)] text-[var(--badge-success-text-color)] border-[var(--badge-success-border-color)]",
        warning: "border bg-[var(--badge-warning-background-color)] text-[var(--badge-warning-text-color)] border-[var(--badge-warning-border-color)]",
        danger: "border bg-[var(--badge-danger-background-color)] text-[var(--badge-danger-text-color)] border-[var(--badge-danger-border-color)]",
        info: "border bg-[var(--badge-info-background-color)] text-[var(--badge-info-text-color)] border-[var(--badge-info-border-color)]"
      }.freeze

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "fp-type-size-xs" "px-[var(--badge-padding-x-xs)]" "py-[var(--badge-padding-y-xs)]" "fp-type-size-sm" "px-[var(--badge-padding-x-sm)]" "py-[var(--badge-padding-y-sm)]" "px-[var(--badge-padding-x-md)]" "py-[var(--badge-padding-y-md)]" "fp-type-size-lg" "px-[var(--badge-padding-x-lg)]" "py-[var(--badge-padding-y-lg)]"
      SIZES = {
        xs: "fp-type-size-xs px-[var(--badge-padding-x-xs)] py-[var(--badge-padding-y-xs)]",
        sm: "fp-type-size-sm px-[var(--badge-padding-x-sm)] py-[var(--badge-padding-y-sm)]",
        md: "px-[var(--badge-padding-x-md)] py-[var(--badge-padding-y-md)]",
        lg: "fp-type-size-lg px-[var(--badge-padding-x-lg)] py-[var(--badge-padding-y-lg)]"
      }.freeze

      # Circle skips the pill padding utilities. Those utilities are what the
      # small-pill rule uses to add the 0.5px top shift. The type size stays.
      CIRCLE_TYPE = {
        xs: "fp-type-size-xs",
        sm: "fp-type-size-sm",
        md: nil,
        lg: "fp-type-size-lg"
      }.freeze

      # "justify-center" centres the count. It is already in the kit.
      SHAPES = {
        pill: nil,
        circle: "fp-badge-circle justify-center"
      }.freeze

      def initialize(
        text:,
        style: :default,
        size: :md,
        dot: false,
        removable: false,
        shape: :pill,
        **system_arguments
      )
        super(**system_arguments)
        @text = text
        @style = style.to_sym
        @size = size.to_sym
        @dot = dot
        @removable = removable
        @shape = shape.to_sym

        validate_text!
        validate_style!
        validate_size!
        validate_shape!
      end

      def call
        content_tag(:span, **badge_attributes) do
          safe_join([
            render_dot,
            @text,
            render_remove_button
          ])
        end
      end

      private

      def render_dot
        return unless @dot

        content_tag(:span, nil, class: dot_classes, "aria-hidden": "true")
      end

      def render_remove_button
        return unless @removable

        content_tag(:button,
          type: "button",
          class: "ml-1 inline-flex items-center justify-center rounded-[var(--badge-radius)] fp-hit-target-inline hover:bg-[var(--badge-remove-hover-background-color)] focus:outline-none focus:ring-2 focus:ring-inset focus:ring-offset-2 focus:ring-ring",
          "aria-label": fp_t("badge.remove"),
          data: {action: "click->flat-pack--badge#remove"}) do
          # X icon (close)
          content_tag(:svg, xmlns: "http://www.w3.org/2000/svg", class: "h-3 w-3", viewBox: "0 0 20 20", fill: "currentColor") do
            content_tag(:path, nil, "fill-rule": "evenodd", d: "M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z", "clip-rule": "evenodd")
          end
        end
      end

      def badge_attributes
        attrs = {class: badge_classes}
        if @removable
          attrs[:data] = {
            controller: "flat-pack--badge",
            flat_pack__badge_target: "badge"
          }
        end
        merge_attributes(**attrs)
      end

      def badge_classes
        classes(
          "inline-flex items-center gap-1",
          "rounded-[var(--badge-radius)] fp-type-pill",
          "transition-[color,background-color,border-color] duration-[var(--duration-fast)] ease-[var(--easing-standard)]",
          VARIANTS.fetch(@style),
          size_classes,
          SHAPES.fetch(@shape)
        )
      end

      def size_classes
        return CIRCLE_TYPE.fetch(@size) if @shape == :circle

        SIZES.fetch(@size)
      end

      def dot_classes
        "inline-block h-2 w-2 rounded-full bg-current opacity-75"
      end

      def validate_text!
        return if @text.present?
        raise ArgumentError, "text is required"
      end

      def validate_style!
        return if VARIANTS.key?(@style)
        raise ArgumentError, "Invalid style: #{@style}. Must be one of: #{VARIANTS.keys.join(", ")}"
      end

      def validate_size!
        return if SIZES.key?(@size)
        raise ArgumentError, "Invalid size: #{@size}. Must be one of: #{SIZES.keys.join(", ")}"
      end

      def validate_shape!
        return if SHAPES.key?(@shape)

        raise ArgumentError, "Invalid shape: #{@shape}. Must be one of: #{SHAPES.keys.join(", ")}"
      end
    end
  end
end
