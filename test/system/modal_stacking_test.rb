# frozen_string_literal: true

require "test_helper"

class ModalStackingTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1100, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "an open modal covers the sidebar and the top nav" do
    page.driver.browser.manage.window.resize_to(1100, 900)
    visit "/demo/modals"
    click_button "Scroll inside"

    assert_selector "[data-controller='flat-pack--modal'][id='long-content-modal'].flex", wait: 5

    covered = page.evaluate_script(<<~JS)
      (function () {
        var modal = document.querySelector("[data-controller='flat-pack--modal'][id='long-content-modal']")
        var dialog = modal.querySelector("[role='dialog']")
        var nav = document.querySelector(".fp-layout-top-nav")
        var sidebar = document.querySelector("[data-flat-pack--sidebar-layout-target='sidebar']")
        var navBox = nav.getBoundingClientRect()
        var sideBox = sidebar.getBoundingClientRect()
        var dialogBox = dialog.getBoundingClientRect()
        var strong = Array.from(dialog.querySelectorAll("strong")).find(function (node) {
          return node.textContent.indexOf("Section 1") !== -1
        })
        var word = strong.getBoundingClientRect()
        var letter = document.elementFromPoint(word.left + 2, word.top + (word.height / 2))
        var navHit = document.elementFromPoint(navBox.left + (navBox.width / 2), navBox.top + (navBox.height / 2))
        var sideHit = document.elementFromPoint(sideBox.left + 24, sideBox.top + (sideBox.height / 2))
        return {
          parentIsBody: modal.parentElement === document.body,
          wordLeft: word.left,
          wordWidth: word.width,
          dialogLeft: dialogBox.left,
          sidebarRight: sideBox.right,
          letterInDialog: dialog.contains(letter),
          navInModal: modal.contains(navHit),
          sidebarInModal: modal.contains(sideHit)
        }
      })()
    JS

    assert covered["parentIsBody"], covered
    assert covered["letterInDialog"], covered
    assert_operator covered["wordWidth"], :>, 40, covered
    assert_operator covered["wordLeft"], :>=, 0, covered
    assert covered["navInModal"], covered
    assert covered["sidebarInModal"], covered
    assert_operator covered["dialogLeft"], :<, covered["sidebarRight"], covered
  end

  test "the mobile drawer scrim covers the fab" do
    page.driver.browser.manage.window.resize_to(390, 844)
    visit "/demo/fab?position=bottom_right"
    find("[aria-label='Toggle sidebar']").click

    assert_selector "[data-flat-pack--sidebar-layout-target='backdrop'].opacity-100", wait: 5

    covered = page.evaluate_script(<<~JS)
      (function () {
        var fab = document.querySelector("#live-fab .fp-fab__trigger")
        var scrim = document.querySelector("[data-flat-pack--sidebar-layout-target='backdrop']")
        var box = fab.getBoundingClientRect()
        var hit = document.elementFromPoint(box.left + (box.width / 2), box.top + (box.height / 2))
        return {
          scrimZ: Number(getComputedStyle(scrim).zIndex),
          fabZ: Number(getComputedStyle(fab.closest(".fp-fab")).zIndex),
          hitScrim: scrim.contains(hit)
        }
      })()
    JS

    assert_operator covered["scrimZ"], :>, covered["fabZ"], covered
    assert covered["hitScrim"], covered
  end
end
