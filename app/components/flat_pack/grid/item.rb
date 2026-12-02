# frozen_string_literal: true

module FlatPack
  module Grid
    class Item < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "col-span-1" "col-span-2" "col-span-3" "col-span-4" "col-span-5" "col-span-6"
      # "col-span-7" "col-span-8" "col-span-9" "col-span-10" "col-span-11" "col-span-12" "col-span-full"
      # "sm:col-span-1" "sm:col-span-2" "sm:col-span-3" "sm:col-span-4" "sm:col-span-5" "sm:col-span-6"
      # "sm:col-span-7" "sm:col-span-8" "sm:col-span-9" "sm:col-span-10" "sm:col-span-11" "sm:col-span-12" "sm:col-span-full"
      # "md:col-span-1" "md:col-span-2" "md:col-span-3" "md:col-span-4" "md:col-span-5" "md:col-span-6"
      # "md:col-span-7" "md:col-span-8" "md:col-span-9" "md:col-span-10" "md:col-span-11" "md:col-span-12" "md:col-span-full"
      # "lg:col-span-1" "lg:col-span-2" "lg:col-span-3" "lg:col-span-4" "lg:col-span-5" "lg:col-span-6"
      # "lg:col-span-7" "lg:col-span-8" "lg:col-span-9" "lg:col-span-10" "lg:col-span-11" "lg:col-span-12" "lg:col-span-full"
      # "xl:col-span-1" "xl:col-span-2" "xl:col-span-3" "xl:col-span-4" "xl:col-span-5" "xl:col-span-6"
      # "xl:col-span-7" "xl:col-span-8" "xl:col-span-9" "xl:col-span-10" "xl:col-span-11" "xl:col-span-12" "xl:col-span-full"
      # "fp-grid__item"
      SPAN_COUNTS = (1..12)
      # Every col-span-* class an item can emit, including :full, at every breakpoint.
      SPAN_CLASSES = {
        base: {
          1 => "col-span-1", 2 => "col-span-2", 3 => "col-span-3", 4 => "col-span-4",
          5 => "col-span-5", 6 => "col-span-6", 7 => "col-span-7", 8 => "col-span-8",
          9 => "col-span-9", 10 => "col-span-10", 11 => "col-span-11", 12 => "col-span-12",
          :full => "col-span-full"
        }.freeze,
        sm: {
          1 => "sm:col-span-1", 2 => "sm:col-span-2", 3 => "sm:col-span-3", 4 => "sm:col-span-4",
          5 => "sm:col-span-5", 6 => "sm:col-span-6", 7 => "sm:col-span-7", 8 => "sm:col-span-8",
          9 => "sm:col-span-9", 10 => "sm:col-span-10", 11 => "sm:col-span-11", 12 => "sm:col-span-12",
          :full => "sm:col-span-full"
        }.freeze,
        md: {
          1 => "md:col-span-1", 2 => "md:col-span-2", 3 => "md:col-span-3", 4 => "md:col-span-4",
          5 => "md:col-span-5", 6 => "md:col-span-6", 7 => "md:col-span-7", 8 => "md:col-span-8",
          9 => "md:col-span-9", 10 => "md:col-span-10", 11 => "md:col-span-11", 12 => "md:col-span-12",
          :full => "md:col-span-full"
        }.freeze,
        lg: {
          1 => "lg:col-span-1", 2 => "lg:col-span-2", 3 => "lg:col-span-3", 4 => "lg:col-span-4",
          5 => "lg:col-span-5", 6 => "lg:col-span-6", 7 => "lg:col-span-7", 8 => "lg:col-span-8",
          9 => "lg:col-span-9", 10 => "lg:col-span-10", 11 => "lg:col-span-11", 12 => "lg:col-span-12",
          :full => "lg:col-span-full"
        }.freeze,
        xl: {
          1 => "xl:col-span-1", 2 => "xl:col-span-2", 3 => "xl:col-span-3", 4 => "xl:col-span-4",
          5 => "xl:col-span-5", 6 => "xl:col-span-6", 7 => "xl:col-span-7", 8 => "xl:col-span-8",
          9 => "xl:col-span-9", 10 => "xl:col-span-10", 11 => "xl:col-span-11", 12 => "xl:col-span-12",
          :full => "xl:col-span-full"
        }.freeze
      }.freeze

      SPAN_MODES = FlatPack::Grid::Component::SPAN_MODES

      def initialize(span: nil, columns: nil, span_mode: :default, **system_arguments)
        super(**system_arguments)
        @columns = columns
        @span_mode = span_mode.to_sym
        validate_span_mode!
        @span = normalize_span(span)
        validate_span!
      end

      def call
        content_tag(:div, content, **item_attributes)
      end

      private

      def item_attributes
        host_class = @system_arguments.delete(:class)
        merge_attributes(
          class: ["fp-grid__item", *Array(span_classes), host_class]
        )
      end

      def span_classes
        return if @span.nil?

        @span.map { |breakpoint, count| SPAN_CLASSES.fetch(breakpoint).fetch(count) }
      end

      def normalize_span(span)
        return if span.nil?

        normalized = FlatPack::Shared::Breakpoints.normalize(span) { |count| normalize_span_count(count) }
        return normalized if span.is_a?(Hash) || !normalized.is_a?(Hash)

        count = normalized[:base]
        return {base: count} if count == :full || !count.is_a?(Integer)

        bare_integer_span(count)
      end

      # A bare integer starts at the first breakpoint where the grid has at
      # least that many columns. Later breakpoints keep that span through the
      # min-width cascade, so they are not repeated. When the preset never
      # reaches the count, the span is clamped to the widest column count and
      # starts where that width first appears. Without a preset (a hand-built
      # Item, not with_item), a bare integer adds no span class.
      def bare_integer_span(count)
        counts = columns_by_breakpoint
        if counts.nil?
          unless SPAN_COUNTS.cover?(count)
            raise ArgumentError, "Invalid span: #{count.inspect}. Must be an integer from 1 to 12, or :full."
          end

          return
        end

        return proportional_integer_span(count, counts) if @span_mode == :proportional

        start = FlatPack::Shared::Breakpoints::NAMES.find { |name| counts[name].to_i >= count }
        if start
          {start => count}
        else
          widest = counts.values.compact.max
          start = FlatPack::Shared::Breakpoints::NAMES.find { |name| counts[name] == widest }
          {start => widest}
        end
      end

      # Keep the same fraction of the row at every breakpoint. span: 2 on
      # cols: 4 is half of four, so one of two at md and two of four at lg.
      def proportional_integer_span(count, counts)
        widest = counts.values.compact.max
        previous = nil
        spans = {}

        FlatPack::Shared::Breakpoints::NAMES.each do |name|
          columns = counts[name]
          next if columns.nil?

          spanned = [(count * columns.to_f / widest).ceil, columns].min
          spanned = 1 if spanned < 1
          next if spanned == previous

          spans[name] = spanned
          previous = spanned
        end

        spans
      end

      def columns_by_breakpoint
        return if @columns.nil?

        count = nil
        FlatPack::Shared::Breakpoints::NAMES.to_h do |name|
          count = @columns[name] if @columns.key?(name)
          [name, count]
        end
      end

      def normalize_span_count(count)
        return :full if count == :full || count.to_s == "full"
        return Integer(count) if count.is_a?(Integer) || integer_string?(count)

        count
      end

      def integer_string?(count)
        count.is_a?(String) && count.match?(/\A[+-]?\d+\z/)
      end

      def validate_span_mode!
        return if SPAN_MODES.include?(@span_mode)

        raise ArgumentError, "Invalid span_mode: #{@span_mode}. Must be one of: #{SPAN_MODES.join(", ")}"
      end

      def validate_span!
        return if @span.nil?

        unless @span.is_a?(Hash) && @span.any?
          raise ArgumentError, "Invalid span: #{@span.inspect}. Use an integer 1-12, :full, or a hash like {base: 1, md: 2, lg: 8}."
        end

        FlatPack::Shared::Breakpoints.validate_keys!(@span.keys, label: "span")

        @span.each do |breakpoint, count|
          unless count == :full || count.is_a?(Integer)
            raise ArgumentError, "Invalid span #{breakpoint}: #{count.inspect}. Must be an integer from 1 to 12, or :full."
          end

          next if count == :full || SPAN_COUNTS.cover?(count)

          raise ArgumentError, "Invalid span #{breakpoint}: #{count.inspect}. Must be an integer from 1 to 12, or :full."
        end
      end
    end
  end
end
