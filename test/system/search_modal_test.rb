# frozen_string_literal: true

require "test_helper"
require "uri"
require "rack/utils"

class SearchModalTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "live modal search shows in-flow results and escape closes cleanly" do
    visit "/demo/search#modal"

    within "#modal-live-search" do
      find("button.fp-search__toggle").click
    end

    dialog = find("#modal-live-search-dialog", visible: true)
    within dialog do
      field = find("input[name='q']")
      assert_equal field.native, page.driver.browser.switch_to.active_element
      field.fill_in with: "form"
      assert_selector "[data-flat-pack--search-target='dropdown']:not(.hidden)", text: /Forms/i
      field.send_keys :escape
      assert_selector "[data-flat-pack--search-target='dropdown'].hidden", visible: :all
      field.send_keys :escape
    end

    assert_no_selector "#modal-live-search-dialog.flex"
    assert_equal "false", find("#modal-live-search button.fp-search__toggle")["aria-expanded"]
  end

  test "form modal search submits the host GET form" do
    visit "/demo/search#modal"

    within "#modal-form-search" do
      find("button.fp-search__toggle").click
    end

    within "#modal-form-search-dialog" do
      field = find("input[name='modal_q']")
      field.fill_in with: "lamps"
      field.send_keys :enter
    end

    assert_text "Showing matches for lamps."
    assert_equal "lamps", query_param("modal_q")
  end

  private

  def query_param(name)
    Rack::Utils.parse_query(URI.parse(page.current_url).query)[name]
  end
end
