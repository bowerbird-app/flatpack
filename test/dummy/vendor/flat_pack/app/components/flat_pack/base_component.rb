# frozen_string_literal: true

module FlatPack
  class BaseComponent < ViewComponent::Base
    MOTION_KEYS = %i[reveal stagger parallax intensity delay duration].freeze

    # System arguments pattern for consistent API across components
    # Handles: class, data, aria, id, and other HTML attributes
    def initialize(**system_arguments)
      @motion_attributes = extract_motion_attributes!(system_arguments)
      @system_arguments = sanitize_args(system_arguments)
    end

    def fp_t(key, **options)
      FlatPack::Copy.t(key, **options)
    end

    def fp_text(given, key, **options)
      FlatPack::Copy.text(given, key, **options)
    end

    private

    def set_slot(slot_name, slot_definition = nil, *args, **kwargs, &block)
      __vc_set_slot(slot_name, slot_definition, *args, **kwargs, &block)
    end

    def get_slot(slot_name)
      __vc_get_slot(slot_name)
    end

    def set_polymorphic_slot(slot_name, poly_type = nil, *args, **kwargs, &block)
      __vc_set_polymorphic_slot(slot_name, poly_type, *args, **kwargs, &block)
    end

    def warn_deprecated_api(old_name, new_name)
      ActiveSupport::Deprecation._instance.warn(
        "#{self.class.name}##{old_name} is deprecated and will be removed in a future release. Use ##{new_name} instead."
      )
    end

    def normalize_help_text!(help_text)
      validate_text_option!(help_text, name: :help_text)
      help_text.presence
    end

    def validate_text_option!(value, name:)
      return if value.nil? || (value.is_a?(String) && !value_html_safe?(value))

      raise ArgumentError, "#{name} must be a String"
    end

    def render_help_text(text = @help_text, id: help_text_id)
      return unless text.present?

      content_tag(:p, ERB::Util.html_escape(text.to_s), id: id, class: help_text_classes)
    end

    def value_html_safe?(value)
      value.respond_to?(:html_safe?) && value.html_safe?
    end

    def help_text_classes
      "mt-1 text-xs text-[var(--surface-muted-content-color)]"
    end

    def describedby_attributes(*ids)
      describedby = describedby_tokens(*ids)
      describedby.present? ? {describedby: describedby} : {}
    end

    def describedby_tokens(*ids)
      ids.compact.flat_map { |id| id.to_s.split }.reject(&:blank?).uniq.join(" ")
    end

    def classes(*additional_classes)
      base_classes = @system_arguments.delete(:class) || ""
      FlatPack::ClassMerger.merge([base_classes, *additional_classes].compact.join(" "))
    end

    def data_attributes
      @system_arguments[:data] || {}
    end

    # Extract aria attributes
    def aria_attributes
      @system_arguments[:aria] || {}
    end

    # Get all system arguments except class, data, aria
    def html_attributes
      @system_arguments.except(:class, :data, :aria)
    end

    # Merge all attributes for rendering.
    # A reveal: system argument is applied once, on the first call.
    def merge_attributes(**additional_attrs)
      motion = take_motion_attributes
      extra_class = additional_attrs.delete(:class)
      extra_data = additional_attrs.delete(:data) || {}
      extra_aria = additional_attrs.delete(:aria) || {}

      if motion
        extra_class = [extra_class, motion[:class]].compact.join(" ")
        extra_data = merge_data_attributes(extra_data, motion[:data])
      end

      merged_data = merge_attribute_data(data_attributes, extra_data)

      {
        class: classes(extra_class),
        data: merged_data,
        aria: aria_attributes.merge(extra_aria)
      }.merge(html_attributes).merge(additional_attrs).compact
    end

    # Attach default validation hooks to field attributes so every input-like
    # component participates in shared JS validation unless explicitly disabled.
    def apply_default_validation(attrs, error_id:, has_error:, type: nil)
      return attrs unless validation_enabled?

      merged = attrs.dup
      merged[:data] = merge_data_attributes(
        merged[:data],
        validation_data_attributes(error_id: error_id, type: type)
      )

      merged[:aria] = merge_aria_attributes(
        merged[:aria],
        error_id: error_id,
        has_error: has_error
      )

      merged
    end

    # Sanitize system arguments to prevent XSS attacks
    # Filters out dangerous HTML attributes like onclick, onmouseover, etc.
    def sanitize_args(args)
      FlatPack::AttributeSanitizer.sanitize_attributes(args)
    end

    def validation_enabled?
      flag = data_attributes[:flat_pack_validate]
      flag = data_attributes["flat_pack_validate"] if flag.nil?
      existing_controller = data_attributes[:controller]
      existing_controller = data_attributes["controller"] if existing_controller.nil?

      return false if existing_controller.present?

      return true if flag.nil?

      ![false, 0, "0", "false"].include?(flag)
    end

    def validation_data_attributes(error_id:, type: nil)
      data = {
        controller: "flat-pack--form-validation",
        flat_pack__form_validation_error_id_value: error_id
      }

      data[:flat_pack__form_validation_type_value] = type if type
      data
    end

    # Join controller and action tokens, and keep every other key in Hash#merge order.
    # merge_data_attributes appends those two keys, which reshuffles rendered tags.
    def merge_attribute_data(existing_data, additional_data)
      existing = existing_data || {}
      additional = additional_data || {}
      merged = merge_data_attributes(existing, additional)
      ordered = existing.merge(additional)

      %i[controller action].each do |key|
        string_key = key.to_s
        token = merged[key] || merged[string_key]
        if ordered.key?(string_key) && !ordered.key?(key)
          token ? ordered[string_key] = token : ordered.delete(string_key)
        elsif token
          ordered.delete(string_key)
          ordered[key] = token
        else
          ordered.delete(key)
          ordered.delete(string_key)
        end
      end

      ordered
    end

    def merge_data_attributes(existing_data, additional_data)
      existing = (existing_data || {}).dup
      additional = (additional_data || {}).dup

      merged = existing
        .except(:controller, :action, "controller", "action")
        .merge(additional.except(:controller, :action, "controller", "action"))

      merged_controllers = merge_space_tokens(
        existing[:controller] || existing["controller"],
        additional[:controller] || additional["controller"]
      )

      merged_actions = merge_space_tokens(
        existing[:action] || existing["action"],
        additional[:action] || additional["action"]
      )

      merged[:controller] = merged_controllers if merged_controllers
      merged[:action] = merged_actions if merged_actions
      merged
    end

    def merge_aria_attributes(existing_aria, error_id:, has_error:)
      merged = (existing_aria || {}).dup
      described_by = merged[:describedby] || merged["describedby"]
      tokens = described_by.to_s.split

      if has_error
        tokens << error_id unless tokens.include?(error_id)
        merged[:invalid] = "true"
      end

      merged[:describedby] = tokens.join(" ") if tokens.any?
      merged
    end

    def extract_motion_attributes!(system_arguments)
      return nil unless MOTION_KEYS.any? { |key| system_arguments.key?(key) }

      motion = FlatPack::Motion.attributes(
        reveal: system_arguments.delete(:reveal),
        stagger: motion_flag(system_arguments, :stagger, false),
        parallax: motion_flag(system_arguments, :parallax, false),
        intensity: system_arguments.delete(:intensity),
        delay: system_arguments.delete(:delay),
        duration: system_arguments.delete(:duration)
      )
      apply_motion_style!(system_arguments, motion)
    end

    def apply_motion_style!(arguments, motion)
      style = motion.delete(:style)
      return motion if style.nil?

      if arguments.key?("style")
        arguments["style"] = join_styles(arguments["style"], style)
      else
        arguments[:style] = join_styles(arguments[:style], style)
      end
      motion
    end

    def motion_flag(arguments, key, default)
      value = arguments.delete(key)
      value.nil? ? default : value
    end

    def join_styles(current, extra)
      [current.presence, extra].compact.map(&:to_s).join("; ")
    end

    def take_motion_attributes
      motion = @motion_attributes
      @motion_attributes = nil
      motion
    end

    def merge_space_tokens(left_value, right_value)
      tokens = [left_value, right_value].compact.flat_map { |value| value.to_s.split }
      return nil if tokens.empty?

      tokens.uniq.join(" ")
    end
  end
end
