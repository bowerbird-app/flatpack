# frozen_string_literal: true

require "test_helper"

class OverlayStackingTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "an overlay card scrolls under the top nav and the nav menu paints above it" do
    visit "/demo/overlay?scroll=page"

    scrolled = page.evaluate_script(<<~JS)
      (function () {
        var pane = document.scrollingElement
        var card = document.querySelector("#overlay-example .fp-overlay")
        var nav = document.querySelector(".fp-layout-top-nav")
        if (!pane || !card || !nav) return {ok: false}
        var navBox = nav.getBoundingClientRect()
        var cardBox = card.getBoundingClientRect()
        pane.scrollTop += cardBox.top - navBox.bottom + 48
        navBox = nav.getBoundingClientRect()
        cardBox = card.getBoundingClientRect()
        var item = card.querySelector("[data-fp-placement]")
        var probeX = cardBox.left + (cardBox.width / 2)
        var probeY = navBox.bottom - 8
        var hit = document.elementFromPoint(probeX, probeY)
        return {
          ok: true,
          isolation: getComputedStyle(card).isolation,
          navZ: getComputedStyle(nav).zIndex,
          overlaps: cardBox.top < navBox.bottom && cardBox.bottom > navBox.top,
          hitInNav: !!(hit && nav.contains(hit)),
          hitInItem: !!(hit && item && item.contains(hit))
        }
      })()
    JS

    assert scrolled["ok"], "overlay demo did not render the card under a scrolling pane"
    assert_equal "isolate", scrolled["isolation"]
    assert_equal "20", scrolled["navZ"]
    assert scrolled["overlaps"], "the overlay card did not scroll under the top nav"
    assert scrolled["hitInNav"], "the top nav did not paint over the overlay card"
    refute scrolled["hitInItem"], "an overlay item painted over the top nav"

    find(".fp-layout-top-nav [data-controller='flat-pack--theme'] .fp-button-dropdown__trigger").click
    assert_selector ".fp-button-dropdown__menu[aria-hidden='false']"

    painted = page.evaluate_script(<<~JS)
      (function () {
        var menu = document.querySelector(".fp-button-dropdown__menu[aria-hidden='false']")
        var nav = document.querySelector(".fp-layout-top-nav")
        var card = document.querySelector("#overlay-example .fp-overlay")
        if (!menu || !nav || !card) return {ok: false}
        var box = menu.getBoundingClientRect()
        var probeX = Math.min(Math.max(box.left + 24, 0), window.innerWidth - 1)
        var probeY = Math.min(Math.max(box.top + 24, 0), window.innerHeight - 1)
        var hit = document.elementFromPoint(probeX, probeY)
        return {
          ok: true,
          menuZ: getComputedStyle(menu).zIndex,
          navZ: getComputedStyle(nav).zIndex,
          onBody: menu.parentElement === document.body,
          hitInMenu: !!(hit && menu.contains(hit)),
          coversCard: box.bottom > card.getBoundingClientRect().top
        }
      })()
    JS

    assert painted["ok"]
    assert_equal "50", painted["menuZ"]
    assert_equal "20", painted["navZ"]
    assert painted["onBody"], "the nav menu did not move to the body"
    assert painted["hitInMenu"], "the nav menu did not paint above the page"
    assert painted["coversCard"], "the open menu did not reach the overlay card"
  end
end
