# frozen_string_literal: true

module FlatPack
  module Media
    class Component < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "group/media" "w-full" "block" "h-auto" "max-w-full" "object-cover"
      # The frame fill, hairline, and radius live in kit CSS (.fp-media__frame), not these utilities.
      # "opacity-0" "opacity-100" "group-hover/media:opacity-100" "focus-within:opacity-100"
      # "transition-opacity" "duration-[var(--duration-fast)]" "ease-[var(--easing-standard)]"
      # "motion-reduce:transition-none"

      FRAME_RADIUS = {
        nil => nil,
        :none => "fp-media-radius-none",
        :xs => "fp-media-radius-xs",
        :sm => "fp-media-radius-sm",
        :md => "fp-media-radius-md",
        :lg => "fp-media-radius-lg",
        :xl => "fp-media-radius-xl",
        :card_inner => "fp-card-inner-radius"
      }.freeze

      # Slot carrier. Placement and inset are applied by FlatPack::Overlay::Item.
      class Item < ViewComponent::Base
        attr_reader :placement, :inset, :system_arguments

        def initialize(placement: :top_left, inset: :md, **system_arguments)
          @placement = placement
          @inset = inset
          @system_arguments = system_arguments
        end

        def call
          content
        end
      end

      renders_many :items, Item

      def initialize(
        src:,
        alt:,
        width:,
        height:,
        radius: nil,
        cover: false,
        priority: false,
        srcset: nil,
        sizes: nil,
        **system_arguments
      )
        if system_arguments.key?(:href) || system_arguments.key?(:caption)
          raise ArgumentError, "Media does not take href or caption. Wrap a link in the host and put the filename beside the image."
        end

        super(**system_arguments)
        @src = FlatPack::AttributeSanitizer.sanitize_url(src)
        @alt = alt
        @width = positive_integer!(width, :width)
        @height = positive_integer!(height, :height)

        @radius = radius&.to_sym
        @cover = cover
        @priority = priority
        @srcset = optional_srcset!(srcset)
        @sizes = optional_html_string!(sizes, :sizes)

        validate_cover!
        validate_priority!
        validate_src!(src)
        validate_alt!
        validate_radius!
      end

      def call
        render(FlatPack::Overlay::Component.new(**overlay_arguments)) do |overlay|
          overlay.with_media { media_frame }
          forward_items(overlay)
        end
      end

      private

      def overlay_arguments
        attributes = merge_attributes(class: "w-full")
        attributes[:class] = "#{attributes[:class]} group/media"
        attributes
      end

      def forward_items(overlay)
        items.each do |item|
          overlay.with_item(placement: item.placement, inset: item.inset, **item.system_arguments) do
            item.to_s
          end
        end
      end

      def media_frame
        tag.div(class: frame_classes) { image_tag_html }
      end

      def frame_classes
        ["fp-media__frame", FRAME_RADIUS.fetch(@radius)].compact.join(" ")
      end

      def image_tag_html
        attributes = {
          src: @src,
          alt: @alt,
          width: @width,
          height: @height,
          loading: (@priority ? "eager" : "lazy"),
          decoding: "async",
          class: image_classes,
          style: "aspect-ratio: #{@width} / #{@height}"
        }
        attributes[:fetchpriority] = "high" if @priority
        attributes[:srcset] = @srcset if @srcset
        attributes[:sizes] = @sizes if @sizes

        tag.img(**attributes)
      end

      def image_classes
        [
          "fp-media__image",
          "block",
          ("h-auto" unless @cover),
          "w-full",
          "max-w-full",
          "object-cover"
        ].compact.join(" ")
      end

      def validate_cover!
        return if @cover == true || @cover == false

        raise ArgumentError, "Invalid cover: #{@cover.inspect}. Must be true or false."
      end

      def validate_priority!
        return if @priority == true || @priority == false

        raise ArgumentError, "Invalid priority: #{@priority.inspect}. Must be true or false."
      end

      def optional_srcset!(srcset)
        return nil if srcset.nil?
        raise ArgumentError, "srcset must be a String" unless srcset.is_a?(String)
        return nil if srcset.strip.empty?

        sanitized = FlatPack::AttributeSanitizer.sanitize_srcset(srcset)
        return sanitized if sanitized

        raise ArgumentError, "Invalid srcset: #{srcset.inspect}. Each candidate must be an http(s) or relative URL."
      end

      def optional_html_string!(value, name)
        return nil if value.nil?
        raise ArgumentError, "#{name} must be a String" unless value.is_a?(String)

        stripped = value.strip
        stripped.empty? ? nil : stripped
      end

      def validate_radius!
        return if FRAME_RADIUS.key?(@radius)

        raise ArgumentError, "Invalid radius: #{@radius.inspect}. Must be #{FRAME_RADIUS.keys.map(&:inspect).join(", ")}"
      end

      def validate_src!(original)
        return if @src.present?

        raise ArgumentError, "Invalid src: #{original.inspect}. Must be an http(s) or relative URL."
      end

      def validate_alt!
        return if @alt.is_a?(String)

        raise ArgumentError, "alt must be a String"
      end

      def positive_integer!(value, name)
        integer = case value
        when Integer
          value
        when String
          Integer(value, 10)
        else
          raise ArgumentError, "#{name} must be a positive integer"
        end

        raise ArgumentError, "#{name} must be a positive integer" unless integer.positive?

        integer
      rescue ArgumentError
        raise ArgumentError, "#{name} must be a positive integer"
      end
    end
  end
end
