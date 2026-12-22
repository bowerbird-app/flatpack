# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Grid
    class ComponentTest < ViewComponent::TestCase
      def test_renders_grid_with_default_settings
        render_inline(Component.new) do
          "Grid content"
        end

        assert_selector "div.grid"
        assert_text "Grid content"
      end

      def test_renders_auto_responsive_grid_by_default
        render_inline(Component.new) do
          "Content"
        end

        assert_selector "div.grid-cols-1"
        assert_selector "div.sm\\:grid-cols-2"
        assert_selector "div.lg\\:grid-cols-3"
        assert_selector "div.xl\\:grid-cols-4"
      end

      def test_renders_grid_with_specific_columns
        render_inline(Component.new(cols: 3)) do
          "Content"
        end

        assert_selector "div.grid-cols-1"
        assert_selector "div.md\\:grid-cols-2"
        assert_selector "div.lg\\:grid-cols-3"
      end

      def test_renders_grid_with_medium_gap
        render_inline(Component.new(gap: :md)) do
          "Content"
        end

        assert_includes page.find("div.grid")[:class], "gap-[var(--stack-gap-md)]"
      end

      def test_renders_grid_with_small_gap
        render_inline(Component.new(gap: :sm)) do
          "Content"
        end

        assert_includes page.find("div.grid")[:class], "gap-[var(--stack-gap-sm)]"
      end

      def test_renders_grid_with_large_gap
        render_inline(Component.new(gap: :lg)) do
          "Content"
        end

        assert_includes page.find("div.grid")[:class], "gap-[var(--stack-gap-lg)]"
      end

      def test_renders_grid_with_stretch_alignment
        render_inline(Component.new(align: :stretch)) do
          "Content"
        end

        assert_selector "div.items-stretch"
      end

      def test_renders_grid_with_start_alignment
        render_inline(Component.new(align: :start)) do
          "Content"
        end

        assert_selector "div.items-start"
      end

      def test_renders_grid_with_center_alignment
        render_inline(Component.new(align: :center)) do
          "Content"
        end

        assert_selector "div.items-center"
      end

      def test_raises_error_for_invalid_cols
        assert_raises(ArgumentError) do
          Component.new(cols: :invalid)
        end
      end

      def test_raises_error_for_invalid_gap
        assert_raises(ArgumentError) do
          Component.new(gap: :invalid)
        end
      end

      def test_raises_error_for_invalid_align
        assert_raises(ArgumentError) do
          Component.new(align: :invalid)
        end
      end

      def test_accepts_custom_classes
        render_inline(Component.new(class: "custom-class")) do
          "Content"
        end

        assert_selector "div.grid.custom-class"
      end

      def test_accepts_data_attributes
        render_inline(Component.new(data: {controller: "custom"})) do
          "Content"
        end

        assert_selector "div[data-controller='custom']"
      end

      def test_default_block_content_does_not_wrap_items
        render_inline(Component.new) do
          "<p>Direct child</p>".html_safe
        end

        assert_selector "div.grid > p", text: "Direct child"
        refute_selector "div.grid > div > p"
      end

      def test_item_slot_wraps_content_without_span_classes
        render_inline(Component.new) do |grid|
          grid.with_item(class: "host-cell") { "Plain cell" }
        end

        assert_selector "div.grid > div.fp-grid__item.host-cell", text: "Plain cell"
        html = page.native.to_html
        refute_includes html, "col-span-"
      end

      def test_four_column_preset_stays_one_column_below_md
        render_inline(Component.new(cols: 4)) do |grid|
          grid.with_item(span: :full) { "Full width" }
        end

        classes = page.find("div.grid")[:class].split
        assert_includes classes, "grid-cols-1"
        assert_includes classes, "md:grid-cols-2"
        assert_includes classes, "lg:grid-cols-4"
        refute_includes classes, "grid-cols-2"
        assert_includes page.find("div.fp-grid__item")[:class].split, "col-span-full"
      end

      def test_bare_integer_span_starts_where_the_preset_has_enough_columns
        expectations = {
          :auto => "fp-grid__item sm:col-span-2",
          2 => "fp-grid__item md:col-span-2",
          3 => "fp-grid__item md:col-span-2",
          4 => "fp-grid__item md:col-span-2"
        }

        expectations.each do |cols, expected|
          render_inline(Component.new(cols: cols)) do |grid|
            grid.with_item(span: 2) { "Wide" }
          end

          assert_equal expected, page.find("div.fp-grid__item")[:class], "cols: #{cols.inspect}"
        end
      end

      def test_bare_integer_span_clamps_when_the_preset_never_has_enough_columns
        render_inline(Component.new(cols: 2)) do |grid|
          grid.with_item(span: 3) { "Clamped" }
        end

        assert_equal "fp-grid__item md:col-span-2", page.find("div.fp-grid__item")[:class]
      end

      def test_item_span_base_is_explicit
        render_inline(Item.new(span: {base: 2})) { "Phone" }

        classes = page.find("div.fp-grid__item")[:class].split
        assert_includes classes, "col-span-2"
        refute_includes classes, "sm:col-span-2"
      end

      def test_host_col_span_wins_over_span
        render_inline(Item.new(span: {md: 2, lg: 8}, class: "md:col-span-4 custom")) { "Host" }

        assert_equal "fp-grid__item lg:col-span-8 md:col-span-4 custom", page.find("div.fp-grid__item")[:class]
      end

      def test_item_span_hash_maps_breakpoints
        render_inline(Component.new(cols: 12)) do |grid|
          grid.with_item(span: {base: 1, md: 2, lg: 8}) { "Hero" }
        end

        html = page.native.to_html
        assert_includes html, "col-span-1"
        assert_includes html, "md:col-span-2"
        assert_includes html, "lg:col-span-8"
        refute_includes html, "sm:col-span-"
        refute_includes html, "xl:col-span-"
      end

      def test_item_span_full
        render_inline(Component.new) do |grid|
          grid.with_item(span: :full) { "Full width" }
        end

        assert_includes page.native.to_html, "col-span-full"
      end

      def test_item_span_full_in_hash
        render_inline(Component.new) do |grid|
          grid.with_item(span: {base: :full, lg: 6}) { "Stacked then half" }
        end

        html = page.native.to_html
        assert_includes html, "col-span-full"
        assert_includes html, "lg:col-span-6"
      end

      def test_grid_item_can_render_inside_default_content
        view = vc_test_controller.view_context

        render_inline(Component.new(cols: 4)) do
          view.render(Item.new(span: 3)) { "Nested" }
        end

        assert_equal "fp-grid__item", page.find("div.fp-grid__item")[:class]
        assert_text "Nested"
      end

      def test_rejects_invalid_span
        error = assert_raises(ArgumentError) { Item.new(span: 13) }
        assert_match(/Invalid span/, error.message)
      end

      def test_rejects_non_integer_span
        error = assert_raises(ArgumentError) { Item.new(span: 2.5) }
        assert_match(/integer/i, error.message)

        error = assert_raises(ArgumentError) { Item.new(span: {md: 2.5}) }
        assert_match(/integer/i, error.message)
        assert_match(/2\.5/, error.message)
      end

      def test_rejects_invalid_span_breakpoint
        error = assert_raises(ArgumentError) { Item.new(span: {tablet: 2}) }
        assert_match(/Invalid span breakpoints/, error.message)
      end

      def test_default_span_mode_keeps_the_preset_start
        render_inline(Component.new(cols: 4)) do |grid|
          grid.with_item(span: 2) { "Wide" }
        end

        assert_equal "fp-grid__item md:col-span-2", page.find("div.fp-grid__item")[:class]
      end

      def test_proportional_span_keeps_the_same_fraction_of_the_row
        render_inline(Component.new(cols: 4, span_mode: :proportional)) do |grid|
          grid.with_item(span: 2) { "Half" }
        end

        assert_equal "fp-grid__item col-span-1 lg:col-span-2", page.find("div.fp-grid__item")[:class]
      end

      def test_proportional_span_on_auto_cols_covers_four_breakpoints
        render_inline(Component.new(cols: :auto, span_mode: :proportional)) do |grid|
          grid.with_item(span: 3) { "Three of four" }
        end

        assert_equal "fp-grid__item col-span-1 sm:col-span-2 lg:col-span-3", page.find("div.fp-grid__item")[:class]
      end

      def test_item_span_mode_overrides_the_grid_default
        render_inline(Component.new(cols: 4, span_mode: :default)) do |grid|
          grid.with_item(span: 2, span_mode: :proportional) { "Half" }
        end

        assert_equal "fp-grid__item col-span-1 lg:col-span-2", page.find("div.fp-grid__item")[:class]
      end

      def test_proportional_span_leaves_a_hash_as_written
        render_inline(Component.new(cols: 4, span_mode: :proportional)) do |grid|
          grid.with_item(span: {base: 1, md: 2, lg: 2}) { "Hash" }
        end

        assert_equal "fp-grid__item col-span-1 md:col-span-2 lg:col-span-2", page.find("div.fp-grid__item")[:class]
      end

      def test_rejects_an_unknown_span_mode
        error = assert_raises(ArgumentError) { Component.new(span_mode: :fraction) }

        assert_includes error.message, "Invalid span_mode"
      end

      def test_stretch_passes_the_row_through_a_lone_card_and_leaves_other_cells_alone
        short = card_html("Short", "One line.")
        pair = card_html("Pair", "With a sibling.")

        render_inline(Component.new(align: :stretch, cols: 3)) do |grid|
          grid.with_item { short }
          grid.with_item { "<span class=\"fp-control\">Go</span>".html_safe }
          grid.with_item { "#{pair}<span>Also</span>".html_safe }
        end

        assert_selector "div.grid.items-stretch"
        cells = page.all("div.fp-grid__item")
        assert_equal ["fp-grid__item"] * 3, cells.map { |cell| cell[:class] }

        lone = cells[0]
        assert_equal "fp-card", lone.find("> .fp-card", match: :first)[:class].split.first
        assert_equal 1, lone.all("> *").size
        assert_selector ".fp-card > .flex-1", text: "One line."

        control = cells[1]
        assert_equal "Go", control.find("> .fp-control").text
        refute_includes control[:class], "flex"

        pair_cell = cells[2]
        assert_equal 2, pair_cell.all("> *").size
      end

      def test_start_and_center_do_not_use_the_stretch_contract
        short = card_html("Short", "One line.")

        %i[start center].each do |align|
          render_inline(Component.new(align: align, cols: 3)) do |grid|
            grid.with_item { short }
          end

          classes = page.find("div.grid")[:class].split
          assert_includes classes, "items-#{align}"
          refute_includes classes, "items-stretch"
          assert_equal "fp-grid__item", page.find("div.fp-grid__item")[:class]
        end
      end

      def test_featured_and_overlay_cards_stay_direct_children_of_the_cell
        featured_card = card_html("Featured", "Short copy.", variant: :featured)
        framed_card = card_html("Photo", "On the picture.", variant: :overlay, aspect_ratio: "16/9")
        open_card = card_html("Photo", "No frame.", variant: :overlay)

        render_inline(Component.new(cols: 3)) do |grid|
          grid.with_item { featured_card }
          grid.with_item { framed_card }
          grid.with_item { open_card }
        end

        featured = page.find(".fp-card--featured")
        assert_selector ".fp-grid__item > .fp-card--featured > .fp-card__featured-grid"
        refute_includes featured[:class], "flex-col"

        framed = page.find(".fp-card--overlay", match: :first)
        assert_includes framed[:style], "--fp-card-aspect"
        open = page.all(".fp-card--overlay").last
        refute_includes open[:style].to_s, "--fp-card-aspect"
      end

      def test_stretch_css_fills_a_lone_card_and_skips_the_other_cases
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        rules = css[/\.grid\.items-stretch > \.fp-grid__item:has\(> \.fp-card:only-child\) \{.*?\n\}/m]

        assert_includes rules, "display: flex;"
        assert_includes rules, "flex-direction: column;"
        assert_includes rules, "min-width: 0;"

        card = css[/\.grid\.items-stretch > \.fp-grid__item > \.fp-card:only-child:not\(\.fp-card--overlay\) \{.*?\n\}/m]
        assert_includes card, "flex: 1 1 auto;"
        assert_includes card, "min-width: 0;"

        overlay = css[/\.grid\.items-stretch > \.fp-grid__item > \.fp-card--overlay:only-child:not\(\[style\*="--fp-card-aspect"\]\) \{.*?\n\}/m]
        assert_includes overlay, "flex: 1 1 auto;"

        featured = css[/\.grid\.items-stretch > \.fp-grid__item > \.fp-card--featured:only-child > \.fp-card__featured-grid \{.*?\n\}/m]
        assert_includes featured, "height: 100%;"

        stacked = css[/\.grid\.items-stretch > \.fp-grid__item > \.fp-card--featured:only-child > \.fp-card__featured-grid:has\(> \.fp-card__featured-media\) \{.*?\n\}/m]
        assert_includes stacked, "grid-template-rows: auto minmax(0, 1fr);"

        stretch_rules = [rules, card, overlay, featured].join("\n")
        refute_includes stretch_rules, "items-start"
        refute_includes stretch_rules, "items-center"
      end

      private

      def card_html(title, body, variant: :default, aspect_ratio: nil)
        render_inline(FlatPack::Card::Component.new(border: :strong, variant: variant, aspect_ratio: aspect_ratio)) do |card|
          card.title { title }
          card.body { body }
          card.footer { "Open" }
        end.to_html.html_safe
      end
    end
  end
end
