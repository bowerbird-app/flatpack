# frozen_string_literal: true

module FlatPack
  module TrashButton
    class Component < FlatPack::BaseComponent
      SIZES = %i[sm md lg].freeze
      EXPANDS = %i[right left].freeze
      METHODS = %i[delete post put patch get].freeze
      DEFAULT_TIMEOUT = 4000
      FORM_TARGET = "flat-pack--trash-button-target"

      def initialize(
        text: nil,
        confirm_label: nil,
        url: nil,
        method: :delete,
        expand: :right,
        size: :md,
        timeout: DEFAULT_TIMEOUT,
        armed: false,
        style: :default,
        turbo_frame: nil,
        form_data: {},
        **system_arguments
      )
        super(**system_arguments)
        @text = text.presence
        @confirm_label = confirm_label.presence || fp_t("trash_button.confirm")
        @method = method.to_sym
        @expand = expand.to_sym
        @size = size.to_sym
        @timeout = normalize_timeout(timeout)
        @armed = armed == true
        @style = normalize_style!(style)
        @turbo_frame = turbo_frame.to_s.presence
        @form_data = normalize_form_data!(form_data)

        if url
          @url = FlatPack::AttributeSanitizer.sanitize_url(url)
          raise ArgumentError, "Unsafe URL detected. Only http, https, mailto, tel protocols and relative URLs are allowed." if @url.blank?
        else
          @url = nil
        end

        validate_size!
        validate_expand!
        validate_method!
      end

      def call
        render_control(menu: false)
      end

      def menu_row
        render_control(menu: true)
      end

      private

      def render_control(menu:)
        content_tag(:div, **root_attributes(menu: menu)) do
          safe_join([
            render_primary(menu: menu),
            render_cancel_slot,
            render_live_region
          ])
        end
      end

      def render_primary(menu:)
        content_tag(:div, class: "fp-trash-button__primary", data: {"flat-pack--trash-button-target": "primary"}) do
          safe_join([
            content_tag(:div, **rest_attributes) { render_arm_button(menu: menu) },
            content_tag(:div, **armed_attributes) { render_confirm_control }
          ])
        end
      end

      def render_cancel_slot
        content_tag(:div, **cancel_slot_attributes) do
          content_tag(:div, class: "fp-trash-button__cancel-inner") do
            render_cancel_button
          end
        end
      end

      def render_live_region
        content_tag(
          :div,
          "",
          class: "sr-only",
          aria: {live: "polite"},
          data: {"flat-pack--trash-button-target": "live"}
        )
      end

      def render_arm_button(menu:)
        render FlatPack::Button::Component.new(
          text: arm_text,
          icon: "trash",
          icon_only: menu ? false : icon_only?,
          size: @size,
          style: @style,
          type: "button",
          class: arm_classes(menu: menu),
          data: {
            action: "click->flat-pack--trash-button#arm",
            "flat-pack--trash-button-target": "arm"
          },
          aria: {expanded: @armed ? "true" : "false"}
        )
      end

      def arm_classes(menu:)
        menu ? "fp-trash-button__arm fp-menu-row" : "fp-trash-button__arm"
      end

      def render_confirm_control
        button = render_confirm_button
        return button if @url.blank?

        content_tag(:form, **form_attributes) do
          safe_join([
            method_override_field,
            authenticity_field,
            button
          ].compact)
        end
      end

      def render_confirm_button
        render FlatPack::Button::Component.new(
          text: @confirm_label,
          style: :danger,
          size: @size,
          type: @url.present? ? "submit" : "button",
          class: "fp-trash-button__confirm-btn",
          data: {
            action: "click->flat-pack--trash-button#confirm",
            "flat-pack--trash-button-target": "confirm"
          }
        )
      end

      def render_cancel_button
        render FlatPack::Button::Component.new(
          text: fp_t("common.cancel"),
          icon: "x-mark",
          icon_only: true,
          size: @size,
          style: @style,
          type: "button",
          class: "fp-trash-button__cancel-btn",
          data: {
            action: "click->flat-pack--trash-button#cancel",
            "flat-pack--trash-button-target": "cancel"
          }
        )
      end

      def root_attributes(menu:)
        attrs = merge_attributes(
          class: "fp-trash-button",
          role: "group",
          data: {
            controller: "flat-pack--trash-button",
            fp_armed: @armed ? "true" : "false",
            fp_size: @size.to_s,
            fp_expand: @expand.to_s,
            "flat-pack--trash-button-armed-value": @armed,
            "flat-pack--trash-button-timeout-value": @timeout,
            "flat-pack--trash-button-expand-value": @expand.to_s,
            "flat-pack--trash-button-armed-announcement-value": fp_t("trash_button.armed"),
            "flat-pack--trash-button-restored-announcement-value": fp_t("trash_button.restored")
          }
        )
        attrs[:aria] = {label: arm_text}.merge(attrs[:aria] || {})
        apply_menu_root!(attrs) if menu
        attrs
      end

      def apply_menu_root!(attrs)
        attrs.delete(:id)
        attrs.delete("id")
        attrs[:class] = [attrs[:class], "fp-trash-button--menu"].compact.join(" ")
        attrs[:data] = merge_data_attributes(
          attrs[:data],
          {
            fp_menu: "true",
            flat_pack_dropdown_keep_open: true
          }
        )
      end

      def rest_attributes
        attrs = {
          class: "fp-trash-button__rest",
          data: {"flat-pack--trash-button-target": "rest"}
        }
        attrs[:inert] = true if @armed
        attrs
      end

      def armed_attributes
        attrs = {
          class: "fp-trash-button__confirm",
          data: {"flat-pack--trash-button-target": "armed"}
        }
        attrs[:inert] = true unless @armed
        attrs
      end

      def cancel_slot_attributes
        attrs = {
          class: "fp-trash-button__cancel-slot",
          data: {"flat-pack--trash-button-target": "cancelSlot"}
        }
        attrs[:inert] = true unless @armed
        attrs
      end

      def form_attributes
        {
          action: @url,
          method: form_http_method,
          accept_charset: "UTF-8",
          class: "contents",
          data: form_data_attributes
        }
      end

      def form_data_attributes
        data = {turbo: true}.merge(@form_data)
        frame = @turbo_frame.presence || data[:turbo_frame].presence
        data.delete(:turbo_frame)
        data[:turbo_frame] = frame if frame.present?
        data.delete(FORM_TARGET)
        data.delete(:flat_pack__trash_button_target)
        data.delete("flat_pack__trash_button_target")
        data[FORM_TARGET] = "form"
        data
      end

      def form_http_method
        (@method == :get) ? "get" : "post"
      end

      def method_override_field
        return if @method == :get || @method == :post

        tag.input(type: "hidden", name: "_method", value: @method, autocomplete: "off")
      end

      def authenticity_field
        return if @method == :get

        token = form_authenticity_token_value
        return if token.blank?

        tag.input(type: "hidden", name: "authenticity_token", value: token, autocomplete: "off")
      end

      def form_authenticity_token_value
        return unless helpers.respond_to?(:form_authenticity_token)

        helpers.form_authenticity_token
      rescue ArgumentError, NoMethodError
        nil
      end

      def icon_only?
        @text.blank?
      end

      def arm_text
        @text.presence || fp_t("trash_button.trash")
      end

      def normalize_timeout(timeout)
        return 0 if timeout == false || timeout.nil?

        value = begin
          Integer(timeout)
        rescue ArgumentError, TypeError
          raise ArgumentError, "timeout must be a non-negative integer, 0, or false"
        end
        raise ArgumentError, "timeout must be a non-negative integer" if value.negative?

        value
      end

      def normalize_style!(style)
        name = style.nil? ? :default : style.to_sym
        return name if FlatPack::Button::StyleRegistry.known?(name)

        raise ArgumentError, FlatPack::Button::StyleRegistry.invalid_style_message(name)
      end

      def normalize_form_data!(form_data)
        return {} if form_data.nil?
        raise ArgumentError, "form_data must be a Hash or nil" unless form_data.is_a?(Hash)

        form_data.each_with_object({}) do |(key, value), memo|
          memo[normalize_data_key(key)] = value
        end
      end

      def normalize_data_key(key)
        key.to_s.tr("-", "_").to_sym
      end

      def validate_size!
        return if SIZES.include?(@size)

        raise ArgumentError, "Invalid size: #{@size}. Must be one of: #{SIZES.join(", ")}"
      end

      def validate_expand!
        return if EXPANDS.include?(@expand)

        raise ArgumentError, "Invalid expand: #{@expand}. Must be one of: #{EXPANDS.join(", ")}"
      end

      def validate_method!
        return if METHODS.include?(@method)

        raise ArgumentError, "Invalid method: #{@method}. Must be one of: #{METHODS.join(", ")}"
      end
    end
  end
end
