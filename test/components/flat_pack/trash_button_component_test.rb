# frozen_string_literal: true

require "test_helper"

module FlatPack
  module TrashButton
    class ComponentTest < ViewComponent::TestCase
      def test_renders_icon_only_default_button
        render_inline(Component.new)

        assert_selector ".fp-trash-button[data-controller='flat-pack--trash-button']"
        assert_selector ".fp-trash-button[data-fp-armed='false']"
        assert_selector ".fp-trash-button[data-fp-size='md']"
        assert_selector ".fp-trash-button[data-fp-expand='right']"
        assert_selector ".fp-trash-button[role='group'][aria-label='Trash']"
        assert_selector "button.fp-trash-button__arm[data-fp-style='default'][aria-label='Trash']"
        assert_heroicon "trash", selector: "button.fp-trash-button__arm svg"
        refute_selector "button.fp-trash-button__arm", text: "Trash"
      end

      def test_renders_visible_text_when_provided
        render_inline(Component.new(text: "Trash"))

        assert_selector "button.fp-trash-button__arm", text: "Trash"
        assert_heroicon "trash", selector: "button.fp-trash-button__arm svg"
      end

      def test_confirm_uses_danger_style_and_default_copy
        render_inline(Component.new)

        assert_selector "button.fp-trash-button__confirm-btn[data-fp-style='danger']", text: "Confirm"
        assert_selector "button.fp-trash-button__cancel-btn[data-fp-style='default'][aria-label='Cancel']"
        assert_heroicon "x-mark", selector: "button.fp-trash-button__cancel-btn svg"
      end

      def test_confirm_label_override
        render_inline(Component.new(confirm_label: "Yes, delete"))

        assert_selector "button.fp-trash-button__confirm-btn", text: "Yes, delete"
      end

      def test_sizes_match_button_tokens
        render_inline(Component.new(size: :sm))

        assert_selector ".fp-trash-button[data-fp-size='sm']"
        assert_includes page.native.to_html, "p-[var(--button-icon-only-padding-sm)]"
        assert_includes page.native.to_html, "fp-hit-target"

        render_inline(Component.new(text: "Trash", size: :lg))

        assert_selector ".fp-trash-button[data-fp-size='lg']"
        assert_includes page.native.to_html, "px-[var(--control-padding-x-lg)]"
        assert_includes page.native.to_html, "fp-control-size-lg"
        assert_includes page.native.to_html, "p-[var(--button-icon-only-padding-lg)]"
      end

      def test_cancel_is_icon_only_at_the_same_size
        render_inline(Component.new(text: "Trash", size: :sm))

        assert_selector "button.fp-trash-button__cancel-btn.fp-hit-target[aria-label='Cancel']"
        assert_includes page.native.to_html, "p-[var(--button-icon-only-padding-sm)]"
      end

      def test_styles_lock_shared_height_without_scaling_the_chrome
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        start_at = css.index(".fp-trash-button {")
        stop_at = css.index(".flat-pack-collection-editor {")

        refute_nil start_at
        refute_nil stop_at
        trash = css[start_at...stop_at]

        assert_includes trash, "--fp-trash-button-size"
        assert_includes trash, "height: var(--fp-trash-button-size)"
        assert_includes trash, "max-height: var(--fp-trash-button-size)"
        assert_includes trash, "max-width: var(--fp-trash-button-size)"
        refute_includes trash, "scale("
        refute_includes trash, "transform:"
        assert_includes trash, ".fp-trash-button--menu .fp-trash-button__arm:is(:hover, :focus-visible):not(:disabled)"
        assert_includes trash, "color: var(--color-danger-background-color)"
      end

      def test_armed_starts_in_confirm_state
        render_inline(Component.new(armed: true, timeout: 0))

        assert_selector ".fp-trash-button[data-fp-armed='true']"
        assert_selector ".fp-trash-button__rest[inert]"
        refute_selector ".fp-trash-button__confirm[inert]"
      end

      def test_rest_state_inerts_the_armed_controls
        render_inline(Component.new)

        assert_selector ".fp-trash-button__confirm[inert]"
        assert_selector ".fp-trash-button__cancel-slot[inert]"
        refute_selector ".fp-trash-button__rest[inert]"
      end

      def test_expand_left
        render_inline(Component.new(expand: :left))

        assert_selector ".fp-trash-button[data-fp-expand='left']"
      end

      def test_form_submit_defaults_to_delete
        render_inline(Component.new(url: "/takes/1"))

        assert_selector "form.contents[action='/takes/1'][method='post']"
        assert_selector "form.contents input[name='_method'][value='delete']", visible: :hidden
        assert_selector "form.contents button.fp-trash-button__confirm-btn[type='submit']"
        assert_selector "form.contents[data-turbo='true']"
      end

      def test_form_method_post_skips_override
        render_inline(Component.new(url: "/takes/1", method: :post))

        assert_selector "form.contents[method='post']"
        refute_selector "form.contents input[name='_method']"
      end

      def test_without_url_confirm_is_a_button
        render_inline(Component.new)

        refute_selector "form"
        assert_selector "button.fp-trash-button__confirm-btn[type='button']"
      end

      def test_live_region_and_stimulus_values
        render_inline(Component.new(timeout: 0))

        assert_selector ".sr-only[aria-live='polite']"
        assert_selector ".fp-trash-button[data-flat-pack--trash-button-timeout-value='0']"
        assert_selector ".fp-trash-button[data-flat-pack--trash-button-armed-announcement-value='Confirm to delete']"
        assert_selector ".fp-trash-button[data-flat-pack--trash-button-restored-announcement-value='Delete cancelled']"
      end

      def test_stimulus_actions
        render_inline(Component.new)

        assert_selector "button.fp-trash-button__arm[data-action='click->flat-pack--trash-button#arm']"
        assert_selector "button.fp-trash-button__confirm-btn[data-action='click->flat-pack--trash-button#confirm']"
        assert_selector "button.fp-trash-button__cancel-btn[data-action='click->flat-pack--trash-button#cancel']"
      end

      def test_does_not_change_existing_button_class_names
        render_inline(Component.new(text: "Trash"))

        assert_selector "button.fp-button.fp-button-raised[data-fp-style='default']"
        assert_selector "button.fp-button.fp-button-raised[data-fp-style='danger']"
      end

      def test_rejects_invalid_size
        error = assert_raises(ArgumentError) { Component.new(size: :xl) }
        assert_match(/Invalid size/, error.message)
      end

      def test_rejects_invalid_expand
        error = assert_raises(ArgumentError) { Component.new(expand: :up) }
        assert_match(/Invalid expand/, error.message)
      end

      def test_rejects_invalid_method
        error = assert_raises(ArgumentError) { Component.new(url: "/takes/1", method: :head) }
        assert_match(/Invalid method/, error.message)
      end

      def test_rejects_unsafe_url
        error = assert_raises(ArgumentError) { Component.new(url: "javascript:alert(1)") }
        assert_match(/Unsafe URL/, error.message)
      end

      def test_rejects_negative_timeout
        error = assert_raises(ArgumentError) { Component.new(timeout: -1) }
        assert_match(/timeout/, error.message)
      end

      def test_timeout_false_disables_auto_revert
        render_inline(Component.new(timeout: false))

        assert_selector ".fp-trash-button[data-flat-pack--trash-button-timeout-value='0']"
      end

      def test_style_applies_to_arm_and_cancel_and_keeps_confirm_danger
        render_inline(Component.new(style: :ghost, text: "Trash"))

        assert_selector "button.fp-trash-button__arm[data-fp-style='ghost']"
        assert_selector "button.fp-trash-button__cancel-btn[data-fp-style='ghost']"
        assert_selector "button.fp-trash-button__confirm-btn[data-fp-style='danger']"
      end

      def test_nil_style_is_default
        render_inline(Component.new(style: nil))

        assert_selector "button.fp-trash-button__arm[data-fp-style='default']"
        assert_selector "button.fp-trash-button__cancel-btn[data-fp-style='default']"
      end

      def test_rejects_unknown_style
        error = assert_raises(ArgumentError) { Component.new(style: :stacked) }
        assert_equal FlatPack::Button::StyleRegistry.invalid_style_message(:stacked), error.message
      end

      def test_turbo_frame_top_lands_on_the_confirm_form
        render_inline(Component.new(url: "/takes/1", turbo_frame: "_top"))

        assert_selector "form.contents[data-turbo='true'][data-turbo-frame='_top']"
        assert_selector "form.contents[data-flat-pack--trash-button-target='form']"
      end

      def test_form_data_merges_onto_the_confirm_form
        render_inline(Component.new(
          url: "/takes/1",
          form_data: {turbo_frame: "screen", controller: "take-delete"}
        ))

        assert_selector "form.contents[data-turbo='true'][data-turbo-frame='screen'][data-controller='take-delete']"
        assert_selector "form.contents[data-flat-pack--trash-button-target='form']"
      end

      def test_form_data_can_override_turbo
        render_inline(Component.new(url: "/takes/1", form_data: {turbo: false}))

        assert_selector "form.contents[data-turbo='false']"
        assert_selector "form.contents[data-flat-pack--trash-button-target='form']"
      end

      def test_turbo_frame_wins_over_form_data_frame
        render_inline(Component.new(
          url: "/takes/1",
          turbo_frame: "_top",
          form_data: {turbo_frame: "screen"}
        ))

        assert_selector "form.contents[data-turbo-frame='_top']"
        refute_selector "form.contents[data-turbo-frame='screen']"
      end

      def test_form_data_cannot_drop_the_stimulus_form_target
        render_inline(Component.new(
          url: "/takes/1",
          form_data: {"flat-pack--trash-button-target": "other"}
        ))

        assert_selector "form.contents[data-flat-pack--trash-button-target='form']"
      end

      def test_nil_form_data_keeps_the_default_turbo_form
        render_inline(Component.new(url: "/takes/1", form_data: nil))

        assert_selector "form.contents[data-turbo='true']"
        assert_selector "form.contents[data-flat-pack--trash-button-target='form']"
      end

      def test_rejects_form_data_that_is_not_a_hash
        error = assert_raises(ArgumentError) { Component.new(form_data: "turbo") }
        assert_match(/form_data must be a Hash or nil/, error.message)
      end

      def test_menu_row_is_a_full_width_two_step_row
        component = Component.new(
          url: "/takes/1",
          turbo_frame: "_top",
          form_data: {controller: "take-delete"},
          id: "wide-trash"
        )
        render_inline(component)

        html = component.menu_row
        fragment = Nokogiri::HTML.fragment(html)

        root = fragment.at_css(".fp-trash-button")
        refute_nil root
        assert_equal "true", root["data-fp-menu"]
        assert_equal "true", root["data-flat-pack-dropdown-keep-open"]
        assert_nil root["id"]
        assert fragment.at_css("button.fp-trash-button__arm.fp-menu-row")
        assert_includes fragment.at_css("button.fp-trash-button__arm").text, "Trash"
        refute fragment.at_css("button.fp-trash-button__arm")["class"].to_s.include?("fp-hit-target")
        form = fragment.at_css("form")
        assert_equal "_top", form["data-turbo-frame"]
        assert_equal "take-delete", form["data-controller"]
        assert_equal "form", form["data-flat-pack--trash-button-target"]
        assert fragment.at_css("button.fp-trash-button__confirm-btn[data-fp-style='danger']")
        assert fragment.at_css("button.fp-trash-button__cancel-btn")
        refute_includes html, "window.confirm"
      end

      def test_menu_row_does_not_change_the_wide_render
        component = Component.new(id: "wide-trash")
        render_inline(component)
        component.menu_row

        assert_selector "#wide-trash.fp-trash-button"
        refute_selector ".fp-trash-button--menu"
        assert_selector "button.fp-trash-button__arm.fp-hit-target"
      end
    end
  end
end
