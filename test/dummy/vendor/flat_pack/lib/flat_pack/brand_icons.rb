# frozen_string_literal: true

require "json"
require "securerandom"

module FlatPack
  # Lazy in-memory copy of FlatPack brand-mark inner SVG markup.
  module BrandIcons
    VARIANTS = %w[outline solid mini micro].freeze
    BANKS = (VARIANTS + %w[color]).freeze
    GRADIENT_TOKEN = "FP_INSTAGRAM_GRADIENT"
    PATH = File.expand_path("brand_icons/paths.json", __dir__)
    MUTEX = Mutex.new

    class << self
      def fetch(variant, name)
        banks[variant.to_s]&.[](name.to_s)
      end

      def names(variant = "outline")
        banks[variant.to_s]&.keys || []
      end

      def color?(name)
        names("color").include?(name.to_s)
      end

      def color_markup(name, gradient_id: nil)
        markup = fetch("color", name)
        return unless markup
        return markup unless markup.include?(GRADIENT_TOKEN)

        markup.gsub(GRADIENT_TOKEN, gradient_id || unique_gradient_id)
      end

      def banks
        return @banks if @banks

        MUTEX.synchronize do
          @banks ||= load_banks
        end
      end

      private

      def unique_gradient_id
        "fp-instagram-#{SecureRandom.hex(8)}"
      end

      def load_banks
        raw = File.read(PATH).sub(/\A\s*\/\/.*\n/, "")
        parsed = JSON.parse(raw)
        BANKS.to_h { |variant|
          bank = parsed.fetch(variant).each_with_object({}) { |(icon_name, markup), memo|
            memo[icon_name.freeze] = markup.freeze
          }
          [variant.freeze, bank.freeze]
        }.freeze
      end
    end
  end
end
