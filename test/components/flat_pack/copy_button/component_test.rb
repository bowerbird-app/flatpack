# frozen_string_literal: true

require "test_helper"

module FlatPack
  module CopyButton
    class ComponentTest < ViewComponent::TestCase
      def test_renders_a_labelled_button_for_a_string
        render_inline(Component.new(text: "sk_live_123", id: "copy-key"))

        assert_selector "span#copy-key.inline-flex[data-controller='flat-pack--clipboard']"
        assert_selector "span[data-flat-pack--clipboard-source-value='text']"
        assert_selector "span[data-flat-pack--clipboard-text-value='sk_live_123']"
        assert_selector "span[data-flat-pack--clipboard-feedback-value='button']"
        assert_selector "span[data-flat-pack--clipboard-timeout-value='2000']"
        refute_selector "span[data-flat-pack--clipboard-target-value]"
        assert_selector "button[type='button'][data-fp-style='default'][data-fp-clipboard-state='idle']"
        assert_selector "button[aria-label='Copy'][data-action='click->flat-pack--clipboard#copy']"
        assert_selector "button.fp-button.fp-copy-button"
        assert_selector "[data-flat-pack--clipboard-target='label']", text: "Copy"
        assert_heroicon "clipboard-document", selector: "[data-icon='idle'] svg"
        assert_heroicon "check", selector: "[data-icon='copied'] svg"
        assert_heroicon "exclamation-circle", selector: "[data-icon='error'] svg"
        assert_selector "[data-flat-pack--clipboard-target='live'][aria-live='polite']", text: ""
        assert_includes page.native.to_html, %(data-flat-pack--clipboard-error-label-value="#{I18n.t("flatpack.clipboard.error_label")}")
      end

      def test_icon_only_keeps_an_accessible_name
        render_inline(Component.new(text: "sk_live_123", icon_only: true, label: "Copy key"))

        assert_selector "button[aria-label='Copy key'].fp-hit-target"
        refute_selector "[data-flat-pack--clipboard-target='label']"
      end

      def test_target_copies_an_element_and_text_wins_when_both_are_set
        render_inline(Component.new(target: "invite-code"))

        assert_selector "span[data-flat-pack--clipboard-source-value='target']"
        assert_selector "span[data-flat-pack--clipboard-target-value='invite-code']"
        refute_selector "span[data-flat-pack--clipboard-text-value]"

        render_inline(Component.new(text: "kept", target: "#invite-code"))

        assert_selector "span[data-flat-pack--clipboard-source-value='text']"
        assert_selector "span[data-flat-pack--clipboard-text-value='kept']"
        refute_selector "span[data-flat-pack--clipboard-target-value]"
      end

      def test_accepts_a_selector_target_and_a_custom_style_and_size
        render_inline(Component.new(target: ".invite", style: :primary, size: :sm, timeout: 0, class: "mt-2"))

        assert_selector "span.mt-2[data-flat-pack--clipboard-target-value='.invite']"
        assert_selector "span[data-flat-pack--clipboard-timeout-value='0']"
        assert_selector "button[data-fp-style='primary'].fp-button-raised"
        assert_includes page.native.to_html, "px-[var(--control-padding-x-sm)]"
      end

      def test_disabled_lands_on_the_button
        render_inline(Component.new(text: "sk_live_123", disabled: true))

        assert_selector "button[disabled]"
        refute_selector "span[disabled]"
      end

      def test_french_label_comes_from_the_locale
        I18n.with_locale(:fr) do
          render_inline(Component.new(text: "bonjour"))
        end

        assert_selector "button[aria-label='Copier']"
        assert_selector "[data-flat-pack--clipboard-target='label']", text: "Copier"
        assert_includes page.native.to_html, 'data-flat-pack--clipboard-copied-label-value="Copié"'
        assert_includes page.native.to_html, 'data-flat-pack--clipboard-error-label-value="Pas copié"'
      end

      def test_requires_text_or_target
        error = assert_raises(ArgumentError) { Component.new }
        assert_match(/text: or target:/, error.message)
      end

      def test_rejects_an_unknown_style_size_and_timeout
        assert_raises(ArgumentError) { Component.new(text: "x", style: :nope) }
        assert_raises(ArgumentError) { Component.new(text: "x", size: :xl) }
        assert_raises(ArgumentError) { Component.new(text: "x", timeout: -1) }
      end

      def test_menu_row_is_a_flat_full_width_copy_control
        component = Component.new(text: "sk_live_123", id: "copy-key", class: "mt-2", label: "Copy key")
        wide = render_inline(component).to_html
        row = Nokogiri::HTML.fragment(component.menu_row)

        assert_includes wide, 'id="copy-key"'
        assert_includes wide, "mt-2"
        assert_nil row.at_css("#copy-key")
        refute_includes row.at_css("span")["class"].to_s, "mt-2"
        assert_equal "flex w-full", row.at_css("span")["class"]
        assert_equal "flat-pack--clipboard", row.at_css("span")["data-controller"]
        button = row.at_css("button")
        assert_includes button["class"], "fp-menu-row"
        assert_includes button["class"], "fp-copy-button"
        refute_includes button["class"].to_s, "fp-button"
        assert_equal "idle", button["data-fp-clipboard-state"]
        assert_equal "Copy key", button["aria-label"]
        assert row.at_css("[data-icon='idle']")
        assert row.at_css("[data-icon='copied']")
        assert row.at_css("[data-icon='error']")
        assert_equal "Copy key", row.at_css("[data-flat-pack--clipboard-target='label']").text
        assert row.at_css("[data-flat-pack--clipboard-target='live'][aria-live='polite']")
      end

      def test_menu_row_does_not_change_the_wide_render
        component = Component.new(text: "sk_live_123", id: "copy-key")
        before = render_inline(component).to_html
        component.menu_row
        after = render_inline(Component.new(text: "sk_live_123", id: "copy-key")).to_html

        assert_equal before, after
        assert_includes before, "fp-button"
        refute_includes before, "fp-menu-row"
      end

      def test_menu_row_keeps_danger_text_token
        component = Component.new(text: "secret", style: :danger)
        render_inline(component)
        row = Nokogiri::HTML.fragment(component.menu_row)

        assert_equal "danger", row.at_css("button")["data-fp-style"]
      end
    end
  end
end
