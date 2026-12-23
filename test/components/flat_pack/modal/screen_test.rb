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
        omitted = rendered_content

        render_inline(Screen.new(
          modal_id: "weekender",
          title: "Weekender",
          page_nav: false,
          styles: PageNavRoleStyles::SOLID,
          style: :primary,
          variant: :joined
        )) { "List" }

        assert_equal omitted, rendered_content
        refute_includes omitted, "data-fp-screen-header-actions"
        refute_includes omitted, "fp-button-group"
        refute_includes omitted, "Share"
      end

      def test_page_nav_defaults_to_ghost_md_outlined_menu
        view = register_share
        view.register_page_nav "Delete", "/delete", role: :destructive
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true)) { "List" }

        assert_selector "[data-fp-screen-header-actions] .fp-button-group-menu[data-collapse-at='768']"
        assert_selector "[data-fp-screen-header-actions] .fp-button-group-menu__row.fp-button-group--outlined[data-fp-style=default]"
        assert_selector "[data-fp-screen-header-actions] a[data-fp-style=ghost].fp-control-size-md", text: "Share"
        assert_selector "[data-fp-screen-header-actions] a[data-fp-style=danger].fp-control-size-md", text: "Delete"
        refute_selector "[data-fp-screen-header-actions] .fp-control-size-sm"
        assert_selector "[data-fp-screen-header-actions] .fp-button-group-menu__trigger[aria-label=Menu]"
        refute_selector "[data-fp-screen-header-actions] button[aria-label=Close]"
        assert_text "List"
      end

      def test_page_nav_forwards_styles_and_variant
        register_share
        render_inline(Screen.new(
          modal_id: "weekender",
          title: "Weekender",
          page_nav: true,
          styles: PageNavRoleStyles::SOLID,
          variant: :joined
        )) { "List" }

        assert_selector "[data-fp-screen-header-actions] a[data-fp-style=primary].fp-control-size-sm", text: "Share"
        refute_selector ".fp-button-group--outlined"
      end

      def test_page_nav_forwards_style_onto_the_outlined_group
        register_share
        render_inline(Screen.new(
          modal_id: "weekender",
          title: "Weekender",
          page_nav: true,
          style: :ghost
        )) { "List" }

        assert_selector "[data-fp-screen-header-actions] .fp-button-group--outlined[data-fp-style=ghost]"
        assert_selector "[data-fp-screen-header-actions] a[data-fp-style=ghost]", text: "Share"
      end

      def test_page_nav_rejects_an_unknown_variant
        register_share
        error = assert_raises(ArgumentError) do
          render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true, variant: :stacked)) { "List" }
        end
        assert_equal "variant must be :joined or :outlined", error.message
      end

      def test_page_nav_from_reads_that_bucket_only
        view = register_share
        view.register_page_nav "Notes", "/notes", role: :secondary, into: :notes
        render_inline(Screen.new(modal_id: "weekender", title: "Weekender", page_nav: true, page_nav_from: :notes)) { "List" }

        assert_selector "a[data-fp-style=ghost]", text: "Notes"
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
        assert_includes html, "data-fp-style=\"ghost\""
        assert_includes html, "fp-button-group--outlined"
        assert_includes html, "data-fp-screen-header-actions"
        assert_includes html, "data-collapse-at=\"768\""
      end

      def test_helper_forwards_look_options
        register_share
        html = vc_test_controller.view_context.flat_pack_modal_screen(
          modal_id: "weekender",
          title: "Weekender",
          page_nav: true,
          styles: FlatPack::PageNavRoleStyles::SOLID,
          variant: :outlined,
          style: :primary
        ) { "List" }

        assert_includes html, "data-fp-style=\"primary\""
        assert_includes html, "fp-button-group--outlined"
        assert_includes html, "fp-control-size-sm"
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
