# frozen_string_literal: true

module FlatPack
  module Shared
    class IconComponent < FlatPack::BaseComponent
      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "w-4" "h-4" "w-5" "h-5" "w-6" "h-6" "w-8" "h-8"
      # "block" "shrink-0" "-translate-y-0.5" "fp-icon-directional"
      SIZES = {
        sm: "w-4 h-4",
        md: "w-5 h-5",
        lg: "w-6 h-6",
        xl: "w-8 h-8"
      }.freeze

      # Artwork that sits low in the 24×24 viewBox (diagonal handle, tray, nib).
      # Nudge is optical, not layout — add a name here instead of per-component CSS.
      OPTICAL_NUDGES = {
        "magnifying-glass" => "-translate-y-0.5",
        "magnifying-glass-plus" => "-translate-y-0.5",
        "magnifying-glass-minus" => "-translate-y-0.5",
        "paper-airplane" => "-translate-y-0.5",
        "pencil" => "-translate-y-0.5",
        "pencil-square" => "-translate-y-0.5",
        "arrow-up-tray" => "-translate-y-0.5",
        "arrow-down-tray" => "-translate-y-0.5"
      }.freeze

      # Chat bubbles keep their tail. Left/right in those names is the tail, not travel.
      DIRECTIONAL_EXCEPTIONS = %w[
        chat-bubble-left
        chat-bubble-left-ellipsis
        chat-bubble-left-right
        chat-bubble-oval-left
        chat-bubble-oval-left-ellipsis
      ].freeze

      VIEWBOXES = {
        outline: "0 0 24 24",
        solid: "0 0 24 24",
        mini: "0 0 20 20",
        micro: "0 0 16 16"
      }.freeze

      RED_DOT = {
        outline: {cx: "20", cy: "4", r: "3"},
        solid: {cx: "20", cy: "4", r: "3"},
        mini: {cx: "16.5", cy: "3.5", r: "2.5"},
        micro: {cx: "13", cy: "3", r: "2"}
      }.freeze

      # Maps legacy/shorthand names to canonical Heroicons v2 names.
      # Keys use dash-separated strings (underscores are converted before lookup).
      NAME_MAP = {
        "search" => "magnifying-glass",
        "settings" => "cog-6-tooth",
        "cog" => "cog-6-tooth",
        "alert" => "exclamation-triangle",
        "alert-triangle" => "exclamation-triangle",
        "alert-circle" => "exclamation-circle",
        "info" => "information-circle",
        "check-circle" => "check-circle",
        "upload" => "arrow-up-tray",
        "send" => "paper-airplane",
        "box" => "cube",
        "monitor" => "computer-desktop",
        "laptop" => "computer-desktop",
        "dashboard" => "squares-2x2",
        "mail" => "envelope",
        "edit-3" => "pencil",
        "table" => "table-cells",
        "type" => "document-text",
        "square" => "rectangle-stack",
        "menu" => "bars-3",
        "calendar" => "calendar-days",
        "file" => "document",
        "image" => "photo",
        "chat" => "chat-bubble-left-ellipsis",
        "message-circle" => "chat-bubble-left-ellipsis",
        "dots" => "ellipsis-vertical",
        "question" => "question-mark-circle",
        "lock" => "lock-closed",
        "align-left" => "bars-3-bottom-left",
        "align-center" => "bars-3",
        "align-right" => "bars-3-bottom-right",
        "keyboard" => "rectangle-group"
      }.freeze

      def initialize(name:, size: :md, variant: nil, color: false, animate: nil, trigger: :hover, optical_nudge: true, **system_arguments)
        super(**system_arguments)
        @name = name
        @size = size.to_sym
        @variant = normalize_variant(variant)
        @color = color
        @animate = animate&.to_sym
        @trigger = trigger.to_sym
        @optical_nudge = optical_nudge

        validate_size!
        validate_motion!
        validate_optical_nudge!
        validate_color!
      end

      def call
        content_tag(:svg, icon_body, **svg_attributes)
      end

      private

      def svg_attributes
        merge_attributes(
          class: icon_classes,
          xmlns: "http://www.w3.org/2000/svg",
          viewBox: color? ? "0 0 24 24" : VIEWBOXES.fetch(@variant),
          aria: {hidden: "true"},
          data: icon_data,
          **presentation_attributes
        )
      end

      def presentation_attributes
        return {fill: "none"} if color?
        return {fill: "currentColor"} unless @variant == :outline

        {
          fill: "none",
          stroke: "currentColor",
          "stroke-width": "var(--icon-stroke-width, 1.5)"
        }
      end

      def icon_body
        safe_join([registry_markup, red_dot_markup].compact)
      end

      def registry_markup
        inner = if color?
          FlatPack::BrandIcons.color_markup(heroicon_name)
        else
          FlatPack::Heroicons.fetch(@variant, heroicon_name) ||
            FlatPack::BrandIcons.fetch(@variant, heroicon_name) ||
            FlatPack::CustomIcons.fetch(@variant, heroicon_name)
        end
        return inner.html_safe if inner

        message = %([FlatPack] Unknown icon: "#{heroicon_name}")
        if Rails.env.development? || Rails.env.test?
          raise ArgumentError, message
        end

        Rails.logger.warn(message)
        nil
      end

      def red_dot_markup
        return unless red_dot?

        config = RED_DOT.fetch(@variant)
        tag.circle(class: "fp-red-dot-indicator", **config)
      end

      def red_dot?
        icon_classes.split(/\s+/).include?("fp-red-dot")
      end

      def icon_classes
        @icon_classes ||= begin
          user_class = @system_arguments.delete(:class)
          FlatPack::ClassMerger.merge(
            ["block", "shrink-0", size_classes, optical_nudge_class, directional_class, motion_class, user_class]
              .compact
              .join(" ")
          )
        end
      end

      def optical_nudge_class
        return unless @optical_nudge

        OPTICAL_NUDGES[heroicon_name]
      end

      def validate_optical_nudge!
        return if @optical_nudge == true || @optical_nudge == false

        raise ArgumentError, "Invalid optical_nudge: #{@optical_nudge.inspect}. Must be true or false."
      end

      def validate_color!
        unless @color == true || @color == false
          raise ArgumentError, "Invalid color: #{@color.inspect}. Must be true or false."
        end
        return unless color?
        return if FlatPack::BrandIcons.color?(heroicon_name)

        raise ArgumentError, "color: true is only valid for brand marks. #{heroicon_name.inspect} is not a brand mark."
      end

      def color?
        @color == true
      end

      def directional_class
        "fp-icon-directional" if directional?
      end

      def directional?
        name = heroicon_name
        return false if DIRECTIONAL_EXCEPTIONS.include?(name)

        name.match?(/-(left|right)(?:-|\z)/)
      end

      def motion_class
        return unless @animate

        names = ["fp-icon-motion"]
        names << "cursor-pointer" if @trigger == :hover || @trigger == :click
        names.join(" ")
      end

      def icon_data
        return {} unless @animate

        {
          controller: "flat-pack--svg-motion",
          "flat-pack--svg-motion-definition-value": motion_definition.to_json,
          "flat-pack--svg-motion-state-value": "play",
          "flat-pack--svg-motion-trigger-value": @trigger.to_s
        }
      end

      def motion_definition
        @motion_definition ||= FlatPack::AnimatedCharacter::Presets.fetch(@animate)
      end

      def validate_motion!
        return if @animate.nil?

        motion_definition
        return if FlatPack::AnimatedCharacter::Presets::TRIGGERS.include?(@trigger)

        raise ArgumentError, "Invalid trigger: #{@trigger}. Must be one of: #{FlatPack::AnimatedCharacter::Presets::TRIGGERS.join(", ")}"
      end

      def size_classes
        SIZES.fetch(@size)
      end

      def validate_size!
        return if SIZES.key?(@size)
        raise ArgumentError, "Invalid size: #{@size}. Must be one of: #{SIZES.keys.join(", ")}"
      end

      def normalize_variant(variant)
        normalized_variant = (variant || FlatPack.configuration.default_icon_variant).to_sym

        return normalized_variant if VIEWBOXES.key?(normalized_variant)

        raise ArgumentError, "Invalid heroicon variant: #{variant}. Must be one of: #{VIEWBOXES.keys.join(", ")}"
      end

      def heroicon_name
        raw = @name.to_s.tr("_", "-")
        NAME_MAP.fetch(raw, raw)
      end
    end
  end
end
