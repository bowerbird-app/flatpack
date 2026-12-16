# frozen_string_literal: true

require "test_helper"

module FlatPack
  module List
    class ComponentTest < ViewComponent::TestCase
      def test_renders_unordered_list_by_default
        render_inline(Component.new) { "content" }

        assert_selector "ul.flat-pack-list[role='list']"
        refute_selector "ol"
      end

      def test_renders_ordered_list_when_ordered
        render_inline(Component.new(ordered: true)) { "content" }

        assert_selector "ol.flat-pack-list[role='list']"
        refute_selector "ul"
      end

      def test_renders_list_items
        render_inline(Component.new) do
          "<li>Item 1</li><li>Item 2</li><li>Item 3</li>".html_safe
        end

        assert_selector "li", count: 3
        assert_text "Item 1"
        assert_text "Item 2"
        assert_text "Item 3"
      end

      def test_includes_spacing_classes
        render_inline(Component.new) { "content" }

        html = page.native.to_html
        assert_includes html, "flex flex-col"
        assert_includes html, "gap-3"
        refute_includes html, "space-y-3"
      end

      def test_list_item_css_clears_bottom_margin
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read

        assert_includes css, ".flat-pack-list > li[role=\"listitem\"]"
        assert_match(/\.flat-pack-list > li\[role="listitem"\] \{[^}]*margin-bottom:\s*0/m, css)
        assert_match(/\.flat-pack-list > li\[role="listitem"\] \{[^}]*margin-block-end:\s*0/m, css)
      end

      def test_merges_custom_classes
        render_inline(Component.new(class: "custom-class")) { "content" }

        assert_selector ".custom-class"
      end

      def test_accepts_data_attributes
        render_inline(Component.new(data: {testid: "my-list"})) { "content" }

        assert_selector "[data-testid='my-list']"
      end

      def test_divider_uses_a_straight_rule
        render_inline(Component.new(divider: true)) { "content" }

        assert_selector "ul.flat-pack-list.flat-pack-list-divided"
        refute_includes page.native.to_html, "divide-y"
      end

      def test_divider_rule_css_stays_square_and_unlayered
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        layer_end = layered_components_end_index(css)
        rule = css[/^\.flat-pack-list\.flat-pack-list-divided > li \+ li::before \{.*?\n\}/m]

        refute_nil rule
        assert_operator css.index(rule), :>, layer_end
        assert_includes rule, "height: 1px;"
        assert_includes rule, "background-color: var(--surface-border-color);"
        assert_includes rule, "border-radius: 0;"
        square = css[/\.flat-pack-list\.flat-pack-list-divided > li,\n\.flat-pack-list\.flat-pack-list-divided > li > a,.*?\n\}/m]
        refute_nil square
        assert_operator css.index(square), :>, layer_end
        assert_includes square, "border-radius: 0;"
      end

      def test_divided_rows_on_a_card_follow_the_card_corner
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        layer_end = layered_components_end_index(css)
        corner = css[/\.fp-card > \.flat-pack-list\.flat-pack-list-divided:first-child > :first-child,.*?\n\}/m]

        refute_nil corner
        assert_operator css.index(corner), :>, layer_end
        assert_includes corner, ".fp-card > [data-fp-card-padding]:first-child > .flat-pack-list.flat-pack-list-divided:first-child > :first-child"
        assert_includes corner, "border-top-left-radius: max(0px, calc(var(--card-radius) - var(--card-border-width) - var(--card-inset)));"
        assert_includes corner, "border-top-right-radius: max(0px, calc(var(--card-radius) - var(--card-border-width) - var(--card-inset)));"
        refute_includes corner, "overflow"

        bottom = css[/\.fp-card > \.flat-pack-list\.flat-pack-list-divided:last-child > :last-child,.*?\n\}/m]
        refute_nil bottom
        assert_operator css.index(bottom), :>, css.index(corner)
        assert_includes bottom, ".fp-card > [data-fp-card-padding]:last-child > .flat-pack-list.flat-pack-list-divided:last-child > :last-child"
        assert_includes bottom, "border-bottom-left-radius: max(0px, calc(var(--card-radius) - var(--card-border-width) - var(--card-inset)));"
        assert_includes css, ".fp-card > [data-fp-card-padding=\"none\"] {\n  --card-inset: 0px;\n}"
      end

      def test_flush_card_body_keeps_overflow_visible_around_a_divided_list
        render_inline(FlatPack::Card::Component.new(padding: :none)) do |card|
          card.body(padding: :none) do
            vc_test_controller.view_context.render(Component.new(divider: true)) do
              Item.new(hover: true).with_content("First").render_in(vc_test_controller.view_context)
            end
          end
        end

        assert_selector ".fp-card.overflow-visible"
        refute_selector ".fp-card.overflow-hidden"
        assert_selector ".fp-card > [data-fp-card-padding='none'] > ul.flat-pack-list-divided > li", text: "First"
        assert_includes page.find(".fp-card li")[:class], "hover:bg-[var(--list-item-hover-background-color)]"
        refute_includes page.find(".fp-card li")[:class], "rounded-[var(--radius-sm)]"
      end

      def test_divided_list_can_be_the_card_content
        list = vc_test_controller.view_context.render(Component.new(divider: true)) {
          Item.new(hover: true).with_content("Only").render_in(vc_test_controller.view_context)
        }
        render_inline(FlatPack::Card::Component.new(padding: :none)) { list }

        assert_selector ".fp-card.overflow-visible > ul.flat-pack-list-divided:first-child > li", text: "Only"
        assert_equal "none", page.find(".fp-card")["data-fp-card-padding"]
      end

      def test_renders_dense_spacing
        render_inline(Component.new(spacing: :dense)) { "content" }
        html = page.native.to_html
        assert_includes html, "gap-1"
        refute_includes html, "space-y-1"
      end

      def test_renders_none_spacing_without_a_gap_class
        render_inline(Component.new(spacing: :none)) { "content" }
        html = page.native.to_html
        refute_includes html, "gap-3"
        refute_includes html, "gap-1"
        refute_includes html, "space-y-0"
      end

      def test_key_value_none_spacing_omits_gap_y
        render_inline(Component.new(layout: :key_value, spacing: :none)) {
          Item.new(key: "Room").with_content("Studio B").render_in(vc_test_controller.view_context)
        }

        html = page.native.to_html
        refute_includes html, "gap-y-3"
        refute_includes html, "gap-y-1"
      end

      def test_unknown_spacing_falls_back_to_gap_3
        render_inline(Component.new(spacing: :tight)) { "content" }
        html = page.native.to_html
        assert_includes html, "gap-3"
        refute_includes html, "gap-1"
      end

      def test_enables_selectable_behavior_when_requested
        render_inline(Component.new(selectable: true)) { "content" }

        assert_selector "ul[data-controller='flat-pack--list-selectable']"
        assert_selector "ul[data-action='click->flat-pack--list-selectable#activate']"
      end

      def test_orderable_response_defaults_to_json_and_omits_the_value
        render_inline(Component.new(
          orderable: true,
          orderable_url: "/demo/list/reorder"
        )) { "content" }

        html = page.native.to_html
        assert_selector "ul[data-flat-pack--list-orderable-orderable-url-value='/demo/list/reorder']"
        assert_selector "ul[data-flat-pack--list-orderable-orderable-method-value='PATCH']"
        refute_includes html, "orderable-response-value"
      end

      def test_orderable_response_turbo_stream_sets_the_stimulus_value
        render_inline(Component.new(
          orderable: true,
          orderable_url: "/demo/list/reorder",
          orderable_response: :turbo_stream
        )) { "content" }

        assert_selector "ul[data-flat-pack--list-orderable-orderable-response-value='turbo_stream']"
      end

      def test_orderable_response_rejects_unknown_values
        error = assert_raises(ArgumentError) { Component.new(orderable_response: :html) }

        assert_equal "Invalid orderable_response: :html. Must be one of: json, turbo_stream.", error.message
      end

      def test_enables_orderable_behavior_when_requested
        render_inline(Component.new(
          orderable: true,
          orderable_url: "/demo/list/reorder",
          param_uuid_name: "moving_recording_id",
          param_target_position_name: "target_position"
        )) { "content" }

        assert_selector "ul.flat-pack-list--orderable[data-controller='flat-pack--list-orderable']"
        assert_selector "ul[data-flat-pack--list-orderable-orderable-url-value='/demo/list/reorder']"
        assert_selector "ul[data-flat-pack--list-orderable-orderable-method-value='PATCH']"
        assert_selector "ul[data-flat-pack--list-orderable-param-uuid-name-value='moving_recording_id']"
        assert_selector "ul[data-flat-pack--list-orderable-param-target-position-name-value='target_position']"
      end

      def test_divided_list_rows_are_square
        render_inline(Component.new(divider: true)) {
          Item.new(active: true, hover: true).with_content("Row").render_in(vc_test_controller.view_context)
        }

        html = page.native.to_html
        refute_includes html, "rounded-[var(--radius-sm)]"
        assert_includes html, "bg-[var(--list-item-active-background-color)]"
        assert_includes html, "hover:bg-[var(--list-item-hover-background-color)]"
      end

      def test_undivided_filled_rows_keep_the_radius
        render_inline(Component.new) {
          Item.new(active: true).with_content("Row").render_in(vc_test_controller.view_context)
        }

        assert_includes page.native.to_html, "rounded-[var(--radius-sm)]"
      end

      def test_divided_list_omits_the_spacing_gap
        render_inline(Component.new(spacing: :dense, divider: true)) { "content" }

        html = page.native.to_html
        assert_selector "ul.flat-pack-list.flat-pack-list-divided"
        refute_includes html, "gap-1"
        refute_includes html, "gap-3"
      end

      def test_plain_style_omits_the_spacing_gap
        render_inline(Component.new(style: :plain)) { "content" }

        html = page.native.to_html
        refute_includes html, "gap-3"
        refute_includes html, "gap-1"
        refute_selector "ul.flat-pack-list-divided"
      end

      def test_plain_list_rows_drop_radius_and_active_fill
        render_inline(Component.new(style: :plain)) {
          Item.new(active: true, hover: true).with_content("Row").render_in(vc_test_controller.view_context)
        }

        html = page.native.to_html
        refute_includes html, "rounded-[var(--radius-sm)]"
        refute_includes html, "bg-[var(--list-item-active-background-color)]"
        assert_includes html, "hover:bg-[var(--list-item-hover-background-color)]"
      end

      def test_style_must_be_filled_or_plain
        assert_raises(ArgumentError) { Component.new(style: :cards) }
      end

      def test_orderable_divided_list_skips_gap
        render_inline(Component.new(
          orderable: true,
          divider: true,
          orderable_url: "/demo/list/reorder"
        )) { "content" }

        html = page.native.to_html
        assert_selector "ul.flat-pack-list--orderable.flat-pack-list-divided"
        refute_includes html, "gap-3"
        refute_includes html, "gap-1"
      end

      def test_combines_selectable_and_orderable_controllers
        render_inline(Component.new(
          selectable: true,
          orderable: true,
          orderable_url: "/demo/list/reorder",
          param_uuid_name: "moving_recording_id",
          param_target_position_name: "target_position"
        )) { "content" }

        assert_selector "ul[data-controller='flat-pack--list-orderable flat-pack--list-selectable']"
        assert_selector "ul[data-action='click->flat-pack--list-selectable#activate']"
      end

      def test_ordered_list_wrapping_items_renders_markers
        render_inline(Component.new(ordered: true)) { rendered_items("First", "Second") }

        assert_selector "ol.flat-pack-list > li .flat-pack-list-item-marker", count: 2
        assert_selector "ol.flat-pack-list > li .flat-pack-list-item-marker[aria-hidden='true']", count: 2
        assert_text "First"
        assert_text "Second"
      end

      def test_unordered_list_wrapping_items_keeps_marker_slots
        render_inline(Component.new) { rendered_items("First", "Second") }

        assert_selector "ul.flat-pack-list > li .flat-pack-list-item-marker", count: 2
        refute_selector "ol"
      end

      def test_orderable_slot_is_a_visible_landing_mark
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        placeholder_rule = css[/\.flat-pack-list-reorder-placeholder \{[^}]+\}/]

        refute_nil placeholder_rule
        assert_includes placeholder_rule, "background-color: var(--list-item-hover-background-color)"
        assert_includes placeholder_rule, "border-radius: var(--radius-sm)"
        refute_includes placeholder_rule, "visibility: hidden"
        assert_includes css, "box-shadow: var(--shadow-lg)"
        assert_includes css, ".is-pressing"
        assert_includes css, "scale: 0.98"
        assert_includes css, "scale: 1.02"
        assert_includes css, ".flat-pack-list-reorder-placeholder.is-visible"
        assert_includes css, "color: var(--surface-muted-content-color)"
      end

      def test_marker_css_is_unlayered
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        layer_end = layered_components_end_index(css)

        assert_includes css, "counter-reset: flat-pack-list-item"
        assert_includes css, "ol.flat-pack-list"
        assert_operator css.index("ol.flat-pack-list"), :>, layer_end
      end

      def test_marker_css_targets_only_direct_item_slots
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read

        assert_includes css, "ol.flat-pack-list > li > .flat-pack-list-item-marker"
        assert_includes css, "ol.flat-pack-list > li > a.flat-pack-list-item-link > .flat-pack-list-item-marker"
        refute_includes css, "ol.flat-pack-list > li .flat-pack-list-item-marker {"
        refute_includes css, "ol.flat-pack-list > li .flat-pack-list-item-marker::before"
      end

      def test_nested_unordered_list_keeps_hidden_marker_slots
        nested = Component.new.with_content(rendered_items("Nested")).render_in(vc_test_controller.view_context)
        outer_item = Item.new.with_content(nested).render_in(vc_test_controller.view_context)
        render_inline(Component.new(ordered: true)) { outer_item }

        assert_selector "ol.flat-pack-list > li > span.flat-pack-list-item-marker", count: 1
        assert_selector "ol.flat-pack-list ul.flat-pack-list > li > span.flat-pack-list-item-marker", count: 1
      end

      def test_key_value_layout_renders_a_description_list
        row = key_value_row_builder
        render_inline(Component.new(layout: :key_value, key_width: "10rem", divider: true, spacing: :comfortable)) {
          row.call("Room", "Studio B")
        }

        assert_selector "dl.flat-pack-list.flat-pack-list--key-value.flat-pack-list-divided"
        refute_selector "dl[role='list']"
        refute_selector "ul"
        refute_selector "ol"
        assert_selector "dl > div.flat-pack-list-key-value-row > dt", text: "Room"
        assert_selector "dl > div.flat-pack-list-key-value-row > dd", text: "Studio B"
        html = page.native.to_html
        assert_includes html, "--fp-list-key-width: 10rem"
        refute_includes html, "gap-y-3"
        assert_includes html, "grid-cols-[max-content_var(--fp-list-key-width)_var(--stack-gap-md)_minmax(0,1fr)_max-content]"
        refute_includes html, "flat-pack-list-item-marker"
      end

      def test_key_value_fit_width_uses_the_widest_key
        row = key_value_row_builder
        render_inline(Component.new(layout: :key_value)) { row.call("Session notes", "Bring the ribbon mic") }

        assert_includes page.native.to_html, "--fp-list-key-width: max-content"
      end

      def test_key_value_dense_spacing_uses_row_gap_only
        row = key_value_row_builder
        render_inline(Component.new(layout: :key_value, spacing: :dense)) { row.call("Room", "Studio B") }

        html = page.native.to_html
        assert_includes html, "gap-y-1"
        refute_includes html, "gap-y-3"
        refute_includes html, "gap-1"
        refute_includes html, "gap-3"
      end

      def test_key_value_stack_below_uses_breakpoint_classes
        row = key_value_row_builder
        render_inline(Component.new(layout: :key_value, stack_below: :md)) { row.call("Room", "Studio B") }

        html = page.native.to_html
        assert_includes html, "grid-cols-1"
        assert_includes html, "md:grid-cols-[max-content_var(--fp-list-key-width)_var(--stack-gap-md)_minmax(0,1fr)_max-content]"
        assert_includes html, "md:grid-cols-subgrid"
      end

      def test_key_value_merges_a_caller_style_after_the_key_width
        row = key_value_row_builder
        render_inline(Component.new(layout: :key_value, style: "outline: 1px solid var(--surface-border-color)")) {
          row.call("Room", "Studio B")
        }

        style = page.find("dl")["style"]
        assert_includes style, "--fp-list-key-width: max-content"
        assert_includes style, "outline: 1px solid var(--surface-border-color)"
      end

      def test_key_value_sets_the_layout_while_rendering_rows
        seen = nil
        row = key_value_row_builder
        render_inline(Component.new(layout: :key_value, stack_below: :lg)) do
          seen = [Rendering.layout, Rendering.stack_below]
          row.call("Room", "Studio B")
        end

        assert_equal [:key_value, :lg], seen
        assert_equal :items, Rendering.layout
      end

      def test_key_value_rejects_ordered_orderable_and_selectable
        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, ordered: true) }
        assert_match(/ordered/, error.message)

        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, orderable: true) }
        assert_match(/orderable/, error.message)

        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, selectable: true) }
        assert_match(/selectable/, error.message)
      end

      def test_key_value_rejects_an_unknown_layout_width_or_breakpoint
        error = assert_raises(ArgumentError) { Component.new(layout: :cards) }
        assert_match(/Invalid layout/, error.message)

        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, key_width: "10rem; color: red") }
        assert_match(/Invalid key_width/, error.message)

        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, key_width: "10") }
        assert_match(/Invalid key_width/, error.message)

        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, stack_below: :xl) }
        assert_match(/Invalid stack_below/, error.message)
      end

      def test_items_layout_rejects_key_value_options
        error = assert_raises(ArgumentError) { Component.new(key_width: "10rem") }
        assert_match(/key_width/, error.message)

        error = assert_raises(ArgumentError) { Component.new(stack_below: :sm) }
        assert_match(/stack_below/, error.message)
      end

      def test_items_layout_is_unchanged
        render_inline(Component.new) { "content" }

        html = page.native.to_html
        assert_selector "ul.flat-pack-list[role='list']"
        refute_includes html, "flat-pack-list--key-value"
        refute_includes html, "--fp-list-key-width"
        assert_includes html, "gap-3"
      end

      def test_key_value_divider_rule_stays_square_and_unlayered
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        layer_end = layered_components_end_index(css)
        selector = ".flat-pack-list.flat-pack-list-divided.flat-pack-list--key-value > " \
          ".flat-pack-list-key-value-row + .flat-pack-list-key-value-row::before"
        rule = css[/^#{Regexp.escape(selector)} \{.*?\n\}/m]

        refute_nil rule
        assert_operator css.index(rule), :>, layer_end
        assert_includes rule, "height: 1px;"
        assert_includes rule, "background-color: var(--surface-border-color);"
        assert_includes rule, "border-radius: 0;"
        assert_includes css, ".flat-pack-list--key-value dd"
        refute_includes rule, "justify-content: center"
      end

      def test_align_is_inherited_by_items_rendered_in_the_list
        render_inline(Component.new(align: :center)) { rendered_items("Take 3") }

        assert_selector "ul.flat-pack-list > li.flex.items-center", text: "Take 3"
        refute_selector "ul.flat-pack-list > li.items-start"
        html = page.native.to_html
        assert_includes html, "gap-3"
        refute_includes html, "space-y-0"
      end

      def test_item_align_overrides_the_list
        render_inline(Component.new(align: :center)) do
          Item.new(align: :end).with_content("Override").render_in(vc_test_controller.view_context)
        end

        assert_selector "ul.flat-pack-list > li.flex.items-end", text: "Override"
        refute_selector "ul.flat-pack-list > li.items-center"
      end

      def test_invalid_align_raises
        error = assert_raises(ArgumentError) { Component.new(align: :middle) }
        assert_includes error.message, "Invalid align: :middle"
      end

      def test_key_value_rejects_a_non_start_align
        error = assert_raises(ArgumentError) { Component.new(layout: :key_value, align: :center) }
        assert_match(/align:/, error.message)
      end

      def test_ordered_list_keeps_icons_beside_markers
        first = Item.new(icon: :sun).with_content("Heat the pan").render_in(vc_test_controller.view_context)
        second = Item.new(icon: :star).with_content("Crack two eggs").render_in(vc_test_controller.view_context)
        render_inline(Component.new(ordered: true)) { [first, second].join.html_safe }

        assert_selector "ol.flat-pack-list > li > span.flat-pack-list-item-marker", count: 2
        assert_selector "ol.flat-pack-list > li > span.flat-pack-list-item-icon", count: 2
        assert_heroicon "sun", selector: "span.flat-pack-list-item-icon svg"
        assert_heroicon "star", selector: "span.flat-pack-list-item-icon svg"
      end

      private

      def key_value_row_builder
        context = vc_test_controller.view_context
        lambda do |key, value|
          Item.new(key: key).with_content(value).render_in(context)
        end
      end

      def rendered_items(*labels)
        labels.map { |label|
          Item.new.with_content(label).render_in(vc_test_controller.view_context)
        }.join.html_safe
      end

      def layered_components_end_index(css)
        start = css.index("@layer components")
        raise "missing @layer components" unless start

        open_at = css.index("{", start)
        depth = 0
        css.each_char.with_index do |char, index|
          next if index < open_at

          depth += 1 if char == "{"
          depth -= 1 if char == "}"
          return index if depth.zero? && index > open_at
        end

        raise "unclosed @layer components"
      end
    end
  end
end
