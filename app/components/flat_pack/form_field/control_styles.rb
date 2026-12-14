# frozen_string_literal: true

module FlatPack
  module FormField
    # Shared box class list for form controls that use --form-control-padding-x and --form-control-padding-y.
    # Included by TextInput, Select, TextArea, and the other matching inputs.
    module ControlStyles
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "text-[var(--color-error)]" "border-[var(--color-error)]"
      # "px-[var(--form-control-padding-x)]" "py-[var(--form-control-padding-y)]"
      # "px-[var(--form-control-padding-x-sm)]" "py-[var(--form-control-padding-y-sm)]"
      # "px-[var(--form-control-padding-x-lg)]" "py-[var(--form-control-padding-y-lg)]"
      # "fp-type-control" "fp-type-size-sm" "fp-type-size-lg"
      # "pr-10" "pr-12" "pr-3" "pr-4" "right-3" "right-4"
      # "bg-[var(--surface-background-color)]" "text-[var(--surface-content-color)]"
      # "border" "border-[var(--surface-border-color)]" "rounded-[var(--form-control-radius)]" "rounded-[var(--form-control-round-radius)]" "placeholder:text-[var(--surface-muted-content-color)]"
      # "focus:ring-ring" "focus:border-transparent" "appearance-none"
      # "border-0" "bg-transparent" "rounded-none" "focus:outline-none" "focus:ring-0"

      CHROMES = %i[field cell].freeze
      SIZES = %i[sm md lg].freeze

      # :md keeps today's class strings. :sm and :lg follow Button's padding steps
      # and type size so the rendered height matches, including the 1px border.
      PADDING_CLASSES = {
        sm: ["px-[var(--form-control-padding-x-sm)]", "py-[var(--form-control-padding-y-sm)]"],
        md: ["px-[var(--form-control-padding-x)]", "py-[var(--form-control-padding-y)]"],
        lg: ["px-[var(--form-control-padding-x-lg)]", "py-[var(--form-control-padding-y-lg)]"]
      }.freeze

      TYPE_CLASSES = {
        sm: ["fp-type-control", "fp-type-size-sm"],
        md: ["fp-type-control"],
        lg: ["fp-type-control", "fp-type-size-lg"]
      }.freeze

      # Same step as Search: the inset glyph stays :sm until the field is :lg.
      ICON_SIZES = {sm: :sm, md: :sm, lg: :md}.freeze
      TRAILING_PADDING_CLASSES = {sm: "pr-10", md: "pr-10", lg: "pr-12"}.freeze
      TRAILING_INSET_CLASSES = {sm: "right-3", md: "right-3", lg: "right-4"}.freeze
      TRAILING_ICON_PADDING_CLASSES = {sm: "pr-3", md: "pr-3", lg: "pr-4"}.freeze

      def assign_control_chrome!(chrome)
        name = (chrome.presence || :field).to_s.to_sym
        raise ArgumentError, "chrome must be :field or :cell" unless CHROMES.include?(name)

        @control_chrome = name
      end

      def assign_control_round!(round)
        unless round == true || round == false
          raise ArgumentError, "Invalid round: #{round.inspect}. Must be true or false."
        end

        @control_round = round
      end

      def assign_control_size!(size)
        name = size&.to_sym
        unless SIZES.include?(name)
          raise ArgumentError, "Invalid size: #{size.inspect}. Must be one of: sm, md, lg"
        end

        @control_size = name
      end

      def cell_chrome?
        @control_chrome == :cell
      end

      def control_round?
        @control_round == true
      end

      def control_size
        @control_size || :md
      end

      def control_icon_size
        ICON_SIZES.fetch(control_size)
      end

      def control_trailing_padding_class
        TRAILING_PADDING_CLASSES.fetch(control_size)
      end

      def control_trailing_inset_class
        TRAILING_INSET_CLASSES.fetch(control_size)
      end

      def control_trailing_icon_padding_class
        TRAILING_ICON_PADDING_CLASSES.fetch(control_size)
      end

      # Width + color utilities that survive host Tailwind preflight when it
      # loads after kit CSS. Color-only `border-[…]` is not enough.
      def form_control_border_classes(error:)
        [
          "border",
          (error ? "border-[var(--color-error)]" : "border-[var(--surface-border-color)]")
        ]
      end

      def form_control_padding_classes
        PADDING_CLASSES.fetch(control_size)
      end

      def form_control_type_classes
        TYPE_CLASSES.fetch(control_size)
      end

      def form_control_classes(
        error:,
        custom_class: nil,
        control_class: "flat-pack-input",
        extra: [],
        placeholder: true,
        appearance_none: false
      )
        base_classes = if cell_chrome?
          cell_control_classes(
            control_class: control_class,
            extra: extra,
            placeholder: placeholder,
            appearance_none: appearance_none
          )
        else
          field_control_classes(
            error: error,
            control_class: control_class,
            extra: extra,
            placeholder: placeholder,
            appearance_none: appearance_none
          )
        end

        classes(*base_classes, custom_class)
      end

      def field_control_classes(error:, control_class:, extra:, placeholder:, appearance_none:)
        [
          control_class,
          "w-full",
          (control_round? ? "rounded-[var(--form-control-round-radius)]" : "rounded-[var(--form-control-radius)]"),
          *form_control_border_classes(error: error),
          ("appearance-none" if appearance_none),
          "bg-[var(--surface-background-color)]",
          "text-[var(--surface-content-color)]",
          *form_control_padding_classes,
          *form_control_type_classes,
          "transition-colors duration-base",
          ("placeholder:text-[var(--surface-muted-content-color)]" if placeholder),
          "focus:outline-none focus:ring-2 focus:ring-inset focus:ring-ring focus:border-transparent",
          "disabled:opacity-50 disabled:cursor-not-allowed",
          *Array(extra)
        ].compact
      end

      def cell_control_classes(control_class:, extra:, placeholder:, appearance_none:)
        [
          control_class,
          "w-full",
          "border-0",
          "rounded-none",
          ("appearance-none" if appearance_none),
          "bg-transparent",
          "text-[var(--surface-content-color)]",
          *form_control_padding_classes,
          *form_control_type_classes,
          "transition-colors duration-base",
          ("placeholder:text-[var(--surface-muted-content-color)]" if placeholder),
          "focus:outline-none focus:ring-0",
          "disabled:opacity-50 disabled:cursor-not-allowed",
          *Array(extra)
        ].compact
      end
    end
  end
end
