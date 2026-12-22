# frozen_string_literal: true

module FlatPack
  module Search
    class Component < FlatPack::BaseComponent
      MAX_WIDTH_CLASSES = {
        none: "max-w-none",
        md: "max-w-md",
        lg: "max-w-lg",
        xl: "max-w-xl"
      }.freeze

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "py-[var(--search-padding-y-sm)]" "pl-[var(--search-padding-inline-sm)]" "pr-[var(--search-padding-inline-sm)]" "text-xs"
      # "py-[var(--search-padding-y-md)]" "pl-[var(--search-padding-inline-md)]" "pr-[var(--search-padding-inline-md)]" "text-sm"
      # "py-[var(--search-padding-y-lg)]" "pl-[var(--search-padding-inline-lg)]" "pr-[var(--search-padding-inline-lg)]" "text-base"
      # "left-2" "left-3" "left-4" "right-2" "right-3" "right-4"
      # "flex-col" "items-stretch"
      SIZES = {
        sm: "py-[var(--search-padding-y-sm)] pl-[var(--search-padding-inline-sm)] pr-[var(--search-padding-inline-sm)] text-xs",
        md: "py-[var(--search-padding-y-md)] pl-[var(--search-padding-inline-md)] pr-[var(--search-padding-inline-md)] text-sm",
        lg: "py-[var(--search-padding-y-lg)] pl-[var(--search-padding-inline-lg)] pr-[var(--search-padding-inline-lg)] text-base"
      }.freeze

      ICON_SIZES = {
        sm: :sm,
        md: :sm,
        lg: :md
      }.freeze

      ICON_INSET_CLASSES = {
        sm: "left-2",
        md: "left-3",
        lg: "left-4"
      }.freeze

      CLEAR_INSET_CLASSES = {
        sm: "right-2",
        md: "right-3",
        lg: "right-4"
      }.freeze

      PASSTHROUGH_SKIP = %w[title description url].freeze

      renders_one :trailing

      def initialize(
        placeholder: FlatPack::Copy::OMITTED,
        name: "q",
        value: nil,
        search_url: nil,
        items: nil,
        max_width: :md,
        size: :md,
        min_characters: 2,
        debounce: 250,
        no_results_text: FlatPack::Copy::OMITTED,
        collapsible: false,
        collapsed: true,
        grow: :end,
        round: false,
        submit_on_clear: false,
        modal: false,
        **system_arguments
      )
        super(**system_arguments)
        @placeholder = fp_text(placeholder, "search.placeholder")
        @name = name
        @value = value
        @search_url = search_url.present? ? FlatPack::AttributeSanitizer.sanitize_url(search_url) : nil
        @items = normalize_items(items)
        @max_width = max_width.to_sym
        @size = size.to_sym
        @min_characters = min_characters
        @debounce = debounce
        @no_results_text = fp_text(no_results_text, "search.no_results")
        @round = round
        @submit_on_clear = submit_on_clear
        @modal = modal
        @collapse = Collapse.resolve(collapsible: collapsible, collapsed: collapsed, grow: grow, value: @value)
        @generated_input_id = "fp-search-#{SecureRandom.hex(4)}" if @collapse.active? || modal?
        @generated_modal_id = "fp-search-modal-#{SecureRandom.hex(4)}" if modal?

        validate_search_url!(search_url) if search_url.present?
        validate_max_width!
        validate_size!
        validate_round!
        validate_submit_on_clear!
        validate_modal!
        validate_modal_collapsible!
      end

      def call
        return render_modal if modal?

        @collapse.active? ? render_collapsible : render_field
      end

      private

      def render_field
        content_tag(:div, **wrapper_attributes) do
          safe_join([
            *query_controls,
            (render_dropdown if live_search?)
          ].compact)
        end
      end

      def render_collapsible
        content_tag(:div, **collapsible_wrapper_attributes) do
          safe_join([
            render_toggle,
            content_tag(:div, **field_attributes) { collapsible_field_controls },
            (render_dropdown if live_search?)
          ].compact)
        end
      end

      def render_modal
        content_tag(:div, **modal_host_attributes) do
          safe_join([
            render_modal_trigger,
            render_search_dialog
          ])
        end
      end

      def render_search_dialog
        render FlatPack::Modal::Component.new(
          id: modal_dialog_id,
          title: toggle_label,
          size: :lg,
          align: :start
        ) do |dialog|
          dialog.body { render_modal_field }
        end
      end

      def render_modal_field
        previous_max_width = @max_width
        @max_width = :none
        @in_modal_field = true
        render_field
      ensure
        @max_width = previous_max_width
        @in_modal_field = false
      end

      def render_modal_trigger
        render FlatPack::Button::Component.new(
          text: toggle_label,
          icon: :search,
          icon_only: true,
          round: true,
          size: @size,
          type: "button",
          class: "fp-search__toggle",
          data: {
            modal_id: modal_dialog_id,
            flat_pack__search_modal_target: "trigger"
          },
          aria: {
            haspopup: "dialog",
            expanded: "false",
            controls: modal_dialog_id
          }
        )
      end

      def query_controls
        controls = [render_icon, render_input, render_clear_button]
        if modal?
          wrapped = [content_tag(:div, safe_join(controls.compact), class: "fp-search__query relative w-full")]
          wrapped << render_trailing if trailing?
          return wrapped
        end
        return controls unless trailing?

        [
          content_tag(:div, safe_join(controls.compact), class: "fp-search__query"),
          render_trailing
        ]
      end

      def collapsible_field_controls
        unless trailing?
          return safe_join([render_icon, render_input, render_clear_button].compact)
        end

        safe_join([
          render_icon,
          content_tag(:div, safe_join([render_input, render_clear_button].compact), class: "fp-search__query"),
          render_trailing
        ].compact)
      end

      def render_trailing
        return unless trailing?

        content_tag(:div, **trailing_attributes) { trailing.to_s.html_safe }
      end

      def trailing_attributes
        attributes = {class: "fp-search__trailing"}
        return attributes unless live_search?

        attributes.merge(
          data: {
            flat_pack__search_target: "trailing",
            action: "change->flat-pack--search#search"
          }
        )
      end

      def render_toggle
        options = {
          text: toggle_label,
          icon: :search,
          icon_only: true,
          round: true,
          size: @size,
          type: "button",
          class: "fp-search__toggle",
          data: {
            flat_pack__search_collapse_target: "toggle",
            action: "click->flat-pack--search-collapse#expand"
          },
          aria: {
            expanded: (@collapse.collapsed? ? "false" : "true"),
            controls: input_control_id
          }
        }
        options[:inert] = true unless @collapse.collapsed?

        render FlatPack::Button::Component.new(**options)
      end

      def render_icon
        content_tag(:span, class: icon_wrapper_classes) do
          render FlatPack::Shared::IconComponent.new(
            name: :search,
            size: search_glyph_size,
            optical_nudge: false
          )
        end
      end

      def render_input
        tag.input(**input_attributes)
      end

      def render_clear_button
        content_tag(:button,
          type: "button",
          class: clear_button_classes,
          data: {
            action: "flat-pack--search-input#clear",
            flat_pack__search_input_target: "clearButton"
          },
          aria: {label: clear_button_label}) do
          render FlatPack::Shared::IconComponent.new(
            name: "x-mark",
            size: icon_size
          )
        end
      end

      def wrapper_attributes
        attrs = {
          class: wrapper_classes,
          data: {
            controller: wrapper_controller_names
          }.merge(search_input_controller_data)
        }

        attrs[:data].merge!(live_search_data)

        return attrs if @in_modal_field

        merge_attributes(**attrs)
      end

      def modal_host_attributes
        attrs = {
          class: modal_host_classes,
          data: {
            controller: "flat-pack--search-modal",
            flat_pack__search_modal_modal_id_value: modal_dialog_id
          }
        }

        merged = merge_attributes(**attrs)
        label = merged[:aria]
        return merged unless label.is_a?(Hash)

        stripped = label.except(:label, "label")
        stripped.empty? ? merged.except(:aria) : merged.merge(aria: stripped)
      end

      def modal_host_classes
        classes(
          "fp-search",
          "fp-search--modal",
          ("fp-search--round" if @round),
          "inline-flex",
          "items-center",
          "min-w-0"
        )
      end

      def collapsible_wrapper_attributes
        attrs = {
          class: collapsible_wrapper_classes,
          data: merge_data_attributes(data_attributes, {
            controller: classes("flat-pack--search-collapse", wrapper_controller_names),
            action: "focusout->flat-pack--search-collapse#dismiss flat-pack--search-input:close->flat-pack--search-collapse#close",
            flat_pack__search_collapse_collapsed_value: @collapse.collapsed?,
            fp_collapsed: @collapse.collapsed?.to_s,
            fp_grow: @collapse.grow.to_s,
            fp_size: @size.to_s
          }.merge(search_input_controller_data))
        }
        attrs[:data].merge!(live_search_data)

        merged = merge_attributes(**attrs)
        label = merged[:aria]
        return merged unless label.is_a?(Hash)

        stripped = label.except(:label, "label")
        stripped.empty? ? merged.except(:aria) : merged.merge(aria: stripped)
      end

      def collapsible_wrapper_classes
        classes(
          "fp-search",
          "fp-search--collapsible",
          ("fp-search--round" if @round),
          ("fp-search--with-trailing" if trailing?),
          "relative",
          "flex",
          "items-center",
          "min-w-0",
          "max-w-full",
          max_width_class
        )
      end

      def field_attributes
        attrs = {
          class: "fp-search__field min-w-0 w-full",
          data: {flat_pack__search_collapse_target: "field"}
        }
        attrs[:inert] = true if @collapse.collapsed?
        attrs
      end

      def search_input_controller_data
        data = {}
        data[:flat_pack__search_input_submit_on_clear_value] = true if @submit_on_clear
        if @collapse.active?
          data[:flat_pack__search_input_collapsible_value] = true
          data[:flat_pack__search_input_clear_label_value] = fp_t("search.clear")
          data[:flat_pack__search_input_close_label_value] = fp_t("search.close")
        end
        data
      end

      def clear_button_label
        return fp_t("search.close") if @collapse.active? && !Collapse.occupied?(@value)

        fp_t("search.clear")
      end

      def live_search_data
        return {} unless live_search?

        {
          flat_pack__search_url_value: @search_url,
          flat_pack__search_param_value: @name,
          flat_pack__search_min_characters_value: @min_characters,
          flat_pack__search_debounce_value: @debounce,
          flat_pack__search_items_value: @items
        }
      end

      def toggle_label
        explicit = aria_attributes[:label].presence || aria_attributes["label"].presence
        explicit || fp_t("common.search")
      end

      def input_control_id
        return unless @collapse.active? || modal?

        host_id = html_attributes[:id].presence
        host_id ? "#{host_id}-field" : @generated_input_id
      end

      def modal_dialog_id
        host_id = html_attributes[:id].presence
        host_id ? "#{host_id}-dialog" : @generated_modal_id
      end

      def modal?
        @modal == true
      end

      def wrapper_classes
        classes(
          "fp-search",
          ("fp-search--round" if @round),
          ("fp-search--with-trailing" if trailing?),
          "relative",
          "flex",
          (modal? ? "flex-col" : nil),
          (modal? ? "items-stretch" : "items-center"),
          "w-full",
          max_width_class
        )
      end

      def max_width_class
        MAX_WIDTH_CLASSES.fetch(@max_width)
      end

      def icon_wrapper_classes
        if @collapse.active?
          return classes(
            "fp-search__icon",
            "pointer-events-none",
            "text-[var(--search-icon-color)]"
          )
        end

        classes(
          "absolute",
          "inset-y-0",
          icon_inset_class,
          "flex",
          "items-center",
          "pointer-events-none",
          "text-[var(--search-icon-color)]"
        )
      end

      def icon_inset_class
        ICON_INSET_CLASSES.fetch(@size)
      end

      def clear_inset_class
        insets = icon_anchored_at_end? ? ICON_INSET_CLASSES : CLEAR_INSET_CLASSES
        insets.fetch(@size)
      end

      def icon_anchored_at_end?
        @collapse.active? && @collapse.grow == :start
      end

      def input_attributes
        input_data = {
          flat_pack__search_input_target: "input",
          action: input_action
        }
        input_data[:flat_pack__search_collapse_target] = "input" if @collapse.active?

        attrs = {
          type: "text",
          name: @name,
          value: @value,
          placeholder: @placeholder,
          class: input_classes,
          data: input_data
        }
        attrs[:id] = input_control_id if @collapse.active? || modal?
        attrs[:data][:fp_modal_initial_focus] = true if modal?

        if live_search?
          attrs[:autocomplete] = "off"
          attrs[:data][:flat_pack__search_target] = "input"
          attrs[:aria] = {
            haspopup: "listbox",
            expanded: "false"
          }
        end

        merged = merge_attributes(**attrs.compact)
        return merged unless @in_modal_field

        merged.except(:id).merge(id: input_control_id)
      end

      def input_classes
        classes(
          "fp-search__input",
          "w-full",
          ("min-w-0" if @collapse.active? || trailing? || modal?),
          size_classes,
          "text-[var(--search-input-text-color)]",
          *input_chrome_classes,
          "placeholder:text-[var(--search-input-placeholder-color)]"
        )
      end

      def input_chrome_classes
        return [] if trailing?

        [
          "bg-[var(--search-input-background-color)]",
          "border",
          "border-[var(--search-input-border-color)]",
          "focus:outline-none",
          "focus:ring-2",
          "focus:ring-inset",
          "focus:ring-[var(--search-input-focus-ring-color)]",
          "focus:border-transparent"
        ]
      end

      def size_classes
        SIZES.fetch(@size)
      end

      def icon_size
        ICON_SIZES.fetch(@size)
      end

      def search_glyph_size
        return FlatPack::Button::Component.painted_icon_size(@size) if @collapse.active?

        icon_size
      end

      def clear_button_classes
        classes(
          "absolute",
          clear_inset_class,
          "top-1/2",
          "-translate-y-1/2",
          "h-full",
          "leading-none",
          "cursor-pointer",
          "text-[var(--search-icon-color)]",
          "transition-colors",
          "hover:text-[var(--search-input-text-color)]",
          ("hidden" unless @collapse.active? || @value.present?)
        )
      end

      def wrapper_controller_names
        classes(
          "flat-pack--search-input",
          ("flat-pack--search" if live_search?)
        )
      end

      def input_action
        classes(
          "input->flat-pack--search-input#toggleClearButton",
          ("input->flat-pack--search#search keydown->flat-pack--search#handleKeydown" if live_search?)
        )
      end

      def render_dropdown
        content_tag(:div, **dropdown_attributes) do
          safe_join([
            content_tag(:ul, "", class: results_list_classes, data: {flat_pack__search_target: "results"}, role: "listbox"),
            content_tag(:div, @no_results_text, class: "hidden px-[var(--search-result-padding-x)] py-[var(--search-result-padding-y)] text-sm text-[var(--search-dropdown-muted-text-color)]", data: {flat_pack__search_target: "noResults"}),
            content_tag(:div, fp_t("search.searching"), class: "hidden px-[var(--search-result-padding-x)] py-[var(--search-result-padding-y)] text-sm text-[var(--search-dropdown-muted-text-color)]", data: {flat_pack__search_target: "loading"})
          ])
        end
      end

      def dropdown_attributes
        {
          class: classes(
            "hidden",
            (modal? ? "relative" : "absolute"),
            ("left-0" unless modal?),
            ("right-0" unless modal?),
            ("top-full" unless modal?),
            "mt-2",
            ("z-[var(--z-dropdown)]" unless modal?),
            "rounded-[var(--menu-radius)]",
            "border",
            "border-[var(--search-dropdown-border-color)]",
            "bg-[var(--search-dropdown-background-color)]",
            "shadow-sm",
            ("overflow-hidden" unless modal?),
            "p-[var(--search-menu-padding)]"
          ),
          data: {
            flat_pack__search_target: "dropdown"
          }
        }
      end

      def results_list_classes
        modal? ? nil : "max-h-72 overflow-y-auto"
      end

      def live_search?
        @search_url.present? || @items.any?
      end

      def normalize_items(items)
        Array(items).filter_map do |item|
          next unless item.respond_to?(:to_h)

          hash = item.to_h
          title = hash[:title] || hash["title"]
          next if title.blank?

          normalized = {
            title: title.to_s,
            description: (hash[:description] || hash["description"]).to_s.presence,
            url: hash[:url] || hash["url"]
          }.compact

          hash.each do |key, value|
            name = key.to_s
            next if PASSTHROUGH_SKIP.include?(name)
            next unless passthrough_value?(value)

            normalized[name.to_sym] = value
          end

          normalized
        end
      end

      def passthrough_value?(value)
        return false if value.is_a?(String) && value.blank?

        value.is_a?(String) || value.is_a?(Numeric) || value == true || value == false
      end

      def validate_search_url!(original_url)
        return if @search_url.present?

        raise ArgumentError, "Unsafe search_url detected. Only http, https, mailto, tel protocols and relative URLs are allowed."
      end

      def validate_max_width!
        return if MAX_WIDTH_CLASSES.key?(@max_width)

        raise ArgumentError, "Invalid max_width: #{@max_width}. Must be one of: #{MAX_WIDTH_CLASSES.keys.join(", ")}."
      end

      def validate_size!
        return if SIZES.key?(@size)

        raise ArgumentError, "Invalid size: #{@size}. Must be one of: #{SIZES.keys.join(", ")}."
      end

      def validate_round!
        return if @round == true || @round == false

        raise ArgumentError, "Invalid round: #{@round.inspect}. Must be true or false."
      end

      def validate_submit_on_clear!
        return if @submit_on_clear == true || @submit_on_clear == false

        raise ArgumentError, "Invalid submit_on_clear: #{@submit_on_clear.inspect}. Must be true or false."
      end

      def validate_modal!
        return if @modal == true || @modal == false

        raise ArgumentError, "Invalid modal: #{@modal.inspect}. Must be true or false."
      end

      def validate_modal_collapsible!
        return unless modal? && @collapse.active?

        raise ArgumentError, "modal: true cannot be combined with collapsible: true."
      end
    end
  end
end
