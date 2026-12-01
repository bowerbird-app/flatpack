# frozen_string_literal: true

module FlatPack
  # Interface copy for kit chrome. Keys live under `flatpack.*`.
  # Hosts override any key in their own locale files. A flatpack key the
  # active locale does not define uses the English string. Explicit component
  # props still win over these defaults.
  module Copy
    NAMESPACE = "flatpack"
    ENGLISH_LOCALE = :en
    OMITTED = Object.new.freeze

    JS_KEYS = %w[
      password.show
      password.hide
      chip.remove
      collection_editor.already_joined
      collection_editor.create_failed
      collection_editor.load_failed
      collection_editor.save_failed
      collection_editor.remove_named
      collection_editor.reorder_named
      collection_editor.moved
      collection_editor.moved_row
      collection_editor.new_item
      collection_editor.edit_named
      collection_editor.create
      collection_editor.new_record
      collection_editor.record
      combobox.empty
      combobox.error
      combobox.searching
      combobox.type_to_search
      common.edit
      common.save
      select.remove
      search.result_fallback
      picker.untitled
      picker.results_loaded
      picker.preview
      picker.item
      picker.record_badge
      pagination.error_loading
      pagination.loading
      file_input.size_exceeded
      file_input.size_bytes
      file_input.size_kilobytes
      file_input.size_megabytes
      form.please_select
      form.invalid_selection
      form.invalid_value
      text.characters
      text.characters_with_limit
      rich_text.placeholder
      rich_text.anonymous
      rich_text.insert_content
      rich_text.bold
      rich_text.italic
      rich_text.underline
      rich_text.strikethrough
      rich_text.inline_code
      rich_text.highlight
      rich_text.heading_1
      rich_text.heading_2
      rich_text.heading_3
      rich_text.bullet_list
      rich_text.numbered_list
      rich_text.task_list
      rich_text.blockquote
      rich_text.align_left
      rich_text.align_center
      rich_text.align_right
      rich_text.insert_link
      rich_text.link
      rich_text.insert_image
      rich_text.insert_table
      rich_text.undo
      rich_text.redo
      rich_text.link_placeholder
      rich_text.apply
      rich_text.remove
      rich_text.image_placeholder
      rich_text.insert
      rich_text.upload_from_computer
      rich_text.uploading
      rich_text.upload_failed
      rich_text.upload_failed_connection
      rich_text.enter_link_url
      rich_text.text_formatting
      rich_text.or_upload
      rich_text.upload_image_file
      timestamp.just_now
      timestamp.a_min_ago
      timestamp.minutes_ago
      timestamp.hours_ago
      timestamp.yesterday
      timestamp.days_ago
      timestamp.weeks_ago
      timestamp.months_ago
      timestamp.short_a_min_ago
      timestamp.short_min_ago
      timestamp.short_hr_ago
      timestamp.short_yesterday
      timestamp.short_d_ago
      timestamp.short_wk_ago
      timestamp.short_mo_ago
      inline_edit.saving
      inline_edit.saved
      inline_edit.required
      inline_edit.too_long
      inline_edit.save_failed
      content_editor.image_upload_failed
      content_editor.edit_url
      content_editor.enter_url
      content_editor.save_failed
      date_picker.summary
      chat.you
      chat.attachment
      chat.sending
      chat.failed
      clipboard.nothing
      clipboard.copied
      clipboard.unable
      clipboard.copy
      clipboard.copied_label
      clipboard.error_label
    ].freeze

    module_function

    def t(key, **options)
      if options.key?(:scope)
        raise ArgumentError, "FlatPack::Copy.t does not take scope. The key is already under flatpack."
      end

      full_key = "#{NAMESPACE}.#{key}"
      locale = (options[:locale] || I18n.locale).to_sym

      if english_fallback?(full_key, locale, options)
        return ActiveSupport::Notifications.instrument("fallback.flat_pack_copy", key: full_key, locale: locale) do
          I18n.t(full_key, **options, locale: ENGLISH_LOCALE)
        end
      end

      I18n.t(full_key, **options)
    end

    # Omitted keywords use the locale default. `nil` and other values, including
    # a blank string, are explicit overrides.
    def text(given, key, **options)
      given.equal?(OMITTED) ? t(key, **options) : given
    end

    def interpolate(template, **variables)
      template.to_s.gsub(/%\{(\w+)\}/) { |_| variables[Regexp.last_match(1).to_sym].to_s }
    end

    def js_payload
      JS_KEYS.each_with_object({}) do |key, payload|
        payload[key] = t(key)
      end
    end

    class << self
      private

      # An explicit default is the caller's missing-key answer, so I18n keeps
      # it. A key missing in English too falls through to I18n, which still
      # raises when the host raises on missing translations. `t` builds the
      # key as `flatpack.*` and rejects `scope:`, so this lookup cannot leave
      # that namespace.
      def english_fallback?(full_key, locale, options)
        return false if locale == ENGLISH_LOCALE
        return false if options.key?(:default) && !options[:default].nil?

        !translation_present?(full_key, locale) &&
          translation_present?(full_key, ENGLISH_LOCALE)
      end

      def translation_present?(full_key, locale)
        I18n.exists?(full_key, locale)
      end
    end
  end
end
