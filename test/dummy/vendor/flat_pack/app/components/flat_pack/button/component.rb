# frozen_string_literal: true

module FlatPack
  module Button
    class Component < FlatPack::BaseComponent
      SCHEMES = StyleRegistry::BUILT_IN.transform_values { |config| config.fetch(:press) }.freeze

      SIZES = {
        sm: "px-[var(--control-padding-x-sm)] py-[var(--control-padding-y-sm)] fp-control-size-sm",
        md: "px-[var(--control-padding-x-md)] py-[var(--control-padding-y-md)] fp-control-size-md",
        lg: "px-[var(--control-padding-x-lg)] py-[var(--control-padding-y-lg)] fp-control-size-lg"
      }.freeze

      ICON_ONLY_SIZES = {
        sm: "p-[var(--button-icon-only-padding-sm)]",
        md: "p-[var(--button-icon-only-padding-md)]",
        lg: "p-[var(--button-icon-only-padding-lg)]",
        xs: "p-[var(--button-icon-only-padding-xs)]"
      }.freeze

      # :xs is icon-only. It stays out of SIZES so SegmentedButtons, Tabs, and Button::Pill do not inherit it.
      PUBLIC_SIZES = (SIZES.keys + [:xs]).freeze

      ROUND_RADIUS_CLASS = "rounded-[var(--button-round-border-radius)]"

      ROUND_ICON_ONLY_SIZES = {
        sm: "h-[var(--button-round-size-sm)] w-[var(--button-round-size-sm)] shrink-0",
        md: "h-[var(--button-round-size-md)] w-[var(--button-round-size-md)] shrink-0",
        lg: "h-[var(--button-round-size-lg)] w-[var(--button-round-size-lg)] shrink-0",
        xs: "h-[var(--button-round-size-xs)] w-[var(--button-round-size-xs)] shrink-0"
      }.freeze

      ICON_ONLY_HIT_CLASSES = {
        sm: "fp-hit-target",
        md: "fp-hit-target",
        lg: "fp-hit-target",
        xs: "fp-hit-slop"
      }.freeze

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "max-md:p-[var(--button-icon-only-padding-sm)]" "max-md:p-[var(--button-icon-only-padding-md)]"
      # "max-md:p-[var(--button-icon-only-padding-lg)]"
      # "max-md:h-[var(--button-round-size-sm)]" "max-md:w-[var(--button-round-size-sm)]" "max-md:shrink-0"
      # "max-md:h-[var(--button-round-size-md)]" "max-md:w-[var(--button-round-size-md)]"
      # "max-md:h-[var(--button-round-size-lg)]" "max-md:w-[var(--button-round-size-lg)]"
      # "max-md:min-h-[var(--hit-target-min)]" "max-md:min-w-[var(--hit-target-min)]"
      # "md:px-[var(--control-padding-x-sm)]" "md:py-[var(--control-padding-y-sm)]" "md:fp-control-size-sm"
      # "md:px-[var(--control-padding-x-md)]" "md:py-[var(--control-padding-y-md)]" "md:fp-control-size-md"
      # "md:px-[var(--control-padding-x-lg)]" "md:py-[var(--control-padding-y-lg)]" "md:fp-control-size-lg"
      # "max-md:sr-only" "max-md:hidden" "max-md:absolute" "max-md:inset-0" "max-md:overflow-hidden"
      # "md:h-6" "md:w-6" "md:h-8" "md:w-8" "md:h-10" "md:w-10"
      # "h-6" "w-6" "h-8" "w-8" "h-10" "w-10" "absolute" "inset-0" "overflow-hidden" "relative"
      RESPONSIVE_ICON_ONLY_SIZES = {
        sm: "max-md:p-[var(--button-icon-only-padding-sm)]",
        md: "max-md:p-[var(--button-icon-only-padding-md)]",
        lg: "max-md:p-[var(--button-icon-only-padding-lg)]"
      }.freeze

      RESPONSIVE_ROUND_ICON_ONLY_SIZES = {
        sm: "max-md:h-[var(--button-round-size-sm)] max-md:w-[var(--button-round-size-sm)] max-md:shrink-0",
        md: "max-md:h-[var(--button-round-size-md)] max-md:w-[var(--button-round-size-md)] max-md:shrink-0",
        lg: "max-md:h-[var(--button-round-size-lg)] max-md:w-[var(--button-round-size-lg)] max-md:shrink-0"
      }.freeze

      # Same floor as fp-hit-target. A max-md: prefix on that component class is not a Tailwind utility.
      RESPONSIVE_ICON_ONLY_HIT_CLASSES = {
        sm: "max-md:min-h-[var(--hit-target-min)] max-md:min-w-[var(--hit-target-min)]",
        md: "max-md:min-h-[var(--hit-target-min)] max-md:min-w-[var(--hit-target-min)]",
        lg: "max-md:min-h-[var(--hit-target-min)] max-md:min-w-[var(--hit-target-min)]"
      }.freeze

      RESPONSIVE_SIZES = {
        sm: "md:px-[var(--control-padding-x-sm)] md:py-[var(--control-padding-y-sm)] md:fp-control-size-sm",
        md: "md:px-[var(--control-padding-x-md)] md:py-[var(--control-padding-y-md)] md:fp-control-size-md",
        lg: "md:px-[var(--control-padding-x-lg)] md:py-[var(--control-padding-y-lg)] md:fp-control-size-lg"
      }.freeze

      # Same boxes as Avatar xs / sm / md. Two letters need that room; the icon
      # sizes (16 / 20 / 24) clip a wide pair such as MW.
      LEADING_SIZES = {
        sm: "h-6 w-6",
        md: "h-8 w-8",
        lg: "h-10 w-10",
        xs: "h-6 w-6"
      }.freeze

      RESPONSIVE_LEADING_SIZES = {
        sm: "max-md:absolute max-md:inset-0 md:h-6 md:w-6",
        md: "max-md:absolute max-md:inset-0 md:h-8 md:w-8",
        lg: "max-md:absolute max-md:inset-0 md:h-10 md:w-10"
      }.freeze

      LEADING_FILL = "absolute inset-0"
      LABEL_BELOW_MD = "max-md:sr-only"
      TRAILING_BELOW_MD = "max-md:hidden"

      XS_REQUIRES_ICON_ONLY = "size: :xs is only for icon-only buttons. Pass icon_only: true."
      ICON_ONLY_BELOW_MD_NEEDS_TEXT = "icon_only: :below_md needs text:. The label is the accessible name."
      LEADING_OR_ICON = "Pass icon: or a leading slot, not both. The leading slot replaces the icon."
      BELOW_MD_NEEDS_MARK = "icon_only: :below_md needs an icon or a leading slot."

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "inline-flex" "gap-2" "items-center" "items-start" "justify-center" "justify-start"
      # "min-w-0" "max-w-full" "flex-1" "text-center" "text-start" "truncate" "line-clamp-2"
      # "shrink-0" "self-start"
      ALIGNS = {
        center: "justify-center",
        start: "justify-start"
      }.freeze

      LABEL_ALIGNS = {
        center: "min-w-0 max-w-full text-center",
        start: "min-w-0 flex-1 text-start"
      }.freeze

      LINES = {
        1 => "truncate",
        2 => "line-clamp-2"
      }.freeze

      TRAILING_CLASSES = {
        1 => "shrink-0",
        2 => "shrink-0 self-start"
      }.freeze

      # Omit cross_align and a two-line row stays top-aligned. :center centres
      # the icon, the label, and the trailing slot. The label can still wrap.
      CROSS_ALIGNS = {
        center: "items-center"
      }.freeze

      ICON_VARIANTS = IconOptions::VARIANTS
      ICON_STYLES = IconOptions::STYLES

      include FlatPack::Button::FormSubmit

      renders_one :leading
      renders_one :trailing

      def initialize(
        text: nil,
        style: :default,
        size: :md,
        round: false,
        href: nil,
        url: nil,
        method: nil,
        params: nil,
        turbo: true,
        target: nil,
        icon: nil,
        icon_variant: nil,
        icon_style: nil,
        icon_only: false,
        loading: false,
        disabled: false,
        type: "button",
        align: :center,
        lines: 1,
        cross_align: nil,
        current: false,
        title: nil,
        badge: nil,
        badge_label: nil,
        badge_style: nil,
        **system_arguments
      )
        super(**system_arguments)
        @text = text
        @style = style.to_sym
        @size = size.to_sym
        @round = round
        @method = method
        @params = params
        @turbo = turbo
        @target = target
        @icon = icon
        @icon_variant = IconOptions.normalize_variant!(icon_variant)
        @icon_style = IconOptions.normalize_style!(icon_style)
        @icon_only = self.class.normalize_icon_only!(icon_only)
        @loading = loading
        @disabled = disabled ? true : false
        @type = type
        @align = align.to_sym
        @lines = lines
        @cross_align = cross_align&.to_sym
        @current = current
        @title = title

        if href && url
          raise ArgumentError, "Pass href: or url:, not both. href: navigates. url: submits a form."
        end

        # Sanitize URL for security and validate
        if href
          @href = FlatPack::AttributeSanitizer.sanitize_url(href)
          validate_href!(href)
          @url = nil
        elsif url
          @url = FlatPack::AttributeSanitizer.sanitize_url(url)
          validate_url!(url)
          @href = nil
          @method = normalize_form_method(@method)
          @type = "submit"
        else
          @href = nil
          @url = nil
        end

        validate_turbo!
        validate_params!
        validate_style!
        validate_size!
        validate_round!
        validate_content!
        validate_align!
        validate_lines!
        validate_cross_align!
        validate_current!
        validate_title!
        @badge_text, @badge_label, @badge_style = self.class.normalize_badge!(
          badge: badge,
          badge_label: badge_label,
          badge_style: badge_style
        )
      end

      def self.normalize_badge!(badge:, badge_label:, badge_style:)
        if badge.nil?
          raise ArgumentError, "badge_label: needs badge:" unless badge_label.nil?
          raise ArgumentError, "badge_style: needs badge:" unless badge_style.nil?

          return [nil, nil, nil]
        end

        text = case badge
        when Integer
          badge.to_s
        when String
          raise ArgumentError, "badge must be a count or short text" if markup_string?(badge)
          badge
        else
          raise ArgumentError, "badge must be a count or short text"
        end
        raise ArgumentError, "badge must be a count or short text" if text.blank?

        if badge_label
          raise ArgumentError, "badge_label must be a String" unless badge_label.is_a?(String) && !markup_string?(badge_label)
          raise ArgumentError, "badge_label must be present" if badge_label.blank?
        end

        style_name = badge_style.nil? ? :default : badge_style
        style_name = style_name.to_sym if style_name.respond_to?(:to_sym)
        unless Badge::Component::VARIANTS.key?(style_name)
          raise ArgumentError, "Invalid style: #{style_name}. Must be one of: #{Badge::Component::VARIANTS.keys.join(", ")}"
        end

        [text, badge_label, style_name]
      end

      def self.markup_string?(value)
        value.respond_to?(:html_safe?) && value.html_safe?
      end

      def call
        validate_slots!

        if @url
          render_form { render_button }
        elsif @href
          render_link
        else
          render_button
        end
      end

      # Plain row for a collapsing button group. Label, href, and the leading
      # mark stay. The leading slot replaces icon when present. Danger is red
      # text. The wide control keeps id, class, and button chrome.
      def menu_row
        validate_slots!

        row = if @href
          link_to(@href, **menu_row_attributes(link: true)) { menu_row_content }
        else
          button_tag(**menu_row_attributes(link: false)) { menu_row_content }
        end
        return row unless @url

        render_form { row }
      end

      def self.painted_icon_size(size)
        (size.to_sym == :xs) ? :sm : size
      end

      def self.icon_only_classes_for(size, round:)
        [
          ICON_ONLY_SIZES.fetch(size),
          (ROUND_ICON_ONLY_SIZES.fetch(size) if round),
          ICON_ONLY_HIT_CLASSES.fetch(size)
        ].compact.join(" ")
      end

      def self.normalize_icon_only!(icon_only)
        return false if icon_only.nil? || icon_only == false
        return true if icon_only == true
        return :below_md if icon_only.respond_to?(:to_sym) && icon_only.to_sym == :below_md

        raise ArgumentError, "Invalid icon_only: #{icon_only.inspect}. Must be true, false, or :below_md."
      end

      def self.validate_size!(size, icon_only:)
        if size == :xs && icon_only != true
          raise ArgumentError, XS_REQUIRES_ICON_ONLY
        end

        return if SIZES.key?(size) || ICON_ONLY_SIZES.key?(size)

        raise ArgumentError, "Invalid size: #{size}. Must be one of: #{SIZES.keys.join(", ")}"
      end

      def self.responsive_icon_only_classes_for(size, round:)
        [
          RESPONSIVE_ICON_ONLY_SIZES.fetch(size),
          (RESPONSIVE_ROUND_ICON_ONLY_SIZES.fetch(size) if round),
          RESPONSIVE_ICON_ONLY_HIT_CLASSES.fetch(size)
        ].compact.join(" ")
      end

      private

      def render_link
        link_to @href, **link_attributes do
          button_content
        end
      end

      def render_button
        button_tag(**button_attributes) do
          button_content
        end
      end

      def render_form
        render_submit_form(url: @url, method: @method, params: @params, turbo: @turbo) { yield }
      end

      def menu_row_content
        content = []

        if @loading
          content << render(FlatPack::Spinner::Component.new(size: icon_size, label: nil))
        elsif leading?
          content << render_menu_row_leading
        elsif @icon
          content << render_leading_icon
        end

        label = menu_row_label
        if label.present?
          label_options = {}
          label_options[:class] = "min-w-0 truncate" if @badge_text && !@loading
          content << content_tag(:span, label, **label_options)
        end
        content.concat(count_nodes(menu: true))
        safe_join(content)
      end

      def menu_row_label
        return fp_t("button.loading") if @loading

        @text.presence || explicit_aria_label
      end

      def menu_row_attributes(link:)
        attrs = html_attributes.except(:id, "id")
        attrs[:class] = "fp-menu-row"
        attrs[:title] = @title if @title.present?
        data = menu_row_data
        attrs[:data] = data if data.present?
        aria = menu_row_aria(link)
        attrs[:aria] = aria if aria.present?

        if link
          attrs[:method] = @method if @method
          attrs[:target] = @target if @target
          attrs[:rel] = "noopener noreferrer" if @target == "_blank"
        else
          attrs[:type] = @type
          attrs[:disabled] = true if inactive?
        end

        attrs
      end

      def menu_row_data
        data = data_attributes.dup
        data.delete(:fp_style)
        data.delete("fp_style")
        data[:fp_style] = "danger" if @style.to_sym == :danger
        data.presence
      end

      def menu_row_aria(link)
        aria = aria_attributes.dup
        label_key = if aria.key?(:label)
          :label
        elsif aria.key?("label")
          "label"
        end
        if label_key && @badge_text && !@loading
          aria[label_key] = "#{aria[label_key]}, #{badge_announcement}"
        end
        aria[:current] = "page" if link && @current
        aria[:busy] = "true" if @loading
        aria.presence
      end

      def button_content
        content = []

        if @loading
          content << render(FlatPack::Spinner::Component.new(size: icon_size, label: nil))
          content << content_tag(:span, fp_t("button.loading"), class: label_classes) unless icon_only_fixed?
        else
          content << render_leading_mark
          content << content_tag(:span, @text, class: label_classes) if @text && !icon_only_fixed?
          content.concat(count_nodes(menu: false))
          content << render_trailing if show_trailing?
        end

        safe_join(content)
      end

      def show_trailing?
        !@loading && !icon_only_fixed? && trailing?
      end

      def render_trailing
        content_tag(:span, trailing, class: trailing_classes)
      end

      def trailing_classes
        box = centered_cross_align? ? "shrink-0" : TRAILING_CLASSES.fetch(@lines)
        return "#{box} #{TRAILING_BELOW_MD}" if icon_only_below_md?

        box
      end

      def render_leading_mark
        return render_leading_slot if leading?
        return render_leading_icon if @icon

        nil
      end

      def render_leading_slot
        content_tag(:span, leading, class: leading_classes, aria: {hidden: true})
      end

      # Menu rows sit next to Heroicon-sized items. Stretch the slot into that
      # box so an Avatar does not dwarf the other rows.
      def render_menu_row_leading
        content_tag(:span, leading, class: menu_row_leading_classes, aria: {hidden: true})
      end

      def menu_row_leading_classes
        "fp-button__leading inline-flex shrink-0 items-center justify-center #{FlatPack::Shared::IconComponent::SIZES.fetch(icon_size)}"
      end

      def leading_classes
        box = if icon_only_fixed?
          LEADING_FILL
        elsif icon_only_below_md?
          RESPONSIVE_LEADING_SIZES.fetch(@size)
        else
          LEADING_SIZES.fetch(@size)
        end

        "fp-button__leading inline-flex shrink-0 items-center justify-center #{box}"
      end

      # Heroicon names stay here so icon_variant and icon_style are not dropped.
      # A trusted `<svg` string, or a host prepend on render_icon, goes through
      # render_icon. Do not pass user input as icon:.
      def render_leading_icon
        return render_icon if FlatPack::Shared::InlineSvg.markup?(@icon)

        render_heroicon
      end

      def render_icon
        if FlatPack::Shared::InlineSvg.markup?(@icon)
          content_tag(:span, @icon.html_safe, class: inline_svg_classes, aria: {hidden: true})
        else
          render_heroicon
        end
      end

      # Tailwind CSS scanning requires these classes as string literals.
      # DO NOT REMOVE:
      # "inline-flex" "h-4" "w-4" "h-5" "w-5" "h-6" "w-6" "[&_svg]:h-full" "[&_svg]:w-full"
      def inline_svg_classes
        [
          "inline-flex shrink-0 items-center justify-center",
          FlatPack::Shared::IconComponent::SIZES.fetch(icon_size),
          "[&_svg]:h-full [&_svg]:w-full"
        ].join(" ")
      end

      def render_heroicon
        render FlatPack::Shared::IconComponent.new(
          **IconOptions.component_arguments(
            name: @icon,
            size: icon_size,
            icon_variant: @icon_variant,
            icon_style: @icon_style,
            optical_nudge: !icon_only_fixed?
          )
        )
      end

      def icon_size
        self.class.painted_icon_size(@size)
      end

      def conditional_size_classes
        return if icon_only_fixed?
        return RESPONSIVE_SIZES.fetch(@size) if icon_only_below_md?

        size_classes
      end

      def button_attributes
        attrs = {
          type: @type,
          class: button_classes,
          data: style_data
        }
        attrs[:disabled] = true if inactive?
        apply_shared_control_attributes!(attrs)
        merge_attributes(**attrs)
      end

      def link_attributes
        attrs = {
          class: button_classes,
          method: @method,
          target: @target,
          data: style_data
        }
        attrs[:rel] = "noopener noreferrer" if @target == "_blank"
        apply_shared_control_attributes!(attrs)
        if @current
          attrs[:aria] ||= {}
          attrs[:aria][:current] = "page"
        end
        merge_attributes(**attrs).compact
      end

      def apply_shared_control_attributes!(attrs)
        attrs[:title] = @title if @title.present?
        aria = {}
        aria[:label] = derived_icon_only_label if derived_icon_only_label.present?
        aria[:busy] = "true" if @loading
        attrs[:aria] = aria if aria.any?
      end

      def button_classes
        classes(
          "inline-flex gap-2",
          cross_align_class,
          ALIGNS.fetch(@align),
          default_radius_class,
          "fp-type-control",
          "cursor-pointer",
          "fp-button",
          press_class,
          "border",
          "transition-[color,background-color,border-color,box-shadow,transform] duration-[var(--duration-fast)] ease-[var(--easing-standard)]",
          "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-[var(--button-focus-ring-color)] focus-visible:ring-offset-2 focus-visible:ring-offset-[var(--button-focus-ring-offset-color)]",
          "disabled:pointer-events-none disabled:opacity-[var(--button-disabled-opacity)]",
          "fp-touch-manipulation",
          conditional_size_classes,
          icon_only_classes,
          leading_layout_classes,
          ("fp-button-current" if @current)
        )
      end

      def cross_align_class
        return "items-center" if centered_cross_align?

        (@lines == 2) ? "items-start" : "items-center"
      end

      def centered_cross_align?
        @cross_align == :center
      end

      def label_classes
        box = "#{LABEL_ALIGNS.fetch(@align)} #{LINES.fetch(@lines)}"
        return "#{box} #{LABEL_BELOW_MD}" if icon_only_below_md?

        box
      end

      def default_radius_class
        return if custom_radius_override?

        @round ? ROUND_RADIUS_CLASS : "rounded-[var(--button-border-radius)]"
      end

      def custom_radius_override?
        class_tokens = Array(@system_arguments[:class]).flat_map { |value| value.to_s.split }

        class_tokens.any? do |token|
          token.match?(/\A!?rounded(?:$|-(?:none|sm|md|lg|xl|2xl|3xl|4xl|full|\[[^\]]+\]))\z/)
        end
      end

      def icon_only_classes
        keep_square = @round && @badge_text.nil?
        return self.class.icon_only_classes_for(@size, round: keep_square) if icon_only_fixed?
        return self.class.responsive_icon_only_classes_for(@size, round: keep_square) if icon_only_below_md?

        nil
      end

      def leading_layout_classes
        return unless leading?

        if icon_only_fixed?
          "relative overflow-hidden"
        elsif icon_only_below_md?
          "relative max-md:overflow-hidden"
        end
      end

      def icon_only_fixed?
        @icon_only == true
      end

      def icon_only_below_md?
        @icon_only == :below_md
      end

      def validate_round!
        return if @round == true || @round == false

        raise ArgumentError, "Invalid round: #{@round.inspect}. Must be true or false."
      end

      def press_class
        StyleRegistry.press_class(@style)
      end

      def style_data
        {fp_style: @style.to_s}
      end

      def size_classes
        SIZES.fetch(@size)
      end

      def validate_style!
        return if StyleRegistry.known?(@style)

        raise ArgumentError, StyleRegistry.invalid_style_message(@style)
      end

      def validate_size!
        self.class.validate_size!(@size, icon_only: @icon_only)
      end

      def validate_content!
        if icon_only_below_md?
          raise ArgumentError, ICON_ONLY_BELOW_MD_NEEDS_TEXT if @text.blank?

          return
        end

        has_text = @text.present?
        has_icon = @icon.present?
        unless has_text || has_icon
          raise ArgumentError, "Button must have either a text prop or an icon prop"
        end

        return unless icon_only_fixed?
        return if icon_only_accessible_name.present?

        raise ArgumentError, "Icon-only buttons need an accessible name. Pass text: or aria: { label: \"Search\" }."
      end

      def icon_only_accessible_name
        explicit_aria_label.presence || @text.presence
      end

      def explicit_aria_label
        aria_attributes[:label].presence || aria_attributes["label"].presence
      end

      def derived_icon_only_label
        return unless icon_only_fixed?

        if @badge_text
          base = explicit_aria_label.presence || @text.presence
          return if base.blank?

          return "#{base}, #{badge_announcement}"
        end

        return if explicit_aria_label.present?

        @text.presence
      end

      def badge_announcement
        @badge_label.presence || @badge_text
      end

      def count_nodes(menu:)
        return [] if @badge_text.blank? || @loading

        if icon_only_fixed? && !menu
          return [count_chip(menu: false, hidden: true)]
        end

        if @badge_label.present?
          [
            content_tag(:span, ", #{@badge_label}", class: "sr-only"),
            count_chip(menu: menu, hidden: true)
          ]
        else
          [
            content_tag(:span, ", ", class: "sr-only"),
            count_chip(menu: menu, hidden: false)
          ]
        end
      end

      def count_chip(menu:, hidden:)
        arguments = {
          text: @badge_text,
          style: @badge_style,
          size: :sm,
          class: menu ? "fp-button__count fp-button__count--end" : "fp-button__count"
        }
        arguments[:aria] = {hidden: true} if hidden
        render FlatPack::Badge::Component.new(**arguments)
      end

      def validate_align!
        return if ALIGNS.key?(@align)

        raise ArgumentError, "Invalid align: #{@align.inspect}. Must be one of: #{ALIGNS.keys.join(", ")}."
      end

      def validate_lines!
        return if LINES.key?(@lines)

        raise ArgumentError, "Invalid lines: #{@lines.inspect}. Must be 1 or 2."
      end

      def validate_cross_align!
        return if @cross_align.nil? || CROSS_ALIGNS.key?(@cross_align)

        raise ArgumentError, "Invalid cross_align: #{@cross_align.inspect}. Omit it, or pass :center."
      end

      def validate_current!
        return if @current == true || @current == false

        raise ArgumentError, "Invalid current: #{@current.inspect}. Must be true or false."
      end

      def inactive?
        @disabled || @loading
      end

      def validate_title!
        validate_text_option!(@title, name: :title)
      end

      def validate_slots!
        validate_trailing!
        validate_leading!
      end

      def validate_trailing!
        return unless icon_only_fixed? && trailing?

        raise ArgumentError, "Trailing slot is not supported on icon-only buttons."
      end

      def validate_leading!
        if leading? && @icon.present?
          raise ArgumentError, LEADING_OR_ICON
        end

        return unless icon_only_below_md?
        return if @icon.present? || leading?

        raise ArgumentError, BELOW_MD_NEEDS_MARK
      end

      def validate_href!(original_url)
        # Check if the original URL was provided but sanitization failed
        return if @href.present?

        # Use a generic error message to avoid leaking sensitive information in logs
        raise ArgumentError, FormSubmit::UNSAFE_URL
      end

      def validate_url!(original_url)
        return if @url.present?

        raise ArgumentError, FormSubmit::UNSAFE_URL
      end

      def normalize_form_method(method)
        FormSubmit.normalize_method(method)
      end

      def validate_turbo!
        FormSubmit.validate_turbo!(@turbo)
      end

      def validate_params!
        FormSubmit.validate_params!(@params, url: @url)
      end
    end
  end
end
