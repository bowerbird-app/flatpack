# frozen_string_literal: true

module FlatPack
  module PhoneInput
    class Component < FlatPack::BaseComponent
      include FlatPack::FormField::ControlStyles

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "text-[var(--color-error)]" "border-[var(--color-error)]"
      # "px-[var(--control-padding-x-sm)]" "py-[var(--control-padding-y-sm)]" "fp-control-size-sm"
      # "px-[var(--control-padding-x-md)]" "py-[var(--control-padding-y-md)]" "fp-control-size-md"
      # "px-[var(--control-padding-x-lg)]" "py-[var(--control-padding-y-lg)]" "fp-control-size-lg"
      # "fp-type-control" "min-w-[18rem]" "max-h-80" "flex-1" "min-w-0"
      # "focus-within:ring-2" "focus-within:ring-inset" "focus-within:ring-ring" "focus-within:border-transparent"
      # "bg-[var(--list-item-hover-background-color)]" "bg-[var(--surface-active-background-color)]"
      # "text-[var(--surface-active-text-color)]" "hover:bg-[var(--list-item-hover-background-color)]"

      ISO_CODE = /\A[A-Za-z]{2}\z/

      def initialize(
        name:,
        value: nil,
        placeholder: nil,
        disabled: false,
        required: false,
        label: nil,
        error: nil,
        help_text: nil,
        chrome: :field,
        round: false,
        size: :md,
        country_name: nil,
        country_value: nil,
        default_country: nil,
        preferred_countries: nil,
        countries: nil,
        country_error: nil,
        **system_arguments
      )
        assign_control_chrome!(chrome)
        assign_control_round!(round)
        assign_control_size!(size)
        @custom_class = system_arguments[:class]
        super(**system_arguments)
        @name = name
        @value = value
        @placeholder = placeholder
        @disabled = disabled
        @required = required
        @label = label
        @error = error
        @help_text = normalize_help_text!(help_text)
        @country_error = normalize_country_error!(country_error)
        assign_country_name!(country_name)
        if international?
          @country_value = normalize_iso!(country_value, name: "country_value")
          @default_country = normalize_iso!(default_country, name: "default_country")
          @countries = normalize_countries!(countries)
          @preferred_countries = normalize_preferred!(preferred_countries)
        end

        validate_name!
      end

      def call
        render FlatPack::FormField::Component.new(**field_arguments) do |field|
          field.with_control { international? ? render_international : render_input }
        end
      end

      private

      def field_arguments
        arguments = {
          label: @label,
          error: field_error,
          help_text: @help_text,
          field_id: input_id,
          class: wrapper_classes
        }
        arguments[:label_id] = label_id if international? && @label.present?
        arguments
      end

      def render_input
        tag.input(**input_attributes)
      end

      def render_international
        content_tag(:div, **group_attributes) do
          safe_join([
            render_country_field,
            render_country_trigger,
            render_divider,
            render_number_field,
            render_country_menu
          ])
        end
      end

      def render_country_field
        tag.input(
          type: "hidden",
          name: @country_name,
          id: country_input_id,
          value: selected_code.to_s,
          disabled: @disabled,
          autocomplete: "off",
          data: {flat_pack__phone_input_target: "country"}
        )
      end

      def render_country_trigger
        content_tag(:button, **trigger_attributes) do
          safe_join([
            content_tag(:span, trigger_text, data: {flat_pack__phone_input_target: "label"}),
            content_tag(:span, class: "inline-flex shrink-0 text-[var(--surface-muted-content-color)] transition-transform duration-base", aria: {hidden: true}, data: {flat_pack__phone_input_target: "chevron"}) do
              render FlatPack::Shared::IconComponent.new(name: "chevron-down", size: control_icon_size)
            end
          ])
        end
      end

      def render_divider
        tag.span(class: "w-px shrink-0 self-stretch bg-[var(--surface-border-color)]", aria: {hidden: true})
      end

      def render_number_field
        tag.input(**number_attributes)
      end

      def render_country_menu
        content_tag(:div, **menu_attributes) do
          safe_join([
            render_country_search,
            render_country_options
          ])
        end
      end

      def render_country_search
        content_tag(:div, class: "border-b border-[var(--surface-border-color)] p-[var(--select-search-padding)]") do
          tag.input(
            type: "text",
            id: search_id,
            class: search_classes,
            placeholder: fp_t("phone_input.search"),
            autocomplete: "off",
            spellcheck: "false",
            role: "combobox",
            aria: {
              autocomplete: "list",
              expanded: "true",
              controls: list_id,
              label: fp_t("phone_input.search")
            },
            data: {
              flat_pack__phone_input_target: "search",
              action: "input->flat-pack--phone-input#filter keydown->flat-pack--phone-input#searchKeydown"
            }
          )
        end
      end

      def render_country_options
        rows = ordered_countries
        preferred = rows.select { |country| preferred_codes.include?(country.code) }
        rest = rows.reject { |country| preferred_codes.include?(country.code) }

        content_tag(:div, id: list_id, role: "listbox", class: "max-h-60 overflow-y-auto p-[var(--select-menu-padding)]", aria: {label: fp_t("phone_input.list")}) do
          parts = preferred.map { |country| render_country_option(country, preferred: true) }
          if preferred.any? && rest.any?
            parts << tag.div(class: "my-1 border-t border-[var(--surface-border-color)]", role: "separator", data: {flat_pack__phone_input_target: "divider"})
          end
          parts.concat(rest.map { |country| render_country_option(country, preferred: false) })
          parts << content_tag(:p, fp_t("phone_input.empty"), class: "hidden px-[var(--select-option-padding-x)] py-[var(--select-option-padding-y)] text-sm text-[var(--surface-muted-content-color)]", data: {flat_pack__phone_input_target: "empty"})
          safe_join(parts)
        end
      end

      def render_country_option(country, preferred:)
        selected = country.code == selected_code
        content_tag(
          :div,
          role: "option",
          id: "#{list_id}-#{country.code}",
          class: option_classes(selected),
          aria: {selected: selected.to_s},
          data: {
            code: country.code,
            name: country.name,
            dial: country.dial,
            preferred: preferred.to_s,
            flat_pack__phone_input_target: "option",
            action: "mousedown->flat-pack--phone-input#choose"
          }
        ) do
          safe_join([
            content_tag(:span, country.name, class: "min-w-0 truncate"),
            content_tag(:span, "#{country.code} +#{country.dial}", class: "shrink-0 text-[var(--surface-muted-content-color)]")
          ])
        end
      end

      def input_attributes
        attrs = {
          type: "tel",
          name: @name,
          id: input_id,
          value: @value,
          placeholder: @placeholder,
          disabled: @disabled,
          required: @required,
          class: input_classes
        }

        describedby = describedby_tokens((help_text_id if @help_text), (error_id if @error))
        attrs[:aria] = describedby.present? ? {describedby: describedby} : {}
        attrs[:aria][:invalid] = "true" if @error

        merge_attributes(**apply_default_validation(attrs.compact, error_id: error_id, has_error: @error.present?))
      end

      def number_attributes
        describedby = describedby_tokens((help_text_id if @help_text), (error_id if field_error))
        attrs = {
          type: "tel",
          name: @name,
          id: input_id,
          value: @value,
          placeholder: @placeholder,
          disabled: @disabled,
          required: @required,
          inputmode: "tel",
          autocomplete: "tel-national",
          class: number_classes,
          aria: describedby.present? ? {describedby: describedby} : {},
          data: {
            flat_pack__phone_input_target: "number",
            action: "input->flat-pack--phone-input#numberChanged"
          }
        }
        attrs[:aria][:invalid] = "true" if @error

        merge_attributes(**apply_default_validation(attrs.compact, error_id: error_id, has_error: @error.present?))
      end

      def group_attributes
        labelled = @label.present? ? {labelledby: label_id} : {}
        {
          role: "group",
          class: group_classes,
          aria: labelled,
          data: {
            controller: "flat-pack--phone-input",
            flat_pack__phone_input_preferred_countries_value: preferred_codes.to_json,
            flat_pack__phone_input_label_template_value: fp_t("phone_input.country_code", name: "{{name}}", dial: "{{dial}}"),
            flat_pack__phone_input_empty_label_value: fp_t("phone_input.country_code_empty")
          }
        }
      end

      def trigger_attributes
        describedby = describedby_tokens((help_text_id if @help_text), (error_id if field_error))
        aria = {
          label: trigger_aria_label,
          haspopup: "listbox",
          expanded: "false",
          controls: menu_id
        }
        aria[:describedby] = describedby if describedby.present?
        aria[:invalid] = "true" if @country_error.present?

        {
          type: "button",
          id: trigger_id,
          class: trigger_classes,
          disabled: @disabled,
          aria: aria,
          data: {
            flat_pack__phone_input_target: "trigger",
            action: "click->flat-pack--phone-input#toggle keydown->flat-pack--phone-input#triggerKeydown"
          }
        }
      end

      def menu_attributes
        {
          id: menu_id,
          class: menu_classes,
          popover: "manual",
          data: {flat_pack__phone_input_target: "menu"}
        }
      end

      def wrapper_classes
        "flat-pack-input-wrapper"
      end

      def input_classes
        form_control_classes(error: @error, custom_class: @custom_class)
      end

      def group_classes
        return cell_group_classes if cell_chrome?

        [
          "fp-phone-input flex w-full min-w-0 items-stretch",
          "bg-[var(--surface-background-color)] text-[var(--surface-content-color)]",
          *form_control_border_classes(error: field_error.present?),
          (control_round? ? "rounded-[var(--form-control-round-radius)]" : "rounded-[var(--form-control-radius)]"),
          "focus-within:outline-none focus-within:ring-2 focus-within:ring-inset focus-within:ring-ring focus-within:border-transparent",
          ("opacity-50" if @disabled)
        ].compact.join(" ")
      end

      def cell_group_classes
        [
          "fp-phone-input flex w-full min-w-0 items-stretch",
          "border-0 bg-transparent rounded-none",
          "text-[var(--surface-content-color)]",
          ("opacity-50" if @disabled)
        ].compact.join(" ")
      end

      def trigger_classes
        [
          "inline-flex shrink-0 items-center gap-1 border-0 bg-transparent",
          "text-left text-[var(--surface-content-color)]",
          *form_control_padding_classes,
          *form_control_type_classes,
          "focus:outline-none focus:ring-0",
          "disabled:cursor-not-allowed",
          ("text-[var(--color-error)]" if @country_error.present?)
        ].compact.join(" ")
      end

      def number_classes
        [
          "flat-pack-input min-w-0 flex-1 border-0 bg-transparent rounded-none shadow-none",
          "text-[var(--surface-content-color)]",
          *form_control_padding_classes,
          *form_control_type_classes,
          "placeholder:text-[var(--surface-muted-content-color)]",
          "focus:outline-none focus:ring-0",
          "disabled:cursor-not-allowed",
          ("text-[var(--color-error)]" if @error.present?),
          @custom_class
        ].compact.join(" ")
      end

      def search_classes
        [
          "fp-phone-input__search w-full border border-[var(--surface-border-color)]",
          "bg-[var(--surface-background-color)] text-[var(--surface-content-color)]",
          "rounded-[var(--form-control-radius)]",
          *form_control_padding_classes,
          *form_control_type_classes,
          "focus:outline-none focus:ring-1 focus:ring-inset focus:ring-ring"
        ].join(" ")
      end

      def option_classes(selected)
        [
          "flex cursor-pointer items-center justify-between gap-3",
          "px-[var(--select-option-padding-x)] py-[var(--select-option-padding-y)]",
          "text-sm rounded-[var(--dropdown-item-radius)]",
          "hover:bg-[var(--list-item-hover-background-color)]",
          (selected ? "bg-[var(--surface-active-background-color)] text-[var(--surface-active-text-color)]" : "text-[var(--surface-content-color)]")
        ].join(" ")
      end

      def menu_classes
        "fp-phone-input__menu fp-menu-surface inset-auto m-0 hidden h-auto min-w-[18rem] max-h-80 w-max overflow-hidden rounded-[var(--menu-radius)] border border-[var(--surface-border-color)] bg-[var(--surface-background-color)] p-0 text-[var(--surface-content-color)] shadow-lg"
      end

      def field_error
        messages = [@error, @country_error].filter_map { |message| message.to_s.strip.presence }
        return if messages.empty?
        return messages.first if messages.one?

        safe_join(messages.map { |message| tag.span(message, class: "block") })
      end

      def international?
        @country_name.present?
      end

      def countries
        @countries || FlatPack::PhoneCountries.all
      end

      def preferred_codes
        @preferred_countries || []
      end

      def ordered_countries
        preferred = preferred_codes.filter_map { |code| countries.find { |country| country.code == code } }
        rest = countries.reject { |country| preferred_codes.include?(country.code) }
        rest = rest.sort_by { |country| country.name.downcase }
        preferred + rest
      end

      def selected_country
        return @selected_country if defined?(@selected_country)

        code = known_code(@country_value) || known_code(@default_country)
        @selected_country = code && countries.find { |country| country.code == code }
      end

      def selected_code
        selected_country&.code
      end

      def known_code(code)
        return if code.blank?
        return unless countries.any? { |country| country.code == code }

        code
      end

      def trigger_text
        return "+" unless selected_country

        "#{selected_country.code} +#{selected_country.dial}"
      end

      def trigger_aria_label
        return fp_t("phone_input.country_code_empty") unless selected_country

        fp_t("phone_input.country_code", name: selected_country.name, dial: selected_country.dial)
      end

      def input_id
        @input_id ||= @system_arguments[:id] || "#{@name.to_s.gsub(/[^a-zA-Z0-9_-]/, "_")}_#{SecureRandom.hex(4)}"
      end

      def label_id
        "#{input_id}_label"
      end

      def country_input_id
        "#{input_id}_country"
      end

      def trigger_id
        "#{input_id}_country_trigger"
      end

      def menu_id
        "#{input_id}_countries"
      end

      def list_id
        "#{input_id}_country_list"
      end

      def search_id
        "#{input_id}_country_search"
      end

      def error_id
        "#{input_id}_error"
      end

      def help_text_id
        "#{input_id}_help_text"
      end

      def validate_name!
        raise ArgumentError, "name is required" if @name.nil? || @name.to_s.strip.empty?
      end

      def assign_country_name!(country_name)
        return if country_name.nil?

        unless country_name.is_a?(String) || country_name.is_a?(Symbol)
          raise ArgumentError, "country_name must be a String"
        end

        @country_name = country_name.to_s.strip.presence
      end

      def normalize_country_error!(country_error)
        validate_text_option!(country_error, name: :country_error)
        country_error.presence
      end

      def normalize_iso!(code, name:)
        return if code.nil? || code == ""

        unless code.is_a?(String) || code.is_a?(Symbol)
          raise ArgumentError, "#{name} must be an ISO country code"
        end

        text = code.to_s.strip
        return if text.empty?
        raise ArgumentError, "#{name} must be an ISO country code" unless text.match?(ISO_CODE)

        text.upcase
      end

      def normalize_countries!(countries)
        return FlatPack::PhoneCountries.all if countries.nil?
        raise ArgumentError, "countries must be an Array" unless countries.is_a?(Array)

        countries.map { |entry| normalize_country!(entry) }
      end

      def normalize_country!(entry)
        code, name, dial = country_parts(entry)
        iso = normalize_iso!(code, name: "countries code")
        raise ArgumentError, "countries entries must include code, name, and dial" if iso.blank? || name.blank? || dial.blank?

        FlatPack::PhoneCountries::Country.new(code: iso, name: name.to_s, dial: normalize_dial!(dial))
      end

      def country_parts(entry)
        if entry.is_a?(Hash)
          code = entry[:code] || entry["code"] || entry[:iso] || entry["iso"]
          name = entry[:name] || entry["name"]
          dial = entry[:dial] || entry["dial"] || entry[:dial_code] || entry["dial_code"]
          [code, name, dial]
        elsif entry.respond_to?(:code) && entry.respond_to?(:name) && (entry.respond_to?(:dial) || entry.respond_to?(:dial_code))
          dial = entry.respond_to?(:dial) ? entry.dial : entry.dial_code
          [entry.code, entry.name, dial]
        else
          raise ArgumentError, "countries entries must include code, name, and dial"
        end
      end

      def normalize_dial!(dial)
        text = dial.to_s.strip.sub(/\A\+/, "").gsub(/\D/, "")
        raise ArgumentError, "countries dial must be digits" if text.empty?

        text
      end

      def normalize_preferred!(preferred)
        return [] if preferred.nil?
        raise ArgumentError, "preferred_countries must be an Array" unless preferred.is_a?(Array)

        preferred.filter_map { |code|
          iso = normalize_iso!(code, name: "preferred_countries")
          iso if iso && countries.any? { |country| country.code == iso }
        }.uniq
      end
    end
  end
end
