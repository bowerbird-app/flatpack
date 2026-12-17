# frozen_string_literal: true

require "test_helper"

class ModalOverlayCloseTest < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "the edge-to-edge close glyph sits in the middle of the circle" do
    visit "/demo/modals"
    find("[data-modal-id='stool-modal']").click
    assert_selector "#stool-modal[aria-hidden='false']"

    overlay = close_geometry("#stool-modal .fp-modal__close--overlay .fp-button")

    assert_equal "grid", overlay.fetch("display")
    assert_equal "center", overlay.fetch("justifyItems")
    assert_equal "center", overlay.fetch("alignItems")
    assert_equal "stretch", overlay.fetch("justifyContent")
    assert_in_delta 0, overlay.fetch("dx"), 1, overlay.inspect
    assert_in_delta 0, overlay.fetch("dy"), 1, overlay.inspect
    assert_in_delta overlay.fetch("width"), overlay.fetch("height"), 0.5
    assert_operator overlay.fetch("width"), :>, 40
    assert_operator overlay.fetch("radius"), :>, overlay.fetch("width")
    assert_equal overlay.fetch("paddingTop"), overlay.fetch("paddingRight")
    assert_equal overlay.fetch("paddingTop"), overlay.fetch("paddingBottom")
    assert_equal overlay.fetch("paddingTop"), overlay.fetch("paddingLeft")

    find("#stool-modal .fp-modal__close--overlay .fp-button").click
    assert_selector "#stool-modal[aria-hidden='true']", visible: :all

    find("[data-modal-id='basic-modal']").click
    assert_selector "#basic-modal[aria-hidden='false']"
    header = close_geometry("#basic-modal .fp-modal__close .fp-button")
    assert_equal "flex-end", header.fetch("justifyContent")
    assert_operator header.fetch("dx").abs, :>, 4, header.inspect

    back = close_geometry("#gallery-editor .fp-modal__back .fp-button")
    assert_equal "flex-start", back.fetch("justifyContent")
  end

  private

  def close_geometry(selector)
    page.evaluate_script(<<~JS, selector)
      (function (selector) {
        const button = document.querySelector(selector)
        const icon = button.querySelector("svg")
        const buttonBox = button.getBoundingClientRect()
        const iconBox = icon.getBoundingClientRect()
        const style = getComputedStyle(button)
        return {
          display: style.display,
          justifyContent: style.justifyContent,
          justifyItems: style.justifyItems,
          alignItems: style.alignItems,
          paddingTop: style.paddingTop,
          paddingRight: style.paddingRight,
          paddingBottom: style.paddingBottom,
          paddingLeft: style.paddingLeft,
          width: buttonBox.width,
          height: buttonBox.height,
          radius: parseFloat(style.borderTopLeftRadius) || 0,
          dx: (iconBox.left + iconBox.width / 2) - (buttonBox.left + buttonBox.width / 2),
          dy: (iconBox.top + iconBox.height / 2) - (buttonBox.top + buttonBox.height / 2)
        }
      })(arguments[0])
    JS
  end
end
