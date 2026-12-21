# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Button
    class DropdownComponentTest < ViewComponent::TestCase
      # Basic rendering tests
      def test_renders_dropdown_with_trigger_button
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "button", text: "Actions"
        assert_selector "div[role='menu']"
      end

      def test_renders_dropdown_with_chevron_icon
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
      end

      def test_chevron_name_sits_after_the_label
        render_inline(Dropdown::Component.new(text: "More", chevron: "archive-box"))

        trigger = page.find("button")
        assert_equal ["span", "span"], trigger.native.element_children.map(&:name)
        chevron = trigger.find("span:last-child svg")
        assert_heroicon_html chevron.native.inner_html, "archive-box"
        assert_nil chevron["data-flat-pack--button-dropdown-target"]

        error = assert_raises(ArgumentError) { Dropdown::Component.new(text: "More", chevron: true) }
        assert_equal "chevron must be a string", error.message
      end

      def test_hides_chevron_when_show_chevron_is_false
        render_inline(Dropdown::Component.new(text: "Actions", show_chevron: false))

        assert_no_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
      end

      def test_renders_menu_with_hidden_class
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "div[role='menu'].hidden"
        assert_selector "div[role='menu'].opacity-0"
        assert_selector "div[role='menu'].scale-95"
        assert_includes page.native.to_html, "transition-[opacity,transform]"
        assert_includes page.native.to_html, "ease-[var(--easing-enter)]"
      end

      # Style variants
      def test_renders_primary_style
        render_inline(Dropdown::Component.new(text: "Actions", style: :primary))

        assert_selector "button"
        assert_includes page.native.to_html, "data-fp-style=\"primary\""
        assert_includes page.native.to_html, "fp-button"
      end

      def test_renders_secondary_style
        render_inline(Dropdown::Component.new(text: "Actions", style: :secondary))

        assert_selector "button"
        assert_includes page.native.to_html, "data-fp-style=\"secondary\""
      end

      def test_renders_ghost_style
        render_inline(Dropdown::Component.new(text: "Actions", style: :ghost))

        assert_selector "button"
        assert_includes page.native.to_html, "data-fp-style=\"ghost\""
      end

      def test_renders_success_style
        render_inline(Dropdown::Component.new(text: "Actions", style: :success))

        assert_selector "button"
        assert_includes page.native.to_html, "data-fp-style=\"success\""
      end

      def test_renders_warning_style
        render_inline(Dropdown::Component.new(text: "Actions", style: :warning))

        assert_selector "button"
        assert_includes page.native.to_html, "data-fp-style=\"warning\""
      end

      def test_renders_registered_style
        FlatPack::Button.register_style(:spec_partner, press: :raised)
        render_inline(Dropdown::Component.new(text: "Actions", style: :spec_partner))

        assert_includes page.native.to_html, "data-fp-style=\"spec_partner\""
        assert_includes page.native.to_html, "fp-button-raised"
      ensure
        FlatPack::Button.unregister_style(:spec_partner)
      end

      def test_raises_error_for_invalid_style
        error = assert_raises(ArgumentError) do
          Dropdown::Component.new(text: "Actions", style: :not_a_style)
        end

        assert_match(/Invalid style/, error.message)
      end

      # Size variants
      def test_renders_small_size
        render_inline(Dropdown::Component.new(text: "Actions", size: :sm))

        assert_selector "button"
        assert_includes page.native.to_html, "px-[var(--control-padding-x-sm)]"
        assert_includes page.native.to_html, "py-[var(--control-padding-y-sm)]"
        assert_includes page.native.to_html, "fp-control-size-sm"
        refute_includes page.native.to_html, "fp-type-size-sm"
      end

      def test_renders_medium_size
        render_inline(Dropdown::Component.new(text: "Actions", size: :md))

        assert_selector "button"
        assert_includes page.native.to_html, "px-[var(--control-padding-x-md)]"
        assert_includes page.native.to_html, "py-[var(--control-padding-y-md)]"
        assert_includes page.native.to_html, "fp-type-control"
        assert_includes page.native.to_html, "fp-control-size-md"
        refute_includes page.native.to_html, "fp-type-size-"
      end

      def test_renders_large_size
        render_inline(Dropdown::Component.new(text: "Actions", size: :lg))

        assert_selector "button"
        assert_includes page.native.to_html, "px-[var(--control-padding-x-lg)]"
        assert_includes page.native.to_html, "py-[var(--control-padding-y-lg)]"
        assert_includes page.native.to_html, "fp-control-size-lg"
        refute_includes page.native.to_html, "fp-type-size-lg"
      end

      # Position options
      def test_renders_bottom_right_position
        render_inline(Dropdown::Component.new(text: "Actions", placement: :bottom_right))

        assert_selector "div[data-controller='flat-pack--button-dropdown'][data-flat-pack--button-dropdown-placement-value='bottom_right']"
      end

      def test_renders_bottom_left_position
        render_inline(Dropdown::Component.new(text: "Actions", placement: :bottom_left))

        assert_selector "div[data-controller='flat-pack--button-dropdown'][data-flat-pack--button-dropdown-placement-value='bottom_left']"
      end

      def test_renders_top_right_position
        render_inline(Dropdown::Component.new(text: "Actions", placement: :top_right))

        assert_selector "div[data-controller='flat-pack--button-dropdown'][data-flat-pack--button-dropdown-placement-value='top_right']"
      end

      def test_renders_top_left_position
        render_inline(Dropdown::Component.new(text: "Actions", placement: :top_left))

        assert_selector "div[data-controller='flat-pack--button-dropdown'][data-flat-pack--button-dropdown-placement-value='top_left']"
      end

      def test_raises_error_for_invalid_position
        assert_raises(ArgumentError) do
          Dropdown::Component.new(text: "Actions", placement: :invalid)
        end
      end

      # Icon support
      def test_renders_button_with_icon
        render_inline(Dropdown::Component.new(text: "Actions", icon: "settings"))

        assert_selector "button", text: "Actions"
        assert_heroicon "cog-6-tooth", selector: "button svg.fp-button-icon"
        assert_heroicon "chevron-down", selector: "button svg:not(.fp-button-icon)"
      end

      def test_trigger_picks_up_an_inline_svg_icon
        svg = '<svg data-logo="mark" class="block h-5 w-5 shrink-0" viewBox="0 0 24 24"></svg>'
        render_inline(Dropdown::Component.new(text: "Google", icon: svg))

        assert_selector "button > span[aria-hidden='true'] > svg[data-logo='mark']"
        assert_heroicon "chevron-down", selector: "button svg"
        assert_empty page.find("button svg[data-logo='mark']").native.element_children
      end

      def test_leading_icon_takes_variant_and_style_and_the_chevron_does_not
        render_inline(Dropdown::Component.new(
          text: "Publish",
          icon: "check-circle",
          icon_variant: :solid,
          icon_style: :success
        ))

        assert_heroicon "check-circle", variant: "solid", selector: "button svg.fp-button-icon[data-icon-style='success']"
        assert_includes page.native.to_html, FlatPack::Button::IconOptions::STYLES.fetch(:success)
        assert_heroicon "chevron-down", variant: "outline", selector: "button svg"
        refute_heroicon "chevron-down", selector: "button svg[data-icon-style]"
        refute_heroicon "chevron-down", selector: "button svg.fp-button-icon"
      end

      def test_invalid_dropdown_icon_variant_and_icon_style
        assert_raises(ArgumentError) { Dropdown::Component.new(text: "Actions", icon_variant: :filled) }
        assert_raises(ArgumentError) { Dropdown::Component.new(text: "Actions", icon_style: :info) }
      end

      def test_applies_trigger_attributes_to_button
        render_inline(Dropdown::Component.new(
          text: "",
          icon: "dots",
          show_chevron: false,
          trigger_attributes: {
            title: "Conversation actions",
            aria: {label: "Conversation actions"}
          }
        ))

        assert_selector "button[title='Conversation actions'][aria-label='Conversation actions']"
      end

      def test_trigger_attributes_do_not_replace_button_options
        render_inline(Dropdown::Component.new(
          text: "Actions",
          style: :primary,
          size: :md,
          icon: "cog-6-tooth",
          trigger_attributes: {
            style: :not_a_style,
            size: :huge,
            text: "Nope",
            icon: "nope",
            type: "submit",
            title: "Conversation actions"
          }
        ))

        assert_selector "button.fp-button[data-fp-style='primary'][type='submit'][title='Conversation actions']", text: "Actions"
        assert_heroicon "cog-6-tooth", selector: "button svg"
        refute_selector "button", text: "Nope"
      end

      def test_trigger_attributes_drop_style_string_href_method_and_target
        render_inline(Dropdown::Component.new(
          text: "Actions",
          trigger_attributes: {
            style: "color: red",
            href: "/secret",
            method: :delete,
            target: "_blank",
            title: "Kept"
          }
        ))

        button = page.find("button.fp-button-dropdown__trigger")
        assert_equal "Kept", button["title"]
        assert_nil button["style"]
        assert_nil button["href"]
        assert_nil button["target"]
        refute_includes button.native.attribute("method")&.value.to_s, "delete"
        html = button.native.to_html
        refute_includes html, "color: red"
        refute_includes html, "/secret"
        refute_includes html, "_blank"
      end

      # Disabled state
      def test_renders_disabled_button
        render_inline(Dropdown::Component.new(text: "Actions", disabled: true))

        assert_selector "button[disabled]"
      end

      # Items rendering
      def test_renders_dropdown_menu_items
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", href: "/edit")
          dropdown.menu_item(text: "Delete", href: "/delete")
        end

        assert_selector "a[href='/edit']", text: "Edit"
        assert_selector "a[href='/delete']", text: "Delete"
        assert_includes page.native.to_html, "rounded-[var(--dropdown-item-radius)]"
      end

      def test_renders_dropdown_menu_items_and_divider
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", href: "/edit")
          dropdown.menu_divider
          dropdown.menu_item(text: "Delete", href: "/delete")
        end

        assert_selector "a[href='/edit']", text: "Edit"
        assert_selector "div[role='separator']"
        assert_selector "a[href='/delete']", text: "Delete"
      end

      def test_renders_item_with_icon
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", icon: "pencil", href: "/edit")
        end

        assert_selector "a[href='/edit']", text: "Edit"
        assert_heroicon "pencil", selector: "a[href='/edit'] svg.fp-button-icon"
      end

      def test_menu_item_icon_takes_variant_and_style
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(
            text: "Unpublish",
            icon: "x-circle",
            icon_variant: :mini,
            icon_style: :danger,
            href: "/unpublish"
          )
        end

        assert_heroicon "x-circle", variant: "mini", selector: "a[href='/unpublish'] svg.fp-button-icon[data-icon-style='danger']"
        assert_includes page.native.to_html, FlatPack::Button::IconOptions::STYLES.fetch(:danger)
      end

      def test_invalid_menu_item_icon_style
        dropdown = Dropdown::Component.new(text: "Actions")

        assert_raises(ArgumentError) do
          dropdown.menu_item(text: "Edit", icon_style: :info)
        end
      end

      def test_menu_item_row_passes_icon_variant_and_style
        item = DropdownItem::Component.new(
          text: "Publish now",
          icon: "check-circle",
          icon_variant: :solid,
          icon_style: :success,
          href: "/publish"
        )

        assert_equal :solid, item.menu_row[:icon_variant]
        assert_equal :success, item.menu_row[:icon_style]
      end

      def test_menu_row_passes_trigger_and_item_icon_variant_and_style
        component = Dropdown::Component.new(
          text: "Publish",
          icon: "check-circle",
          icon_variant: :solid,
          icon_style: :success
        )
        render_inline(component) do |dropdown|
          dropdown.menu_item(
            text: "Publish now",
            icon: "check-circle",
            icon_variant: :solid,
            icon_style: :success,
            href: "/publish"
          )
          dropdown.menu_item(
            text: "Schedule",
            icon: "clock",
            icon_position: :end,
            icon_variant: :mini,
            icon_style: :warning
          )
        end

        fragment = Nokogiri::HTML.fragment(component.menu_row)
        header = fragment.at_css(".fp-menu-collapse__icon svg")

        assert_equal "currentColor", header["fill"]
        assert_nil header["stroke-width"]
        assert_equal "success", header["data-icon-style"]
        assert_heroicon_html header.inner_html, "check-circle", "solid"
        assert_includes header["class"], FlatPack::Button::IconOptions::STYLES.fetch(:success)

        link_icon = fragment.at_css("a.fp-menu-collapse__item svg")
        assert_equal "currentColor", link_icon["fill"]
        assert_nil link_icon["stroke-width"]
        assert_equal "success", link_icon["data-icon-style"]
        assert_heroicon_html link_icon.inner_html, "check-circle", "solid"

        schedule = fragment.css("button.fp-menu-collapse__item").find { |node| node.text.include?("Schedule") }
        schedule_icon = schedule.at_css("svg")
        assert_equal "0 0 20 20", schedule_icon["viewbox"]
        assert_nil schedule_icon["stroke-width"]
        assert_heroicon_html schedule_icon.inner_html, "clock", "mini"
        assert_equal "warning", schedule_icon["data-icon-style"]
        assert_includes schedule_icon["class"], "ms-auto"
        assert_includes schedule_icon["class"], "fp-button-icon"
      end

      def test_renders_item_with_badge
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Messages", badge: "5", href: "/messages")
        end

        assert_selector "a[href='/messages']", text: "Messages"
        assert_selector "span", text: "5"
      end

      def test_renders_disabled_item
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Disabled", disabled: true)
        end

        assert_selector "button[disabled]", text: "Disabled"
      end

      def test_renders_destructive_item
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Delete", destructive: true, href: "/delete")
        end

        assert_selector "a[href='/delete']", text: "Delete"
        assert_includes page.native.to_html, "text-danger-text-color"
      end

      # Accessibility attributes
      def test_renders_aria_haspopup_attribute
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "button[aria-haspopup='true']"
      end

      def test_renders_aria_expanded_false
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "button[aria-expanded='false']"
      end

      def test_renders_menu_role
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "div[role='menu']"
      end

      def test_renders_menuitem_role_on_items
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", href: "/edit")
        end

        assert_selector "a[role='menuitem']"
      end

      def test_renders_separator_role_on_divider
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_divider
        end

        assert_selector "div[role='separator']"
      end

      # Stimulus integration
      def test_renders_stimulus_controller
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "div[data-controller='flat-pack--button-dropdown']"
        assert_selector "div[data-flat-pack--button-dropdown-placement-value='bottom_right']"
      end

      def test_renders_stimulus_target_on_trigger
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "button[data-flat-pack--button-dropdown-target='trigger']"
      end

      def test_renders_stimulus_target_on_menu
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "div[data-flat-pack--button-dropdown-target='menu']"
        assert_selector "div[role='menu'].fixed"
      end

      def test_renders_stimulus_action_on_trigger
        render_inline(Dropdown::Component.new(text: "Actions"))

        assert_selector "button[data-action='click->flat-pack--button-dropdown#toggle keydown.enter->flat-pack--button-dropdown#openFromKey keydown.space->flat-pack--button-dropdown#openFromKey']"
      end

      def test_renders_custom_max_height
        render_inline(Dropdown::Component.new(text: "Actions", max_height: "200px"))

        menu = page.find("div[role='menu']")
        assert_includes menu["style"], "--dropdown-max-height: 200px"
        refute_match(/(^|;)\s*max-height\s*:/, menu["style"])
        assert_includes menu["class"], "fp-button-dropdown__menu"
        assert_selector "[data-flat-pack--button-dropdown-max-height-value='200px']"
      end

      def test_omitted_max_height_does_not_emit_the_inline_variable
        render_inline(Dropdown::Component.new(text: "Actions"))

        menu = page.find("div[role='menu']")
        style = menu["style"].to_s
        refute_includes style, "--dropdown-max-height"
        refute_match(/(^|;)\s*max-height\s*:/, style)
        refute_selector "[data-flat-pack--button-dropdown-max-height-value]"
      end

      def test_menu_renders_one_max_height_style_attribute
        render_inline(Dropdown::Component.new(text: "Actions", max_height: "200px", menu_attributes: {style: "color: red"}))

        menu = page.native.at_css("div[role='menu']")
        opening = menu.to_html[/\A<div[^>]*>/]

        assert_equal 1, opening.scan(/\sstyle="/).size
        assert_match(/--dropdown-max-height:\s*200px/, opening)
        assert_match(/color:\s*red/, opening)
        refute_match(/(^|;)\s*max-height\s*:/, menu["style"])
      end

      def test_menu_max_height_comes_from_the_css_variable
        css = File.read(FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css"))

        assert_includes css, ".fp-button-dropdown__menu"
        assert_includes css, "max-height: var(--dropdown-max-height, calc(100dvh - var(--dropdown-viewport-margin, 2rem)));"
      end

      # Custom attributes
      def test_accepts_custom_classes
        render_inline(Dropdown::Component.new(text: "Actions", class: "custom-class"))

        assert_selector "div.custom-class"
      end

      def test_accepts_data_attributes
        render_inline(Dropdown::Component.new(text: "Actions", data: {test: "value"}))

        assert_selector "div[data-test='value']"
      end

      def test_accepts_id_attribute
        render_inline(Dropdown::Component.new(text: "Actions", id: "my-dropdown"))

        assert_selector "div#my-dropdown"
      end

      # Item validation
      def test_item_sanitizes_unsafe_url
        assert_raises(ArgumentError) do
          render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
            dropdown.menu_item(text: "Evil", href: "javascript:alert('xss')")
          end
        end
      end

      def test_item_allows_safe_url
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Safe", href: "https://example.com")
        end

        assert_selector "a[href='https://example.com']", text: "Safe"
      end

      def test_item_allows_relative_url
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Safe", href: "/path/to/page")
        end

        assert_selector "a[href='/path/to/page']", text: "Safe"
      end

      def test_default_trigger_html_stays_the_labeled_button
        render_inline(Dropdown::Component.new(text: "Actions"))
        default_html = page.native.to_html

        render_inline(Dropdown::Component.new(text: "Actions", icon_only: false, round: false))

        assert_equal default_html, page.native.to_html
        trigger = page.find("button")
        assert_includes trigger["class"], "fp-button"
        assert_includes trigger["class"], "fp-button-dropdown__trigger"
        assert_equal "default", trigger["data-fp-style"]
        assert_equal "click->flat-pack--button-dropdown#toggle keydown.enter->flat-pack--button-dropdown#openFromKey keydown.space->flat-pack--button-dropdown#openFromKey", trigger["data-action"]
        assert_equal "trigger", trigger["data-flat-pack--button-dropdown-target"]
        assert_equal "true", trigger["aria-haspopup"]
        assert_equal "false", trigger["aria-expanded"]
        assert_selector "button span", text: "Actions"
        assert_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
        refute_includes default_html, "fp-hit-target"
        refute_includes default_html, "button-round-size"
        refute_includes default_html, "button-icon-only-padding"
        refute_includes default_html, "aria-label"
      end

      def test_icon_only_uses_button_padding_hit_target_and_hides_the_label
        %i[sm md lg].each do |size|
          render_inline(Dropdown::Component.new(text: "Add to list", icon: "heart", icon_only: true, size: size))

          html = page.native.to_html
          assert_selector "button[aria-label='Add to list'][aria-haspopup='true'][aria-expanded='false']"
          refute_selector "button span", text: "Add to list"
          refute_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
          assert_includes html, FlatPack::Button::Component::ICON_ONLY_SIZES.fetch(size)
          assert_includes html, "fp-hit-target"
          assert_includes html, "rounded-[var(--button-border-radius)]"
          refute_includes html, "button-round-size"
          refute_includes html, FlatPack::Button::Component::SIZES.fetch(size)
        end
      end

      def test_xs_icon_only_trigger_uses_button_slop
        render_inline(Dropdown::Component.new(
          text: "Share",
          icon: "share",
          icon_only: true,
          round: true,
          size: :xs
        ))

        html = page.native.to_html
        assert_selector "button[aria-label='Share']"
        assert_includes html, "p-[var(--button-icon-only-padding-xs)]"
        assert_includes html, "h-[var(--button-round-size-xs)]"
        assert_includes html, "fp-hit-slop"
        assert_includes html, "w-4 h-4"
        refute_includes html, "fp-hit-target"
        refute_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
      end

      def test_xs_without_icon_only_raises
        error = assert_raises(ArgumentError) do
          Dropdown::Component.new(text: "Share", size: :xs)
        end

        assert_equal FlatPack::Button::Component::XS_REQUIRES_ICON_ONLY, error.message
      end

      def test_round_icon_only_uses_button_circle_sizes
        %i[sm md lg].each do |size|
          render_inline(Dropdown::Component.new(
            text: "Add to list",
            icon: "heart",
            icon_only: true,
            round: true,
            size: size
          ))

          html = page.native.to_html
          assert_includes html, FlatPack::Button::Component::ROUND_RADIUS_CLASS
          assert_includes html, FlatPack::Button::Component::ROUND_ICON_ONLY_SIZES.fetch(size)
          assert_includes html, FlatPack::Button::Component::ICON_ONLY_SIZES.fetch(size)
          assert_includes html, "fp-hit-target"
          refute_includes html, "rounded-[var(--button-border-radius)]"
          refute_selector "button span", text: "Add to list"
        end
      end

      def test_round_labeled_trigger_keeps_label_padding_and_chevron
        render_inline(Dropdown::Component.new(text: "Notify", round: true, size: :lg))

        html = page.native.to_html
        assert_includes html, FlatPack::Button::Component::ROUND_RADIUS_CLASS
        assert_includes html, FlatPack::Button::Component::SIZES.fetch(:lg)
        refute_includes html, "button-round-size"
        refute_includes html, "fp-hit-target"
        assert_selector "button span", text: "Notify"
        assert_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
      end

      def test_icon_only_text_becomes_aria_label_and_keeps_popup_state
        render_inline(Dropdown::Component.new(text: "Add to list", icon: "heart", icon_only: true))

        assert_selector "button[aria-label='Add to list'][aria-haspopup='true'][aria-expanded='false']"
        refute_selector "button span", text: "Add to list"
      end

      def test_icon_only_keeps_trigger_aria_label
        render_inline(Dropdown::Component.new(
          text: "Heart",
          icon: "heart",
          icon_only: true,
          trigger_attributes: {aria: {label: "Add to list"}}
        ))

        assert_selector "button[aria-label='Add to list'][aria-haspopup='true'][aria-expanded='false']"
        refute_selector "button[aria-label='Heart']"
        refute_selector "button span", text: "Heart"
      end

      def test_icon_only_without_accessible_name_raises
        error = assert_raises(ArgumentError) do
          Dropdown::Component.new(text: "", icon: "heart", icon_only: true)
        end

        assert_match("Icon-only buttons need an accessible name", error.message)
      end

      def test_icon_only_without_icon_raises
        error = assert_raises(ArgumentError) do
          render_inline(Dropdown::Component.new(text: "Add to list", icon_only: true))
        end

        assert_match(/icon/, error.message)
      end

      def test_icon_only_hides_the_chevron_unless_the_caller_asks_for_it
        render_inline(Dropdown::Component.new(text: "Add to list", icon: "heart", icon_only: true))
        refute_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"

        render_inline(Dropdown::Component.new(
          text: "Add to list",
          icon: "heart",
          icon_only: true,
          show_chevron: false
        ))
        refute_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"

        error = assert_raises(ArgumentError) do
          Dropdown::Component.new(text: "Add to list", icon: "heart", icon_only: true, show_chevron: true)
        end
        assert_match(/chevron/, error.message)
      end

      def test_catalog_reports_nil_chevron_default
        FlatPack::ComponentCatalog.reset!
        parameters = FlatPack::ComponentCatalog.show("Button::Dropdown::Component").fetch(:parameters)
        chevron = parameters.find { |row| row.fetch(:name) == "show_chevron" }
        icon_only = parameters.find { |row| row.fetch(:name) == "icon_only" }
        round = parameters.find { |row| row.fetch(:name) == "round" }

        assert chevron.key?(:default)
        assert_nil chevron.fetch(:default)
        assert_equal false, icon_only.fetch(:default)
        assert_equal false, round.fetch(:default)
      end

      def test_invalid_round_raises
        [nil, :round, "true", 1].each do |round|
          error = assert_raises(ArgumentError) { Dropdown::Component.new(text: "Actions", round: round) }
          assert_match(/round/, error.message)
        end
      end

      def test_mobile_full_width_defaults_true_and_rejects_other_values
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Search", href: "#")
        end

        assert_selector "[data-flat-pack--button-dropdown-mobile-full-width-value='true']"

        render_inline(Dropdown::Component.new(text: "Actions", mobile_full_width: false)) do |dropdown|
          dropdown.menu_item(text: "Search", href: "#")
        end

        assert_selector "[data-flat-pack--button-dropdown-mobile-full-width-value='false']"

        [nil, "true", 1].each do |value|
          error = assert_raises(ArgumentError) { Dropdown::Component.new(text: "Actions", mobile_full_width: value) }
          assert_match(/mobile_full_width/, error.message)
        end
      end

      def test_menu_class_appends_to_the_menu
        render_inline(Dropdown::Component.new(text: "Actions", menu_class: "min-w-[18rem]"))

        menu = page.find("div[role='menu']")
        assert_includes menu["class"], "min-w-[18rem]"
        assert_includes menu["class"], "fixed"
        assert_includes menu["class"], "z-[var(--z-modal)]"
      end

      def test_menu_attributes_merge_onto_the_menu
        render_inline(Dropdown::Component.new(
          text: "Actions",
          menu_attributes: {
            id: "host-menu",
            class: "w-72",
            data: {controller: "lists--add-to-list"},
            aria: {label: "Lists"},
            role: "dialog"
          }
        ))

        assert_selector "div[role='menu']#host-menu[aria-label='Lists'][aria-hidden='true']"
        menu = page.find("div[role='menu']#host-menu")
        assert_includes menu["class"], "w-72"
        assert_includes menu["data-controller"], "lists--add-to-list"
        assert_equal "menu", menu["data-flat-pack--button-dropdown-target"]
        refute_selector "div[role='dialog']"
      end

      def test_trigger_label_slot_replaces_the_visible_label
        render_inline(Dropdown::Component.new(text: "Lists")) do |dropdown|
          dropdown.with_trigger_label { "Lists · 3" }
          dropdown.menu_item(text: "Favorites", href: "/favorites")
        end

        assert_selector "button.fp-button-dropdown__trigger", text: "Lists · 3"
        refute_selector "button.fp-button-dropdown__trigger", text: "Lists", exact_text: true
        assert_selector "button[aria-haspopup='true'][aria-expanded='false']"
        assert_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
      end

      def test_omitting_host_hooks_keeps_the_default_menu_and_trigger
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", icon: "pencil", href: "/edit")
        end
        default_html = page.native.to_html

        render_inline(Dropdown::Component.new(
          text: "Actions",
          menu_class: nil,
          menu_attributes: {}
        )) do |dropdown|
          dropdown.menu_item(text: "Edit", icon: "pencil", href: "/edit", icon_position: :start, keep_open: false)
        end

        assert_equal default_html, page.native.to_html
        refute_includes default_html, "order-last"
        refute_includes default_html, "ms-auto"
        refute_includes default_html, "data-flat-pack-dropdown-keep-open"
        refute_includes default_html, "fp-button-dropdown__form"
        assert_selector "a[role='menuitem'][href='/edit']", text: "Edit"
      end

      def test_default_icon_position_puts_the_icon_before_the_label
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Favorites", icon: "heart", href: "/favorites")
        end

        link = page.find("a[role='menuitem'][href='/favorites']")
        children = link.native.element_children
        assert_equal "svg", children[0].name
        assert_heroicon_html children[0].inner_html, "heart"
        refute_includes children[0]["class"].to_s, "ms-auto"
        assert_equal "span", children[1].name
        assert_equal "Favorites", children[1].text
      end

      def test_item_icon_position_end_puts_the_icon_last
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Favorites", icon: "heart", icon_position: :end, href: "/favorites")
        end

        link = page.find("a[role='menuitem'][href='/favorites']")
        children = link.native.element_children
        assert_equal "span", children[0].name
        assert_equal "Favorites", children[0].text
        assert_equal "svg", children[1].name
        assert_includes children[1]["class"], "ms-auto"
        assert_heroicon_html children[1].inner_html, "heart"
        refute_includes link.native.to_html, "order-last"
      end

      def test_invalid_icon_position_raises
        dropdown = Dropdown::Component.new(text: "Actions")

        error = assert_raises(ArgumentError) do
          dropdown.menu_item(text: "Edit", icon: "pencil", icon_position: :middle)
        end
        assert_match(/icon_position/, error.message)
      end

      def test_keep_open_item_keeps_menuitem_role
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Pin", keep_open: true)
          dropdown.menu_item(text: "Edit", href: "/edit")
        end

        assert_selector "button[role='menuitem'][data-flat-pack-dropdown-keep-open='true']", text: "Pin"
        assert_selector "a[role='menuitem'][href='/edit']"
        refute_selector "a[data-flat-pack-dropdown-keep-open]"
      end

      def test_invalid_keep_open_raises
        dropdown = Dropdown::Component.new(text: "Actions")

        error = assert_raises(ArgumentError) do
          dropdown.menu_item(text: "Pin", keep_open: "yes")
        end
        assert_match(/keep_open/, error.message)
      end

      def test_form_item_keeps_menu_chrome_and_submits
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", icon: "pencil", href: "/edit")
          dropdown.menu_item(
            text: "Publish",
            icon: "check-circle",
            url: "/takes/1",
            method: :patch,
            params: {state: "live", take: {id: 4}, tags: ["live", "mix"]},
            keep_open: true
          )
          dropdown.menu_item(text: "Archive", url: "/takes/1/archive")
        end

        assert_selector "div[role='menu']"
        refute_selector "[role='dialog']"
        refute_selector "form[role]"

        link = page.find("a[role='menuitem'][href='/edit']")
        publish = page.find("button[role='menuitem'][type='submit']", text: "Publish")
        assert_equal link[:class], publish[:class]
        assert_equal "true", publish["data-flat-pack-dropdown-item"]
        assert_equal "true", publish["data-flat-pack-dropdown-keep-open"]
        assert_heroicon "check-circle", selector: "button[role='menuitem'] svg"

        form = publish.find(:xpath, "ancestor::form[1]")
        assert_equal "/takes/1", form[:action]
        assert_equal "post", form[:method]
        assert_equal "UTF-8", form[:"accept-charset"]
        assert_equal "true", form["data-turbo"]
        assert_includes form[:class].to_s.split, "contents"
        assert_selector "form[action='/takes/1'] input[name='_method'][value='patch']", visible: :hidden
        assert_selector "input[name='state'][value='live']", visible: :hidden
        assert_selector "input[name='take[id]'][value='4']", visible: :hidden
        assert_selector "input[name='tags[]'][value='live']", visible: :hidden
        assert_selector "input[name='tags[]'][value='mix']", visible: :hidden
        assert_predicate form.find("input[name='authenticity_token']", visible: :hidden).value, :present?

        archive = page.find("button[role='menuitem'][type='submit']", text: "Archive")
        assert_nil archive["data-flat-pack-dropdown-keep-open"]
        archive_form = archive.find(:xpath, "ancestor::form[1]")
        assert_equal "/takes/1/archive", archive_form[:action]
        assert_equal "post", archive_form[:method]
        assert_equal "true", archive_form["data-turbo"]
        refute_selector "form[action='/takes/1/archive'] input[name='_method']"
      end

      def test_form_item_keeps_page_transition_clear_on_desktop_and_collapse
        dropdown = Dropdown::Component.new(text: "Actions")
        render_inline(dropdown) do |menu|
          menu.menu_item(
            text: "Publish",
            url: "/takes/1",
            method: :patch,
            data: {fp_page_transition: "clear"}
          )
        end

        assert_selector "form.contents[action='/takes/1'] button[type='submit'][data-fp-page-transition='clear']", text: "Publish"
        refute_selector "form.contents[action='/takes/1'][data-fp-page-transition]"

        fragment = Nokogiri::HTML.fragment(dropdown.menu_row)
        collapse = fragment.at_css("form.contents[action='/takes/1'] button.fp-menu-collapse__item[type='submit']")
        assert_equal "clear", collapse["data-fp-page-transition"]
        assert_nil fragment.at_css("form.contents[action='/takes/1']")["data-fp-page-transition"]
      end

      def test_form_item_get_skips_method_override_and_csrf
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Filter", url: "/takes", method: :get, turbo: false)
        end

        assert_selector "form.contents[action='/takes'][method='get'][data-turbo='false']"
        assert_selector "form button[role='menuitem'][type='submit'][data-flat-pack-dropdown-item='true']", text: "Filter"
        refute_selector "input[name='_method']"
        refute_selector "input[name='authenticity_token']"
      end

      def test_form_item_disabled_stays_a_submit_button
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Publish", url: "/takes/1", method: :patch, disabled: true)
        end

        assert_selector "form[action='/takes/1'] button[role='menuitem'][type='submit'][disabled]", text: "Publish"
        refute_selector "a", text: "Publish"
      end

      def test_form_item_rejects_href_with_url_and_bad_options
        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", href: "/takes/1", url: "/takes/1")
        end
        assert_match(/href: or url:/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", url: "javascript:alert('xss')")
        end
        assert_match(/Unsafe URL/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", url: "/takes/1", method: :head)
        end
        assert_match(/Invalid method/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", url: "/takes/1", params: "nope")
        end
        assert_match(/params:/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", params: {id: 1})
        end
        assert_match(/needs url/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", method: :patch)
        end
        assert_match(/method: needs url/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", href: "/takes/1", method: :delete)
        end
        assert_match(/method: needs url/, error.message)

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Publish", url: "/takes/1", turbo: "yes")
        end
        assert_match(/turbo/, error.message)
      end

      def test_form_item_menu_row_and_collapse_submit_and_keep_open
        item = DropdownItem::Component.new(
          text: "Publish",
          icon: "check-circle",
          url: "/takes/1",
          method: :patch,
          params: {state: "live"},
          turbo: true,
          keep_open: true
        )
        row = item.menu_row
        assert_equal "/takes/1", row[:url]
        assert_equal :patch, row[:method]
        assert_equal({state: "live"}, row[:params])
        assert_equal true, row[:turbo]
        assert_equal true, row[:keep_open]
        assert_nil row[:href]

        link_row = DropdownItem::Component.new(text: "Edit", href: "/edit").menu_row
        assert_nil link_row[:url]
        assert_nil link_row[:method]
        assert_nil link_row[:params]
        assert_equal true, link_row[:turbo]
        assert_equal false, link_row[:keep_open]

        dropdown = Dropdown::Component.new(text: "Take", icon: "ellipsis-horizontal")
        render_inline(dropdown) do |menu|
          menu.menu_item(text: "Pin", href: "/pin", keep_open: true)
          menu.menu_item(
            text: "Publish",
            icon: "check-circle",
            url: "/takes/1",
            method: :patch,
            params: {state: "live"},
            keep_open: true
          )
          menu.menu_item(
            text: "Unpublish",
            url: "/takes/1",
            method: :patch,
            turbo: false,
            destructive: true,
            keep_open: true
          )
        end

        collapse = Capybara.string(dropdown.menu_row)
        assert collapse.has_selector?(
          "a.fp-menu-collapse__item[href='/pin'][data-flat-pack-dropdown-keep-open='true']",
          visible: :all
        )
        assert collapse.has_selector?(
          "form.contents[action='/takes/1'][method='post'][accept-charset='UTF-8'][data-turbo='true'] " \
            "button.fp-menu-collapse__item[type='submit'][data-flat-pack-dropdown-keep-open='true']",
          text: "Publish",
          visible: :all
        )
        assert collapse.has_selector?("form[data-turbo='true'] input[name='_method'][value='patch']", visible: :all)
        assert collapse.has_selector?("form[data-turbo='true'] input[name='state'][value='live']", visible: :all)
        assert collapse.has_selector?("form[data-turbo='true'] input[name='authenticity_token']", visible: :all)
        assert collapse.has_selector?(
          "form.contents[data-turbo='false'] button.fp-menu-collapse__item[type='submit'][data-fp-style='danger'][data-flat-pack-dropdown-keep-open='true']",
          text: "Unpublish",
          visible: :all
        )
        assert collapse.has_selector?("form[data-turbo='false'] input[name='_method'][value='patch']", visible: :all, count: 1)
      end

      def test_blank_dialog_name_comes_from_the_menu_catalog
        render_inline(Dropdown::Component.new(text: "", icon: "heart")) do |dropdown|
          dropdown.menu_form { "<form><input name='name' type='text'></form>".html_safe }
        end

        assert_selector "div[role='dialog'][aria-label='Menu']"

        I18n.backend.store_translations(:en, flatpack: {button_group: {menu: "Choices"}})
        render_inline(Dropdown::Component.new(text: "", icon: "heart")) do |dropdown|
          dropdown.menu_form { "<form><input name='name' type='text'></form>".html_safe }
        end

        assert_selector "div[role='dialog'][aria-label='Choices']"
      ensure
        I18n.reload!
      end

      def test_menu_form_is_a_dialog_without_menu_roles
        render_inline(Dropdown::Component.new(text: "Add to list")) do |dropdown|
          dropdown.menu_item(text: "Favorites", href: "/favorites")
          dropdown.menu_form do
            "<form><input name='name' type='text'><button type='submit'>Add</button></form>".html_safe
          end
        end

        assert_selector "div[role='dialog'][aria-modal='false'][aria-label='Add to list'].fp-button-dropdown__menu"
        assert_selector "button[aria-haspopup='dialog']"
        assert_selector "div.fp-button-dropdown__form[data-flat-pack-dropdown-keep-open='true'] form input[name='name']"
        assert_selector "a[href='/favorites'][data-flat-pack-dropdown-item='true']", text: "Favorites"
        refute_selector "[role='menu']"
        refute_selector "[role='menuitem']"
        refute_selector "[role='none']"
        refute_selector "form[role]"
        refute_selector "input[role]"
      end

      def test_dialog_item_keeps_a_host_action_without_menuitem
        render_inline(Dropdown::Component.new(text: "Add to list")) do |dropdown|
          dropdown.menu_item(
            text: "Favorites",
            href: "/favorites",
            data: {action: "click->lists--add-to-list#toggle"}
          )
          dropdown.menu_form do
            "<form><button type='submit'>Add</button></form>".html_safe
          end
        end

        assert_selector "a[href='/favorites'][data-flat-pack-dropdown-item='true'][data-action='click->lists--add-to-list#toggle']"
        refute_selector "a[role='menuitem']"
      end

      def test_nested_dropdown_inside_menu_form_keeps_its_own_menu
        render_inline(Dropdown::Component.new(text: "Lists")) do |dropdown|
          dropdown.menu_item(text: "Favorites", href: "/favorites")
          dropdown.menu_form do
            vc_test_controller.view_context.render(Dropdown::Component.new(text: "More")) do |nested|
              nested.menu_item(text: "Pin", href: "/pin")
            end
          end
        end

        assert_selector "div[role='dialog'] a[href='/favorites'][data-flat-pack-dropdown-item='true']"
        refute_selector "a[href='/favorites'][role='menuitem']"
        assert_selector "div[role='menu'] a[role='menuitem'][href='/pin']"
      end

      def test_host_menu_role_is_dropped_and_logged_in_development
        messages = []
        logger = Logger.new(StringIO.new)
        logger.define_singleton_method(:warn) { |message| messages << message }
        development = ActiveSupport::StringInquirer.new("development")
        rails = class << Rails; self; end
        original_env = rails.instance_method(:env)
        original_logger = rails.instance_method(:logger)
        rails.define_method(:env) { development }
        rails.define_method(:logger) { logger }

        begin
          render_inline(Dropdown::Component.new(
            text: "Actions",
            menu_attributes: {role: "listbox"}
          )) do |dropdown|
            dropdown.menu_item(text: "Edit", href: "/edit")
          end
        ensure
          rails.define_method(:env, original_env)
          rails.define_method(:logger, original_logger)
        end

        assert_selector "div[role='menu']"
        refute_selector "[role='listbox']"
        assert_match(/listbox/, messages.join)
        assert_match(/menu/, messages.join)
      end

      def test_catalog_reports_new_dropdown_defaults
        FlatPack::ComponentCatalog.reset!
        parameters = FlatPack::ComponentCatalog.show("Button::Dropdown::Component").fetch(:parameters)
        slots = FlatPack::ComponentCatalog.show("Button::Dropdown::Component").fetch(:slots)
        menu_class = parameters.find { |row| row.fetch(:name) == "menu_class" }
        menu_attributes = parameters.find { |row| row.fetch(:name) == "menu_attributes" }

        assert menu_class.key?(:default)
        assert_nil menu_class.fetch(:default)
        refute menu_attributes.key?(:default)
        assert_includes slots.map { |row| row.fetch(:name) }, "trigger_label"
        assert_includes slots.map { |row| row.fetch(:name) }, "trigger_state"
        assert_includes slots.map { |row| row.fetch(:name) }, "menu"

        item = FlatPack::ComponentCatalog.show("Button::DropdownItem::Component")
        item_parameters = item.fetch(:parameters)
        icon_position = item_parameters.find { |row| row.fetch(:name) == "icon_position" }
        keep_open = item_parameters.find { |row| row.fetch(:name) == "keep_open" }
        url = item_parameters.find { |row| row.fetch(:name) == "url" }
        method_name = item_parameters.find { |row| row.fetch(:name) == "method" }
        turbo = item_parameters.find { |row| row.fetch(:name) == "turbo" }

        assert_equal "start", icon_position.fetch(:default)
        assert_equal false, keep_open.fetch(:default)
        assert_nil url.fetch(:default)
        assert_nil method_name.fetch(:default)
        assert_equal true, turbo.fetch(:default)
      end

      def test_icon_only_menu_stays_fixed_for_every_placement
        %i[bottom_right bottom_left top_right top_left].each do |placement|
          render_inline(Dropdown::Component.new(
            text: "Add to list",
            icon: "heart",
            icon_only: true,
            round: true,
            placement: placement
          ))

          assert_selector "div[role='menu'].fixed[data-flat-pack--button-dropdown-target='menu']"
          assert_selector "div[data-flat-pack--button-dropdown-placement-value='#{placement}']"
          assert_selector "button[data-flat-pack--button-dropdown-target='trigger'][aria-haspopup='true']"
        end
      end

      def test_trigger_state_renders_a_hidden_node_inside_the_root
        render_inline(Dropdown::Component.new(text: "Draft", style: :secondary)) do |dropdown|
          dropdown.with_trigger_state(id: "publish-status-state", style: :secondary, label: "Draft")
          dropdown.menu_item(text: "Published", href: "/publish")
        end

        assert_selector "button.fp-button-dropdown__trigger[data-fp-style='secondary'].fp-button-flat", text: "Draft"
        assert_selector "[data-controller='flat-pack--button-dropdown'] > #publish-status-state[hidden]", visible: :all
        node = page.find("#publish-status-state", visible: :all)
        assert_equal "triggerState", node["data-flat-pack--button-dropdown-target"]
        assert_equal "secondary", node["data-style"]
        assert_equal "flat", node["data-press"]
        assert_equal "Draft", node["data-label"]
        assert_no_selector "[role='menu'] [data-flat-pack--button-dropdown-target='triggerState']", visible: :all
      end

      def test_trigger_state_computes_press_and_accepts_an_explicit_press
        render_inline(Dropdown::Component.new(text: "Published", style: :success)) do |dropdown|
          dropdown.with_trigger_state(id: "publish-status-state", style: :success, label: "Published")
        end

        assert_equal "raised", page.find("#publish-status-state", visible: :all)["data-press"]

        FlatPack::Button.register_style(:spec_partner, press: :flat)
        render_inline(Dropdown::Component.new(text: "Partner", style: :spec_partner)) do |dropdown|
          dropdown.with_trigger_state(id: "partner-state", style: :spec_partner, label: "Partner")
        end
        assert_equal "flat", page.find("#partner-state", visible: :all)["data-press"]

        render_inline(Dropdown::Component.new(text: "Draft", style: :secondary)) do |dropdown|
          dropdown.with_trigger_state(id: "draft-state", style: :secondary, label: "Draft", press: :raised)
        end
        node = page.find("#draft-state", visible: :all)
        assert_equal "secondary", node["data-style"]
        assert_equal "raised", node["data-press"]
      ensure
        FlatPack::Button.unregister_style(:spec_partner)
      end

      def test_trigger_label_slot_stays_independent_of_trigger_state
        render_inline(Dropdown::Component.new(text: "Lists", style: :secondary)) do |dropdown|
          dropdown.with_trigger_label { "Lists · 3" }
          dropdown.with_trigger_state(id: "lists-state", style: :success, label: "Published")
        end

        assert_selector "button.fp-button-dropdown__trigger", text: "Lists · 3"
        assert_equal "Published", page.find("#lists-state", visible: :all)["data-label"]
        assert_equal "raised", page.find("#lists-state", visible: :all)["data-press"]
      end

      def test_omitting_trigger_state_renders_no_state_node
        render_inline(Dropdown::Component.new(text: "Actions")) do |dropdown|
          dropdown.menu_item(text: "Edit", href: "/edit")
        end

        assert_no_selector "[data-flat-pack--button-dropdown-target='triggerState']", visible: :all
      end

      def test_trigger_state_rejects_unknown_style_press_and_a_blank_label
        dropdown = Dropdown::Component.new(text: "Draft", style: :secondary)

        style_error = assert_raises(ArgumentError) do
          dropdown.with_trigger_state(id: "publish-status-state", style: :nope, label: "Draft")
        end
        assert_match(/Invalid style/, style_error.message)

        press_error = assert_raises(ArgumentError) do
          dropdown.with_trigger_state(id: "publish-status-state", style: :secondary, label: "Draft", press: :sunk)
        end
        assert_match(/Invalid press/, press_error.message)

        label_error = assert_raises(ArgumentError) do
          dropdown.with_trigger_state(id: "publish-status-state", style: :secondary, label: "  ")
        end
        assert_match(/label is required/, label_error.message)

        type_error = assert_raises(ArgumentError) do
          dropdown.with_trigger_state(id: "publish-status-state", style: :secondary, label: :draft)
        end
        assert_match(/label must be a String/, type_error.message)

        id_error = assert_raises(ArgumentError) do
          dropdown.with_trigger_state(id: "  ", style: :secondary, label: "Draft")
        end
        assert_match(/id is required/, id_error.message)
      end

      def test_item_description_is_a_muted_second_line_linked_with_describedby
        render_inline(Dropdown::Component.new(text: "Workspace")) do |dropdown|
          dropdown.menu_item(
            text: "New workspace",
            icon: "plus",
            badge: "Soon",
            disabled: true,
            description: "Ask an admin to add one."
          )
        end

        item = page.find("button[disabled]", text: "New workspace")
        description = item.find("span.text-xs", text: "Ask an admin to add one.")
        assert_equal description["id"], item["aria-describedby"]
        assert_includes description["class"], "text-xs"
        assert_includes description["class"], "text-[var(--surface-muted-content-color)]"
        assert_selector "button[disabled] span", text: "Soon"
        assert_selector "button[disabled] svg"
        column = description.find(:xpath, "..")
        assert_includes column["class"], "flex-col"
        assert_equal "New workspace", column.all("span").first.text
      end

      def test_item_description_keeps_a_host_describedby_and_rejects_non_strings
        render_inline(Dropdown::Component.new(text: "Workspace")) do |dropdown|
          dropdown.menu_item(
            text: "Northwind",
            href: "/workspaces/northwind",
            description: "Current workspace",
            aria: {describedby: "workspace-hint"}
          )
        end

        link = page.find("a[href='/workspaces/northwind']")
        description = link.find("span.text-xs", text: "Current workspace")
        assert_equal "workspace-hint #{description["id"]}", link["aria-describedby"]

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Northwind", description: :current)
        end
        assert_match(/description must be a String/, error.message)
      end

      def test_icon_only_below_md_trigger_hides_the_label_and_chevron_under_md
        render_inline(Dropdown::Component.new(
          text: "Northwind",
          icon: "building-office",
          icon_only: :below_md,
          round: true
        ))

        trigger = page.find("button.fp-button-dropdown__trigger")
        classes = trigger["class"].split
        assert_includes trigger.find("span", text: "Northwind")["class"], "max-md:sr-only"
        refute_selector "button[aria-label]"
        assert_equal "true", trigger["aria-haspopup"]
        assert_equal "false", trigger["aria-expanded"]
        chevron = trigger.find("svg[data-flat-pack--button-dropdown-target='chevron']").find(:xpath, "..")
        assert_includes chevron["class"], "max-md:hidden"
        assert_includes classes, "max-md:h-[var(--button-round-size-md)]"
        assert_includes classes, "max-md:p-[var(--button-icon-only-padding-md)]"
        assert_includes classes, "md:px-[var(--control-padding-x-md)]"
      end

      def test_responsive_trigger_requires_text_and_a_mark
        text_error = assert_raises(ArgumentError) do
          Dropdown::Component.new(icon: "building-office", icon_only: :below_md, text: "")
        end
        assert_equal FlatPack::Button::Component::ICON_ONLY_BELOW_MD_NEEDS_TEXT, text_error.message

        mark_error = assert_raises(ArgumentError) do
          render_inline(Dropdown::Component.new(text: "Northwind", icon_only: :below_md))
        end
        assert_match(/leading slot/, mark_error.message)
      end

      def test_leading_avatar_trigger_keeps_popup_state_and_keyboard_actions
        render_inline(Dropdown::Component.new(
          text: "Account",
          icon_only: true,
          round: true,
          style: :ghost,
          placement: :bottom_right
        )) do |dropdown|
          dropdown.with_leading do
            vc_test_controller.view_context.render(
              FlatPack::Avatar::Component.new(initials: "AL", alt: "", show_tooltip: false)
            )
          end
          dropdown.menu_item(text: "My profile", href: "/profile")
          dropdown.menu_item(text: "Sign out", url: "/sign-out", method: :delete)
        end

        trigger = page.find("button.fp-button-dropdown__trigger")
        assert_equal "Account", trigger["aria-label"]
        assert_equal "true", trigger["aria-haspopup"]
        assert_equal "false", trigger["aria-expanded"]
        assert_equal "click->flat-pack--button-dropdown#toggle keydown.enter->flat-pack--button-dropdown#openFromKey keydown.space->flat-pack--button-dropdown#openFromKey", trigger["data-action"]
        assert_equal "trigger", trigger["data-flat-pack--button-dropdown-target"]
        leading = trigger.find("span.fp-button__leading")
        assert_includes leading.text, "AL"
        assert_equal "true", leading["aria-hidden"]
        assert_includes leading["class"], "absolute"
        assert_includes leading["class"], "inset-0"
        refute_selector "button span", text: "Account"
        refute_selector "button svg[data-flat-pack--button-dropdown-target='chevron']"
        assert_selector "a[href='/profile']", text: "My profile"
        assert_selector "form.contents[action='/sign-out'][method='post'] input[name='_method'][value='delete']", visible: :all
        assert_selector "form.contents button", text: "Sign out"
      end

      def test_leading_slot_replaces_the_trigger_icon
        error = assert_raises(ArgumentError) do
          render_inline(Dropdown::Component.new(text: "Account", icon: "user", icon_only: true)) do |dropdown|
            dropdown.with_leading { "AL" }
          end
        end

        assert_equal FlatPack::Button::Component::LEADING_OR_ICON, error.message
      end

      def test_responsive_leading_trigger_uses_the_slot_below_md
        render_inline(Dropdown::Component.new(text: "Northwind", icon_only: :below_md, round: true, style: :ghost)) do |dropdown|
          dropdown.with_leading { "NW" }
          dropdown.menu_item(text: "New workspace", disabled: true, description: "Ask an admin to add one.")
        end

        trigger = page.find("button.fp-button-dropdown__trigger")
        refute_selector "button[aria-label]"
        assert_includes trigger.find("span", text: "Northwind")["class"], "max-md:sr-only"
        assert_includes trigger.find("span.fp-button__leading")["class"], "max-md:absolute"
        assert_includes trigger.find("span.fp-button__leading")["class"], "md:h-8"
        assert_includes trigger.find("span.fp-button__leading").text, "NW"
        chevron = trigger.find("svg[data-flat-pack--button-dropdown-target='chevron']").find(:xpath, "..")
        assert_includes chevron["class"], "max-md:hidden"
        assert_equal "true", trigger["aria-haspopup"]
        assert_equal "false", trigger["aria-expanded"]
      end

      def test_menu_row_gives_described_items_unique_collapse_ids
        component = Dropdown::Component.new(text: "Workspace")
        render_inline(component) do |dropdown|
          dropdown.menu_item(
            text: "New workspace",
            href: "/workspaces/new",
            icon: "plus",
            description: "Ask an admin to add one."
          )
        end

        desktop = page.find("a[href='/workspaces/new']")
        desktop_description = desktop.find("span.text-xs", text: "Ask an admin to add one.")
        first = Nokogiri::HTML.fragment(component.menu_row)
        second = Nokogiri::HTML.fragment(component.menu_row)
        first_item = first.at_css("a.fp-menu-collapse__item[href='/workspaces/new']")
        second_item = second.at_css("a.fp-menu-collapse__item[href='/workspaces/new']")
        first_description = first_item.at_css("span.text-xs")
        second_description = second_item.at_css("span.text-xs")

        assert_equal desktop_description["id"], desktop["aria-describedby"]
        refute_equal desktop_description["id"], first_description["id"]
        refute_equal first_description["id"], second_description["id"]
        assert_equal first_description["id"], first_item["aria-describedby"]
        assert_equal second_description["id"], second_item["aria-describedby"]
        assert_match(/\Afp-dropdown-item-\d+-collapse-\d+-description\z/, first_description["id"])
        assert_equal desktop.native.at_css("svg").to_html, first_item.at_css("svg").to_html
      end

      def test_menu_row_keeps_links_dividers_and_disabled_items
        component = Dropdown::Component.new(text: "Share", icon: "pencil")
        render_inline(component) do |dropdown|
          dropdown.menu_item(text: "Copy link", href: "/copy", icon: "pencil")
          dropdown.menu_divider
          dropdown.menu_item(text: "Remove", destructive: true, disabled: true)
        end

        fragment = Nokogiri::HTML.fragment(component.menu_row)

        assert fragment.at_css(".fp-menu-collapse__button", text: "Share")
        assert fragment.at_css("a.fp-menu-collapse__item[href='/copy'] svg")
        assert fragment.at_css(".fp-menu-collapse__divider[role='separator']")
        disabled = fragment.at_css("button.fp-menu-collapse__item[disabled]")
        assert_equal "Remove", disabled.text.squish
      end

      def test_menu_row_skips_form_panels_and_raw_html_entries
        component = Dropdown::Component.new(text: "Share")
        render_inline(component) do |dropdown|
          dropdown.menu_item(text: "Copy link", href: "/copy")
          dropdown.menu_html('<span class="raw-menu-html">Raw entry</span>'.html_safe)
          dropdown.menu_form { '<form class="share-form"><input name="name"></form>'.html_safe }
        end

        fragment = Nokogiri::HTML.fragment(component.menu_row)

        assert fragment.at_css("a.fp-menu-collapse__item[href='/copy']")
        assert_nil fragment.at_css(".raw-menu-html")
        assert_nil fragment.at_css(".share-form")
      end

      def test_external_link_item_keeps_target_rel_and_data_on_desktop_and_collapse
        component = Dropdown::Component.new(text: "Share")
        render_inline(component) do |dropdown|
          dropdown.menu_item(
            text: "Docs",
            href: "https://example.com/docs",
            target: "_blank",
            data: {analytics_id: "docs-link"}
          )
          dropdown.menu_item(
            text: "Status",
            href: "https://status.example.com",
            target: "_blank",
            rel: "nofollow"
          )
        end

        assert_selector "a[href='https://example.com/docs'][target='_blank'][rel='noopener noreferrer'][data-analytics-id='docs-link'][data-flat-pack-dropdown-item='true']", text: "Docs"
        assert_selector "a[href='https://status.example.com'][target='_blank'][rel='nofollow']", text: "Status"

        row = DropdownItem::Component.new(
          text: "Docs",
          href: "https://example.com/docs",
          target: "_blank",
          data: {analytics_id: "docs-link"}
        ).menu_row
        assert_equal "_blank", row[:target]
        assert_equal "noopener noreferrer", row[:rel]
        assert_equal "docs-link", row[:data][:analytics_id] || row[:data]["analytics_id"]

        fragment = Nokogiri::HTML.fragment(component.menu_row)
        docs = fragment.at_css("a.fp-menu-collapse__item[href='https://example.com/docs']")
        status = fragment.at_css("a.fp-menu-collapse__item[href='https://status.example.com']")
        assert_equal "_blank", docs["target"]
        assert_equal "noopener noreferrer", docs["rel"]
        assert_equal "docs-link", docs["data-analytics-id"]
        assert_nil docs["data-flat-pack-dropdown-item"]
        assert_equal "nofollow", status["rel"]
      end

      def test_copy_text_item_wires_clipboard_toast_on_desktop_and_collapse
        component = Dropdown::Component.new(text: "Share")
        render_inline(component) do |dropdown|
          dropdown.menu_item(
            text: "Copy link",
            copy_text: "https://example.com/invite",
            data: {analytics_id: "copy-invite"}
          )
        end

        assert_selector "button[type='button'][data-flat-pack-dropdown-item='true'][data-controller='flat-pack--clipboard'][data-action='click->flat-pack--clipboard#copy'][data-flat-pack--clipboard-source-value='text'][data-flat-pack--clipboard-text-value='https://example.com/invite'][data-flat-pack--clipboard-feedback-value='toast'][data-analytics-id='copy-invite']", text: "Copy link"

        row = DropdownItem::Component.new(text: "Copy link", copy_text: "https://example.com/invite").menu_row
        assert_equal "https://example.com/invite", row[:copy_text]
        assert_nil row[:href]

        fragment = Nokogiri::HTML.fragment(component.menu_row)
        button = fragment.at_css("button.fp-menu-collapse__item[data-controller='flat-pack--clipboard']")
        assert_equal "button", button["type"]
        assert_equal "click->flat-pack--clipboard#copy", button["data-action"]
        assert_equal "https://example.com/invite", button["data-flat-pack--clipboard-text-value"]
        assert_equal "toast", button["data-flat-pack--clipboard-feedback-value"]
        assert_equal "copy-invite", button["data-analytics-id"]
        assert_nil button["data-flat-pack-dropdown-item"]

        error = assert_raises(ArgumentError) do
          DropdownItem::Component.new(text: "Copy link", copy_text: "https://example.com", href: "/copy")
        end
        assert_match(/copy_text/, error.message)
      end
    end
  end
end
