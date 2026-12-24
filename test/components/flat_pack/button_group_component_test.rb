# frozen_string_literal: true

require "test_helper"
require "open3"

module FlatPack
  module ButtonGroup
    class ComponentTest < ViewComponent::TestCase
      def test_renders_button_group
        render_inline(Component.new) do |group|
          group.button(FlatPack::Button::Component.new(text: "Left", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Right", style: :secondary))
        end

        assert_selector "div.inline-flex"
        assert_selector "button", count: 2
      end

      def test_applies_group_classes
        render_inline(Component.new) do |group|
          group.button(FlatPack::Button::Component.new(text: "Button", style: :secondary))
        end

        assert_selector "div.inline-flex"
      end

      def test_collapse_false_is_the_joined_row
        render_inline(Component.new(collapse: false, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Left", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Right", style: :secondary))
        end

        assert_selector "div.inline-flex"
        assert_selector "button", count: 2
        assert_no_selector ".fp-button-group-menu"
        assert_no_text "More"
      end

      def test_collapse_menu_renders_the_trigger_and_each_button_once
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :danger))
        end

        assert_selector ".fp-button-group-menu__trigger", count: 1
        assert_selector ".fp-button-group-menu__row", count: 1
        assert_selector ".fp-button-group-menu__panel", count: 1
        assert_selector ".fp-button-group-menu__row .fp-button", text: "Rename", count: 1
        assert_selector ".fp-button-group-menu__row .fp-button", text: "Archive", count: 1
        assert_selector ".fp-button-group-menu__panel .fp-menu-row", text: "Rename", count: 1
        assert_selector ".fp-button-group-menu__panel .fp-menu-row[data-fp-style=danger]", text: "Archive", count: 1
        assert_no_selector ".fp-button-group-menu__panel .fp-button"
        assert_selector "button", text: "More", count: 1
        trigger = page.find(".fp-button-group-menu__trigger")
        children = trigger.native.element_children
        assert_equal %w[span span], children.map(&:name)
        assert_equal "More", children.first.text
        assert_heroicon_html children.last.at_css("svg").inner_html, "chevron-down"
        refute_heroicon "bars-3", selector: ".fp-button-group-menu__trigger svg"
        refute trigger["aria-label"]
        assert_equal "false", page.find(".fp-button-group-menu")["data-open"]
      end

      def test_collapse_menu_uses_copy_button_menu_row
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::CopyButton::Component.new(
            text: "https://example.com/invite",
            label: "Copy link",
            style: :ghost,
            size: :md,
            id: "copy-invite"
          ))
        end

        assert_selector ".fp-button-group-menu__row #copy-invite button.fp-copy-button", text: "Copy link"
        refute_selector ".fp-button-group-menu__row .fp-menu-row"
        assert_selector ".fp-button-group-menu__panel button.fp-menu-row.fp-copy-button", text: "Copy link"
        refute_selector ".fp-button-group-menu__panel #copy-invite"
        refute_selector ".fp-button-group-menu__panel .fp-button"
        ids = page.all("[id]", visible: :all).map { |node| node[:id] }
        assert_equal ids.uniq, ids
      end

      def test_collapse_menu_uses_trash_button_menu_row
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::TrashButton::Component.new(
            url: "/takes/1",
            turbo_frame: "_top",
            timeout: 0
          ))
        end

        assert_selector ".fp-button-group-menu__row .fp-trash-button"
        refute_selector ".fp-button-group-menu__row .fp-trash-button--menu"
        assert_selector ".fp-button-group-menu__panel .fp-trash-button--menu[data-flat-pack-dropdown-keep-open='true']"
        assert_selector ".fp-button-group-menu__panel button.fp-trash-button__arm.fp-menu-row", text: "Trash"
        assert_selector ".fp-button-group-menu__panel form[data-turbo-frame='_top']"
        assert_selector ".fp-button-group-menu__panel button.fp-trash-button__confirm-btn", text: "Confirm"
        assert_selector ".fp-button-group-menu__panel button.fp-trash-button__cancel-btn"
      end

      def test_overflow_menu_uses_copy_button_menu_row
        render_inline(Component.new(visible: 1)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary))
          group.button(FlatPack::CopyButton::Component.new(
            text: "https://example.com/invite",
            label: "Copy link",
            id: "copy-invite"
          ))
        end

        assert_selector ".fp-button-group__overflow button.fp-menu-row.fp-copy-button", text: "Copy link", visible: :all
        refute_selector ".fp-button-group__overflow #copy-invite"
      end

      def test_overflow_menu_uses_trash_button_menu_row
        render_inline(Component.new(visible: 1)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary))
          group.button(FlatPack::TrashButton::Component.new(url: "/takes/1", timeout: 0))
        end

        assert_selector ".fp-button-group__overflow .fp-trash-button--menu"
        assert_selector ".fp-button-group__overflow button.fp-trash-button__arm.fp-menu-row", text: "Trash"
        refute_selector ".fp-button-group > .fp-trash-button--menu"
      end

      def test_collapse_menu_wires_aria
        render_inline(Component.new(collapse: :menu)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        trigger = page.find(".fp-button-group-menu__trigger")
        panel = page.find(".fp-button-group-menu__panel")

        assert_equal "false", trigger["aria-expanded"]
        assert_equal "true", trigger["aria-haspopup"]
        assert_equal panel[:id], trigger["aria-controls"]
        assert_equal "Menu", trigger["aria-label"]
        assert_equal "group", panel["role"]
        assert_equal "Menu", panel["aria-label"]
        assert_match(/\Abutton-group-menu-/, panel[:id])
      end

      def test_collapse_at_sets_the_breakpoint
        render_inline(Component.new(collapse: :menu, collapse_at: 900)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        assert_selector ".fp-button-group-menu[data-collapse-at='900']"
        assert_includes rendered_content, "@media (min-width: 900px)"
        assert_includes rendered_content, '.fp-button-group-menu[data-collapse-at="900"] > .fp-button-group-menu__trigger'
      end

      def test_menu_icon_overrides_the_hamburger
        render_inline(Component.new(collapse: :menu, menu_icon: "plus")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        trigger = page.find(".fp-button-group-menu__trigger")
        assert_equal ["svg"], trigger_child_names(trigger)
        assert_heroicon_html trigger.find("svg").native.inner_html, "plus"
        assert_equal "Menu", trigger["aria-label"]
      end

      def test_menu_label_puts_an_explicit_icon_after_the_word
        render_inline(Component.new(collapse: :menu, menu_label: "View", menu_icon: :plus)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        trigger = page.find(".fp-button-group-menu__trigger")
        children = trigger.native.element_children
        assert_equal %w[span span], children.map(&:name)
        assert_equal "View", children.first.text
        assert_heroicon_html children.last.at_css("svg").inner_html, "plus"
        refute_heroicon "chevron-down", selector: ".fp-button-group-menu__trigger svg"
        refute_heroicon "bars-3", selector: ".fp-button-group-menu__trigger svg"
        refute trigger["aria-label"]

        error = assert_raises(ArgumentError) { Component.new(menu_icon: true) }
        assert_equal "menu_icon must be a string", error.message
      end

      def test_collapse_menu_keeps_a_caller_controller
        render_inline(Component.new(collapse: :menu, data: {controller: "segmented-buttons-demo"})) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        controllers = page.find(".fp-button-group-menu")["data-controller"]
        assert_includes controllers, "flat-pack--button-group-menu"
        assert_includes controllers, "segmented-buttons-demo"
      end

      def test_invalid_collapse_raises
        error = assert_raises(ArgumentError) { Component.new(collapse: :drawer) }
        assert_equal "collapse must be false or :menu", error.message
        assert_raises(ArgumentError) { Component.new(collapse: true) }
      end

      def test_invalid_collapse_at_raises
        assert_raises(ArgumentError) { Component.new(collapse: :menu, collapse_at: 0) }
        assert_raises(ArgumentError) { Component.new(collapse: :menu, collapse_at: "768px") }
      end

      def test_mobile_full_width_defaults_true_and_reaches_the_overflow_dropdown
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        assert_selector ".fp-button-group-menu[data-mobile-full-width='true']"

        render_inline(Component.new(collapse: :menu, mobile_full_width: false)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
        end

        assert_selector ".fp-button-group-menu[data-mobile-full-width='false']"

        render_inline(Component.new(visible: 1, mobile_full_width: false)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Share", style: :secondary))
        end

        assert_selector ".fp-button-group__overflow[data-flat-pack--button-dropdown-mobile-full-width-value='false']"
        assert_no_selector ".fp-button-group-menu"

        [nil, "true", :yes].each do |value|
          error = assert_raises(ArgumentError) { Component.new(mobile_full_width: value) }
          assert_match(/mobile_full_width/, error.message)
        end
      end

      def test_wide_row_styles_direct_children_only
        render_inline(Component.new(collapse: :menu)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary, href: "/rename", icon: "pencil"))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :danger, id: "archive-button"))
        end

        refute_includes rendered_content, "button-dropdown-target"
        assert_includes rendered_content, '.fp-button-group-menu[data-collapse-at="768"] > .fp-button-group-menu__row > :not(.fp-button-group__overflow)'
        assert_includes rendered_content, '.fp-button-group-menu[data-collapse-at="768"] > .fp-button-group-menu__row > :not(.fp-button-group__overflow):first-child'
        assert_includes rendered_content, '.fp-button-group-menu[data-collapse-at="768"] > .fp-button-group-menu__row > :not(.fp-button-group__overflow):last-child'
        assert_includes rendered_content, '.fp-button-group-menu[data-collapse-at="768"] > .fp-button-group-menu__row > :not(.fp-button-group__overflow):has(+ .fp-button-group__overflow)'
        assert_includes rendered_content, '.fp-button-group-menu[data-collapse-at="768"] > .fp-button-group-menu__row > .fp-button-dropdown'

        assert_selector ".fp-button-group-menu__row a.fp-button[href='/rename']", text: "Rename"
        assert_selector ".fp-button-group-menu__panel a.fp-menu-row[href='/rename']", text: "Rename"
        assert_selector ".fp-button-group-menu__panel a.fp-menu-row svg"
        assert_selector ".fp-button-group-menu__row #archive-button.fp-button[data-fp-style=danger]", text: "Archive"
        assert_selector ".fp-button-group-menu__panel .fp-menu-row[data-fp-style=danger]", text: "Archive", count: 1
        assert_no_selector ".fp-button-group-menu__panel #archive-button"

        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        refute_includes css, 'data-flat-pack--button-dropdown-target="trigger"'
        assert_includes css, ".fp-button-group:not(.fp-button-group--outlined) > .fp-button-dropdown:not(.fp-button-group__overflow) > .fp-button-dropdown__trigger"
        assert_includes css, "border-radius: inherit"
        assert_includes css, ".fp-button-group:not(.fp-button-group--outlined) > .fp-button-dropdown:not(.fp-button-group__overflow):last-child > .fp-button-dropdown__trigger"
        assert_includes css, ".fp-button-group:not(.fp-button-group--outlined) > .fp-button-dropdown,\n.fp-button-group-menu__row:not(.fp-button-group--outlined) > .fp-button-dropdown {\n  border-width: 0;\n}"
        refute_includes css, ".fp-button-group:not(.fp-button-group--outlined) > .fp-button-dropdown > .fp-button-dropdown__trigger {"
      end

      def test_plain_group_joins_a_dropdown_on_its_root
        render_inline(Component.new) do |group|
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Share", style: :secondary)) do |dropdown|
            dropdown.menu_item(text: "Copy link", href: "#")
          end
        end

        assert_selector ".fp-button-group > .fp-button-dropdown", count: 1
        assert_selector ".fp-button-group > .fp-button-dropdown > .fp-button-dropdown__trigger", text: "Share"
        assert_no_selector ".fp-menu-collapse"
        assert_no_selector ".fp-button-group-menu"

        render_inline(FlatPack::Button::Dropdown::Component.new(text: "Share", style: :secondary)) do |dropdown|
          dropdown.menu_item(text: "Copy link", href: "#")
        end

        assert_selector ".fp-button-dropdown", count: 1
        assert_no_selector ".fp-button-group"
        assert_no_selector ".fp-menu-collapse"
      end

      def test_plain_group_does_not_restyle_a_wrapped_dropdown
        render_inline(Component.new) do |group|
          group.button('<div class="host-wrap"><button type="button" class="inner">Share</button></div>'.html_safe)
        end

        assert_selector ".fp-button-group > .host-wrap > .inner", text: "Share"
        refute_includes rendered_content, "button-dropdown-target"
      end

      def test_collapse_menu_renders_a_dropdown_as_its_own_menu_row
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Share", style: :secondary, icon: "pencil")) do |dropdown|
            dropdown.menu_item(text: "Copy link", href: "/copy", icon: "pencil")
            dropdown.menu_divider
            dropdown.menu_item(text: "Remove", destructive: true)
          end
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :danger))
        end

        assert_selector ".fp-button-group-menu__row .fp-button-dropdown", count: 1
        assert_selector ".fp-button-group-menu__row .fp-button-dropdown__trigger", text: "Share"
        assert_no_selector ".fp-button-group-menu__panel .fp-button-dropdown"
        assert_no_selector ".fp-button-group-menu__dropdown"
        assert_no_selector ".fp-button-group-menu__inline"
        assert_selector ".fp-button-group-menu__panel > .fp-menu-collapse", count: 1
        assert_selector ".fp-menu-collapse__button", text: "Share"
        assert_equal "false", page.find(".fp-menu-collapse__button")["aria-expanded"]
        assert_selector ".fp-menu-collapse__items a", text: "Copy link", visible: :all
        assert_selector ".fp-menu-collapse__items a svg", visible: :all
        assert_selector ".fp-menu-collapse__divider[role='separator']", visible: :all
        assert_selector ".fp-menu-collapse__items button[data-fp-style='danger']", text: "Remove", visible: :all
        refute_match(/display:\s*contents/, rendered_content)
      end

      def test_collapse_menu_gives_dropdown_descriptions_their_own_phone_ids
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Workspace", style: :secondary)) do |dropdown|
            dropdown.menu_item(text: "New workspace", href: "/workspaces/new", description: "Ask an admin to add one.")
            dropdown.menu_item(text: "Rename", href: "/workspaces/rename")
          end
        end

        desktop = page.find(".fp-button-group-menu__row a[href='/workspaces/new']")
        phone = page.find(".fp-button-group-menu__panel a.fp-menu-collapse__item[href='/workspaces/new']", visible: :all)
        desktop_description = desktop.find("span.text-xs", text: "Ask an admin to add one.")
        phone_description = phone.find("span.text-xs", text: "Ask an admin to add one.", visible: :all)

        refute_equal desktop_description["id"], phone_description["id"]
        assert_equal desktop_description["id"], desktop["aria-describedby"]
        assert_equal phone_description["id"], phone["aria-describedby"]
        assert_match(/\Afp-dropdown-item-\d+-description\z/, desktop_description["id"])
        assert_match(/\Afp-dropdown-item-\d+-collapse-\d+-description\z/, phone_description["id"])
        assert_equal 1, page.all("[id='#{desktop_description["id"]}']", visible: :all).size
        assert_equal 1, page.all("[id='#{phone_description["id"]}']", visible: :all).size
        assert_selector ".fp-button-group-menu__panel .fp-menu-collapse__item[href='/workspaces/rename']", text: "Rename", visible: :all
      end

      def test_collapse_menu_keeps_overflow_and_phone_description_ids_distinct
        render_inline(Component.new(collapse: :menu, visible: 1)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Workspace", style: :secondary), overflow: true) do |dropdown|
            dropdown.menu_item(text: "New workspace", description: "Ask an admin to add one.")
          end
        end

        overflow = page.find(".fp-button-group__overflow button.fp-menu-collapse__item", text: "New workspace", visible: :all)
        phone = page.find(".fp-button-group-menu__panel button.fp-menu-collapse__item", text: "New workspace", visible: :all)
        overflow_id = overflow.find("span.text-xs", visible: :all)["id"]
        phone_id = phone.find("span.text-xs", visible: :all)["id"]

        refute_equal overflow_id, phone_id
        assert_equal overflow_id, overflow["aria-describedby"]
        assert_equal phone_id, phone["aria-describedby"]
        assert_equal 1, page.all("[id='#{overflow_id}']", visible: :all).size
        assert_equal 1, page.all("[id='#{phone_id}']", visible: :all).size
        assert_no_selector ".fp-button-group-menu__row > .fp-button-dropdown:not(.fp-button-group__overflow)"
      end

      def test_collapse_menu_still_uses_a_child_menu_row
        render_inline(Component.new(collapse: :menu)) do |group|
          group.button(ButtonGroupOverflowHost.new)
        end

        assert_selector ".fp-button-group-menu__row #publish-wide", text: "Publish"
        assert_selector ".fp-button-group-menu__panel .fp-menu-row[data-fp-style=danger]", text: "Publish"
        assert_no_selector ".fp-button-group-menu__panel #publish-wide"
      end

      def test_collapse_menu_skips_dropdown_form_panels_and_raw_menu_html
        render_inline(Component.new(collapse: :menu, menu_label: "More")) do |group|
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Share", style: :secondary)) do |dropdown|
            dropdown.menu_item(text: "Copy link", href: "/copy")
            dropdown.menu_html('<span class="raw-menu-html">Raw entry</span>'.html_safe)
            dropdown.menu_form { '<form class="share-form"><input name="name"></form>'.html_safe }
          end
        end

        assert_selector ".fp-button-group-menu__row .raw-menu-html", text: "Raw entry"
        assert_selector ".fp-button-group-menu__row .share-form input[name='name']", visible: :all
        assert_selector ".fp-button-group-menu__panel .fp-menu-collapse__item[href='/copy']", text: "Copy link", visible: :all
        assert_no_selector ".fp-button-group-menu__panel .raw-menu-html"
        assert_no_selector ".fp-button-group-menu__panel .share-form"
      end

      def test_collapse_menu_repeats_a_child_without_menu_row
        render_inline(Component.new(collapse: :menu)) do |group|
          group.button('<span class="raw-child">Raw</span>'.html_safe)
        end

        assert_selector ".fp-button-group-menu__row > .raw-child", text: "Raw", count: 1
        assert_selector ".fp-button-group-menu__panel > .raw-child", text: "Raw", count: 1
        assert_no_selector ".fp-menu-row"
        assert_no_selector ".fp-menu-collapse"
      end

      def test_plain_group_leaves_a_dropdown_floating
        render_inline(Component.new) do |group|
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Share", style: :secondary)) do |dropdown|
            dropdown.menu_item(text: "Copy link", href: "/copy")
          end
        end

        assert_selector "[data-controller='flat-pack--button-dropdown']", count: 1
        assert_no_selector ".fp-menu-collapse"
        assert_no_selector ".fp-button-group-menu__inline"
      end

      def test_portaled_child_dropdown_menu_is_not_an_outside_click
        test_file = FlatPack::Engine.root.join("test/javascript/button_group_menu_controller_test.js")
        stdout, status = Open3.capture2e("node", "--test", test_file.to_s)

        assert status.success?, stdout
      end

      def test_visible_keeps_the_first_children_and_parks_the_rest
        render_inline(Component.new(visible: 2)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Duplicate", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Share", style: :secondary, href: "/share"))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :danger))
        end

        assert_equal ["Rename", "Duplicate"], row_labels(".fp-button-group")
        assert_equal ["Share", "Archive"], overflow_labels
        trigger = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger")
        assert_equal "More", trigger["aria-label"]
        assert_equal ["svg"], trigger_child_names(trigger)
        assert_heroicon_html trigger.find("svg").native.inner_html, "ellipsis-horizontal"
        assert_no_selector ".fp-button-group__overflow > .fp-button-dropdown__trigger", text: "More"
        assert_selector ".fp-button-group__overflow .fp-menu-row[href='/share']", text: "Share"
        assert_selector ".fp-button-group__overflow .fp-menu-row[data-fp-style=danger]", text: "Archive"
        assert_no_selector ".fp-button-group > .fp-button", text: "Archive"
        assert_no_selector ".fp-button-group-menu"
      end

      def test_overflow_flag_beats_the_visible_count_and_keeps_order
        render_inline(Component.new(visible: 2, overflow_label: "Extras")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Delete", style: :danger), overflow: true)
          group.button(FlatPack::Button::Component.new(text: "Share", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Duplicate", style: :secondary), overflow: false)
          group.button(FlatPack::Button::Component.new(text: "Move", style: :secondary))
        end

        assert_equal ["Rename", "Duplicate"], row_labels(".fp-button-group")
        assert_equal ["Delete", "Share", "Move"], overflow_labels
        trigger = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger")
        assert_equal ["span", "span"], trigger_child_names(trigger)
        assert_equal "Extras", trigger.find("span", match: :first).text
        assert_heroicon_html trigger.find("svg").native.inner_html, "chevron-down"
        refute_heroicon "ellipsis-horizontal", selector: ".fp-button-group__overflow svg"
        assert_selector ".fp-button-group__overflow .fp-menu-row[data-fp-style=danger]", text: "Delete"
        assert_no_selector ".fp-button-group > .fp-button", text: "Delete"
      end

      def test_overflow_true_without_a_count_still_opens_the_menu
        render_inline(Component.new) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Delete", style: :danger), overflow: true)
        end

        assert_equal ["Rename"], row_labels(".fp-button-group")
        assert_equal ["Delete"], overflow_labels
        assert_no_selector ".fp-button-group__overflow", text: "Rename"
      end

      def test_a_full_row_has_no_overflow_menu
        render_inline(Component.new(visible: 4, overflow_label: "Extras")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Duplicate", style: :secondary))
        end

        assert_equal ["Rename", "Duplicate"], row_labels(".fp-button-group")
        assert_no_selector ".fp-button-group__overflow"
        assert_no_text "Extras"
      end

      def test_collapse_menu_puts_every_child_in_the_phone_menu_once
        render_inline(Component.new(collapse: :menu, visible: 2)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Delete", style: :danger), overflow: true)
          group.button(FlatPack::Button::Dropdown::Component.new(text: "Share", style: :secondary, icon: "pencil")) do |dropdown|
            dropdown.menu_item(text: "Copy link", href: "/copy")
            dropdown.menu_item(text: "Remove", destructive: true)
          end
          group.button(FlatPack::Button::Component.new(text: "Duplicate", style: :secondary), overflow: false)
          group.button(ButtonGroupOverflowHost.new)
        end

        assert_equal ["Rename", "Duplicate"], row_labels(".fp-button-group-menu__row")
        assert_equal ["Delete", "Share", "Publish"], overflow_labels
        assert_no_selector ".fp-button-group-menu__row .fp-button-dropdown .fp-button-dropdown"
        assert_no_selector ".fp-button-group__overflow .fp-button-dropdown"
        assert_selector ".fp-button-group__overflow > .fp-menu-collapse", count: 0
        assert_selector ".fp-button-group__overflow .fp-menu-collapse", count: 1
        assert_selector ".fp-button-group__overflow .fp-menu-collapse__button", text: "Share"
        assert_selector ".fp-button-group__overflow .fp-menu-collapse__items a", text: "Copy link", visible: :all
        assert_selector ".fp-button-group__overflow .fp-menu-collapse__items button[data-fp-style='danger']", text: "Remove", visible: :all
        assert_selector ".fp-button-group__overflow .fp-menu-row[data-fp-style=danger]", text: "Delete"
        assert_selector ".fp-button-group__overflow .fp-menu-row[data-fp-style=danger]", text: "Publish"
        assert_no_selector "#publish-wide"

        assert_equal ["Rename", "Delete", "Share", "Duplicate", "Publish"], panel_labels
        assert_selector ".fp-button-group-menu__panel > .fp-menu-row", text: "Rename", count: 1
        assert_selector ".fp-button-group-menu__panel > .fp-menu-row[data-fp-style=danger]", text: "Delete", count: 1
        assert_selector ".fp-button-group-menu__panel > .fp-menu-collapse", count: 1
        assert_selector ".fp-button-group-menu__panel > .fp-menu-row", text: "Duplicate", count: 1
        assert_selector ".fp-button-group-menu__panel > .fp-menu-row[data-fp-style=danger]", text: "Publish", count: 1
        assert_no_selector ".fp-button-group-menu__panel .fp-button-group__overflow"
        assert_no_selector ".fp-button-group-menu__panel .fp-button-dropdown"
        assert_selector ".fp-button-group-menu__trigger", text: "Menu", count: 0
        assert_selector ".fp-button-group-menu__trigger[aria-label=Menu]", count: 1
      end

      def test_overflow_renders_a_child_without_menu_row_as_itself
        render_inline(Component.new(visible: 0, collapse: :menu)) do |group|
          group.button('<span class="raw-child">Raw</span>'.html_safe)
        end

        assert_selector ".fp-button-group-menu__row > .fp-button-group__overflow .raw-child", text: "Raw", count: 1
        assert_no_selector ".fp-button-group-menu__row > .raw-child"
        assert_selector ".fp-button-group-menu__panel > .raw-child", text: "Raw", count: 1
        assert_equal 2, page.all(".raw-child", visible: :all).size
      end

      def test_joined_is_the_default_and_keeps_the_merged_row
        render_inline(Component.new) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary))
          group.button(FlatPack::Button::Component.new(text: "Share", style: :secondary))
        end

        group = page.find(".fp-button-group")
        assert_equal "joined", group["data-variant"]
        assert_includes group[:class], "[&>*]:rounded-none"
        assert_includes group[:class], "[&>*]:border-r-0"
        refute_includes group[:class], "fp-button-group--outlined"
      end

      def test_outlined_is_a_container_and_leaves_children_alone
        render_inline(Component.new(variant: :outlined)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Share", style: :ghost, size: :sm, href: "/share"))
        end

        group = page.find(".fp-button-group")
        assert_equal "outlined", group["data-variant"]
        assert_includes group[:class], "fp-button-group--outlined"
        assert_includes group[:class], "inline-flex"
        refute_includes group[:class], "[&>*]:rounded-none"
        refute_includes group[:class], "[&>*]:border-r-0"
        refute_includes group[:class], "shadow-sm"
        assert_selector ".fp-button-group--outlined > a.fp-button[data-fp-style=ghost][href='/share']", text: "Share"
        assert_includes page.find("a", text: "Share")[:class], "rounded-[var(--button-border-radius)]"

        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        outlined = [
          ".fp-button-group--outlined {",
          "  align-items: center;",
          "  gap: var(--space-1);",
          "  padding: var(--space-1);",
          "  border-width: 1px;",
          "  border-style: solid;",
          "  border-color: var(--fp-button-border);",
          "  border-radius: var(--button-group-radius);",
          "  background-color: var(--fp-button-background);",
          "  box-shadow: none;",
          "}"
        ].join("\n")
        assert_includes css, outlined
        refute_includes css, ".fp-button-group--outlined .fp-button"
        refute_includes css, ".fp-button-group--outlined > .fp-button"
      end

      def test_outlined_accepts_the_string_and_unknown_variants_raise
        render_inline(Component.new(variant: "outlined")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost))
        end

        assert_selector ".fp-button-group--outlined[data-variant=outlined][data-fp-style=default]"

        error = assert_raises(ArgumentError) { Component.new(variant: :stacked) }
        assert_equal "variant must be :joined or :outlined", error.message
        assert_raises(ArgumentError) { Component.new(variant: "") }
        assert_raises(ArgumentError) { Component.new(variant: true) }
      end

      def test_outlined_style_marks_the_container_and_leaves_each_child
        render_inline(Component.new(variant: :outlined, style: nil)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Keep", style: :default, size: :sm))
        end

        assert_equal "default", page.find(".fp-button-group--outlined")["data-fp-style"]
        assert_selector ".fp-button-group--outlined > .fp-button[data-fp-style=ghost]", text: "Edit"
        assert_selector ".fp-button-group--outlined > .fp-button[data-fp-style=default]", text: "Keep"

        render_inline(Component.new(variant: :outlined, style: "secondary")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Keep", style: :default, size: :sm))
        end

        assert_equal "secondary", page.find(".fp-button-group--outlined")["data-fp-style"]
        assert_selector ".fp-button-group--outlined > .fp-button[data-fp-style=ghost]", text: "Edit"
        assert_selector ".fp-button-group--outlined > .fp-button[data-fp-style=default]", text: "Keep"

        render_inline(Component.new(variant: :joined, style: :primary)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary))
        end

        assert_nil page.find(".fp-button-group")["data-fp-style"]
        assert_selector ".fp-button[data-fp-style=secondary]", text: "Edit"

        render_inline(Component.new(variant: :outlined, collapse: :menu, style: :primary)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm, href: "/edit"))
        end

        assert_nil page.find(".fp-button-group-menu")["data-fp-style"]
        assert_equal "primary", page.find(".fp-button-group-menu__row.fp-button-group--outlined")["data-fp-style"]
        assert_nil page.find(".fp-button-group-menu__panel")["data-fp-style"]
        assert_selector ".fp-button-group-menu__row > a.fp-button[data-fp-style=ghost][href='/edit']", text: "Edit"

        error = assert_raises(ArgumentError) { Component.new(style: :stacked) }
        assert_equal FlatPack::Button::StyleRegistry.invalid_style_message(:stacked), error.message
      end

      def test_outlined_overflow_trigger_is_ghost_and_joined_stays_default
        render_inline(Component.new(variant: :outlined, visible: 1)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :ghost, size: :sm))
        end

        assert_selector ".fp-button-group--outlined > .fp-button[data-fp-style=ghost]", text: "Edit"
        assert_round_overflow_trigger(style: :ghost, icon_only: true)
        assert_no_selector ".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=default]"

        render_inline(Component.new(variant: :joined, visible: 1)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :secondary, size: :sm))
        end

        assert_round_overflow_trigger(style: :default, icon_only: true)
        assert_no_selector ".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=ghost]"
        assert_no_selector ".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=secondary]"
      end

      def test_outlined_collapse_keeps_the_phone_menu_and_skips_joined_edges
        render_inline(Component.new(variant: :outlined, collapse: :menu, visible: 1)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm, href: "/edit"))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :ghost, size: :sm))
        end

        assert_selector ".fp-button-group-menu[data-variant=outlined]"
        assert_selector ".fp-button-group-menu__row.fp-button-group--outlined"
        assert_selector ".fp-button-group-menu__trigger[aria-label=Menu]"
        assert_selector ".fp-button-group-menu__panel .fp-menu-row[href='/edit']", text: "Edit"
        assert_selector ".fp-button-group-menu__panel .fp-menu-row", text: "Archive"
        assert_no_selector ".fp-button-group-menu__panel .fp-button-group__overflow"
        assert_round_overflow_trigger(style: :ghost, icon_only: true)
        refute_includes rendered_content, "border-radius: 0"
        refute_includes rendered_content, "border-right-width: 0"
        assert_includes rendered_content, "> .fp-button-group-menu__row {\n    display: inline-flex;\n  }"
      end

      def test_outlined_collapse_marks_a_row_that_is_only_overflow
        render_inline(Component.new(variant: :outlined, collapse: :menu)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :ghost, size: :sm), overflow: true)
          group.button(FlatPack::Button::Component.new(text: "Delete", style: :danger, size: :sm), overflow: true)
        end

        row = page.find(".fp-button-group-menu__row")
        assert_includes row[:class], "fp-button-group--outlined"
        assert_includes row[:class], "fp-button-group--overflow-only"
        assert_equal "true", row["data-overflow-only"]
        assert_selector ".fp-button-group-menu[data-controller='flat-pack--button-group-menu'] > .fp-button-group-menu__trigger"
        assert_selector ".fp-button-group-menu > .fp-button-group-menu__panel"
        assert_selector ".fp-button-group-menu__row > .fp-button-group__overflow", count: 1
        assert_no_selector ".fp-button-group-menu__row > .fp-button"
        assert_round_overflow_trigger(style: :ghost, icon_only: true)

        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        assert_includes css, <<~CSS
          .fp-button-group-menu[data-collapse-at] > .fp-button-group--outlined.fp-button-group--overflow-only {
            align-items: center;
            gap: var(--space-1);
            border-radius: var(--button-group-radius);
            box-shadow: none;
          }
        CSS
        refute_includes css, ".fp-button-group--overflow-only {\n  padding: 0;"
      end

      def test_outlined_collapse_with_a_visible_item_keeps_the_shell
        render_inline(Component.new(variant: :outlined, collapse: :menu)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :ghost, size: :sm), overflow: true)
        end

        row = page.find(".fp-button-group-menu__row")
        refute_includes row[:class], "fp-button-group--overflow-only"
        assert_nil row["data-overflow-only"]
        assert_selector ".fp-button-group-menu__row > .fp-button", text: "Edit"
        assert_selector ".fp-button-group-menu__row > .fp-button-group__overflow"
      end

      def test_non_collapse_group_does_not_mark_overflow_only
        render_inline(Component.new(variant: :outlined, visible: 0)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :ghost, size: :sm), overflow: true)
        end

        group = page.find(".fp-button-group")
        refute_includes group[:class], "fp-button-group--overflow-only"
        assert_nil group["data-overflow-only"]
        assert_selector ".fp-button-group > .fp-button-group__overflow"
        assert_no_selector ".fp-button-group-menu"
      end

      def test_overflow_label_is_followed_by_the_chevron
        render_inline(Component.new(variant: :outlined, visible: 1, overflow_label: "More")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :ghost, size: :sm))
        end

        trigger = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=ghost]")
        assert_round_overflow_trigger(style: :ghost, icon_only: false)
        assert_equal ["span", "span"], trigger_child_names(trigger)
        assert_equal "More", trigger.find("span", match: :first).text
        assert_heroicon_html trigger.find("svg").native.inner_html, "chevron-down"
        assert_equal "chevron", trigger.find("svg")["data-flat-pack--button-dropdown-target"]
        refute trigger["aria-label"]

        render_inline(Component.new(variant: :joined, visible: 1, overflow_label: " ")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Archive", style: :secondary, size: :sm))
        end

        blank = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger")
        assert_equal "More", blank["aria-label"]
        assert_equal ["svg"], trigger_child_names(blank)
      end

      def test_overflow_icon_replaces_the_default_in_both_modes
        render_inline(Component.new(variant: :outlined, visible: 1, overflow_icon: "archive-box")) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :ghost, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Share", style: :ghost, size: :sm))
        end

        icon_only = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=ghost]")
        assert_equal "More", icon_only["aria-label"]
        assert_equal ["svg"], trigger_child_names(icon_only)
        assert_heroicon_html icon_only.find("svg").native.inner_html, "archive-box"

        render_inline(Component.new(variant: :joined, visible: 1, overflow_label: "More", overflow_icon: :archive_box)) do |group|
          group.button(FlatPack::Button::Component.new(text: "Edit", style: :secondary, size: :sm))
          group.button(FlatPack::Button::Component.new(text: "Share", style: :secondary, size: :sm))
        end

        labeled = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=default]")
        assert_equal ["span", "span"], trigger_child_names(labeled)
        assert_equal "More", labeled.find("span", match: :first).text
        assert_heroicon_html labeled.find("svg").native.inner_html, "archive-box"
        refute_heroicon "chevron-down", selector: ".fp-button-group__overflow svg"
        refute_heroicon "ellipsis-horizontal", selector: ".fp-button-group__overflow svg"

        error = assert_raises(ArgumentError) { Component.new(overflow_icon: true) }
        assert_equal "overflow_icon must be a string", error.message
        assert_raises(ArgumentError) { Component.new(overflow_icon: 1) }
      end

      def test_invalid_visible_and_overflow_raise
        assert_raises(ArgumentError) { Component.new(visible: -1) }
        assert_raises(ArgumentError) { Component.new(visible: 1.5) }
        assert_raises(ArgumentError) { Component.new(visible: "2") }

        error = assert_raises(ArgumentError) do
          render_inline(Component.new(visible: 1)) do |group|
            group.button(FlatPack::Button::Component.new(text: "Rename", style: :secondary), overflow: "yes")
          end
        end
        assert_equal "overflow must be true or false", error.message
      end

      private

      def assert_round_overflow_trigger(style:, icon_only:)
        trigger = page.find(".fp-button-group__overflow > .fp-button-dropdown__trigger[data-fp-style=#{style}]")
        classes = trigger[:class].to_s
        button = FlatPack::Button::Component

        assert_equal "true", trigger["aria-haspopup"]
        assert_equal "false", trigger["aria-expanded"]
        assert_includes classes, button::ROUND_RADIUS_CLASS
        refute_includes classes, "rounded-[var(--button-border-radius)]"
        refute_includes classes, button::ROUND_ICON_ONLY_SIZES.fetch(:sm)
        assert_includes classes, (style == :ghost) ? "fp-button-flat" : "fp-button-raised"

        if icon_only
          assert_equal "More", trigger["aria-label"]
          assert_includes classes, button::ROUND_ICON_ONLY_SIZES.fetch(:md)
          assert_includes classes, button::ICON_ONLY_SIZES.fetch(:md)
          refute_includes classes, button::SIZES.fetch(:md)
        else
          assert_nil trigger["aria-label"]
          assert_includes classes, button::SIZES.fetch(:md)
          refute_includes classes, "button-round-size"
        end
      end

      def trigger_child_names(trigger)
        trigger.native.element_children.map(&:name)
      end

      def row_labels(row_selector)
        page.all("#{row_selector} > :not(.fp-button-group__overflow)", visible: :all).map { |node| entry_label(node) }
      end

      def overflow_labels
        page.all(".fp-button-group__overflow [data-flat-pack--button-dropdown-target='menu'] > *", visible: :all).map { |node| entry_label(node) }
      end

      def panel_labels
        page.all(".fp-button-group-menu__panel > *", visible: :all).map { |node| entry_label(node) }
      end

      def entry_label(node)
        return node.find(".fp-menu-collapse__button", visible: :all).text.squish if node[:class].to_s.split.include?("fp-menu-collapse")

        node.text.squish
      end
    end
  end
end

class ButtonGroupOverflowHost < ViewComponent::Base
  def call
    render(wide_button)
  end

  def menu_row
    wide_button.menu_row
  end

  private

  def wide_button
    @wide_button ||= FlatPack::Button::Component.new(text: "Publish", id: "publish-wide", style: :danger)
  end
end
