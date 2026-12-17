# frozen_string_literal: true

module FlatPack
  module Cover
    class Component < FlatPack::BaseComponent
      ALIGNS = %i[start center end].freeze
      BACKGROUNDS = %i[neutral shaded brand none].freeze
      HEIGHTS = %i[sm md lg].freeze
      RADII = {
        default: "var(--media-radius)",
        none: "0px",
        sm: "var(--radius-sm)",
        md: "var(--radius-md)",
        lg: "var(--radius-lg)",
        xl: "var(--radius-xl)",
        xxl: "var(--radius-xxl)",
        xxxl: "var(--radius-xxxl)"
      }.freeze

      renders_one :overlap_slot
      undef_method :with_overlap_slot, :with_overlap_slot_content

      def overlap(**args, &block)
        return overlap_slot if args.empty? && !block

        set_slot(:overlap_slot, nil, **args, &block)
      end

      def overlap?
        overlap_slot?
      end

      def initialize(
        src: nil,
        alt: "",
        aspect_ratio: "3/1",
        height: nil,
        radius: :default,
        background: :neutral,
        align: :center,
        **system_arguments
      )
        super(**system_arguments)
        assign_src!(src)
        @alt = normalize_alt(alt)
        @aspect_ratio = normalize_aspect_ratio(aspect_ratio)
        @height = normalize_optional(height, HEIGHTS, :height)
        @radius = normalize_choice(radius, RADII, :radius, default: :default)
        @background = normalize_choice(background, BACKGROUNDS, :background, default: :neutral)
        @align = normalize_choice(align, ALIGNS, :align, default: :center)
      end

      def call
        content_tag(:div, **root_attributes) do
          safe_join([
            render_banner,
            (render_overlap if overlap?)
          ].compact)
        end
      end

      private

      def render_banner
        content_tag(:div, class: "fp-cover__banner") do
          tag.img(src: @src, alt: @alt, class: "fp-cover__image") if @src
        end
      end

      def render_overlap
        content_tag(:div, class: "fp-cover__dock") do
          content_tag(:div, overlap, class: "fp-cover__ring")
        end
      end

      def root_attributes
        caller_style = html_attributes[:style] || html_attributes["style"]
        attributes = merge_attributes(class: root_classes)
        attributes[:style] = combine_style(caller_style, banner_variables)
        attributes
      end

      def root_classes
        [
          "fp-cover",
          ("fp-cover--background-#{@background}" unless @background == :neutral),
          ("fp-cover--align-#{@align}" unless @align == :center),
          ("fp-cover--height-#{@height}" if @height)
        ].compact.join(" ")
      end

      def banner_variables
        aspect = @aspect_ratio.sub("/", " / ")
        "--fp-cover-radius: #{RADII.fetch(@radius)}; --fp-cover-aspect: #{aspect}"
      end

      def combine_style(caller_style, declaration)
        return declaration if caller_style.blank?

        "#{caller_style.to_s.sub(/;\s*\z/, "")}; #{declaration}"
      end

      def assign_src!(src)
        @src = nil
        return if src.nil?
        raise ArgumentError, "src must be a String" unless src.is_a?(String)
        return if src.strip.empty?

        sanitized = FlatPack::AttributeSanitizer.sanitize_url(src)
        if sanitized.blank?
          raise ArgumentError, "Unsafe URL detected. Only http, https, mailto, tel protocols and relative URLs are allowed."
        end

        @src = sanitized
      end

      def normalize_alt(alt)
        return "" if alt.nil?

        validate_text_option!(alt, name: :alt)
        alt
      end

      def normalize_aspect_ratio(value)
        ratio = (value.nil? ? "3/1" : value).to_s.strip.delete(" ")
        return ratio if ratio.match?(/\A\d+(?:\.\d+)?\/\d+(?:\.\d+)?\z/)

        raise ArgumentError, "aspect_ratio must look like \"16/9\""
      end

      def normalize_optional(value, allowed, name)
        return if value.nil?

        token = value.respond_to?(:to_sym) ? value.to_sym : value
        return token if allowed.include?(token)

        raise ArgumentError, "Invalid #{name}: #{value.inspect}. Must be one of: #{allowed.join(", ")}"
      end

      def normalize_choice(value, allowed, name, default:)
        return default if value.nil?

        token = value.respond_to?(:to_sym) ? value.to_sym : value
        list = allowed.respond_to?(:key?) ? allowed.keys : allowed
        return token if list.include?(token)

        raise ArgumentError, "Invalid #{name}: #{value.inspect}. Must be one of: #{list.join(", ")}"
      end
    end
  end
end
