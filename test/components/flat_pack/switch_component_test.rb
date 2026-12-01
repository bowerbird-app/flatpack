# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Switch
    class ComponentTest < ViewComponent::TestCase
      def test_renders_switch_with_name
        render_inline(Component.new(name: "notifications"))

        assert_selector "input[type='checkbox'][name='notifications'][role='switch']"
        refute_selector "div[role='switch']"
        assert_selector "div[aria-hidden='true']", count: 2
        refute_selector "[aria-checked]"
      end

      def test_renders_unchecked_switch_by_default
        render_inline(Component.new(name: "notifications"))

        refute_selector "input[checked]"
        assert_selector "input[role='switch']"
        refute_selector "[aria-checked]"
        assert_track_follows_peer
      end

      def test_renders_checked_switch
        render_inline(Component.new(name: "notifications", checked: true))

        assert_selector "input[role='switch'][checked]"
        refute_selector "div[role='switch']"
        refute_selector "[aria-checked]"
        assert_track_follows_peer
      end

      def test_renders_with_label
        render_inline(Component.new(name: "notifications", label: "Enable notifications"))

        assert_selector "span", text: "Enable notifications"
      end

      def test_renders_help_text
        render_inline(Component.new(name: "notifications", help_text: "Receive product update emails."))

        assert_selector "p#notifications_help_text", text: "Receive product update emails."
        assert_selector "input[role='switch'][aria-describedby='notifications_help_text']"
      end

      def test_help_text_and_error_sit_beside_the_control
        render_inline(Component.new(
          name: "notifications",
          label: "Enable notifications",
          help_text: "Receive product update emails.",
          error: "This field is required"
        ))

        assert_selector ".flat-pack-switch-wrapper.flex.items-start > label > input[role='switch']"
        assert_selector ".flat-pack-switch-copy > span", text: "Enable notifications"
        assert_selector ".flat-pack-switch-copy > p#notifications_help_text", text: "Receive product update emails."
        assert_selector ".flat-pack-switch-copy > span#notifications_error", text: "This field is required"
        assert_selector "input[aria-describedby='notifications_help_text notifications_error'][aria-invalid='true']"
        refute_selector ".flat-pack-switch-wrapper > p"
        refute_selector ".flat-pack-switch-wrapper > span#notifications_error"
      end

      def test_renders_without_label
        render_inline(Component.new(name: "notifications"))

        refute_selector "span", text: "Enable notifications"
      end

      def test_renders_disabled_switch
        render_inline(Component.new(name: "notifications", disabled: true))

        assert_selector "input[disabled]"
      end

      def test_renders_required_switch
        render_inline(Component.new(name: "notifications", required: true))

        assert_selector "input[required]"
      end

      def test_renders_with_error_message
        render_inline(Component.new(name: "notifications", error: "This field is required"))

        assert_selector "span", text: "This field is required"
        assert_selector "input[role='switch'][aria-invalid='true'][aria-describedby='notifications_error']"
      end

      def test_renders_small_size
        render_inline(Component.new(name: "notifications", size: :sm))

        assert_selector "input[type='checkbox']"
        assert_includes page.native.to_html, "h-5"
        assert_includes page.native.to_html, "w-9"
      end

      def test_renders_medium_size
        render_inline(Component.new(name: "notifications", size: :md))

        assert_selector "input[type='checkbox']"
        assert_includes page.native.to_html, "h-6"
        assert_includes page.native.to_html, "w-11"
      end

      def test_renders_large_size
        render_inline(Component.new(name: "notifications", size: :lg))

        assert_selector "input[type='checkbox']"
        assert_includes page.native.to_html, "h-7"
        assert_includes page.native.to_html, "w-12"
      end

      def test_default_size_is_medium
        render_inline(Component.new(name: "notifications"))

        assert_includes page.native.to_html, "h-6"
        assert_includes page.native.to_html, "w-11"
      end

      def test_raises_error_for_invalid_size
        assert_raises(ArgumentError) do
          Component.new(name: "notifications", size: :xl)
        end
      end

      def test_raises_error_without_name
        assert_raises(ArgumentError) do
          Component.new
        end
      end

      def test_merges_custom_classes
        render_inline(Component.new(name: "notifications", class: "custom-class"))

        assert_selector "div.custom-class"
      end

      def test_accepts_data_attributes
        render_inline(Component.new(name: "notifications", data: {testid: "switch"}))

        assert_selector "input[data-testid='switch']"
      end

      def test_accepts_aria_attributes
        render_inline(Component.new(name: "notifications", aria: {label: "Toggle notifications"}))

        assert_selector "input[aria-label='Toggle notifications']"
      end

      def test_accepts_id_attribute
        render_inline(Component.new(name: "notifications", id: "notification-switch"))

        assert_selector "input#notification-switch"
      end

      def test_input_has_value_attribute
        render_inline(Component.new(name: "notifications"))

        assert_selector "input[value='1']"
      end

      def test_filters_dangerous_onclick_attribute
        render_inline(Component.new(name: "notifications", onclick: "alert('xss')"))

        refute_selector "input[onclick]"
      end

      def test_thumb_and_track_use_standard_easing
        render_inline(Component.new(name: "notifications"))

        html = page.native.to_html
        assert_includes html, "ease-[var(--easing-standard)]"
        assert_includes html, "duration-[var(--duration-base)]"
        refute_includes html, "ease-in-out"
      end

      private

      def assert_track_follows_peer
        track = page.all("div[aria-hidden='true']").first
        class_names = track[:class].split

        assert_includes class_names, "bg-[var(--switch-track-background-color)]"
        assert_includes class_names, "peer-checked:bg-[var(--switch-track-checked-background-color)]"
        refute_includes class_names, "bg-[var(--switch-track-checked-background-color)]"
      end
    end
  end
end
