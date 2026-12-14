# frozen_string_literal: true

module FlatPack
  module TextArea
    class Component < FlatPack::BaseComponent
      include FlatPack::FormField::ControlStyles
      include FlatPack::Clipboard::QuickCopy

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "text-[var(--color-error)]" "border-[var(--color-error)]"
      # "min-h-[var(--chat-composer-control-height)]" "max-h-32"
      # "rounded-[var(--chat-composer-radius)]"
      # "border-[var(--chat-input-border-color)]"
      # "bg-[var(--chat-input-background-color)]"
      # "px-4" "py-[var(--chat-composer-control-padding-y)]" "leading-5"
      # "text-[var(--chat-input-text-color)]"
      # "placeholder:text-[var(--chat-input-placeholder-color)]"
      # "focus:ring-[var(--chat-input-focus-ring-color)]"

      VARIANTS = %i[default chat].freeze

      def initialize(
        name:,
        value: nil,
        placeholder: nil,
        disabled: false,
        required: false,
        label: nil,
        error: nil,
        help_text: nil,
        rows: nil,
        autogrow: true,
        submit_on_enter: false,
        character_count: false,
        quick_copy: false,
        min_characters: nil,
        max_characters: nil,
        rich_text: false,
        rich_text_options: {},
        chrome: :field,
        variant: :default,
        **system_arguments
      )
        raise ArgumentError, "TextArea does not accept round:" if system_arguments.key?(:round)
        raise ArgumentError, "TextArea does not accept size:" if system_arguments.key?(:size)

        assign_control_chrome!(chrome)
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
        @variant = (variant.presence || :default).to_s.to_sym
        @rows = rows.nil? ? default_rows : rows
        @autogrow = autogrow
        @submit_on_enter = submit_on_enter
        @character_count = character_count
        @quick_copy = quick_copy
        @min_characters = min_characters
        @max_characters = max_characters
        @rich_text = rich_text

        # Build and validate rich text options early so consumers get clear feedback.
        @rich_text_options = @rich_text ? RichTextOptions.new(rich_text_options) : nil

        validate_name!
        validate_variant!
        validate_chat_chrome!
        validate_rows! unless @rich_text
        validate_character_limits! unless @rich_text
      end

      def call
        render FlatPack::FormField::Component.new(
          label: @label,
          error: @error,
          help_text: @help_text,
          field_id: field_id,
          help_text_class: help_text_classes,
          **wrapper_attributes
        ) do |field|
          if @rich_text
            field.with_control { render_rich_text_editor_surface }
            field.with_after_help { render_rich_text_character_count } if rich_text_character_count?
          else
            field.with_control { render_textarea }
            field.with_after_help { render_character_count } if @character_count
          end
        end
      end

      private

      # ── Shared helpers used in both modes ────────────────────────────────────

      def render_textarea
        field = content_tag(:textarea, @value, **textarea_attributes)
        return field unless @quick_copy

        render_quick_copy_field(
          target_id: field_id,
          button_label: fp_t("text.copy_textarea"),
          disabled: @disabled,
          button_position: :top
        ) { field }
      end

      def textarea_attributes
        attrs = {
          name: @name,
          id: field_id,
          placeholder: @placeholder,
          disabled: @disabled,
          readonly: @quick_copy,
          required: @required,
          rows: @rows,
          class: textarea_classes,
          data: {
            flat_pack__text_area_target: "textarea",
            action: textarea_actions
          }.compact
        }

        describedby = describedby_tokens((help_text_id if @help_text), (error_id if @error))
        attrs[:aria] = describedby.present? ? {describedby: describedby} : {}
        attrs[:aria][:invalid] = "true" if @error

        merge_attributes(**apply_default_validation(attrs.compact, error_id: error_id, has_error: @error.present?))
      end

      # ── Plain textarea mode ──────────────────────────────────────────────────

      def render_character_count
        return unless @character_count

        content_tag(
          :p,
          character_count_text,
          id: character_count_id,
          class: character_count_classes,
          data: {flat_pack__text_area_target: "count"}
        )
      end

      # ── Rich text editor mode ────────────────────────────────────────────────

      # Renders the full rich-text editor scaffold: toolbar, editor surface,
      # bubble/floating menu containers, and the hidden submission field.
      # All containers are populated by the TipTap Stimulus controller
      # (flat-pack--tiptap) after TipTap is initialized client-side.
      def render_rich_text_editor_surface
        safe_join([
          render_rich_text_toolbar_region,
          render_rich_text_editor_container,
          render_bubble_menu_region,
          render_floating_menu_region,
          render_rich_text_hidden_field
        ].compact)
      end

      # Empty toolbar container — JavaScript populates buttons based on preset.
      def render_rich_text_toolbar_region
        return if @rich_text_options.options[:toolbar] == :none

        content_tag(
          :div,
          "",
          class: "flat-pack-richtext-toolbar",
          role: "toolbar",
          data: {flat_pack__tiptap_target: "toolbar"},
          aria: {label: fp_t("text.formatting_toolbar")}
        )
      end

      # The container where TipTap mounts the ProseMirror contenteditable surface.
      def render_rich_text_editor_container
        content_tag(
          :div,
          "",
          class: rich_text_editor_container_classes,
          data: {flat_pack__tiptap_target: "editorContainer"}
        )
      end

      # Shown by TipTap's BubbleMenu extension when text is selected.
      def render_bubble_menu_region
        return unless @rich_text_options.options[:bubble_menu]

        content_tag(
          :div,
          "",
          class: "flat-pack-richtext-bubble-menu",
          data: {flat_pack__tiptap_target: "bubbleMenu"}
        )
      end

      # Shown by TipTap's FloatingMenu extension at empty paragraphs.
      def render_floating_menu_region
        return unless @rich_text_options.options[:floating_menu]

        content_tag(
          :div,
          "",
          class: "flat-pack-richtext-floating-menu",
          data: {flat_pack__tiptap_target: "floatingMenu"}
        )
      end

      # Character count display updated by TipTap's CharacterCount extension.
      # Enabled when character_count is set via component prop OR rich_text_options.
      def render_rich_text_character_count
        return unless @character_count || @rich_text_options.options[:character_count]

        content_tag(
          :p,
          fp_t("text.characters", count: 0),
          id: character_count_id,
          class: character_count_classes,
          data: {flat_pack__tiptap_target: "characterCount"}
        )
      end

      # Hidden input synchronized by the TipTap controller; the actual form field.
      def render_rich_text_hidden_field
        attrs = {
          type: "hidden",
          name: @name,
          id: "#{field_id}_hidden",
          value: (@value || "").to_s,
          data: {flat_pack__tiptap_target: "hiddenField"}
        }
        attrs[:disabled] = true if @disabled
        tag.input(**attrs)
      end

      # ── Wrapper attributes dispatched by mode ────────────────────────────────

      def wrapper_attributes
        @rich_text ? rich_text_wrapper_attributes : plain_textarea_wrapper_attributes
      end

      def plain_textarea_wrapper_attributes
        {
          class: wrapper_classes,
          data: {
            controller: "flat-pack--text-area",
            flat_pack__text_area_autogrow_value: @autogrow,
            flat_pack__text_area_submit_on_enter_value: @submit_on_enter,
            flat_pack__text_area_min_characters_value: @min_characters,
            flat_pack__text_area_max_characters_value: @max_characters,
            flat_pack__text_area_character_count_enabled_value: @character_count,
            flat_pack__text_area_chat_value: (true if chat_variant?)
          }.compact
        }
      end

      def rich_text_wrapper_attributes
        opts_json = @rich_text_options.for_json.to_json

        data_attrs = {
          controller: "flat-pack--tiptap",
          flat_pack__tiptap_options_value: opts_json,
          flat_pack__tiptap_editor_id_value: field_id,
          flat_pack__tiptap_placeholder_value: @placeholder,
          flat_pack__tiptap_disabled_value: @disabled,
          flat_pack__tiptap_required_value: @required,
          flat_pack__tiptap_has_error_value: @error.present?,
          flat_pack__tiptap_error_id_value: @error.present? ? error_id : nil,
          flat_pack__tiptap_help_text_id_value: @help_text.present? ? help_text_id : nil,
          flat_pack__tiptap_value_value: (@value || "").to_s
        }.compact

        {class: rich_text_wrapper_classes, data: data_attrs}
      end

      # ── CSS class helpers ────────────────────────────────────────────────────

      def wrapper_classes
        "flat-pack-input-wrapper"
      end

      def rich_text_wrapper_classes
        base = ["flat-pack-input-wrapper", "flat-pack-richtext-wrapper"]
        base << "flat-pack-richtext--error" if @error.present?
        base << "flat-pack-richtext--disabled" if @disabled
        base << "flat-pack-richtext--required" if @required
        classes(*base, @custom_class)
      end

      def rich_text_editor_container_classes
        if cell_chrome?
          return classes(
            "flat-pack-richtext-editor",
            "flat-pack-richtext-editor--cell",
            "border-0",
            "bg-transparent",
            "rounded-none",
            *form_control_padding_classes
          )
        end

        classes(
          "flat-pack-richtext-editor",
          *form_control_border_classes(error: @error),
          *form_control_padding_classes,
          *chat_variant_classes
        )
      end

      def textarea_classes
        form_control_classes(
          error: @error,
          custom_class: @custom_class,
          extra: [
            "resize-none",
            (@quick_copy ? "pr-10" : nil),
            *chat_variant_classes
          ].compact
        )
      end

      def chat_variant?
        @variant == :chat
      end

      def default_rows
        chat_variant? ? 1 : 3
      end

      def chat_variant_classes
        return [] unless chat_variant?

        [
          "min-h-[var(--chat-composer-control-height)]",
          "max-h-32",
          "rounded-[var(--chat-composer-radius)]",
          (@error ? nil : "border-[var(--chat-input-border-color)]"),
          "bg-[var(--chat-input-background-color)]",
          "px-4",
          "py-[var(--chat-composer-control-padding-y)]",
          "leading-5",
          "text-[var(--chat-input-text-color)]",
          "placeholder:text-[var(--chat-input-placeholder-color)]",
          "focus:ring-[var(--chat-input-focus-ring-color)]"
        ].compact
      end

      def character_count_classes
        "mt-1 text-xs text-[var(--surface-muted-content-color)]"
      end

      def help_text_classes
        "text-xs text-[var(--surface-muted-content-color)]"
      end

      def rich_text_character_count?
        @character_count || @rich_text_options.options[:character_count]
      end

      # ── ID helpers ───────────────────────────────────────────────────────────

      # Unified field ID for the label `for` attribute in both modes.
      # In rich text mode, this ID is passed to JS which sets it as the
      # editorProps id on the ProseMirror element for label-to-editor association.
      def field_id
        @field_id ||= @system_arguments[:id] ||
          "#{@name.to_s.gsub(/[^a-zA-Z0-9_-]/, "_")}_#{SecureRandom.hex(4)}"
      end

      # Backward-compatible alias so plain-textarea internal methods still work.
      alias_method :textarea_id, :field_id

      def error_id
        "#{field_id}_error"
      end

      def character_count_id
        "#{field_id}_character_count"
      end

      def help_text_id
        "#{field_id}_help_text"
      end

      def character_count_text
        count = (@value || "").to_s.length

        if @max_characters
          fp_t("text.characters_with_limit", count: count, limit: @max_characters)
        else
          fp_t("text.characters", count: count)
        end
      end

      def validate_name!
        raise ArgumentError, "name is required" if @name.nil? || @name.to_s.strip.empty?
      end

      def validate_variant!
        return if VARIANTS.include?(@variant)

        raise ArgumentError, "Invalid variant: #{@variant}. Must be one of: #{VARIANTS.join(", ")}"
      end

      def validate_chat_chrome!
        return unless chat_variant? && cell_chrome?

        raise ArgumentError, "variant: :chat is not compatible with chrome: :cell"
      end

      def textarea_actions
        actions = ["input->flat-pack--text-area#updateCharacterCount"]
        actions.unshift("input->flat-pack--text-area#autoExpand") if @autogrow
        actions << "keydown->flat-pack--text-area#handleKeydown" if @submit_on_enter
        actions.join(" ")
      end

      def validate_rows!
        raise ArgumentError, "rows must be a positive integer" if @rows.to_i <= 0
      end

      def validate_character_limits!
        return unless @character_count

        if @min_characters&.to_i&.negative?
          raise ArgumentError, "min_characters must be 0 or greater"
        end

        if @max_characters&.to_i&.negative?
          raise ArgumentError, "max_characters must be 0 or greater"
        end

        if @min_characters && @max_characters && @min_characters.to_i > @max_characters.to_i
          raise ArgumentError, "min_characters must be less than or equal to max_characters"
        end
      end
    end
  end
end
