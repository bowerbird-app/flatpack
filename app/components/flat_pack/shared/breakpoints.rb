# frozen_string_literal: true

module FlatPack
  module Shared
    # Shared breakpoint names for responsive column and span maps.
    # base is the smallest width. sm, md, lg, and xl follow Tailwind's min-width steps.
    # Class strings live on the component that emits them. Do not build a utility
    # name here: Tailwind only sees a class that is written out in full.
    module Breakpoints
      NAMES = %i[base sm md lg xl].freeze

      module_function

      def normalize(value)
        if value.is_a?(Hash)
          value.to_h { |breakpoint, entry| [breakpoint.to_sym, yield(entry)] }
        else
          {base: yield(value)}
        end
      rescue ArgumentError, TypeError
        value
      end

      def validate_keys!(keys, label:)
        unknown = Array(keys) - NAMES
        return if unknown.empty?

        raise ArgumentError, "Invalid #{label} breakpoints: #{unknown.join(", ")}. Must be one of: #{NAMES.join(", ")}"
      end
    end
  end
end
