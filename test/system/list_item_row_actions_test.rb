# frozen_string_literal: true

require "test_helper"

class ListItemRowActionsTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "the row link navigates and the trailing menu does not" do
    visit "/demo/list#row-actions"

    assert_selector "#row-actions li.flat-pack-list-item--stretch", count: 3
    assert_no_selector "#row-actions a button"
    assert_selector "#row-actions li > a.flat-pack-list-item-link + span.flat-pack-list-item-trailing button", count: 3

    row = find("#row-actions li", match: :first)
    link = row.find("a.flat-pack-list-item-link")
    assert_includes link.text, "Chorus"
    refute_includes link.text, "Actions"

    url = current_url
    row.find(".fp-button-dropdown__trigger").click
    assert_selector "#row-actions-chorus-menu", visible: true
    assert_equal url, current_url

    find("#row-actions-chorus-menu [role='menuitem']", text: "Rename").click
    assert_equal url, current_url
    assert_no_selector "[role='menu']", visible: true

    find("#row-actions li:first-child a.flat-pack-list-item-link").click
    assert_current_path(/track=chorus/)
  end

  test "tab reaches the menu after the row link and enter follows the link" do
    visit "/demo/list#row-actions"

    find("#row-actions li:nth-child(2) a.flat-pack-list-item-link").send_keys(:tab)
    assert page.evaluate_script(<<~JS)
      document.activeElement.matches("#row-actions li:nth-child(2) .fp-button-dropdown__trigger")
    JS

    page.driver.browser.switch_to.active_element.send_keys(:enter)
    assert_selector "#row-actions-room-tone-menu", visible: true

    find("#row-actions li:nth-child(3) a.flat-pack-list-item-link").send_keys(:enter)
    assert_current_path(/track=last-take/)
  end
end
