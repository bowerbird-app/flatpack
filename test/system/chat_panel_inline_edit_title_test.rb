# frozen_string_literal: true

require "test_helper"

class ChatPanelInlineEditTitleTest < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1440, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  PLAIN = "#chat-panel-inline-edit-plain"
  SPLIT = "#chat-panel-inline-edit-split"

  test "plain and split headers keep an inline edit title on one line" do
    visit "/demo/chat/panel"

    assert_no_selector "#{PLAIN} [data-flat-pack-chat-panel-part]"
    assert_selector "#{SPLIT} [data-flat-pack-chat-panel-part='header'].fp-chat-panel-header"
    assert_no_selector "#{SPLIT} [data-flat-pack-chat-panel-part='right-header'].fp-chat-panel-header"

    [PLAIN, SPLIT].each do |root|
      style = title_metrics("#{root} .fp-inline-edit__surface")
      assert_equal "nowrap", style["whiteSpace"], root
      assert_equal "ellipsis", style["textOverflow"], root
      assert_equal "hidden", style["overflowX"], root
      assert_equal "0px", style["surfaceMinWidth"], root
      assert_equal "0px", style["editMinWidth"], root
      assert_equal "0px", style["headerMinWidth"], root
      assert_operator style["scrollWidth"], :>, style["clientWidth"], root
      assert_operator style["height"], :<, style["lineHeight"] * 2, root
    end
  end

  test "editing a header title scrolls sideways and other inline edits still wrap" do
    visit "/demo/chat/panel"
    surface = find("#{PLAIN} .fp-inline-edit__surface")
    surface.click

    assert_selector "#{PLAIN} .fp-inline-edit.is-editing"
    editing = title_metrics("#{PLAIN} .fp-inline-edit__surface")
    assert_includes %w[nowrap pre], editing["whiteSpace"], editing.inspect
    assert_equal "auto", editing["overflowX"], editing.inspect
    assert_operator editing["height"], :<, editing["lineHeight"] * 2

    surface.send_keys(:end)
    scrolled = title_metrics("#{PLAIN} .fp-inline-edit__surface")
    assert_operator scrolled["scrollLeft"], :>, 0

    visit "/demo/inline_edit"
    wrap = title_metrics("#wrap .fp-inline-edit__surface")
    assert_equal "pre-wrap", wrap["whiteSpace"]
    assert_operator wrap["height"], :>, wrap["lineHeight"] * 1.5
  end

  private

  def title_metrics(selector)
    page.evaluate_script(<<~JS, selector)
      (() => {
        const surface = document.querySelector(arguments[0])
        const edit = surface.closest(".fp-inline-edit")
        const header = surface.closest(".fp-chat-panel-header")
        const style = getComputedStyle(surface)
        return {
          whiteSpace: style.whiteSpace,
          textOverflow: style.textOverflow,
          overflowX: style.overflowX,
          surfaceMinWidth: style.minWidth,
          editMinWidth: edit ? getComputedStyle(edit).minWidth : null,
          headerMinWidth: header ? getComputedStyle(header).minWidth : null,
          scrollWidth: surface.scrollWidth,
          clientWidth: surface.clientWidth,
          scrollLeft: surface.scrollLeft,
          height: surface.getBoundingClientRect().height,
          lineHeight: parseFloat(style.lineHeight)
        }
      })()
    JS
  end
end
