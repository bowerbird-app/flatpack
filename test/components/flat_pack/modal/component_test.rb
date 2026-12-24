# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Modal
    class ComponentTest < ViewComponent::TestCase
      def test_renders_modal_with_id
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Modal content" }
        end

        assert_selector "div#my-modal"
        assert_text "Modal content"
      end

      def test_renders_modal_with_title
        render_inline(Component.new(id: "my-modal", title: "Confirm Action")) do |component|
          component.body { "Are you sure?" }
        end

        assert_selector "h2", text: "Confirm Action"
        assert_includes page.native.to_html, "fp-text-balance"
        assert_selector ".flat-pack-modal__header button[aria-label='Close']"
        assert_no_selector ".flat-pack-modal__close"
      end

      def test_renders_modal_with_header_slot
        render_inline(Component.new(id: "my-modal")) do |component|
          component.header { "Custom header" }
          component.body { "Content" }
        end

        assert_selector ".flat-pack-modal__header"
        assert_selector ".flat-pack-modal__header button[aria-label='Close']"
        assert_no_selector ".flat-pack-modal__close"
        assert_text "Custom header"
        assert_text "Content"
      end

      def test_does_not_expose_with_prefixed_slot_setters
        component = Component.new(id: "my-modal")

        refute_respond_to component, :with_header
        refute_respond_to component, :with_body
        refute_respond_to component, :with_footer
        refute_respond_to component, :with_aside
      end

      def test_renders_modal_with_footer_slot
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
          component.footer { "Footer buttons" }
        end

        assert_selector ".flat-pack-modal__footer"
        assert_text "Footer buttons"
      end

      def test_does_not_render_header_wrapper_without_title_or_header
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        assert_no_selector ".flat-pack-modal__header"
        assert_no_selector "div[aria-labelledby]"
        assert_selector ".flat-pack-modal__close"
        assert_selector ".flat-pack-modal__close button[aria-label='Close']"
      end

      def test_does_not_render_body_wrapper_without_body
        render_inline(Component.new(id: "my-modal", title: "Only header and footer")) do |component|
          component.footer { "Footer buttons" }
        end

        assert_selector ".flat-pack-modal__header"
        assert_no_selector ".flat-pack-modal__body"
        assert_selector ".flat-pack-modal__footer"
      end

      def test_does_not_render_footer_wrapper_without_footer
        render_inline(Component.new(id: "my-modal", title: "No footer")) do |component|
          component.body { "Content" }
        end

        assert_selector ".flat-pack-modal__body"
        assert_no_selector ".flat-pack-modal__footer"
      end

      def test_renders_close_button
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        assert_selector ".fp-modal__close button.fp-button.fp-hit-target[data-fp-style='ghost'][type='button'][aria-label='Close'][data-action='flat-pack--modal#close']"
      end

      def test_titled_close_button_aligns_to_first_title_line
        render_inline(Component.new(id: "my-modal", title: "Invite member")) do |component|
          component.body { "Content" }
        end

        html = page.native.to_html

        assert_includes html, "flat-pack-modal__header shrink-0 flex items-start justify-between gap-3"
        assert_includes html, "leading-[calc(var(--text-lg)*var(--leading-normal))]"
        close_class = page.find(".flat-pack-modal__header button[aria-label='Close']")[:class]
        assert_includes close_class, Component::CLOSE_EDGE_CLASS
        assert_includes close_class, Component::TITLE_LINE_OFFSET_CLASS
      end

      def test_close_only_row_pulls_to_content_edge_without_title_offset
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        close_class = page.find(".flat-pack-modal__close button[aria-label='Close']")[:class]
        assert_includes close_class, Component::CLOSE_EDGE_CLASS
        refute_includes close_class, Component::TITLE_LINE_OFFSET_CLASS
      end

      def test_navigable_header_order_is_back_title_actions_close
        render_inline(Component.new(id: "gallery-editor", title: "Gallery", navigable: true, src: "/demo/modals/gallery_editor"))

        children = page.all(".flat-pack-modal__header > *", visible: :all)

        assert_equal 4, children.size
        assert_includes children[0][:class], "fp-modal__back"
        assert_selector ".flat-pack-modal__header > :nth-child(2) h2", text: "Gallery", visible: :all
        assert_equal "headerActions", children[2]["data-flat-pack--navigable-target"]
        assert_includes children[2][:class], "fp-modal__header-actions"
        assert_includes children[3][:class], "fp-modal__close"
        refute_includes children[3][:class], "fp-modal__back"
        assert_selector ".flat-pack-modal__header > :nth-child(4) button[aria-label='Close']", visible: :all
      end

      def test_navigable_close_and_back_align_to_title_line
        render_inline(Component.new(id: "gallery-editor", title: "Gallery", navigable: true, src: "/demo/modals/gallery_editor"))

        html = page.native.to_html

        assert_includes html, "flat-pack-modal__header shrink-0 flex items-start justify-between gap-3"
        close_class = page.find(".flat-pack-modal__header button[aria-label='Close']")[:class]
        back_class = page.find(".fp-modal__back button[aria-label='Back']", visible: :all)[:class]
        assert_includes close_class, Component::CLOSE_EDGE_CLASS
        assert_includes close_class, Component::TITLE_LINE_OFFSET_CLASS
        assert_includes back_class, Component::BACK_EDGE_CLASS
        assert_includes back_class, Component::TITLE_LINE_OFFSET_CLASS
        refute_includes back_class, Component::CLOSE_EDGE_CLASS
      end

      def test_modal_has_dialog_role
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        assert_selector "div[role='dialog']"
        assert_selector "div[aria-modal='true']"
      end

      def test_modal_hidden_by_default
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        assert_selector "div.hidden"
      end

      def test_modal_has_stimulus_controller
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        assert_selector "div[data-controller='flat-pack--modal']"
      end

      def test_modal_size_small
        render_inline(Component.new(id: "my-modal", size: :sm)) do |component|
          component.body { "Content" }
        end

        assert_selector "div.max-w-sm"
      end

      def test_modal_size_medium
        render_inline(Component.new(id: "my-modal", size: :md)) do |component|
          component.body { "Content" }
        end

        assert_selector "div.max-w-xl"
      end

      def test_modal_size_large
        render_inline(Component.new(id: "my-modal", size: :lg)) do |component|
          component.body { "Content" }
        end

        assert_selector "div.max-w-2xl"
      end

      def test_raises_error_without_id
        assert_raises(ArgumentError) do
          Component.new
        end
      end

      def test_raises_error_for_invalid_size
        assert_raises(ArgumentError) do
          Component.new(id: "my-modal", size: :invalid)
        end
      end

      def test_accepts_custom_classes
        render_inline(Component.new(id: "my-modal", class: "custom-class")) do |component|
          component.body { "Content" }
        end

        assert_selector "div.custom-class"
      end

      def test_close_on_backdrop_value
        render_inline(Component.new(id: "my-modal", close_on_backdrop: false)) do |component|
          component.body { "Content" }
        end

        assert_selector "div[data-flat-pack--modal-close-on-backdrop-value='false']"
      end

      def test_close_on_escape_value
        render_inline(Component.new(id: "my-modal", close_on_escape: false)) do |component|
          component.body { "Content" }
        end

        assert_selector "div[data-flat-pack--modal-close-on-escape-value='false']"
      end

      def test_supports_fixed_body_height
        render_inline(Component.new(id: "my-modal", body_height_mode: :fixed, body_height: "24rem")) do |component|
          component.body { "Content" }
        end

        assert_selector "div[style*='--flatpack-modal-body-height: 24rem'][style*='height: var(--flatpack-modal-body-height)']"
      end

      def test_supports_min_body_height
        render_inline(Component.new(id: "my-modal", body_height_mode: :min, body_height: "20rem")) do |component|
          component.body { "Content" }
        end

        assert_selector "div[style*='--flatpack-modal-body-height: 20rem'][style*='min-height: var(--flatpack-modal-body-height)']"
      end

      def test_raises_error_for_invalid_body_height_mode
        assert_raises(ArgumentError) do
          Component.new(id: "my-modal", body_height_mode: :invalid)
        end
      end

      def test_dialog_uses_duration_tokens_and_reduced_motion_scale
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Modal content" }
        end

        html = page.native.to_html
        assert_includes html, "duration-[var(--duration-slow)]"
        assert_includes html, "ease-[var(--easing-enter)]"
        assert_includes html, "motion-reduce:scale-100"
        assert_includes html, "transition-[opacity,scale]"
        refute_includes html, "transition-[opacity,transform]"
        refute_includes html, "duration-300"
        refute_includes html, "transition-all"
        refute_includes html, "ease-in-out"
      end

      def test_raises_error_when_non_auto_body_height_missing
        assert_raises(ArgumentError) do
          Component.new(id: "my-modal", body_height_mode: :fixed)
        end
      end

      def test_default_scroll_is_body
        render_inline(Component.new(id: "my-modal")) do |component|
          component.body { "Content" }
        end

        html = page.native.to_html
        assert_selector "[data-fp-modal-scroll='body']"
        assert_includes html, "fp-modal-dialog-cap"
        assert_includes html, "overflow-hidden"
        assert_includes html, "fp-modal-overlay-min"
        refute_includes html, "fp-modal-page-sticky"
        refute_includes html, "sm:my-auto"
      end

      def test_page_scroll_drops_dialog_cap_and_body_overflow
        render_inline(Component.new(id: "my-modal", scroll: :page, title: "Page scroll")) do |component|
          component.body { "Tall content" }
          component.footer { "Actions" }
        end

        html = page.native.to_html
        dialog = page.find("[data-flat-pack--modal-target='dialog']")[:class]
        body = page.find(".flat-pack-modal__body")[:class]

        assert_selector "[data-fp-modal-scroll='page']"
        refute_includes dialog, "fp-modal-dialog-cap"
        refute_includes dialog, "overflow-hidden"
        assert_includes dialog, "sm:my-auto"
        refute_includes body, "overflow-y-auto"
        assert_includes html, "fp-modal-overlay-min"
        assert_selector ".flat-pack-modal__footer"
        refute_selector ".fp-modal-sticky-footer"
      end

      def test_page_scroll_keeps_fixed_body_height_and_internal_scroll
        render_inline(Component.new(id: "my-modal", scroll: :page, body_height_mode: :fixed, body_height: "24rem")) do |component|
          component.body { "Content" }
        end

        assert_selector "div[style*='--flatpack-modal-body-height: 24rem'][style*='height: var(--flatpack-modal-body-height)']"
        assert_includes page.find(".flat-pack-modal__body")[:class], "overflow-y-auto"
      end

      def test_page_scroll_min_body_height_does_not_cap_overflow
        render_inline(Component.new(id: "my-modal", scroll: :page, body_height_mode: :min, body_height: "20rem")) do |component|
          component.body { "Content" }
        end

        assert_selector "div[style*='min-height: var(--flatpack-modal-body-height)']"
        refute_includes page.find(".flat-pack-modal__body")[:class], "overflow-y-auto"
      end

      def test_sticky_footer_on_page_scroll
        render_inline(Component.new(id: "my-modal", scroll: :page, sticky_footer: true, title: "Pinned")) do |component|
          component.body { "Form fields" }
          component.footer { "Save" }
        end

        html = page.native.to_html
        assert_includes html, "fp-modal-page-sticky"
        assert_includes html, "fp-modal-sticky-footer"
        assert_includes html, "fp-modal-sticky-header"
      end

      def test_sticky_footer_without_footer_slot_is_a_no_op
        render_inline(Component.new(id: "my-modal", scroll: :page, sticky_footer: true, title: "No actions")) do |component|
          component.body { "Just reading" }
        end

        html = page.native.to_html
        refute_includes html, "fp-modal-page-sticky"
        refute_includes html, "fp-modal-sticky-footer"
      end

      def test_raises_error_for_invalid_scroll
        error = assert_raises(ArgumentError) do
          Component.new(id: "my-modal", scroll: :overlay)
        end

        assert_match(/Invalid scroll/, error.message)
      end

      def test_raises_error_for_sticky_footer_on_body_scroll
        error = assert_raises(ArgumentError) do
          Component.new(id: "my-modal", sticky_footer: true)
        end

        assert_match(/sticky_footer requires scroll: :page/, error.message)
      end

      def test_raises_error_for_non_boolean_sticky_footer
        error = assert_raises(ArgumentError) do
          Component.new(id: "my-modal", scroll: :page, sticky_footer: "yes")
        end

        assert_match(/sticky_footer must be true or false/, error.message)
      end

      def test_default_markup_omits_navigable_chrome
        render_inline(Component.new(id: "my-modal", title: "Confirm Action")) do |component|
          component.body { "Are you sure?" }
        end

        html = page.native.to_html
        assert_selector "div[data-controller='flat-pack--modal']"
        refute_includes html, "flat-pack--navigable"
        refute_includes html, "turbo-frame"
        refute_includes html, "data-fp-nav"
        refute_includes html, "gallery-editor-screen"
        refute_includes html, "data-flat-pack--navigable"
        refute_selector "[data-fp-screen]"
        assert_no_selector "button[aria-label='Back']"
      end

      def test_navigable_false_matches_omitted_navigable
        render_inline(Component.new(id: "my-modal", title: "Same")) do |modal|
          modal.body { "Body" }
        end
        omitted = page.native.to_html.dup

        render_inline(Component.new(id: "my-modal", title: "Same", navigable: false)) do |modal|
          modal.body { "Body" }
        end

        assert_equal omitted, page.native.to_html
      end

      def test_navigable_markup_uses_turbo_frame_and_managed_header
        render_inline(Component.new(id: "gallery-editor", title: "Gallery", navigable: true, src: "/demo/modals/gallery_editor"))

        assert_selector "div[data-controller='flat-pack--modal flat-pack--navigable']"
        assert_selector "[data-flat-pack--navigable-src-value='/demo/modals/gallery_editor']"
        assert_selector "turbo-frame#gallery-editor-screen[src='/demo/modals/gallery_editor'][loading='lazy']"
        assert_selector "[data-flat-pack--navigable-target='frame']"
        assert_selector "[data-flat-pack--navigable-target='title']", text: "Gallery"
        assert_selector "button.fp-button[data-flat-pack--navigable-target='backButton'][hidden][disabled][data-fp-nav='back'][aria-label='Back']", visible: :all
        assert_selector ".fp-modal__close button.fp-button.fp-hit-target[aria-label='Back']", visible: :all
        assert_selector "[data-flat-pack--navigable-target='headerActions']"
        assert_selector "[data-flat-pack--navigable-target='footer'][hidden]", visible: :all
        assert_selector "[data-flat-pack--navigable-target='loading'][hidden]", visible: :all
        assert_selector "[data-flat-pack--navigable-target='error'][hidden]", visible: :all
        assert_selector "[data-flat-pack--navigable-target='liveRegion'][aria-live='polite']", visible: :all
        assert_selector "button[aria-label='Close']"
        assert_includes page.native.to_html, "Try again"
      end

      def test_navigable_placeholder_and_loading_overlay_use_skeletons_without_spinner
        render_inline(Component.new(id: "gallery-editor", title: "Gallery", navigable: true, src: "/demo/modals/gallery_editor"))

        assert_selector "turbo-frame#gallery-editor-screen [role='status'][aria-busy='true']", count: 2
        assert_selector "[data-flat-pack--navigable-target='loading'] [role='status'][aria-busy='true']", count: 2, visible: :all
        refute_selector ".fp-spinner", visible: :all
      end

      def test_navigable_keeps_size_scroll_and_sticky_footer
        render_inline(Component.new(
          id: "gallery-editor",
          title: "Gallery",
          navigable: true,
          src: "/demo/modals/gallery_editor",
          size: :lg,
          scroll: :page,
          sticky_footer: true
        ))

        assert_selector "div.max-w-2xl"
        assert_selector "[data-fp-modal-scroll='page']"
        assert_includes page.native.to_html, "fp-modal-page-sticky"
        assert_includes page.native.to_html, "fp-modal-sticky-footer"
      end

      def test_navigable_requires_src_and_rejects_body_or_header_slots
        error = assert_raises(ArgumentError) do
          Component.new(id: "gallery-editor", navigable: true)
        end
        assert_match(/src is required/, error.message)

        error = assert_raises(ArgumentError) do
          Component.new(id: "gallery-editor", src: "/gallery")
        end
        assert_match(/src is only valid when navigable/, error.message)

        error = assert_raises(ArgumentError) do
          Component.new(id: "gallery-editor", navigable: "yes", src: "/gallery")
        end
        assert_match(/navigable must be true or false/, error.message)

        error = assert_raises(ArgumentError) do
          render_inline(Component.new(id: "gallery-editor", navigable: true, src: "/gallery")) do |modal|
            modal.body { "nope" }
          end
        end
        assert_match(/body slot is not used/, error.message)

        error = assert_raises(ArgumentError) do
          render_inline(Component.new(id: "gallery-editor", navigable: true, src: "/gallery")) do |modal|
            modal.header { "nope" }
          end
        end
        assert_match(/header slot is not used/, error.message)
      end

      def test_navigable_rejects_unsafe_src
        error = assert_raises(ArgumentError) do
          Component.new(id: "gallery-editor", navigable: true, src: "javascript:alert(1)")
        end
        assert_match(/Unsafe src/, error.message)
      end

      def test_default_origin_omits_origin_value
        render_inline(Component.new(id: "my-modal", title: "Same")) do |modal|
          modal.body { "Body" }
        end
        omitted = page.native.to_html.dup

        render_inline(Component.new(id: "my-modal", title: "Same", origin: :center)) do |modal|
          modal.body { "Body" }
        end

        html = page.native.to_html
        assert_equal omitted, html
        refute_includes html, "flat-pack--modal-origin-value"
        refute_includes html, "trigger_origin"
      end

      def test_trigger_origin_writes_opt_in_value_and_keeps_dialog_classes
        render_inline(Component.new(id: "my-modal", title: "From the button", origin: :trigger)) do |modal|
          modal.body { "Body" }
        end

        html = page.native.to_html
        assert_selector "div[data-flat-pack--modal-origin-value='trigger']"
        assert_includes html, "transition-[opacity,scale]"
        assert_includes html, "scale-95"
        assert_includes html, "motion-reduce:scale-100"
        refute_includes html, "transition-[opacity,transform]"
      end

      def test_trigger_origin_works_with_page_scroll_and_navigable
        render_inline(Component.new(
          id: "gallery-editor",
          title: "Gallery",
          navigable: true,
          src: "/demo/modals/gallery_editor",
          scroll: :page,
          sticky_footer: true,
          origin: :trigger
        ))

        assert_selector "[data-flat-pack--modal-origin-value='trigger']"
        assert_selector "[data-fp-modal-scroll='page']"
        assert_selector "div[data-controller='flat-pack--modal flat-pack--navigable']"
        assert_includes page.native.to_html, "fp-modal-sticky-footer"
      end

      def test_raises_error_for_invalid_origin
        error = assert_raises(ArgumentError) do
          Component.new(id: "my-modal", origin: :morph)
        end

        assert_match(/Invalid origin/, error.message)
      end

      def test_body_hides_the_bar_and_is_a_named_region
        render_inline(Component.new(id: "my-modal", title: "Edit")) do |component|
          component.body { "Fields" }
        end

        body = page.find(".flat-pack-modal__body")
        assert_includes body[:class], "fp-pane-scroll"
        assert_equal "region", body["role"]
        assert_equal "0", body["tabindex"]
        assert_equal "Dialog", body["aria-label"]
        assert_nil body["data-pane-scrollbar"]
      end

      def test_page_scroll_body_does_not_become_a_pane
        render_inline(Component.new(id: "my-modal", scroll: :page, title: "Page")) do |component|
          component.body { "Tall" }
        end

        body = page.find(".flat-pack-modal__body")
        refute_includes body[:class], "fp-pane-scroll"
        assert_nil body["tabindex"]
        assert_nil body["role"]
      end

      def test_fixed_page_body_still_hides_its_bar
        render_inline(Component.new(id: "my-modal", scroll: :page, body_height_mode: :fixed, body_height: "24rem")) do |component|
          component.body { "Content" }
        end

        body = page.find(".flat-pack-modal__body")
        assert_includes body[:class], "fp-pane-scroll"
        assert_equal "0", body["tabindex"]
      end

      def test_visible_scrollbar_uses_the_browser_bar
        render_inline(Component.new(id: "my-modal", scrollbar: "visible")) do |component|
          component.body { "Fields" }
        end

        body = page.find(".flat-pack-modal__body")
        assert_equal "visible", body["data-pane-scrollbar"]
        assert_nil body["tabindex"]
        assert_nil body["role"]
      end

      def test_scrollbar_rejects_unknown_values
        error = assert_raises(ArgumentError) { Component.new(id: "my-modal", scrollbar: :thin) }

        assert_equal "scrollbar must be :hidden or :visible", error.message
      end

      def test_blank_body_class_matches_the_markup_without_the_argument
        render_default_body
        expected = page.native.to_html

        assert_equal DEFAULT_BODY_CLASS, page.find(".flat-pack-modal__body")[:class]
        assert_equal file_fixture("modal_default_markup.html").binread, expected

        [nil, "", "   "].each do |body_class|
          render_default_body(body_class: body_class)

          assert_equal expected, page.native.to_html, "body_class: #{body_class.inspect}"
        end
      end

      def test_body_class_pt_0_replaces_the_default_top_padding
        render_default_body(body_class: "pt-0")

        assert_equal(
          "flat-pack-modal__body min-h-0 flex-1 overflow-y-auto text-sm text-[var(--modal-body-color)] fp-pane-scroll pt-0",
          page.find(".flat-pack-modal__body")[:class]
        )
      end

      def test_body_class_p_0_and_py_0_drop_the_default_top_padding
        render_default_body(body_class: "p-0")
        assert_equal(
          "flat-pack-modal__body min-h-0 flex-1 overflow-y-auto text-sm text-[var(--modal-body-color)] fp-pane-scroll p-0",
          page.find(".flat-pack-modal__body")[:class]
        )

        render_default_body(body_class: "py-0")
        assert_equal(
          "flat-pack-modal__body min-h-0 flex-1 overflow-y-auto text-sm text-[var(--modal-body-color)] fp-pane-scroll py-0",
          page.find(".flat-pack-modal__body")[:class]
        )
      end

      def test_body_class_keeps_defaults_when_the_utility_does_not_conflict
        render_default_body(body_class: "gap-2")

        assert_equal "#{DEFAULT_BODY_CLASS} gap-2", page.find(".flat-pack-modal__body")[:class]
      end

      def test_body_class_appends_a_horizontal_padding_without_dropping_the_top
        render_default_body(body_class: "px-4")

        assert_equal "#{DEFAULT_BODY_CLASS} px-4", page.find(".flat-pack-modal__body")[:class]
      end

      def test_body_class_is_appended_on_a_navigable_body
        render_inline(Component.new(
          id: "gallery-editor",
          title: "Gallery",
          navigable: true,
          src: "/demo/modals/gallery_editor",
          body_class: "pt-0"
        ))

        assert_equal(
          "flat-pack-modal__body min-h-0 relative flex-1 overflow-y-auto text-sm text-[var(--modal-body-color)] fp-pane-scroll pt-0",
          page.find(".flat-pack-modal__body")[:class]
        )
      end

      def test_body_class_py_0_drops_top_padding_when_the_page_scrolls
        render_inline(Component.new(id: "my-modal", scroll: :page, body_class: "py-0")) do |component|
          component.body { "Tall" }
        end

        assert_equal(
          "flat-pack-modal__body min-h-0 flex-1 text-sm text-[var(--modal-body-color)] py-0",
          page.find(".flat-pack-modal__body")[:class]
        )
      end

      DEFAULT_BODY_CLASS = "flat-pack-modal__body min-h-0 flex-1 overflow-y-auto pt-[var(--modal-padding)] text-sm text-[var(--modal-body-color)] fp-pane-scroll"
      EDGE_BODY_CLASS = "flat-pack-modal__body min-h-0 flex flex-col flex-1 overflow-y-auto text-sm text-[var(--modal-body-color)] fp-pane-scroll"

      def test_explicit_default_padding_matches_omitted_padding
        omitted = render_titled_modal_html
        explicit = render_titled_modal_html(padding: :default)

        assert_equal omitted, explicit
      end

      def test_padding_none_drops_dialog_and_body_padding
        render_inline(Component.new(id: "clip-modal", title: "Launch trailer", padding: :none)) do |component|
          component.body { "Clip" }
        end

        dialog_class = page.find("[role='dialog']")[:class]
        refute_includes dialog_class, "p-[var(--modal-padding)]"
        refute_includes dialog_class, "sm:p-[var(--modal-padding-wide)]"
        assert_includes dialog_class, "overflow-hidden"
        assert_includes dialog_class, "rounded-[var(--modal-radius)]"
        assert_equal EDGE_BODY_CLASS, page.find(".flat-pack-modal__body")[:class]
      end

      def test_padding_none_overlays_the_close_button_and_hides_the_title
        render_inline(Component.new(id: "clip-modal", title: "Launch trailer", padding: :none)) do |component|
          component.body { "Clip" }
        end

        assert_selector "[role='dialog'][aria-labelledby='clip-modal-title']"
        assert_selector "h2.sr-only#clip-modal-title", text: "Launch trailer"
        assert_no_selector ".flat-pack-modal__header"
        assert_selector ".fp-modal__close.fp-modal__close--overlay button[aria-label='Close']"
        close_class = page.find(".fp-modal__close--overlay button[aria-label='Close']")[:class]
        assert_includes close_class, "rounded-[var(--radius-full)]"
        refute_includes close_class, Component::CLOSE_EDGE_CLASS
        refute_includes close_class, Component::TITLE_LINE_OFFSET_CLASS
      end

      def test_padding_none_insets_header_and_footer_slots
        render_inline(Component.new(id: "clip-modal", title: "Launch trailer", padding: :none)) do |component|
          component.header { "Custom header" }
          component.body { "Clip" }
          component.footer { "Done" }
        end

        dialog_class = page.find("[role='dialog']")[:class]
        refute_includes dialog_class, "p-[var(--modal-padding)]"
        header_class = page.find(".flat-pack-modal__header")[:class]
        footer_class = page.find(".flat-pack-modal__footer")[:class]
        assert_includes header_class, "p-[var(--modal-padding)]"
        assert_includes header_class, "sm:p-[var(--modal-padding-wide)]"
        assert_includes footer_class, "p-[var(--modal-padding)]"
        assert_includes footer_class, "sm:p-[var(--modal-padding-wide)]"
        refute_includes footer_class, "pt-[var(--modal-padding)]"
        assert_selector ".flat-pack-modal__header button[aria-label='Close']"
        assert_no_selector ".fp-modal__close--overlay"
        assert_no_selector "h2.sr-only"
        assert_equal EDGE_BODY_CLASS, page.find(".flat-pack-modal__body")[:class]
      end

      def test_padding_none_keeps_overflow_hidden_when_the_page_scrolls
        render_inline(Component.new(id: "clip-modal", title: "Launch trailer", padding: :none, scroll: :page)) do |component|
          component.body { "Clip" }
        end

        assert_includes page.find("[role='dialog']")[:class], "overflow-hidden"
      end

      def test_padding_none_keeps_a_navigable_header_visible
        render_inline(Component.new(
          id: "gallery-editor",
          title: "Gallery",
          navigable: true,
          src: "/demo/modals/gallery_editor",
          padding: :none
        ))

        assert_selector "h2", text: "Gallery"
        assert_no_selector "h2.sr-only"
        assert_includes page.find(".flat-pack-modal__header")[:class], "p-[var(--modal-padding)]"
        assert_no_selector ".fp-modal__close--overlay"
        assert_equal(
          "flat-pack-modal__body min-h-0 relative flex flex-col flex-1 overflow-y-auto text-sm text-[var(--modal-body-color)] fp-pane-scroll",
          page.find(".flat-pack-modal__body")[:class]
        )
      end

      def test_invalid_padding_raises
        error = assert_raises(ArgumentError) do
          Component.new(id: "clip-modal", title: "Launch trailer", padding: :spacious)
        end

        assert_equal "Invalid padding: :spacious. Must be one of: default, none", error.message
      end

      def test_padding_none_requires_a_title
        error = assert_raises(ArgumentError) do
          Component.new(id: "clip-modal", padding: :none)
        end

        assert_equal "title is required when padding: :none", error.message
      end

      def test_omitted_aside_keeps_the_stacked_dialog
        render_inline(Component.new(id: "plain-modal", title: "Invite member")) do |component|
          component.body { "Send access to a collaborator." }
        end

        dialog = page.find("[data-flat-pack--modal-target='dialog']")
        assert_includes dialog[:class], "flex"
        assert_includes dialog[:class], "flex-col"
        assert_includes dialog[:class], "p-[var(--modal-padding)]"
        refute_includes dialog[:class], "fp-modal--split"
        assert_nil dialog["data-aside-position"]
        assert_nil dialog["data-aside-width"]
        assert_no_selector ".flat-pack-modal__aside"
      end

      def test_aside_slot_renders_a_split_dialog_on_the_left_by_default
        render_inline(Component.new(id: "share-modal", title: "Share folder", size: :xl)) do |component|
          component.aside { "People with access" }
          component.body { "Invite someone by email." }
          component.footer { "Done" }
        end

        dialog = page.find("[data-flat-pack--modal-target='dialog']")
        assert_includes dialog[:class], "fp-modal--split"
        refute_includes dialog[:class], "flex-col"
        refute_includes dialog[:class], "p-[var(--modal-padding)]"
        assert_equal "left", dialog["data-aside-position"]
        assert_equal "third", dialog["data-aside-width"]
        assert_selector ".flat-pack-modal__aside", text: "People with access"
        assert_selector ".flat-pack-modal__header"
        assert_selector ".flat-pack-modal__body", text: "Invite someone by email."
        html = page.native.to_html
        header_at = html.index("flat-pack-modal__header")
        aside_at = html.index("flat-pack-modal__aside")
        body_at = html.index("flat-pack-modal__body")
        footer_at = html.index("flat-pack-modal__footer")
        assert header_at < aside_at
        assert aside_at < body_at
        assert body_at < footer_at
      end

      def test_aside_position_right_sets_the_split_side
        render_inline(Component.new(id: "share-modal", title: "Share folder", aside_position: :right)) do |component|
          component.aside { "Folder details" }
          component.body { "Invite someone by email." }
        end

        dialog = page.find("[data-flat-pack--modal-target='dialog']")
        assert_equal "right", dialog["data-aside-position"]
        assert_selector ".flat-pack-modal__aside", text: "Folder details"
      end

      def test_invalid_aside_position_raises
        error = assert_raises(ArgumentError) do
          Component.new(id: "share-modal", title: "Share folder", aside_position: :top)
        end

        assert_equal "Invalid aside_position: :top. Must be one of: left, right", error.message
      end

      def test_aside_width_narrow_sets_the_split_width
        render_inline(Component.new(id: "share-modal", title: "Share folder", aside_width: :narrow)) do |component|
          component.aside { "People with access" }
          component.body { "Invite someone by email." }
        end

        dialog = page.find("[data-flat-pack--modal-target='dialog']")
        assert_equal "narrow", dialog["data-aside-width"]
      end

      def test_aside_width_third_is_the_default_split_width
        render_inline(Component.new(id: "share-modal", title: "Share folder", aside_width: :third)) do |component|
          component.aside { "People with access" }
          component.body { "Invite someone by email." }
        end

        dialog = page.find("[data-flat-pack--modal-target='dialog']")
        assert_equal "third", dialog["data-aside-width"]
      end

      def test_aside_width_half_sets_the_split_width
        render_inline(Component.new(id: "share-modal", title: "Share folder", aside_width: :half)) do |component|
          component.aside { "People with access" }
          component.body { "Invite someone by email." }
        end

        dialog = page.find("[data-flat-pack--modal-target='dialog']")
        assert_equal "half", dialog["data-aside-width"]
      end

      def test_invalid_aside_width_raises
        error = assert_raises(ArgumentError) do
          Component.new(id: "share-modal", title: "Share folder", aside_width: :wide)
        end

        assert_equal "Invalid aside_width: :wide. Must be one of: narrow, third, half", error.message
      end

      def test_aside_with_navigable_raises
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(
            id: "gallery-editor",
            title: "Gallery",
            navigable: true,
            src: "/demo/modals/gallery_editor"
          )) do |component|
            component.aside { "People with access" }
          end
        end

        assert_equal "aside slot cannot be used with navigable: true", error.message
      end

      def test_header_title_grows_in_inline_and_navigable_modes
        render_inline(Component.new(id: "my-modal", title: "Confirm Action")) do |component|
          component.body { "Are you sure?" }
        end
        inline_class = page.find(".flat-pack-modal__header > div", match: :first)[:class]
        assert_includes inline_class, "min-w-0"
        assert_includes inline_class, "flex-1"

        render_inline(Component.new(id: "gallery-editor", title: "Gallery", navigable: true, src: "/demo/modals/gallery_editor"))
        navigable_class = page.find(".flat-pack-modal__header > :nth-child(2)")[:class]
        assert_includes navigable_class, "min-w-0"
        assert_includes navigable_class, "flex-1"
      end

      def test_page_nav_off_keeps_the_inline_header
        register_share
        render_inline(Component.new(id: "share-modal", title: "Share folder")) do |component|
          component.body { "People with access" }
        end

        refute_selector ".fp-modal__header-actions"
        refute_selector ".fp-button-group-menu"
        refute_selector "a", text: "Share"
        children = page.all(".flat-pack-modal__header > *", visible: :all)
        assert_equal 2, children.size
      end

      def test_omitted_page_nav_matches_the_flag_off
        register_share
        render_inline(Component.new(id: "share-modal", title: "Share folder")) do |component|
          component.body { "People with access" }
        end
        omitted = page.native.to_html.dup

        render_inline(Component.new(
          id: "share-modal",
          title: "Share folder",
          page_nav: false,
          styles: PageNavRoleStyles::SOLID,
          style: :primary,
          variant: :joined
        )) do |component|
          component.body { "People with access" }
        end

        assert_equal omitted, page.native.to_html
      end

      def test_page_nav_draws_the_registered_group_before_close
        view = register_share
        view.register_page_nav(
          component: FlatPack::CopyButton::Component.new(
            text: "https://example.com/folder",
            label: "Copy link",
            style: :ghost,
            size: :md,
            id: "copy-folder"
          ),
          role: :secondary
        )
        render_inline(Component.new(id: "share-modal", title: "Share folder", page_nav: true)) do |component|
          component.body { "People with access" }
        end

        children = page.all(".flat-pack-modal__header > *", visible: :all)
        assert_equal 3, children.size
        assert_includes children[1][:class], "fp-modal__header-actions"
        refute children[1]["data-flat-pack--navigable-target"]
        assert_includes children[2][:class], "fp-modal__close"
        assert_selector ".fp-modal__header-actions .fp-button-group-menu[data-collapse-at='768']"
        assert_selector ".fp-modal__header-actions .fp-button-group--outlined[data-fp-style=default]"
        assert_selector ".fp-modal__header-actions a[data-fp-style=ghost].fp-control-size-md", text: "Share"
        assert_selector ".fp-modal__header-actions button.fp-copy-button", text: "Copy link"
        assert_selector ".fp-modal__header-actions .fp-button-group-menu__panel button.fp-menu-row.fp-copy-button", text: "Copy link"
        refute_selector ".fp-modal__header-actions .fp-button-group-menu__panel #copy-folder"
        assert_selector "#copy-folder"
      end

      def test_page_nav_works_with_a_split_modal_and_a_header_slot
        register_share
        render_inline(Component.new(
          id: "share-modal",
          title: "Share folder",
          page_nav: true,
          aside_position: :left,
          aside_width: :half,
          scroll: :page,
          size: :"2xl"
        )) do |component|
          component.header { "Folder access" }
          component.aside { "People with access" }
          component.body { "Invite someone." }
        end

        assert_selector ".fp-modal--split"
        assert_selector ".flat-pack-modal__header", text: "Folder access"
        assert_selector ".fp-modal__header-actions a", text: "Share"
        assert_selector ".flat-pack-modal__aside", text: "People with access"
      end

      def test_page_nav_forwards_styles_and_variant
        register_share
        render_inline(Component.new(
          id: "share-modal",
          title: "Share folder",
          page_nav: true,
          styles: PageNavRoleStyles::SOLID,
          variant: :joined
        )) do |component|
          component.body { "People with access" }
        end

        assert_selector ".fp-modal__header-actions a[data-fp-style=primary].fp-control-size-sm", text: "Share"
        refute_selector ".fp-button-group--outlined"
      end

      def test_page_nav_from_reads_that_bucket_only
        view = register_share
        view.register_page_nav "Notes", "/notes", role: :secondary, into: :notes
        render_inline(Component.new(
          id: "share-modal",
          title: "Share folder",
          page_nav: true,
          page_nav_from: :notes
        )) do |component|
          component.body { "People with access" }
        end

        assert_selector "a[data-fp-style=ghost]", text: "Notes"
        refute_selector "a", text: "Share"
      end

      def test_empty_page_nav_bucket_does_not_emit_a_header_actions_wrapper
        clear_page_nav
        render_inline(Component.new(id: "share-modal", title: "Share folder", page_nav: true)) do |component|
          component.body { "People with access" }
        end

        refute_selector ".fp-modal__header-actions"
        refute_selector ".fp-button-group"
        children = page.all(".flat-pack-modal__header > *", visible: :all)
        assert_equal 2, children.size
      end

      def test_page_nav_must_be_boolean
        error = assert_raises(ArgumentError) { Component.new(id: "share-modal", title: "Share folder", page_nav: "yes") }
        assert_equal "page_nav must be true or false", error.message
      end

      def test_page_nav_true_is_rejected_on_a_navigable_modal
        error = assert_raises(ArgumentError) do
          Component.new(
            id: "gallery-editor",
            title: "Gallery",
            navigable: true,
            src: "/demo/modals/gallery_editor",
            page_nav: true
          )
        end
        assert_equal "page_nav is only valid when navigable: false; screens supply page_nav", error.message
      end

      def test_page_nav_true_rejects_a_blank_bucket
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(
            id: "share-modal",
            title: "Share folder",
            page_nav: true,
            page_nav_from: ""
          )) do |component|
            component.body { "People with access" }
          end
        end
        assert_equal "page nav bucket needs a name", error.message
      end

      def test_aside_with_padding_none_raises
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(id: "clip-modal", title: "Launch trailer", padding: :none)) do |component|
            component.aside { "People with access" }
            component.body { "Play the clip." }
          end
        end

        assert_equal "aside slot cannot be used with padding: :none", error.message
      end

      def register_share
        view = clear_page_nav
        view.register_page_nav "Share", "/share", role: :primary, icon: :share
        view
      end
      private :register_share

      def clear_page_nav
        vc_test_controller.request.env.delete(PageNavRegistryHelper::REQUEST_KEY)
        vc_test_controller.view_context
      end
      private :clear_page_nav

      def render_titled_modal_html(**options)
        render_inline(Component.new(id: "my-modal", title: "Invite member", **options)) do |component|
          component.body { "Content" }
          component.footer { "Save" }
        end.to_html
      end
      private :render_titled_modal_html

      def render_default_body(**options)
        render_inline(Component.new(id: "my-modal", **options)) do |component|
          component.body { "Modal content" }
        end
      end
      private :render_default_body
    end
  end
end
