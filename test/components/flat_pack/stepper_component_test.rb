# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Stepper
    class ComponentTest < ViewComponent::TestCase
      def test_renders_current_step
        render_inline(Component.new(steps: ["Details", "Review", "Done"], current_step: 2))

        assert_selector "ol[aria-label='Progress']"
        assert_selector "li[data-status='complete']", text: "Details"
        assert_selector "p[aria-current='step']", text: "Review"
        assert_selector "li[data-status='upcoming']", text: "Done"
      end

      def test_vertical_with_href
        render_inline(Component.new(
          orientation: :vertical,
          current_step: 1,
          steps: [
            {label: "Account", href: "/demo/forms"},
            {label: "Finish"}
          ]
        ))

        assert_selector "a[href='/demo/forms']", text: "Account"
      end

      def test_current_step_out_of_bounds_raises
        error = assert_raises(ArgumentError) { Component.new(steps: ["A", "B"], current_step: 3) }

        assert_match(/current_step must be between/, error.message)
      end

      def test_too_few_steps_raises
        error = assert_raises(ArgumentError) { Component.new(steps: ["Only"]) }

        assert_match(/at least two labels/, error.message)
      end

      def test_horizontal_stacks_the_marker_above_the_copy_from_sm
        render_inline(Component.new(
          current_step: 2,
          steps: [
            {label: "Details", description: "Name and contact"},
            {label: "Review", description: "Check the summary"},
            {label: "Pay", description: "Confirm the charge"},
            {label: "Done", description: "Receipt sent"}
          ]
        ))

        assert_equal "flex flex-col gap-4 sm:flex-row sm:items-start", page.find("ol")[:class]

        items = page.all("ol > li")
        assert_equal 4, items.size
        items.each do |item|
          assert_equal "relative flex flex-1 items-start gap-3 sm:min-w-0 sm:flex-col", item[:class]
          assert_equal "min-w-0 pt-1 sm:relative sm:z-10", item.find("div")[:class]
        end

        connectors = page.all("ol > li > span.pointer-events-none", visible: :all)
        assert_equal 3, connectors.size
        connectors.each do |connector|
          assert_equal(
            "pointer-events-none absolute left-8 right-0 top-4 z-0 hidden h-px " \
              "bg-[var(--stepper-upcoming-color)] sm:left-4 sm:-right-8 sm:block",
            connector[:class]
          )
        end
        assert_empty items.last.all("span.pointer-events-none", visible: :all)
      end

      def test_vertical_step_classes_stay_beside_the_copy
        render_inline(Component.new(
          orientation: :vertical,
          current_step: 2,
          steps: [
            {label: "Account", description: "Email and password"},
            {label: "Finish", description: "You are in"}
          ]
        ))

        assert_equal "flex flex-col gap-0", page.find("ol")[:class]

        items = page.all("ol > li")
        assert_equal 2, items.size
        items.each do |item|
          assert_equal "relative flex gap-3 pb-6 last:pb-0", item[:class]
          assert_equal "min-w-0 pt-1", item.find("div")[:class]
          refute_includes item[:class], "sm:flex-col"
        end

        connector = page.find("ol > li > span.pointer-events-none", visible: :all)
        assert_equal(
          "pointer-events-none absolute left-4 top-8 bottom-0 w-px bg-[var(--stepper-upcoming-color)]",
          connector[:class]
        )
        assert_empty items.last.all("span.pointer-events-none", visible: :all)
      end

      def test_markers_use_kit_paint_class
        render_inline(Component.new(steps: ["Details", "Review", "Done"], current_step: 2))

        html = page.native.to_html

        assert_includes html, "fp-stepper-marker"
        refute_includes html, "bg-[var(--stepper-complete-color)]"
        refute_includes html, "text-[var(--color-success-text)]"
        assert_selector "li[data-status='complete'] > span.fp-stepper-marker"
        assert_selector "li[data-status='current'] > span.fp-stepper-marker"
        assert_selector "li[data-status='upcoming'] > span.fp-stepper-marker"
      end
    end
  end
end
