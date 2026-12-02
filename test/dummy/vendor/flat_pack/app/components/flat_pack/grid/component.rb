# frozen_string_literal: true

module FlatPack
  module Grid
    class Component < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "grid-cols-1" "grid-cols-2" "grid-cols-3" "grid-cols-4" "grid-cols-6" "grid-cols-12"
      # "sm:grid-cols-2" "md:grid-cols-2" "md:grid-cols-3" "md:grid-cols-4" "md:grid-cols-6"
      # "lg:grid-cols-3" "lg:grid-cols-4" "lg:grid-cols-6" "lg:grid-cols-12" "xl:grid-cols-4"
      # "gap-[var(--stack-gap-sm)]" "gap-[var(--stack-gap-md)]" "gap-[var(--stack-gap-lg)]"
      # "items-start" "items-center" "items-stretch"
      # The catalog reads these names here. The maps live on Shared::Flex.
      GAPS = FlatPack::Shared::Flex::GAPS
      ALIGNS = FlatPack::Shared::Flex::ALIGNS
      COLUMN_PRESETS = {
        1 => {base: 1},
        2 => {base: 1, md: 2},
        3 => {base: 1, md: 2, lg: 3},
        4 => {base: 1, md: 2, lg: 4},
        6 => {base: 2, md: 3, lg: 6},
        12 => {base: 2, md: 4, lg: 12},
        :auto => {base: 1, sm: 2, lg: 3, xl: 4}
      }.freeze
      # Every grid-cols-* class a preset can emit. Keyed by breakpoint, then count.
      COLUMN_CLASSES = {
        base: {1 => "grid-cols-1", 2 => "grid-cols-2"}.freeze,
        sm: {2 => "sm:grid-cols-2"}.freeze,
        md: {2 => "md:grid-cols-2", 3 => "md:grid-cols-3", 4 => "md:grid-cols-4"}.freeze,
        lg: {3 => "lg:grid-cols-3", 4 => "lg:grid-cols-4", 6 => "lg:grid-cols-6", 12 => "lg:grid-cols-12"}.freeze,
        xl: {4 => "xl:grid-cols-4"}.freeze
      }.freeze

      SPAN_MODES = %i[default proportional].freeze

      renders_many :items, lambda { |**system_arguments|
        FlatPack::Grid::Item.new(
          columns: COLUMN_PRESETS.fetch(@cols),
          span_mode: system_arguments.delete(:span_mode) || @span_mode,
          **system_arguments
        )
      }

      def initialize(
        cols: :auto,
        gap: :md,
        align: :stretch,
        span_mode: :default,
        **system_arguments
      )
        super(**system_arguments)
        @cols = cols.is_a?(Symbol) ? cols : cols.to_i
        @gap = gap.to_sym
        @align = align.to_sym
        @span_mode = span_mode.to_sym

        validate_cols!
        validate_gap!
        validate_align!
        validate_span_mode!
      end

      def call
        captured = content
        content_tag(:div, **container_attributes) do
          if items?
            safe_join(items)
          else
            captured
          end
        end
      end

      private

      def container_attributes
        merge_attributes(
          class: grid_classes
        )
      end

      def grid_classes
        classes(
          "grid",
          cols_classes,
          gap_classes,
          align_classes
        )
      end

      def cols_classes
        COLUMN_PRESETS.fetch(@cols).map do |breakpoint, count|
          COLUMN_CLASSES.fetch(breakpoint).fetch(count)
        end
      end

      def gap_classes
        FlatPack::Shared::Flex.gap_class(@gap)
      end

      def align_classes
        FlatPack::Shared::Flex.align_class(@align)
      end

      def validate_cols!
        return if COLUMN_PRESETS.key?(@cols)

        raise ArgumentError, "Invalid cols: #{@cols}. Must be one of: #{COLUMN_PRESETS.keys.join(", ")}"
      end

      def validate_gap!
        FlatPack::Shared::Flex.validate_gap!(@gap)
      end

      def validate_align!
        FlatPack::Shared::Flex.validate_align!(@align)
      end

      def validate_span_mode!
        return if SPAN_MODES.include?(@span_mode)

        raise ArgumentError, "Invalid span_mode: #{@span_mode}. Must be one of: #{SPAN_MODES.join(", ")}"
      end
    end
  end
end
