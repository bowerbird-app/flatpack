# frozen_string_literal: true

require "test_helper"
require "uri"
require "rack/utils"

class SearchCollapseTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "expanded empty collapsible search shows close and returns to the toggle" do
    visit "/demo/search#toolbar"

    within "#toolbar-open" do
      assert_selector "button[aria-label='Close search']:not(.hidden)"
      find("button[aria-label='Close search']").click
      assert_selector "button.fp-search__toggle[aria-expanded='false']"
      assert_equal find("button.fp-search__toggle").native, page.driver.browser.switch_to.active_element
    end
  end

  test "typing switches the collapsible X to clear, then a second click closes" do
    visit "/demo/search#toolbar"

    search = find("div#toolbar-open")
    within search do
      field = find("input[name='q']")
      field.fill_in with: "lamps"
      assert_selector "button[aria-label='Clear search']:not(.hidden)"
      find("button[aria-label='Clear search']").click
      assert_field "q", with: ""
      assert_equal "false", search["data-fp-collapsed"]
      assert_equal field.native, page.driver.browser.switch_to.active_element
      assert_selector "button[aria-label='Close search']:not(.hidden)"
      find("button[aria-label='Close search']").click
      assert_selector "button.fp-search__toggle[aria-expanded='false']"
    end
  end

  test "whitespace-only collapsible input closes instead of clearing" do
    visit "/demo/search#toolbar"

    within "#toolbar-open" do
      field = find("input[name='q']")
      field.fill_in with: "   "
      assert_selector "button[aria-label='Close search']:not(.hidden)"
      find("button[aria-label='Close search']").click
      assert_selector "button.fp-search__toggle[aria-expanded='false']"
    end
  end

  test "collapsible submit on clear empties the query and a second click closes" do
    visit "/demo/search?collapse_q=lamps#submit-on-clear"

    within "#collapse-submit-on-clear" do
      assert_field "collapse_q", with: "lamps"
      find("button[aria-label='Clear search']").click
    end

    page.document.synchronize do
      raise Capybara::ExpectationNotMet, "expected collapse_q to clear" unless query_param("collapse_q").to_s == ""
    end
    assert_equal "", query_param("collapse_q")
    search = find("div#collapse-submit-on-clear")
    within search do
      assert_field "collapse_q", with: ""
      assert_equal "false", search["data-fp-collapsed"]
      find("button[aria-label='Close search']").click
      assert_selector "button.fp-search__toggle[aria-expanded='false']"
    end
  end

  test "plain search still hides the X when the field is empty" do
    visit "/demo/search#round"

    within "div#default-field-search" do
      assert_selector "button.hidden[aria-label='Clear search']", visible: :all
      fill_in "q", with: "form"
      assert_selector "button[aria-label='Clear search']:not(.hidden)"
      find("button[aria-label='Clear search']").click
      assert_field "q", with: ""
      assert_selector "button.hidden[aria-label='Clear search']", visible: :all
    end
  end

  private

  def query_param(name)
    query = URI.parse(page.current_url).query
    return nil if query.blank?

    Rack::Utils.parse_query(query)[name]
  end
end
