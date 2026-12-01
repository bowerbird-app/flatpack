# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Tooltip
    class ComponentTest < ViewComponent::TestCase
      def test_sets_tooltip_content_with_short_builder
        render_inline(Component.new) do |tooltip|
          tooltip.tooltip_content { "Tooltip body" }
          "Trigger"
        end

        assert_selector "[role='tooltip']", text: "Tooltip body"
        assert_text "Trigger"
      end

      def test_span_tag_keeps_the_tooltip_in_phrasing_content
        render_inline(Component.new(text: "Saved", tag: :span)) { "Icon" }

        assert_selector "span[data-controller='flat-pack--tooltip'] > span[role='tooltip']", text: "Saved"
        refute_selector "div"
      end

      def test_rejects_a_tag_that_is_not_div_or_span
        error = assert_raises(ArgumentError) { Component.new(tag: :p) }

        assert_includes error.message, "Invalid tag"
      end

      def test_does_not_expose_with_tooltip_content_helper
        component = Component.new

        refute component.respond_to?(:with_tooltip_content, true)
      end
    end
  end
end
