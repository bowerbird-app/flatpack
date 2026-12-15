# frozen_string_literal: true

module FlatPack
  module Card
    # Spacing-scale steps for one side of a card slot.
    # Values stay complete class strings so Tailwind can see them.
    # "pt-[var(--space-1)]" "pt-[var(--space-2)]" "pt-[var(--space-3)]"
    # "pt-[var(--space-4)]" "pt-[var(--space-5)]" "pt-[var(--space-6)]"
    # "pb-[var(--space-1)]" "pb-[var(--space-2)]" "pb-[var(--space-3)]"
    # "pb-[var(--space-4)]" "pb-[var(--space-5)]" "pb-[var(--space-6)]"
    # "px-[var(--card-padding-sm)]" "pt-[var(--card-padding-sm)]" "pb-[var(--card-padding-sm)]"
    # "px-[var(--card-padding-md)]" "pt-[var(--card-padding-md)]" "pb-[var(--card-padding-md)]"
    # "px-[var(--card-padding-lg)]" "pt-[var(--card-padding-lg)]" "pb-[var(--card-padding-lg)]"
    module EdgePadding
      STEPS = (1..6)

      TOP = {
        1 => "pt-[var(--space-1)]",
        2 => "pt-[var(--space-2)]",
        3 => "pt-[var(--space-3)]",
        4 => "pt-[var(--space-4)]",
        5 => "pt-[var(--space-5)]",
        6 => "pt-[var(--space-6)]"
      }.freeze

      BOTTOM = {
        1 => "pb-[var(--space-1)]",
        2 => "pb-[var(--space-2)]",
        3 => "pb-[var(--space-3)]",
        4 => "pb-[var(--space-4)]",
        5 => "pb-[var(--space-5)]",
        6 => "pb-[var(--space-6)]"
      }.freeze

      KEPT = {
        sm: {
          x: "px-[var(--card-padding-sm)]",
          top: "pt-[var(--card-padding-sm)]",
          bottom: "pb-[var(--card-padding-sm)]"
        },
        md: {
          x: "px-[var(--card-padding-md)]",
          top: "pt-[var(--card-padding-md)]",
          bottom: "pb-[var(--card-padding-md)]"
        },
        lg: {
          x: "px-[var(--card-padding-lg)]",
          top: "pt-[var(--card-padding-lg)]",
          bottom: "pb-[var(--card-padding-lg)]"
        }
      }.freeze

      module_function

      def validate!(top:, bottom:)
        class_for(TOP, top, "padding_top")
        class_for(BOTTOM, bottom, "padding_bottom")
        nil
      end

      # One class per side. A `p-*` utility and a `pt-*` utility share specificity,
      # so the later rule in the built stylesheet would win for every card.
      def sides(padding:, top:, bottom:)
        top_class = class_for(TOP, top, "padding_top")
        bottom_class = class_for(BOTTOM, bottom, "padding_bottom")
        return [top_class, bottom_class].compact.join(" ") if padding == :none

        kept = KEPT.fetch(padding)
        [
          top_class || kept[:top],
          kept[:x],
          bottom_class || kept[:bottom]
        ].join(" ")
      end

      def class_for(table, value, name)
        return if value.nil?
        return table.fetch(value) if value.is_a?(Integer) && STEPS.cover?(value)

        raise ArgumentError, "Invalid #{name}: #{value.inspect}. Must be an integer from 1 to 6."
      end
    end
  end
end
