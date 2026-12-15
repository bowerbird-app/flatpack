# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Modal
    class ScreenTest < ViewComponent::TestCase
      def test_renders_matching_turbo_frame_and_title
        render_inline(Screen.new(modal_id: "gallery-editor", title: "Edit image")) do
          "Caption field"
        end

        assert_selector "turbo-frame#gallery-editor-screen"
        assert_selector "[data-fp-screen][data-title='Edit image']"
        assert_text "Caption field"
        assert_equal Component.screen_frame_id("gallery-editor"), "gallery-editor-screen"
      end

      def test_renders_header_actions_and_footer_slots
        render_inline(Screen.new(modal_id: "gallery-editor", title: "Edit image")) do |screen|
          screen.header_actions { "Preview" }
          screen.footer { "Save" }
          "Body"
        end

        assert_selector "[data-fp-screen-header-actions]", text: "Preview"
        assert_selector "[data-fp-screen-footer]", text: "Save"
        assert_text "Body"
      end

      def test_helper_is_defined
        assert_includes FlatPack::ModalHelper.instance_methods, :flat_pack_modal_screen
      end

      def test_requires_modal_id_and_title
        assert_raises(ArgumentError) { Screen.new(title: "Gallery") }
        assert_raises(ArgumentError) { Screen.new(modal_id: "gallery-editor") }
      end

      def test_page_nav_off_ignores_registrations
        register_share
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: false)) { "List" }

        assert_text "List"
        refute_selector "[data-fp-screen-header-actions]"
        refute_selector ".fp-button-group-menu"
        refute_text "Share"
      end

      def test_omitted_page_nav_matches_the_flag_off
        register_share
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender")) { "List" }

        refute_selector "[data-fp-screen-header-actions]"
        refute_text "Share"
      end

      def test_page_nav_draws_the_default_bucket_with_page_layout_styles
        register_share
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true)) { "List" }

        assert_selector "[data-fp-screen-header-actions] .fp-button-group-menu[data-collapse-at='768']"
        assert_selector "[data-fp-screen-header-actions] a[data-fp-style=primary]", text: "Share"
        assert_text "List"
      end

      def test_page_nav_from_reads_that_bucket_only
        view = register_share
        view.register_page_nav "Notes", "/notes", role: :secondary, into: :notes
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true, page_nav_from: :notes)) { "List" }

        assert_selector "a[data-fp-style=secondary]", text: "Notes"
        refute_text "Share"
      end

      def test_explicit_header_actions_come_before_the_registered_group
        register_share
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true)) do |screen|
          screen.header_actions { "Preview" }
          "List"
        end

        slot = page.find("[data-fp-screen-header-actions]")
        assert slot.text.index("Preview") < slot.text.index("Share")
      end

      def test_empty_registrations_render_nothing
        clear_page_nav
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true)) { "List" }

        assert_text "List"
        refute_selector "[data-fp-screen-header-actions]"
        refute_selector ".fp-button-group"
      end

      def test_empty_bucket_still_renders_explicit_header_actions
        clear_page_nav
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true)) do |screen|
          screen.header_actions { "Preview" }
          "List"
        end

        assert_selector "[data-fp-screen-header-actions]", text: "Preview"
        refute_selector ".fp-button-group"
      end

      def test_page_nav_must_be_boolean
        error = assert_raises(ArgumentError) { Screen.new(modal_id: "weekender", title: "Weekender", page_nav: "yes") }
        assert_equal "page_nav must be true or false", error.message
      end

      def test_page_nav_false_ignores_a_blank_bucket
        screen = Screen.new(modal_id: "weekender", title: "Weekender", page_nav: false, page_nav_from: "")
        assert_instance_of Screen, screen
      end

      def test_page_nav_true_rejects_a_blank_bucket
        error = assert_raises(ArgumentError) do
          render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true, page_nav_from: "")) { "List" }
        end
        assert_equal "page nav bucket needs a name", error.message
      end

      def test_helper_draws_the_registered_group
        register_share
        html = vc_test_controller.view_context.flat_pack_modal_screen(
          modal_id: "weekender",
          title: "Weekender",
          page_nav: true
        ) { "List" }

        assert_includes html, "Share"
        assert_includes html, "data-fp-screen-header-actions"
        assert_includes html, "data-collapse-at=\"768\""
      end

      private

      def register_share
        view = clear_page_nav
        view.register_page_nav "Share", "/share", role: :primary, icon: :share
        view
      end

      def clear_page_nav
        vc_test_controller.request.env.delete(PageNavRegistryHelper::REQUEST_KEY)
        vc_test_controller.view_context
      end
    end
  end
end
