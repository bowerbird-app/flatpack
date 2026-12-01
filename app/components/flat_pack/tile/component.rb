# frozen_string_literal: true

module FlatPack
  module Tile
    class Component < FlatPack::BaseComponent
      UNSUPPORTED = %i[help_text error width height].freeze

      def initialize(
        label:,
        src: nil,
        alt: nil,
        icon: "document",
        caption: false,
        name: nil,
        value: "1",
        checked: false,
        href: nil,
        id: nil,
        **system_arguments
      )
        reject_unsupported!(system_arguments)
        super(**system_arguments)
        @label = label
        @alt = alt
        @icon = icon.presence&.to_s || "document"
        @caption = caption
        @name = name
        @value = value.nil? ? "1" : value.to_s
        @checked = checked
        @id = id
        @src = sanitize_src!(src)
        @href = sanitize_href!(href)

        validate_label!
        validate_alt!
        validate_caption!
        validate_checked!
        validate_name!
        validate_id!
        validate_mode!
        @id = @id.presence&.to_s
      end

      def call
        content_tag(root_tag, **root_attributes) do
          safe_join([
            render_input,
            render_frame,
            render_check,
            render_caption,
            render_hidden_name
          ].compact)
        end
      end

      private

      def selection?
        @name.present?
      end

      def link?
        @href.present?
      end

      def image?
        @src.present?
      end

      def root_tag
        return :label if selection?
        return :a if link?

        :div
      end

      def root_attributes
        extra = {class: "fp-tile"}
        extra[:id] = @id if @id.present? && !selection?
        extra[:href] = @href if link?
        merge_attributes(**extra)
      end

      def render_input
        return unless selection?

        tag.input(
          type: "checkbox",
          class: "fp-tile__input",
          name: @name,
          value: @value,
          id: input_id,
          checked: @checked
        )
      end

      def render_frame
        content_tag(:span, class: "fp-tile__frame") do
          image? ? render_image : render_icon
        end
      end

      def render_image
        tag.img(
          src: @src,
          alt: image_alt,
          class: "fp-tile__image",
          loading: "lazy",
          decoding: "async",
          draggable: "false"
        )
      end

      # A visible caption is the accessible name. The image stays decorative
      # so the checkbox or link is not named twice.
      def image_alt
        return "" if @caption
        return @label if @alt.nil?

        @alt
      end

      def render_icon
        content_tag(:span, class: "fp-tile__icon") do
          render FlatPack::Shared::IconComponent.new(name: @icon)
        end
      end

      def render_check
        return unless selection?

        content_tag(:span, class: "fp-tile__check", aria: {hidden: "true"}) do
          content_tag(
            :svg,
            tag.path(d: "m5 13 4 4 10-10"),
            xmlns: "http://www.w3.org/2000/svg",
            viewBox: "0 0 24 24",
            fill: "none",
            stroke: "currentColor",
            "stroke-width": "3",
            "stroke-linecap": "round",
            "stroke-linejoin": "round",
            aria: {hidden: "true"}
          )
        end
      end

      def render_caption
        return unless @caption

        content_tag(:span, @label, class: "fp-tile__caption")
      end

      def render_hidden_name
        return if @caption
        return if image? && image_alt.present?

        content_tag(:span, @label, class: "fp-tile__name")
      end

      def input_id
        @input_id ||= @id.presence || "tile_#{SecureRandom.hex(4)}"
      end

      def sanitize_src!(src)
        return if src.nil? || src.to_s.strip.empty?

        sanitized = FlatPack::AttributeSanitizer.sanitize_url(src)
        return sanitized if sanitized.present?

        raise ArgumentError, "Invalid src: #{src.inspect}. Must be an http(s) or relative URL."
      end

      def sanitize_href!(href)
        return if href.nil? || href.to_s.strip.empty?

        FlatPack::AttributeSanitizer.validate_href!(href)
      end

      def reject_unsupported!(arguments)
        found = UNSUPPORTED.select { |key| arguments.key?(key) }
        return if found.empty?

        raise ArgumentError, "Tile does not take #{found.join(", ")}"
      end

      def validate_label!
        return if @label.is_a?(String) && !value_html_safe?(@label) && @label.strip.present?

        raise ArgumentError, "label is required"
      end

      def validate_alt!
        return if @alt.nil? || (@alt.is_a?(String) && !value_html_safe?(@alt))

        raise ArgumentError, "alt must be a String"
      end

      def validate_caption!
        return if @caption == true || @caption == false

        raise ArgumentError, "caption must be true or false"
      end

      def validate_checked!
        return if @checked == true || @checked == false

        raise ArgumentError, "checked must be true or false"
      end

      def validate_name!
        return if @name.nil?
        return if @name.is_a?(String) && !value_html_safe?(@name) && @name.strip.present?

        raise ArgumentError, "name must be a String"
      end

      def validate_id!
        return if @id.nil? || @id.is_a?(String)

        raise ArgumentError, "id must be a String"
      end

      def validate_mode!
        return unless selection? && link?

        raise ArgumentError, "name and href are mutually exclusive"
      end
    end
  end
end
