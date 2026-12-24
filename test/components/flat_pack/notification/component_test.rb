# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Notification
    class ComponentTest < ViewComponent::TestCase
      def test_does_not_render_badge_when_unread_count_is_nil
        render_inline(Component.new(unread_count: nil, see_all_href: "/notifications"))

        refute_selector "span[aria-hidden='true']"
      end

      def test_does_not_render_badge_when_unread_count_is_zero
        render_inline(Component.new(unread_count: 0, see_all_href: "/notifications"))

        refute_selector "span[aria-hidden='true']"
      end

      def test_does_not_render_badge_when_unread_count_is_negative
        render_inline(Component.new(unread_count: -1, see_all_href: "/notifications"))

        refute_selector "span[aria-hidden='true']"
      end

      def test_renders_badge_text_for_single_unread_notification
        render_inline(Component.new(unread_count: 1, see_all_href: "/notifications"))

        assert_selector "span[aria-hidden='true']", text: "1"
      end

      def test_renders_badge_text_for_nine_unread_notifications
        render_inline(Component.new(unread_count: 9, see_all_href: "/notifications"))

        assert_selector "span[aria-hidden='true']", text: "9"
      end

      def test_renders_nine_plus_for_ten_unread_notifications
        render_inline(Component.new(unread_count: 10, see_all_href: "/notifications"))

        assert_selector "span[aria-hidden='true']", text: "9+"
      end

      def test_renders_nine_plus_for_large_unread_counts
        render_inline(Component.new(unread_count: 100, see_all_href: "/notifications"))

        assert_selector "span[aria-hidden='true']", text: "9+"
      end

      def test_renders_button_trigger
        render_inline(Component.new(see_all_href: "/notifications"))

        assert_selector "button[type='button'][aria-haspopup='dialog']"
      end

      def test_uses_provided_trigger_id
        render_inline(Component.new(trigger_id: "notification-trigger", see_all_href: "/notifications"))

        assert_selector "button#notification-trigger"
      end

      def test_generates_trigger_id_when_none_is_provided
        render_inline(Component.new(see_all_href: "/notifications"))

        assert_selector "button[id^='flat-pack-notification-']"
      end

      def test_includes_base_aria_label_when_unread_count_is_zero
        render_inline(Component.new(unread_count: 0, see_all_href: "/notifications"))

        assert_selector "button[aria-label='Notifications']"
      end

      def test_includes_unread_count_in_aria_label
        render_inline(Component.new(unread_count: 3, see_all_href: "/notifications"))

        assert_selector "button[aria-label='Notifications, 3 unread']"
      end

      def test_includes_nine_or_more_in_aria_label_for_large_counts
        render_inline(Component.new(unread_count: 12, see_all_href: "/notifications"))

        assert_selector "button[aria-label='Notifications, 9 or more unread']"
      end

      def test_renders_popover_component
        render_inline(Component.new(trigger_id: "notification-trigger", see_all_href: "/notifications"))

        assert_selector "div[data-controller='flat-pack--popover']"
      end

      def test_popover_has_expected_trigger_id_data_attribute
        render_inline(Component.new(trigger_id: "notification-trigger", see_all_href: "/notifications"))

        assert_selector "div[data-flat-pack--popover-trigger-id-value='notification-trigger']"
      end

      def test_popover_uses_configured_placement
        render_inline(Component.new(trigger_id: "notification-trigger", placement: :left, see_all_href: "/notifications"))

        assert_selector "div[data-flat-pack--popover-placement-value='left']"
      end

      def test_popover_closes_on_navigate
        render_inline(Component.new(trigger_id: "notification-trigger", see_all_href: "/notifications"))

        assert_selector "div[data-flat-pack--popover-close-on-navigate-value='true']"
      end

      def test_popover_includes_custom_width_and_padding_classes
        render_inline(Component.new(trigger_id: "notification-trigger", see_all_href: "/notifications"))

        html = page.native.to_html

        assert_includes html, "w-80"
        assert_includes html, "max-w-[calc(100vw-2rem)]"
        assert_includes html, "overflow-hidden"
        assert_includes html, "!p-0"
        refute_includes html, "pb-12"
      end

      def test_renders_notification_title
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(title: "New comment")]))

        assert_text "New comment"
      end

      def test_renders_notification_body
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(body: "Marco commented.")]))

        assert_text "Marco commented."
      end

      def test_applies_zero_bottom_margin_to_notification_rows
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification]))

        assert_selector "li.mb-0", text: "New comment"
      end

      def test_does_not_render_icon_column_when_icon_is_blank
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(icon: "")]))

        refute_selector "li span svg"
      end

      def test_left_aligns_notification_title_and_body
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification]))

        assert_selector "li .text-left", text: "New comment"
      end

      def test_renders_linked_notification_item_when_href_is_provided
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(href: "/notifications/1")]))

        assert_selector "li a[href='/notifications/1']"
      end

      def test_renders_non_linked_notification_item_when_href_is_missing
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(href: nil)]))

        assert_selector "li[role='listitem']", text: "New comment"
        refute_selector "li a"
      end

      def test_rollup_defaults_to_regular_notification_when_rollup_key_is_missing
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(children: [notification(title: "Nested")])]))

        refute_selector "[data-controller='flat-pack--notification-rollup']"
        refute_selector "[data-flat-pack--notification-rollup-target='trigger']"
      end

      def test_renders_rollup_controller_and_caret_for_rollup_rows
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification]))

        assert_selector "[data-controller='flat-pack--notification-rollup']"
        assert_selector "[data-flat-pack--notification-rollup-target='trigger'][aria-expanded='false']"
        assert_heroicon "chevron-down", selector: "[data-flat-pack--notification-rollup-target='icon']"
      end

      def test_rollup_parent_does_not_require_href
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification(href: nil)]))

        assert_selector "[data-flat-pack--notification-rollup-target='trigger']", text: "Build completed"
      end

      def test_renders_rollup_children_inside_collapsible_container
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification]))

        assert_selector "li[data-flat-pack--notification-rollup-target='row'].hidden", visible: :all
        assert_selector "div[data-flat-pack--notification-rollup-target='content'][hidden]", visible: :all
        assert_selector "div[data-flat-pack--notification-rollup-target='content'] li", visible: :all
        assert_includes page.text(:all), "Nested alert"
        refute_includes page.native.to_html, " ml-4"
      end

      def test_rollup_parent_shows_unread_children_counter_badge
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification(children: [
          notification(title: "Child 1", unread: true),
          notification(title: "Child 2", unread: true),
          notification(title: "Child 3", unread: false)
        ])]))

        assert_selector "[data-flat-pack--notification-rollup-target='trigger'] .fp-rollup-counter-badge[aria-hidden='true']", text: "2"
      end

      def test_rollup_parent_counter_badge_caps_at_nine_plus
        children = Array.new(10) { |index| notification(title: "Child #{index}", unread: true) }
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification(children: children)]))

        assert_selector "[data-flat-pack--notification-rollup-target='trigger'] .fp-rollup-counter-badge", text: "9+"
      end

      def test_rollup_parent_counter_badge_is_hidden_when_no_unread_children
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification(children: [
          notification(title: "Child 1", unread: false),
          notification(title: "Child 2", unread: false)
        ])]))

        refute_selector "[data-flat-pack--notification-rollup-target='trigger'] .fp-rollup-counter-badge"
      end

      def test_rollup_parent_does_not_use_fp_red_dot_when_counter_badge_is_used
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification(children: [notification(unread: true)])]))

        refute_selector "[data-flat-pack--notification-rollup-target='trigger'] svg.fp-red-dot"
      end

      def test_nested_unread_icons_still_render_fp_red_dot
        render_inline(Component.new(see_all_href: "/notifications", notifications: [rollup_notification(children: [notification(unread: true)])]))

        assert_selector "[data-flat-pack--notification-rollup-target='content'] svg.fp-red-dot", visible: :all
      end

      def test_applies_active_styling_when_notification_is_unread
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(unread: true)]))

        assert_includes page.native.to_html, "bg-[var(--list-item-active-background-color)]"
      end

      def test_adds_fp_red_dot_class_to_unread_notification_icon
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(unread: true, icon: :bell)]))

        assert_heroicon "bell", selector: "li svg.fp-red-dot"
      end

      def test_does_not_add_fp_red_dot_class_to_read_notification_icon
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(unread: false, icon: :bell)]))

        refute_heroicon "bell", selector: "li svg.fp-red-dot"
      end

      def test_renders_empty_state_when_notifications_are_empty
        render_inline(Component.new(see_all_href: "/notifications"))

        assert_text "No recent notifications"
      end

      def test_renders_configured_empty_state
        render_inline(Component.new(see_all_href: "/notifications", empty_text: "Nothing new"))

        assert_text "Nothing new"
      end

      def test_renders_time_element_for_valid_iso8601_timestamp
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(time: "2026-07-03T10:30:00Z")]))

        assert_selector "time[datetime]"
      end

      def test_sets_timestamp_datetime_attribute
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(time: "2026-07-03T10:30:00Z")]))

        assert_selector "time[datetime='2026-07-03T10:30:00Z']"
      end

      def test_uses_timestamp_stimulus_controller
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(time: "2026-07-03T10:30:00Z")]))

        assert_selector "time[data-controller='flat-pack--timestamp']"
      end

      def test_uses_short_timestamp_data_attribute
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(time: "2026-07-03T10:30:00Z")]))

        assert_selector "time[data-flat-pack--timestamp-shorten-timestamp-value='true']"
      end

      def test_uses_timestamp_fallback_behavior_when_timestamp_is_invalid
        render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(time: "not-a-timestamp")]))

        assert_selector "span.flat-pack-timestamp"
      end

      def test_does_not_require_preformatted_relative_timestamp_strings
        travel_to Time.zone.parse("2026-07-03 12:00:00 UTC") do
          render_inline(Component.new(see_all_href: "/notifications", notifications: [notification(time: "2026-07-03T10:30:00Z")]))
        end

        assert_text "2hr ago"
        refute_text "2 hours ago"
      end

      def test_renders_footer_link_text
        render_inline(Component.new(see_all_href: "/notifications"))

        assert_text "See all notifications"
      end

      def test_links_footer_item_to_see_all_href
        render_inline(Component.new(see_all_href: "/notifications"))

        assert_link "See all notifications", href: "/notifications"
      end

      def test_raises_error_when_see_all_href_is_missing
        assert_raises(ArgumentError) do
          Component.new
        end
      end

      def test_raises_error_when_see_all_href_is_blank
        assert_raises(ArgumentError) do
          Component.new(see_all_href: "")
        end
      end

      def test_raises_error_when_see_all_href_is_unsafe
        assert_raises(ArgumentError) do
          Component.new(see_all_href: "javascript:alert(1)")
        end
      end

      def test_raises_error_for_invalid_placement
        assert_raises(ArgumentError) do
          Component.new(see_all_href: "/notifications", placement: :invalid)
        end
      end

      def test_merges_system_arguments_on_wrapper
        render_inline(Component.new(see_all_href: "/notifications", class: "custom-wrapper", data: {testid: "notifications"}))

        assert_selector "div.custom-wrapper[data-testid='notifications']"
      end

      def test_default_panel_keeps_the_max_h_96_class
        render_inline(Component.new(see_all_href: "/notifications"))

        assert_selector "div.max-h-96.overflow-y-auto"
        refute_includes page.native.to_html, "max-height:"
      end

      def test_max_height_sets_an_inline_length_and_drops_max_h_96
        render_inline(Component.new(see_all_href: "/notifications", max_height: " 9rem "))

        assert_selector "div.overflow-y-auto[style='max-height: 9rem;']"
        refute_selector "div.max-h-96"
      end

      def test_max_height_keeps_rows_past_the_cap_in_the_scrolling_list
        render_inline(Component.new(
          see_all_href: "/notifications",
          max_height: "9rem",
          unread_count: 4,
          notifications: 4.times.map { |index|
            notification(title: "Note #{index + 1}", body: "Body #{index + 1}")
          }
        ))

        panel = page.find("div.overflow-y-auto")
        assert_equal "max-height: 9rem;", panel["style"]
        assert_includes panel.text, "Note 1"
        assert_includes panel.text, "Note 4"
        assert_includes panel.text, "Body 4"
        refute_includes panel.text, "See all notifications"
        assert_selector "a[href='/notifications']", text: "See all notifications"
      end

      def test_default_rows_keep_the_filled_list
        render_inline(Component.new(see_all_href: "/notifications", notifications: [
          notification(unread: true, title: "Unread note"),
          notification(unread: false, title: "Read note")
        ]))

        assert_selector "ul.flat-pack-list.flat-pack-list-divided"
        refute_selector "ul.gap-1"
        refute_includes page.native.to_html, "rounded-[var(--radius-sm)]"
        assert_includes page.native.to_html, "bg-[var(--list-item-active-background-color)]"
        assert_includes page.native.to_html, "truncate text-sm font-medium text-[var(--surface-content-color)]"
        refute_selector "[data-flat-pack-notification-state]"
        refute_selector "[data-flat-pack-notification-rollup]"
        refute_selector "[data-flat-pack-notification-indicator]"
        refute_selector "[data-flat-pack-notification-unread-dot]"
        assert_selector "li svg.fp-red-dot"
      end

      def test_plain_rows_drop_the_card_fill_radius_and_gap
        render_inline(Component.new(
          see_all_href: "/notifications",
          style: :plain,
          notifications: [notification(unread: true)]
        ))

        assert_selector "ul.flat-pack-list"
        refute_selector "ul.flat-pack-list.gap-1"
        refute_selector "ul.flat-pack-list-divided"
        refute_includes page.native.to_html, "rounded-[var(--radius-sm)]"
        refute_includes page.native.to_html, "bg-[var(--list-item-active-background-color)]"
        assert_includes page.native.to_html, "hover:bg-[var(--list-item-hover-background-color)]"
      end

      def test_divider_replaces_the_gap_with_the_list_rule
        render_inline(Component.new(
          see_all_href: "/notifications",
          style: :plain,
          divider: true,
          notifications: [notification, notification(title: "Second")]
        ))

        assert_selector "ul.flat-pack-list.flat-pack-list-divided"
        refute_selector "ul.gap-1"
      end

      def test_filled_divider_drops_the_gap_and_keeps_the_card
        render_inline(Component.new(
          see_all_href: "/notifications",
          divider: true,
          notifications: [notification(unread: true)]
        ))

        assert_selector "ul.flat-pack-list.flat-pack-list-divided"
        refute_selector "ul.gap-1"
        refute_includes page.native.to_html, "rounded-[var(--radius-sm)]"
        assert_includes page.native.to_html, "bg-[var(--list-item-active-background-color)]"
      end

      def test_row_block_replaces_the_inner_content_and_keeps_the_link
        render_inline(Component.new(
          see_all_href: "/notifications",
          style: :plain,
          notifications: [notification(unread: true, title: "Unread note")]
        )) { |row| "Host #{row[:title]}" }

        assert_selector "a[href='/notifications/1']", text: "Host Unread note"
        assert_includes page.native.to_html, "hover:bg-[var(--list-item-hover-background-color)]"
        refute_includes page.native.to_html, "bg-[var(--list-item-active-background-color)]"
        refute_selector "svg.fp-red-dot"
        refute_text "Marco commented on your post."
      end

      def test_row_block_on_a_rollup_keeps_the_toggle
        render_inline(Component.new(
          see_all_href: "/notifications",
          notifications: [rollup_notification(title: "Build completed", children: [notification(title: "Nested alert")])]
        )) { |row| row[:title].to_s }

        assert_selector "[data-flat-pack--notification-rollup-target='trigger']", text: "Build completed"
        assert_selector "[data-flat-pack--notification-rollup-target='icon']"
        assert_selector "[data-flat-pack--notification-rollup-target='content']", text: "Nested alert", visible: :all
        refute_selector "svg.fp-red-dot"
      end

      def test_rollup_rows_share_the_list_row_inset
        render_inline(Component.new(
          see_all_href: "/notifications",
          style: :plain,
          divider: true,
          notifications: [
            notification(title: "Plain note"),
            rollup_notification(title: "Rolled up", children: [notification(title: "Nested note")])
          ]
        )) { |row| row[:title].to_s }

        plain = page.find("li", text: "Plain note", match: :prefer_exact)
        rollup = page.find("[data-flat-pack--notification-rollup-target='trigger']").ancestor("li")
        child = page.find("[data-flat-pack--notification-rollup-target='content'] li", text: "Nested note", visible: :all)

        assert_equal row_inset(plain), row_inset(rollup)
        assert_equal row_inset(plain), row_inset(child)

        render_inline(Component.new(
          see_all_href: "/notifications",
          notifications: [
            notification(title: "Filled note"),
            rollup_notification(title: "Filled rollup", children: [notification(title: "Filled child")])
          ]
        ))

        filled = page.find("li", text: "Filled note", match: :first)
        filled_rollup = page.find("[data-flat-pack--notification-rollup-target='trigger']").ancestor("li")
        filled_child = page.find("[data-flat-pack--notification-rollup-target='content'] li", text: "Filled child", visible: :all)

        assert_equal row_inset(filled), row_inset(filled_rollup)
        assert_equal row_inset(filled), row_inset(filled_child)
      end

      def test_rejects_unknown_style_and_divider
        assert_raises(ArgumentError) { Component.new(see_all_href: "/notifications", style: :cards) }
        assert_raises(ArgumentError) { Component.new(see_all_href: "/notifications", divider: nil) }
      end

      def test_max_height_rejects_a_class_name_or_unsafe_value
        ["max-h-96", "", "24rem; color: red", 24, "<style>"].each do |max_height|
          error = assert_raises(ArgumentError) do
            Component.new(see_all_href: "/notifications", max_height: max_height)
          end
          assert_match(/max_height:/, error.message)
        end
      end

      private

      def row_inset(node)
        node[:class].to_s.split.grep(/\Ap[trblxy]?-/)
      end

      def notification(**overrides)
        {
          title: "New comment",
          body: "Marco commented on your post.",
          href: "/notifications/1",
          time: nil,
          unread: false,
          icon: :bell,
          rollup: false,
          children: []
        }.merge(overrides)
      end

      def rollup_notification(**overrides)
        notification(
          title: "Build completed",
          body: "Your export is ready to download.",
          href: "/notifications/2",
          time: "2026-07-03T09:15:00Z",
          unread: true,
          icon: :chat,
          rollup: true,
          children: [
            notification(
              title: "Nested alert",
              body: "A nested notification body.",
              href: "/notifications/3",
              unread: false,
              icon: :check,
              rollup: false,
              children: []
            )
          ]
        ).merge(overrides)
      end
    end
  end
end
