# frozen_string_literal: true

require "test_helper"

class ModalPageNavTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "each screen brings its own header buttons and close stays last" do
    visit "/demo/modals/page_nav"
    click_button "Open the list"

    assert_selector "#weekender-modal[aria-hidden='false']"
    assert_selector "#weekender-modal a", text: "Share"
    assert_header_labels ["Share", "Pack", "Close"]
    assert_no_text "Add socks"

    click_link "Day kit"
    assert_selector "h2", text: "Day kit"
    assert_header_labels ["Back", "Stow", "Add socks", "Close"]
    assert_no_header_text "Share"
    assert_no_header_text "Pack"

    find("#weekender-modal button[aria-label='Back']").click
    assert_selector "h2", text: "Weekender"
    assert_selector "#weekender-modal a", text: "Share"
    assert_header_labels ["Share", "Pack", "Close"]
    assert_no_header_text "Add socks"

    click_link "All packed"
    assert_selector "h2", text: "All packed"
    assert_text "Nothing left in the header."
    assert_no_selector "#weekender-modal .fp-button-group-menu"
    assert_header_labels ["Back", "Close"]

    find("#weekender-modal button[aria-label='Back']").click
    assert_selector "#weekender-modal a", text: "Share"
    assert_header_labels ["Share", "Pack", "Close"]

    page.current_window.resize_to(420, 800)
    assert_header_labels ["Menu", "Close"]
    assert_no_header_text "Share"

    click_link "Day kit"
    assert_selector "h2", text: "Day kit"
    assert_header_labels ["Back", "Menu", "Close"]
    find("#weekender-modal button[aria-label='Menu']").click
    assert_selector "#weekender-modal .fp-button-group-menu__panel", text: "Add socks"
    labels = header_labels
    assert_includes labels, "Add socks"
    assert_equal "Close", labels.last
    assert_equal "Back", labels.first
    refute_includes labels, "Share"
  end

  private

  def assert_header_labels(expected)
    assert_equal expected, header_labels
  end

  def assert_no_header_text(text)
    refute_includes header_labels, text
  end

  def header_labels
    page.evaluate_script(<<~JS)
      (function () {
        var header = document.querySelector("#weekender-modal .flat-pack-modal__header")
        if (!header) return []
        return Array.from(header.querySelectorAll("a[href], button")).filter(function (el) {
          if (el.hidden || el.disabled || el.getAttribute("aria-hidden") === "true") return false
          return el.checkVisibility({checkOpacity: false, checkVisibilityCSS: true})
        }).map(function (el) {
          return (el.getAttribute("aria-label") || el.textContent || "").trim()
        })
      })()
    JS
  end
end
