# frozen_string_literal: true

require "test_helper"

class DividedListCardRadiusTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "flush divided rows follow the card corner and a menu still leaves the card" do
    visit "/demo/list#divided-in-card"
    assert_selector "#divided-card .fp-card.overflow-visible"
    assert_selector "#zero-gap .fp-card li", minimum: 1

    rounded = corner_radii("rounded")
    plain = corner_radii(nil)

    assert_in_delta rounded.fetch("expected"), rounded.fetch("first_top"), 0.6
    assert_in_delta rounded.fetch("expected"), rounded.fetch("last_bottom"), 0.6
    assert_equal 0, rounded.fetch("first_bottom")
    assert_equal 0, rounded.fetch("last_top")
    assert_equal 0, rounded.fetch("middle")
    assert_equal 0, rounded.fetch("padded_first")
    assert_equal "visible", rounded.fetch("overflow")
    assert_operator rounded.fetch("first_top"), :>, 16

    assert_in_delta plain.fetch("expected"), plain.fetch("first_top"), 0.6
    assert_in_delta plain.fetch("expected"), plain.fetch("last_bottom"), 0.6
    assert_equal 0, plain.fetch("first_bottom")
    assert_equal 0, plain.fetch("middle")
    assert_equal 0, plain.fetch("padded_first")
    assert_equal "visible", plain.fetch("overflow")
    assert_operator plain.fetch("first_top"), :>, 8
    assert_operator rounded.fetch("first_top"), :>, plain.fetch("first_top")

    page.execute_script("document.documentElement.setAttribute('data-theme', 'rounded')")
    find("#divided-card li:first-child").hover
    refute_equal card_fill, hovered_fill("#divided-card li:first-child")
    find("#divided-card li:last-child").hover
    refute_equal card_fill, hovered_fill("#divided-card li:last-child")

    find("#card-menu-dropdown .fp-button-dropdown__trigger").click
    assert_selector "#card-menu-panel", visible: true
    escape = menu_escape
    assert_equal "visible", escape.fetch("overflow")
    assert escape.fetch("escapes"), escape.inspect
  end

  private

  def corner_radii(theme)
    page.evaluate_script(<<~JS, theme)
      (function (theme) {
        const root = document.documentElement
        if (theme) root.setAttribute("data-theme", theme)
        else root.removeAttribute("data-theme")

        const px = (node, name) => parseFloat(getComputedStyle(node)[name]) || 0
        const card = document.querySelector("#divided-card .fp-card")
        const rows = card.querySelectorAll("li")
        const first = rows[0]
        const inset = parseFloat(getComputedStyle(first).getPropertyValue("--card-inset")) || 0
        const expected = Math.max(
          0,
          px(card, "borderTopLeftRadius") - px(card, "borderTopWidth") - inset
        )
        const padded = document.querySelector("#zero-gap .fp-card li")

        return {
          expected: expected,
          first_top: px(first, "borderTopLeftRadius"),
          first_bottom: px(first, "borderBottomLeftRadius"),
          middle: px(rows[1], "borderTopLeftRadius"),
          last_top: px(rows[rows.length - 1], "borderTopLeftRadius"),
          last_bottom: px(rows[rows.length - 1], "borderBottomLeftRadius"),
          padded_first: px(padded, "borderTopLeftRadius"),
          overflow: getComputedStyle(card).overflow
        }
      })(arguments[0])
    JS
  end

  def card_fill
    page.evaluate_script("getComputedStyle(document.querySelector('#divided-card .fp-card')).backgroundColor")
  end

  def hovered_fill(selector)
    page.evaluate_script("getComputedStyle(document.querySelector(arguments[0])).backgroundColor", selector)
  end

  def menu_escape
    page.evaluate_script(<<~JS)
      (function () {
        var card = document.querySelector("#card-menu .fp-card").getBoundingClientRect()
        var menu = document.querySelector("#card-menu-panel").getBoundingClientRect()
        var outside = menu.bottom > card.bottom + 1 || menu.top < card.top - 1 ||
          menu.right > card.right + 1 || menu.left < card.left - 1
        return {
          overflow: getComputedStyle(document.querySelector("#card-menu .fp-card")).overflow,
          escapes: outside && menu.width > 0 && menu.height > 0
        }
      })()
    JS
  end
end
