# frozen_string_literal: true

module FlatPack
  # One Turbo Stream action that closes a modal and, when asked, appends a toast.
  module ModalStream
    TOAST_KEYS = %i[text style].freeze

    module TagBuilder
      def flat_pack_modal_close(target, toast: nil)
        turbo_stream_action_tag(
          "flat_pack_modal_close",
          target: target.to_s,
          template: flat_pack_modal_close_template(toast)
        )
      end

      private

      def flat_pack_modal_close_template(toast)
        return "".html_safe if toast.nil?

        FlatPack::Toast::Component.new(
          **FlatPack::ModalStream.toast_options(toast)
        ).render_in(@view_context)
      end
    end

    def self.toast_options(toast)
      attributes = toast_attributes(toast)
      text = plain_text(attributes[:text])
      raise ArgumentError, "text is required" if text.blank?

      options = {text: text}
      options[:style] = attributes[:style] if attributes.key?(:style)
      options
    end

    def self.toast_attributes(toast)
      unless toast.respond_to?(:to_hash)
        raise ArgumentError, "toast must be a Hash"
      end

      normalized = toast.to_hash.each_with_object({}) do |(key, value), result|
        result[key.to_sym] = value
      end
      unknown = normalized.keys - TOAST_KEYS
      if unknown.any?
        raise ArgumentError, "Unknown toast keys: #{unknown.sort.join(", ")}"
      end

      normalized
    end
    private_class_method :toast_attributes

    def self.plain_text(text)
      string = text.is_a?(String) ? text : text.to_s
      plain = String.new(string)
      plain = String.new(plain.to_str) if plain.respond_to?(:html_safe?) && plain.html_safe?
      plain
    end
    private_class_method :plain_text
  end
end
