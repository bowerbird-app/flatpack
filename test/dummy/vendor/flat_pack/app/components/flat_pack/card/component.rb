# frozen_string_literal: true

module FlatPack
  module Card
    class Component < FlatPack::BaseComponent
      VARIANTS = %i[default featured horizontal overlay].freeze
      BODY_ALIGNS = %i[start center end].freeze
      SCRIMS = %i[none edges top bottom].freeze
      FRAMES = %i[none sm md lg].freeze
      ASPECT_RATIO = /\A\d+(?:\.\d+)?\/\d+(?:\.\d+)?\z/

      renders_one :header_slot, FlatPack::Card::Header::Component
      renders_one :body_slot, FlatPack::Card::Body::Component
      renders_one :footer_slot, FlatPack::Card::Footer::Component
      renders_one :media_slot, FlatPack::Card::Media::Component
      renders_one :cover_slot, FlatPack::Cover::Component
      renders_one :badge_slot
      renders_one :title_slot, FlatPack::Card::Title::Component

      undef_method :with_header_slot, :with_header_slot_content
      undef_method :with_body_slot, :with_body_slot_content
      undef_method :with_footer_slot, :with_footer_slot_content
      undef_method :with_media_slot, :with_media_slot_content
      undef_method :with_cover_slot, :with_cover_slot_content
      undef_method :with_badge_slot, :with_badge_slot_content
      undef_method :with_title_slot, :with_title_slot_content

      def header(**args, &block)
        return header_slot if args.empty? && !block

        set_slot(:header_slot, nil, **header_slot_arguments(args), &block)
      end

      def body(**args, &block)
        return body_slot if args.empty? && !block

        set_slot(:body_slot, nil, **body_slot_arguments(args), &block)
      end

      def footer(**args, &block)
        return footer_slot if args.empty? && !block

        set_slot(:footer_slot, nil, **footer_slot_arguments(args), &block)
      end

      def media(**args, &block)
        return media_slot if args.empty? && !block

        set_slot(:media_slot, nil, **merge_slot_arguments(default_media_arguments, args), &block)
      end

      def cover(**args, &block)
        return cover_slot if args.empty? && !block

        set_slot(:cover_slot, nil, **args, &block)
      end

      def badge(**args, &block)
        return badge_slot if args.empty? && !block

        set_slot(:badge_slot, nil, **args, &block)
      end

      def title(**args, &block)
        return title_slot if args.empty? && !block

        @title_padding_top = args.delete(:padding_top)
        @title_padding_bottom = args.delete(:padding_bottom)
        EdgePadding.validate!(top: @title_padding_top, bottom: @title_padding_bottom)
        set_slot(:title_slot, nil, **args, &block)
      end

      # Custom predicate methods
      def header?
        header_slot?
      end

      def body?
        body_slot?
      end

      def footer?
        footer_slot?
      end

      def media?
        media_slot?
      end

      def cover?
        cover_slot?
      end

      def badge?
        badge_slot?
      end

      def title?
        title_slot?
      end

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "border" "border-[var(--card-border-color)]" "border-2" "border-0" "border-solid"
      # "border-[length:var(--card-border-width)]"
      # "shadow-[var(--shadow-sm)]" "shadow-[var(--shadow-md)]" "shadow-none" "shadow-[var(--card-shadow)]"
      SHADOWS = {
        none: "shadow-none",
        sm: "shadow-[var(--shadow-sm)]",
        md: "shadow-[var(--shadow-md)]"
      }.freeze

      BORDERS = {
        none: "border-0",
        default: "border border-[var(--card-border-color)]",
        strong: "border-2 border-[var(--card-border-color)]"
      }.freeze

      THEME_SHADOW = "shadow-[var(--card-shadow)]"
      THEME_BORDER = "border-solid border-[length:var(--card-border-width)] border-[var(--card-border-color)]"

      HOVERS = {
        none: "",
        subtle: "fp-card-hover-subtle",
        strong: "fp-card-hover-strong"
      }.freeze

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "p-[var(--card-padding-sm)]" "p-[var(--card-padding-md)]" "p-[var(--card-padding-lg)]"
      PADDINGS = {
        none: "",
        sm: "p-[var(--card-padding-sm)]",
        md: "p-[var(--card-padding-md)]",
        lg: "p-[var(--card-padding-lg)]"
      }.freeze

      INSETS = %i[sm md lg].freeze

      RADII = {
        default: nil,
        none: "0px",
        sm: "var(--radius-sm)",
        md: "var(--radius-md)",
        lg: "var(--radius-lg)",
        xl: "var(--radius-xl)",
        xxl: "var(--radius-xxl)",
        xxxl: "var(--radius-xxxl)"
      }.freeze

      def initialize(
        background: :default,
        shadow: nil,
        border: nil,
        hover: :none,
        clickable: false,
        href: nil,
        padding: :md,
        inset: nil,
        radius: :default,
        variant: :default,
        body_align: :start,
        aspect_ratio: nil,
        scrim: nil,
        frame: nil,
        **system_arguments
      )
        reject_removed_theme!(system_arguments)
        super(**system_arguments)
        @background = background.to_sym
        @shadow = shadow&.to_sym
        @border = border&.to_sym
        @hover = (hover || :none).to_sym
        @clickable = clickable
        @padding = padding.to_sym
        @inset = inset&.to_sym
        @radius = radius.to_sym
        @variant = normalize_variant(variant)
        @body_align = normalize_body_align(body_align)
        @aspect_ratio = normalize_aspect_ratio(aspect_ratio)
        @scrim = normalize_scrim(scrim)
        @frame = normalize_frame(frame)
        @title_padding_top = nil
        @title_padding_bottom = nil

        # Sanitize URL for security and validate
        if href
          @href = FlatPack::AttributeSanitizer.sanitize_url(href)
          validate_href!(href)
        else
          @href = nil
        end

        validate_background!
        validate_shadow!
        validate_border!
        validate_hover!
        validate_padding!
        validate_inset!
        validate_radius!
        validate_variant!
        validate_body_align!
        validate_scrim!
        validate_frame!
      end

      def call
        if @clickable && @href
          link_to @href, **container_attributes do
            render_card_content
          end
        else
          content_tag(:div, **container_attributes) do
            render_card_content
          end
        end
      end

      private

      def render_card_content
        return render_split_content if split?
        return render_overlay_content if overlay?

        safe_join([
          (cover if cover?),
          (media if media?),
          (header if header?),
          (wrap_part("badge", badge, pad: true) if badge?),
          (wrap_part("title", title, pad: true) if title?),
          (body if body?),
          (footer if footer?),
          (content unless slot_based_content?)
        ].compact)
      end

      def render_split_content
        copy = split_copy
        parts = [
          (split_media if media?),
          copy
        ].compact

        return content if parts.empty? && !cover?

        grid = if parts.empty?
          nil
        else
          content_tag(:div, safe_join(parts), class: split_class("grid"))
        end
        return grid unless cover?

        safe_join([cover, grid].compact)
      end

      def split_media
        content_tag(:div, media, class: split_class("media"), data: {fp_card_part: "media"})
      end

      def split_copy
        inner = safe_join([
          (wrap_part("header", header) if header?),
          split_main,
          (wrap_part("footer", footer) if footer?),
          (content unless split_slot_content?)
        ].compact)
        return if inner.blank?

        content_tag(:div, inner, class: split_class("copy"), data: {fp_card_part: "copy"})
      end

      def split_main
        cluster = safe_join([
          split_identity,
          (wrap_part("body", body) if body?)
        ].compact)
        return if cluster.blank?

        content_tag(:div, cluster, class: split_class("main"), data: {fp_card_part: "main"})
      end

      def split_identity
        identity = safe_join([
          (wrap_part("badge", badge) if badge?),
          (wrap_part("title", title) if title?)
        ].compact)
        return if identity.blank?

        content_tag(:div, identity, class: split_class("identity"), data: {fp_card_part: "identity"})
      end

      def split_class(part)
        "fp-card__#{@variant}-#{part}"
      end

      def wrap_part(name, node, pad: false)
        content_tag(
          :div,
          node,
          class: part_wrapper_class(name, pad: pad),
          data: {fp_card_part: name}
        )
      end

      def part_wrapper_class(name, pad:)
        base = stacked_slot_padding_classes if pad
        return base unless name == "title"
        return base if @title_padding_top.nil? && @title_padding_bottom.nil?

        EdgePadding.sides(
          padding: pad ? @padding : :none,
          top: @title_padding_top,
          bottom: @title_padding_bottom
        )
      end

      def stacked_slot_padding_classes
        padding_classes.presence
      end

      def render_overlay_content
        safe_join([
          (cover if cover?),
          content_tag(:div, (media if media?), class: "fp-card__overlay-media", data: {fp_card_part: "media"}),
          content_tag(
            :div,
            overlay_stack,
            class: "fp-card__overlay-content fp-on-media",
            data: {fp_card_part: "content"}
          )
        ].compact)
      end

      def overlay_stack
        safe_join([
          (wrap_part("header", header) if header?),
          (wrap_part("badge", badge, pad: true) if badge?),
          (wrap_part("title", title, pad: true) if title?),
          (wrap_part("body", body) if body?),
          (wrap_part("footer", footer) if footer?),
          (content unless slot_based_content?)
        ].compact)
      end

      def featured?
        @variant == :featured
      end

      def horizontal?
        @variant == :horizontal
      end

      def split?
        featured? || horizontal?
      end

      def overlay?
        @variant == :overlay
      end

      def split_slot_content?
        cover? || media? || header? || badge? || title? || body? || footer?
      end

      def container_attributes
        attributes = merge_attributes(
          class: card_classes,
          data: card_data
        )

        attributes.delete("style")
        style = joined_style
        attributes[:style] = style if style.present?
        attributes
      end

      def card_classes
        classes(
          "fp-card",
          ("fp-card--featured" if featured?),
          ("fp-card--horizontal" if horizontal?),
          ("fp-card--overlay" if overlay?),
          (body_align_modifier_class unless body_align_start?),
          "rounded-[var(--card-radius)]",
          overflow_class,
          ("flex" unless split?),
          ("flex-col" unless split?),
          "text-[var(--surface-content-color)]",
          background_classes,
          shadow_classes,
          border_classes,
          hover_classes,
          container_padding_classes
        )
      end

      def caller_style
        html_attributes[:style] || html_attributes["style"]
      end

      def joined_style
        declarations = [radius_declaration, aspect_declaration, frame_border_declaration].compact
        return caller_style if declarations.empty?

        base = caller_style.to_s.sub(/;\s*\z/, "").strip
        [base.presence, *declarations].compact.join("; ")
      end

      def radius_declaration
        length = RADII.fetch(@radius)
        return if length.nil?

        "--card-radius: #{length}"
      end

      def aspect_declaration
        return unless overlay? && @aspect_ratio

        "--fp-card-aspect: #{@aspect_ratio.sub("/", " / ")}"
      end

      def frame_border_declaration
        return unless overlay? && @frame != :none && !@border.nil?

        width = {none: "0px", default: "1px", strong: "2px"}.fetch(@border)
        "--card-border-width: #{width}"
      end

      def overflow_class
        (media? || overlay?) ? "overflow-hidden" : "overflow-visible"
      end

      def container_padding_classes
        return nil if slot_based_content?

        padding_classes
      end

      def slot_based_content?
        cover? || media? || header? || badge? || title? || body? || footer?
      end

      def default_media_arguments
        return {padding: :none, aspect_ratio: "1/1", cover: true, class: "fp-card__cover"} if split?
        return {padding: :none, cover: true} if overlay?

        {padding: @padding}
      end

      def header_slot_arguments(args)
        merge_slot_arguments({padding: @padding}.merge(chrome_arguments), args)
      end

      def footer_slot_arguments(args)
        merge_slot_arguments({padding: @padding}.merge(chrome_arguments), args)
      end

      def body_slot_arguments(args)
        return args unless split?

        {padding: :none}.merge(args)
      end

      def chrome_arguments
        return {padding: :none, divider: false} if split?
        return {divider: false} if overlay?

        {}
      end

      def merge_slot_arguments(defaults, args)
        extras = args.dup
        extra_class = extras.delete(:class)
        extra_data = extras.delete(:data)
        merged = defaults.merge(extras)
        merged[:class] = class_names(defaults[:class], extra_class)
        merged[:data] = (defaults[:data] || {}).merge(extra_data || {}) if defaults[:data] || extra_data
        merged
      end

      def background_classes
        Background.classes_for(@background)
      end

      def shadow_classes
        return THEME_SHADOW if @shadow.nil?

        SHADOWS.fetch(@shadow)
      end

      def border_classes
        return THEME_BORDER if @border.nil?

        BORDERS.fetch(@border)
      end

      def padding_classes
        PADDINGS.fetch(@padding)
      end

      def hover_classes
        HOVERS.fetch(@hover)
      end

      def validate_background!
        return if Background::CLASSES.key?(@background)

        raise ArgumentError, "Invalid background: #{@background}. Must be one of: #{Background::NAMES.join(", ")}"
      end

      def validate_shadow!
        return if @shadow.nil? || SHADOWS.key?(@shadow)

        raise ArgumentError, "Invalid shadow: #{@shadow}. Must be one of: #{SHADOWS.keys.join(", ")}"
      end

      def validate_border!
        return if @border.nil? || BORDERS.key?(@border)

        raise ArgumentError, "Invalid border: #{@border}. Must be one of: #{BORDERS.keys.join(", ")}"
      end

      def card_data
        data = {background: @background.to_s, fp_card_padding: @padding.to_s}
        data[:fp_card_inset] = @inset.to_s if @inset
        data[:fp_card_variant] = @variant.to_s if split? || overlay?
        data[:fp_card_scrim] = @scrim.to_s if overlay?
        data[:fp_card_frame] = @frame.to_s if overlay? && @frame != :none
        data
      end

      def validate_padding!
        return if PADDINGS.key?(@padding)
        raise ArgumentError, "Invalid padding: #{@padding}. Must be one of: #{PADDINGS.keys.join(", ")}"
      end

      def validate_inset!
        return if @inset.nil? || INSETS.include?(@inset)

        raise ArgumentError, "Invalid inset: #{@inset}. Must be one of: #{INSETS.join(", ")}"
      end

      def validate_radius!
        return if RADII.key?(@radius)

        raise ArgumentError, "Invalid radius: #{@radius}. Must be one of: #{RADII.keys.join(", ")}"
      end

      def validate_hover!
        return if HOVERS.key?(@hover)

        raise ArgumentError, "Invalid hover: #{@hover}. Must be one of: #{HOVERS.keys.join(", ")}"
      end

      def normalize_variant(variant)
        return :default if variant.nil?
        return variant.to_sym if variant.respond_to?(:to_sym)

        variant
      end

      def validate_variant!
        return if VARIANTS.include?(@variant)

        raise ArgumentError, "Invalid variant: #{@variant.inspect}. Must be one of: #{VARIANTS.join(", ")}"
      end

      def normalize_aspect_ratio(value)
        return if value.nil?

        ratio = value.to_s.strip.delete(" ")
        return ratio if ratio.match?(ASPECT_RATIO)

        raise ArgumentError, "aspect_ratio must look like \"16/9\""
      end

      def normalize_scrim(scrim)
        return default_scrim if scrim.nil?
        return scrim.to_sym if scrim.respond_to?(:to_sym)

        scrim
      end

      def default_scrim
        overlay? ? :edges : :none
      end

      def validate_scrim!
        return if SCRIMS.include?(@scrim)

        raise ArgumentError, "Invalid scrim: #{@scrim.inspect}. Must be one of: #{SCRIMS.join(", ")}"
      end

      def normalize_frame(frame)
        return :none if frame.nil?
        return frame.to_sym if frame.respond_to?(:to_sym)

        frame
      end

      def validate_frame!
        return if FRAMES.include?(@frame)

        raise ArgumentError, "Invalid frame: #{@frame.inspect}. Must be one of: #{FRAMES.join(", ")}"
      end

      def normalize_body_align(body_align)
        return :start if body_align.nil?
        return body_align.to_sym if body_align.respond_to?(:to_sym)

        body_align
      end

      def validate_body_align!
        return if BODY_ALIGNS.include?(@body_align)

        raise ArgumentError, "Invalid body_align: #{@body_align.inspect}. Must be one of: #{BODY_ALIGNS.join(", ")}"
      end

      def body_align_start?
        @body_align == :start
      end

      def body_align_modifier_class
        "fp-card--body-#{@body_align}"
      end

      def reject_removed_theme!(system_arguments)
        %i[style theme tone].each do |removed|
          next unless system_arguments.key?(removed)

          raise ArgumentError, "unknown keyword: :#{removed}"
        end
      end

      def validate_href!(original_href)
        # Check if the original href was provided but sanitization failed
        return if @href.present?

        # Use a generic error message to avoid leaking sensitive information in logs
        raise ArgumentError, "Unsafe URL detected. Only http, https, mailto, tel protocols and relative URLs are allowed."
      end
    end
  end
end
