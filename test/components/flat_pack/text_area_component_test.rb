# frozen_string_literal: true

require "test_helper"

module FlatPack
  module TextArea
    class ComponentTest < ViewComponent::TestCase
      def test_renders_textarea_with_name
        render_inline(Component.new(name: "description"))

        assert_selector "textarea[name='description']"
      end

      def test_renders_with_value
        render_inline(Component.new(name: "description", value: "Some text content"))

        assert_selector "textarea", text: "Some text content"
      end

      def test_renders_with_placeholder
        render_inline(Component.new(name: "description", placeholder: "Enter description"))

        assert_selector "textarea[placeholder='Enter description']"
      end

      def test_renders_with_label
        render_inline(Component.new(name: "description", label: "Description"))

        assert_selector "label", text: "Description"
        assert_selector "textarea"
      end

      def test_renders_help_text
        render_inline(Component.new(name: "description", id: "description", help_text: "Keep the description under two paragraphs."))

        assert_selector "p#description_help_text", text: "Keep the description under two paragraphs."
        assert_includes page.native.to_html, "class=\"text-xs text-[var(--surface-muted-content-color)]\""
        assert_selector "textarea[aria-describedby='description_help_text']"
      end

      def test_help_text_renders_before_character_count
        render_inline(Component.new(name: "description", id: "description", help_text: "Keep it brief.", character_count: true, value: "Hello"))

        assert_match(/description_help_text.*description_character_count/m, page.native.to_html)
      end

      def test_label_for_attribute_matches_textarea_id
        render_inline(Component.new(name: "description", label: "Description", id: "user-description"))

        assert_selector "label[for='user-description']"
        assert_selector "textarea#user-description"
      end

      def test_renders_with_default_rows
        render_inline(Component.new(name: "description"))

        assert_selector "textarea[rows='3']"
      end

      def test_renders_with_custom_rows
        render_inline(Component.new(name: "description", rows: 5))

        assert_selector "textarea[rows='5']"
      end

      def test_raises_error_with_invalid_rows
        assert_raises(ArgumentError) do
          Component.new(name: "description", rows: 0)
        end
      end

      def test_raises_error_with_negative_rows
        assert_raises(ArgumentError) do
          Component.new(name: "description", rows: -1)
        end
      end

      def test_has_stimulus_controller
        render_inline(Component.new(name: "description"))

        assert_selector "div[data-controller='flat-pack--text-area']"
        assert_selector "textarea[data-flat-pack--text-area-target='textarea']"
        assert_selector "div[data-flat-pack--text-area-autogrow-value='true']"
        assert_selector "div[data-flat-pack--text-area-submit-on-enter-value='false']"
      end

      def test_has_auto_expand_action
        render_inline(Component.new(name: "description"))

        assert_selector "textarea[data-action='input->flat-pack--text-area#autoExpand input->flat-pack--text-area#updateCharacterCount']"
      end

      def test_can_disable_auto_expand_action
        render_inline(Component.new(name: "description", autogrow: false))

        assert_selector "div[data-flat-pack--text-area-autogrow-value='false']"
        assert_selector "textarea[data-action='input->flat-pack--text-area#updateCharacterCount']"
      end

      def test_can_submit_on_enter
        render_inline(Component.new(name: "description", submit_on_enter: true))

        assert_selector "div[data-flat-pack--text-area-submit-on-enter-value='true']"
        assert_selector "textarea[data-action='input->flat-pack--text-area#autoExpand input->flat-pack--text-area#updateCharacterCount keydown->flat-pack--text-area#handleKeydown']"
      end

      def test_renders_character_count_when_enabled
        render_inline(Component.new(name: "description", character_count: true, value: "Hello"))

        assert_selector "p[id$='_character_count']", text: "5 characters"
      end

      def test_renders_character_count_with_max
        render_inline(Component.new(name: "description", character_count: true, max_characters: 120, value: "Hello"))

        assert_selector "p[id$='_character_count']", text: "5/120 characters"
      end

      def test_renders_character_count_data_attributes
        render_inline(Component.new(
          name: "description",
          character_count: true,
          min_characters: 10,
          max_characters: 200
        ))

        assert_selector "div[data-flat-pack--text-area-character-count-enabled-value='true']"
        assert_selector "div[data-flat-pack--text-area-min-characters-value='10']"
        assert_selector "div[data-flat-pack--text-area-max-characters-value='200']"
      end

      def test_renders_quick_copy_button_and_textarea_actions
        render_inline(Component.new(name: "api_key", value: "abc123", quick_copy: true))

        assert_selector "div[data-controller='flat-pack--text-area']"
        refute_selector "[data-flat-pack--text-area-quick-copy-enabled-value]"
        assert_selector "div.fp-quick-copy[data-controller='flat-pack--clipboard'][data-flat-pack--clipboard-feedback-value='toast'][data-action='click->flat-pack--clipboard#copy']"
        assert_selector "textarea[data-flat-pack--text-area-target='textarea']"
        assert_selector "textarea[data-action='input->flat-pack--text-area#autoExpand input->flat-pack--text-area#updateCharacterCount']"
        assert_selector "button[aria-label='Copy textarea value'][data-flat-pack--clipboard-target='button'].top-2"
        refute_selector "button[data-action]"
        assert_heroicon "clipboard-document"
      end

      def test_combines_character_count_submit_on_enter_and_quick_copy_actions
        render_inline(Component.new(
          name: "description",
          character_count: true,
          submit_on_enter: true,
          quick_copy: true
        ))

        assert_selector "div[data-flat-pack--text-area-character-count-enabled-value='true']"
        assert_selector "div.fp-quick-copy[data-controller='flat-pack--clipboard']"
        assert_selector "textarea[data-action='input->flat-pack--text-area#autoExpand input->flat-pack--text-area#updateCharacterCount keydown->flat-pack--text-area#handleKeydown']"
      end

      def test_quick_copy_button_is_disabled_with_disabled_textarea
        render_inline(Component.new(name: "api_key", value: "abc123", quick_copy: true, disabled: true))

        assert_selector "button[disabled][aria-label='Copy textarea value']"
      end

      def test_quick_copy_renders_readonly_textarea
        render_inline(Component.new(name: "api_key", value: "abc123", quick_copy: true))

        assert_selector "textarea[readonly]"
      end

      def test_quick_copy_is_not_applied_in_rich_text_mode
        render_inline(Component.new(name: "body", value: "<p>Hello</p>", quick_copy: true, rich_text: true))

        assert_selector "div[data-controller='flat-pack--tiptap']"
        refute_selector "button[aria-label='Copy textarea value']"
        refute_selector "textarea[readonly]"
      end

      def test_rich_text_help_text_exposes_tiptap_description_id
        render_inline(Component.new(name: "body", id: "body", help_text: "Use plain language.", rich_text: true))

        assert_selector "p#body_help_text", text: "Use plain language."
        assert_selector "div[data-controller='flat-pack--tiptap'][data-flat-pack--tiptap-help-text-id-value='body_help_text']"
      end

      def test_does_not_render_character_count_when_disabled
        render_inline(Component.new(name: "description", character_count: false))

        refute_selector "p[id$='_character_count']"
      end

      def test_raises_error_with_negative_min_characters
        assert_raises(ArgumentError) do
          Component.new(name: "description", character_count: true, min_characters: -1)
        end
      end

      def test_raises_error_with_negative_max_characters
        assert_raises(ArgumentError) do
          Component.new(name: "description", character_count: true, max_characters: -1)
        end
      end

      def test_raises_error_when_min_is_greater_than_max
        assert_raises(ArgumentError) do
          Component.new(name: "description", character_count: true, min_characters: 120, max_characters: 100)
        end
      end

      def test_has_resize_none_class
        render_inline(Component.new(name: "description"))

        html = page.native.to_html
        assert_includes html, "resize-none"
      end

      def test_renders_disabled_textarea
        render_inline(Component.new(name: "description", disabled: true))

        assert_selector "textarea[disabled]"
      end

      def test_renders_required_textarea
        render_inline(Component.new(name: "description", required: true))

        assert_selector "textarea[required]"
      end

      def test_renders_with_error
        render_inline(Component.new(name: "description", error: "Description is required"))

        assert_selector "p", text: "Description is required"
        assert_selector "textarea[aria-invalid='true']"
        assert_selector "textarea[aria-describedby]"
      end

      def test_error_styles_applied
        render_inline(Component.new(name: "description", error: "Invalid"))

        html = page.native.to_html
        assert_includes html, "border-[var(--color-error)]"
      end

      def test_renders_with_custom_class
        render_inline(Component.new(name: "description", class: "custom-textarea"))

        assert_selector "textarea.custom-textarea"
      end

      def test_renders_with_data_attributes
        render_inline(Component.new(name: "description", data: {maxlength: "500"}))

        assert_selector "textarea[data-maxlength='500']"
      end

      def test_has_base_flat_pack_input_class
        render_inline(Component.new(name: "description"))

        assert_selector "textarea.flat-pack-input"
        html = page.native.to_html
        assert_includes html, "border-[var(--surface-border-color)]"
        assert_match(/flat-pack-input[^"]*\bborder\b/, html)
      end

      def test_has_wrapper_class
        render_inline(Component.new(name: "description"))

        assert_selector "div.flat-pack-input-wrapper"
      end

      def test_raises_error_without_name
        assert_raises(ArgumentError) do
          Component.new(name: nil)
        end
      end

      def test_raises_error_with_empty_name
        assert_raises(ArgumentError) do
          Component.new(name: "")
        end
      end

      def test_sanitizes_dangerous_attributes
        render_inline(Component.new(name: "description", onclick: "alert('xss')"))

        refute_selector "textarea[onclick]"
      end

      def test_renders_with_all_parameters
        render_inline(Component.new(
          name: "description",
          value: "Initial text",
          placeholder: "Enter text",
          disabled: false,
          required: true,
          label: "Description",
          rows: 5,
          class: "custom"
        ))

        assert_selector "label", text: "Description"
        assert_selector "textarea[name='description']", text: "Initial text"
        assert_selector "textarea[placeholder='Enter text']"
        assert_selector "textarea[required]"
        assert_selector "textarea[rows='5']"
        assert_selector "textarea.custom"
      end

      def test_default_variant_keeps_form_control_tokens
        render_inline(Component.new(name: "description"))

        html = page.native.to_html
        assert_includes html, "rounded-[var(--form-control-radius)]"
        assert_includes html, "py-[var(--form-control-padding-y)]"
        refute_includes html, "rounded-[var(--chat-composer-radius)]"
        refute_includes html, "min-h-[var(--chat-composer-control-height)]"
        refute_selector "[data-flat-pack--text-area-chat-value]"
        assert_selector "textarea[rows='3']"
      end

      def test_chat_variant_uses_composer_tokens
        render_inline(Component.new(name: "chat[message]", variant: :chat, placeholder: "Write a message..."))

        html = page.native.to_html
        assert_selector "textarea[name='chat[message]'][rows='1'][placeholder='Write a message...']"
        assert_selector "div[data-flat-pack--text-area-autogrow-value='true']"
        assert_selector "div[data-flat-pack--text-area-chat-value='true']"
        assert_includes html, "min-h-[var(--chat-composer-control-height)]"
        assert_includes html, "max-h-32"
        assert_includes html, "rounded-[var(--chat-composer-radius)]"
        assert_includes html, "border-[var(--chat-input-border-color)]"
        assert_includes html, "bg-[var(--chat-input-background-color)]"
        assert_includes html, "px-4"
        assert_includes html, "py-[var(--chat-composer-control-padding-y)]"
        assert_includes html, "leading-5"
        assert_includes html, "text-[var(--chat-input-text-color)]"
        assert_includes html, "placeholder:text-[var(--chat-input-placeholder-color)]"
        assert_includes html, "focus:ring-[var(--chat-input-focus-ring-color)]"
        refute_includes html, "rounded-[var(--form-control-radius)]"
        refute_includes html, "py-[var(--form-control-padding-y)]"
        refute_includes html, "px-[var(--form-control-padding-x)]"
      end

      def test_chat_variant_keeps_explicit_rows_and_autogrow_off
        render_inline(Component.new(name: "chat[message]", variant: :chat, rows: 3, autogrow: false))

        assert_selector "textarea[rows='3']"
        assert_selector "div[data-flat-pack--text-area-autogrow-value='false']"
      end

      def test_chat_variant_error_keeps_error_border
        render_inline(Component.new(name: "chat[message]", variant: :chat, error: "Required"))

        html = page.native.to_html
        assert_includes html, "border-[var(--color-error)]"
        refute_includes html, "border-[var(--chat-input-border-color)]"
        assert_includes html, "rounded-[var(--chat-composer-radius)]"
      end

      def test_chat_variant_accepts_string_name
        render_inline(Component.new(name: "chat[message]", variant: "chat"))

        html = page.native.to_html
        assert_includes html, "rounded-[var(--chat-composer-radius)]"
      end

      def test_raises_error_with_invalid_variant
        error = assert_raises(ArgumentError) do
          Component.new(name: "description", variant: :pill)
        end

        assert_equal "Invalid variant: pill. Must be one of: default, chat", error.message
      end

      def test_raises_error_when_chat_variant_uses_cell_chrome
        error = assert_raises(ArgumentError) do
          Component.new(name: "description", variant: :chat, chrome: :cell)
        end

        assert_equal "variant: :chat is not compatible with chrome: :cell", error.message
      end
    end
  end
end
