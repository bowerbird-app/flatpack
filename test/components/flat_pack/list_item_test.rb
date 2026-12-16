# frozen_string_literal: true

require "test_helper"

module FlatPack
  module List
    class ItemTest < ViewComponent::TestCase
      def test_renders_list_item
        render_inline(Item.new) { "Item content" }

        assert_selector "li[role='listitem']"
        assert_selector "span.flat-pack-list-item-marker[aria-hidden='true']"
        assert_text "Item content"
      end

      def test_filled_style_keeps_the_radius_and_active_fill
        render_inline(Item.new(active: true)) { "Content" }

        html = page.native.to_html
        assert_includes html, "rounded-[var(--radius-sm)]"
        assert_includes html, "bg-[var(--list-item-active-background-color)]"
      end

      def test_plain_style_drops_the_radius_and_active_fill
        render_inline(Item.new(style: :plain, active: true, hover: true)) { "Content" }

        html = page.native.to_html
        refute_includes html, "rounded-[var(--radius-sm)]"
        refute_includes html, "bg-[var(--list-item-active-background-color)]"
        assert_includes html, "hover:bg-[var(--list-item-hover-background-color)]"
      end

      def test_style_must_be_filled_or_plain
        assert_raises(ArgumentError) { Item.new(style: :cards) }
      end

      def test_renders_without_icon
        render_inline(Item.new) { "Content" }

        refute_selector "svg"
      end

      def test_renders_with_icon
        render_inline(Item.new(icon: :check)) { "Content" }

        assert_heroicon "check", selector: "span svg"
      end

      def test_inline_svg_icon_renders_as_an_svg_element
        svg = '  <svg data-logo="mark" viewBox="0 0 24 24"></svg>'
        render_inline(Item.new(icon: svg)) { "Content" }

        assert_selector "span.flat-pack-list-item-icon > svg[data-logo='mark']"
        refute_selector "[data-controller*='flat-pack--icon']"
        assert_empty page.find("svg[data-logo='mark']").native.element_children
        refute_includes page.native.to_html, "&lt;svg"
      end

      def test_icon_has_proper_styling
        render_inline(Item.new(icon: :check)) { "Content" }

        assert_includes page.native.to_html, "flat-pack-list-item-icon"
        assert_includes page.native.to_html, "flex-shrink-0"
        refute_includes page.native.to_html, "text-[var(--surface-muted-content-color)]"
      end

      def test_named_icons_do_not_use_legacy_sprite_markup
        render_inline(Item.new(icon: :check)) { "Content" }

        refute_includes page.native.to_html, "xlink:href"
      end

      def test_content_wrapped_in_container
        render_inline(Item.new) { "Content" }

        assert_selector "div.min-w-0.flex-1", text: "Content"
      end

      def test_includes_flex_layout
        render_inline(Item.new) { "Content" }

        assert_includes page.native.to_html, "flex items-start"
        assert_selector "li.flex.items-start > span.flat-pack-list-item-marker"
      end

      def test_includes_padding_and_corner_radius
        render_inline(Item.new) { "Content" }

        assert_includes page.native.to_html, "py-[var(--list-item-padding-y)] px-[var(--list-item-padding-x)]"
        assert_includes page.native.to_html, "rounded-[var(--radius-sm)]"
      end

      def test_merges_custom_classes
        render_inline(Item.new(class: "custom-class")) { "Content" }

        assert_selector "li.custom-class"
      end

      def test_accepts_data_attributes
        render_inline(Item.new(data: {testid: "list-item"})) { "Content" }

        assert_selector "li[data-testid='list-item']"
      end

      def test_renders_link_when_href_is_present
        render_inline(Item.new(href: "/demo/list")) { "Content" }

        assert_selector "li a[href='/demo/list']", text: "Content"
        assert_selector "li a.flat-pack-list-item-link > span.flat-pack-list-item-marker[aria-hidden='true']:first-child"
        assert_includes page.native.to_html, "flat-pack-list-item-link"
        assert_includes page.native.to_html, "focus-visible:ring-inset"
      end

      def test_renders_hover_styles_when_hover_enabled
        render_inline(Item.new(href: "/demo/list", hover: true)) { "Content" }

        assert_includes page.native.to_html, "hover:bg-[var(--list-item-hover-background-color)]"
      end

      def test_renders_active_styles_when_active_enabled
        render_inline(Item.new(href: "/demo/list", active: true)) { "Content" }

        assert_selector "li[class*='bg-[var(--list-item-active-background-color)]']"
        assert_no_selector "a[class*='bg-[var(--list-item-active-background-color)]']"
      end

      def test_accepts_link_arguments
        render_inline(Item.new(href: "/demo/list", link_arguments: {data: {turbo_frame: "chat-demo-panel"}})) { "Content" }

        assert_selector "li a[data-turbo-frame='chat-demo-panel']"
      end

      def test_raises_error_for_unsafe_href
        assert_raises ArgumentError do
          Item.new(href: "javascript:alert('xss')")
        end
      end

      def test_key_value_row_renders_term_value_icon_and_trailing
        Rendering.with(layout: :key_value, stack_below: :sm) do
          render_inline(Item.new(key: " Guest code ", icon: :key, trailing: "Copy")) { "morning-b" }
        end

        assert_selector "div.flat-pack-list-key-value-row > dt > span.flat-pack-list-key", text: "Guest code"
        assert_selector "div.flat-pack-list-key-value-row > dd .flat-pack-list-value", text: "morning-b"
        assert_heroicon "key", selector: "dt span.flat-pack-list-item-icon[aria-hidden='true'] svg"
        assert_selector "dd span.flat-pack-list-key-value-trailing", text: "Copy"
        html = page.native.to_html
        assert_includes html, "sm:grid-cols-subgrid"
        assert_includes html, "text-[var(--surface-muted-content-color)]"
        assert_includes html, "break-words"
        refute_selector "li"
        refute_selector "a"
      end

      def test_key_value_without_an_icon_keeps_an_icon_slot
        Rendering.with(layout: :key_value) do
          render_inline(Item.new(key: "Room")) { "Studio B" }
        end

        assert_selector "dt span.flat-pack-list-key-value-icon-slot[aria-hidden='true']"
        refute_selector "svg"
      end

      def test_key_value_hides_the_empty_icon_slot_until_the_breakpoint
        Rendering.with(layout: :key_value, stack_below: :md) do
          render_inline(Item.new(key: "Room")) { "Studio B" }
        end

        assert_includes page.native.to_html, "hidden md:block"
      end

      def test_key_value_requires_a_key_and_rejects_href_and_leading
        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new }
        end
        assert_match(/key: is required/, error.message)

        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: "   ") }
        end
        assert_match(/key: is required/, error.message)

        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: :room) }
        end
        assert_match(/must be a String/, error.message)

        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: "Room", href: "/demo/list") }
        end
        assert_match(/href/, error.message)

        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: "Room", leading: "1") }
        end
        assert_match(/leading/, error.message)
      end

      def test_key_is_only_supported_in_a_key_value_list
        error = assert_raises(ArgumentError) { Item.new(key: "Room") }
        assert_match(/only supported/, error.message)
      end

      def test_marker_does_not_replace_icon_or_content
        render_inline(Item.new(icon: :check)) { "Content" }

        assert_selector "span.flat-pack-list-item-marker[aria-hidden='true']"
        assert_heroicon "check", selector: "span.flat-pack-list-item-icon svg"
        assert_selector "div.min-w-0.flex-1", text: "Content"
      end

      def test_align_center_uses_items_center_on_the_row_and_link
        render_inline(Item.new(align: :center, href: "/demo/list")) { "Content" }

        assert_selector "li.flex.items-center"
        refute_selector "li.items-start"
        assert_selector "li a.flat-pack-list-item-link.items-center"
        refute_selector "li a.items-start"
      end

      def test_align_end_and_baseline
        render_inline(Item.new(align: :end)) { "Content" }

        assert_selector "li.flex.items-end"
        refute_selector "li.items-start"

        render_inline(Item.new(align: :baseline)) { "Content" }

        assert_selector "li.flex.items-baseline"
      end

      def test_invalid_align_raises
        error = assert_raises(ArgumentError) { Item.new(align: :middle) }
        assert_includes error.message, "Invalid align: :middle"
      end

      def test_title_and_subtitle_use_kit_type
        render_inline(Item.new(title: "Take 3", subtitle: "Room tone, no talking.", icon: :microphone))

        assert_selector "p.fp-text.fp-list-item-title[data-fp-weight=medium]", text: "Take 3"
        assert_selector "p.fp-text.fp-list-item-subtitle", text: "Room tone, no talking."
        html = page.native.to_html
        assert_includes html, "fp-type-body--sm"
        assert_includes html, "text-[var(--surface-muted-content-color)]"
        assert_includes html, "fp-list-item-subtitle break-words mt-0.5"
      end

      def test_title_slots_replace_the_strings
        render_inline(Item.new) do |item|
          item.with_title { "Slotted title" }
          item.with_subtitle { "Slotted subtitle" }
        end

        assert_text "Slotted title"
        assert_text "Slotted subtitle"
        refute_selector "p.fp-list-item-title"
      end

      def test_title_keeps_the_item_block_after_the_lines
        render_inline(Item.new(title: "Take 3")) { "Extra" }

        assert_selector "p.fp-list-item-title", text: "Take 3"
        assert_text "Extra"
      end

      def test_omitted_title_keeps_the_block_as_the_only_copy
        render_inline(Item.new) { "First item" }

        assert_selector "div.min-w-0.flex-1", text: "First item"
        refute_selector "p.fp-list-item-title"
        refute_selector "p.fp-list-item-subtitle"
      end

      def test_blank_title_is_omitted
        render_inline(Item.new(title: "  ")) { "Only the block" }

        refute_selector "p.fp-list-item-title"
        assert_selector "div.min-w-0.flex-1", text: "Only the block"
      end

      def test_title_escapes_html
        render_inline(Item.new(title: "<b>Take</b>", subtitle: "<i>tone</i>"))

        assert_selector "p.fp-list-item-title", text: "<b>Take</b>"
        refute_selector "p.fp-list-item-title b"
      end

      def test_title_rejects_html_safe_strings
        error = assert_raises(ArgumentError) { Item.new(title: "<b>Take</b>".html_safe) }
        assert_match(/title/, error.message)

        error = assert_raises(ArgumentError) { Item.new(subtitle: "<i>tone</i>".html_safe) }
        assert_match(/subtitle/, error.message)
      end

      def test_system_arguments_title_is_the_tooltip
        render_inline(Item.new(title: "Take 3", system_arguments: {title: "Session note"}))

        assert_selector "li[title='Session note']"
        assert_selector "p.fp-list-item-title", text: "Take 3"
        refute_selector "li[title='Take 3']"

        render_inline(Item.new(system_arguments: {title: "Session note"})) { "First item" }

        assert_selector "li[title='Session note']", text: "First item"
        refute_selector "p.fp-list-item-title"
      end

      def test_title_and_slot_together_raise
        error = assert_raises(ArgumentError) do
          render_inline(Item.new(title: "Take 3")) do |item|
            item.with_title { "Other" }
          end
        end
        assert_match(/title:/, error.message)
      end

      def test_key_value_rejects_title_and_subtitle
        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: "Room", title: "Studio B") }
        end
        assert_match(/title:/, error.message)

        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: "Room", subtitle: "Online") }
        end
        assert_match(/subtitle:/, error.message)
      end

      def test_key_value_rejects_a_title_slot
        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) do
            render_inline(Item.new(key: "Room")) do |item|
              item.with_title { "Studio B" }
            end
          end
        end
        assert_match(/title:/, error.message)
      end

      def test_key_value_rejects_a_non_start_align
        error = assert_raises(ArgumentError) do
          Rendering.with(layout: :key_value) { Item.new(key: "Room", align: :center) }
        end
        assert_match(/align:/, error.message)
      end

      def test_linked_item_without_trailing_keeps_the_full_row_link
        render_inline(Item.new(href: "/demo/list", title: "Chorus"))

        assert_selector "li > a.flat-pack-list-item-link[href='/demo/list']", count: 1
        assert_selector "a.flat-pack-list-item-link.w-full p.fp-list-item-title", text: "Chorus"
        assert_includes page.native.to_html, "focus-visible:ring-inset"
        refute_selector ".flat-pack-list-item--stretch"
        refute_selector ".flat-pack-list-item-trailing"
        refute_selector "li > a + span"
      end

      def test_linked_trailing_renders_outside_the_anchor
        edit = '<button type="button">Edit</button>'.html_safe
        render_inline(Item.new(href: "/takes/1", title: "Chorus", trailing: edit))

        assert_selector "a.flat-pack-list-item-link[href='/takes/1'] p.fp-list-item-title", text: "Chorus"
        assert_selector "li.flat-pack-list-item--stretch > a.flat-pack-list-item-link"
        assert_selector "li.flat-pack-list-item--stretch > span.flat-pack-list-item-trailing > button", text: "Edit"
        refute_selector "a.flat-pack-list-item-link button"
        refute_selector "a.flat-pack-list-item-link span.flat-pack-list-item-trailing"
        refute_includes page.native.to_html, "focus-visible:ring-inset"
      end

      def test_unlinked_trailing_stays_in_the_row
        render_inline(Item.new(title: "Chorus", trailing: "Edit"))

        refute_selector "a"
        refute_selector ".flat-pack-list-item--stretch"
        refute_selector ".flat-pack-list-item-trailing"
        assert_selector "li > span.flex-shrink-0", text: "Edit"
      end
    end
  end
end
