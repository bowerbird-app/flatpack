# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Modal
    class ComponentTest < ViewComponent::TestCase
      def test_dialog_wrapper_uses_overlay_pad
        render_inline(Component.new(id: "invite-modal", title: "Invite member")) do |modal|
          modal.body { "Invite a collaborator to this workspace." }
        end

        html = page.native.to_html

        assert_includes html, "z-[var(--z-scrim)]"
        assert_includes html, "relative z-[var(--z-modal)]"
        assert_includes html, "fp-overlay-pad pointer-events-none"
        assert_includes html, "pointer-events-auto"
        assert_includes html, "fp-modal-overlay-min"
        assert_includes html, "fp-modal-dialog-cap"
        refute_includes page.find("[data-controller='flat-pack--modal']")[:class], "transition-opacity"
        assert_selector "[data-controller='flat-pack--modal'][data-action*='keydown.tab->flat-pack--modal#handleKeydown']"
        assert_selector "[data-flat-pack--modal-target='frost']"
        frost = page.find("[data-flat-pack--modal-target='frost']")
        assert_includes frost[:class], "opacity-0"
        assert_includes frost[:class], "transition-opacity"
        assert_includes frost[:class], "backdrop-blur-[var(--modal-backdrop-blur)]"
        assert_selector "[data-flat-pack--modal-target='dialog'][tabindex='-1'][role='dialog']"
        assert_selector "[data-action='click->flat-pack--modal#clickBackdrop']"
        assert_includes html, "overflow-y-auto"
        assert_includes html, "flat-pack-modal__body"
        assert_includes html, "fp-hit-target"
      end

      def test_caller_controller_and_action_merge_with_modal_defaults
        render_inline(Component.new(
          id: "clip-modal",
          title: "Clip",
          data: {
            controller: "video-modal",
            action: "flat-pack:modal-closed->video-modal#stop",
            clip_id: "abc"
          }
        )) do |modal|
          modal.body { "Play the clip." }
        end

        assert_selector "[data-controller='video-modal flat-pack--modal']"
        assert_selector "[data-action*='flat-pack:modal-closed->video-modal#stop']"
        assert_selector "[data-action*='keydown.tab->flat-pack--modal#handleKeydown']"
        assert_selector "[data-action*='keydown.esc->flat-pack--modal#close']"
        assert_selector "[data-clip-id='abc']"
        assert_selector "[data-flat-pack--modal-close-on-backdrop-value]"
      end

      def test_align_start_keeps_the_dialog_at_the_top
        render_inline(Component.new(id: "top-modal", title: "Find", align: :start)) do |modal|
          modal.body { "Search from the top." }
        end

        html = page.native.to_html
        assert_includes html, "items-start"
        refute_includes html, "sm:items-center"
        refute_includes html, "sm:my-auto"
      end

      def test_invalid_align_raises
        error = assert_raises(ArgumentError) do
          Component.new(id: "bad-align", title: "Find", align: :bottom)
        end

        assert_match "Invalid align", error.message
      end

      def test_tab_trap_stays_wired_when_escape_close_is_disabled
        render_inline(Component.new(id: "locked-modal", title: "Locked", close_on_escape: false)) do |modal|
          modal.body { "Tab still cycles inside the dialog." }
        end

        assert_selector "[data-controller='flat-pack--modal'][data-action='keydown.tab->flat-pack--modal#handleKeydown']"
        refute_selector "[data-action*='keydown.esc']"
      end
    end
  end
end
