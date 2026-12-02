# frozen_string_literal: true

require "test_helper"
require "uri"
require "rack/utils"

class PageNavReturnToFlowTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "the anchor follows the next page, a redirect, and then drops" do
    visit "/demo/page_nav/carry"

    assert_text "Come back here"
    assert_nil query_param("return_to")

    click_link "Next"

    assert_text "Keep going"
    assert_equal "/demo/page_nav/carry/next", current_path
    assert_equal "/demo/page_nav/carry", query_param("return_to")

    click_button "Save and continue"

    assert_text "Still with you"
    assert_equal "/demo/page_nav/carry/done", current_path
    assert_equal "/demo/page_nav/carry", query_param("return_to")

    click_link "Back"

    assert_text "Come back here"
    assert_equal "/demo/page_nav/carry", current_path
    assert_nil query_param("return_to")
  end

  test "a created page and a rejected page keep the close link" do
    visit "/demo/page_nav/carry"
    click_link "Next"
    click_button "Show the code"

    assert_text "Your code is ready"
    assert_text "fp-live-7f3a"
    assert_selector "nav.flat-pack-page-nav a[href='/demo/page_nav/carry']"

    visit "/demo/page_nav/carry"
    click_link "Next"
    click_button "Save without a name"

    assert_text "Add a name"
    assert_selector "nav.flat-pack-page-nav a[href='/demo/page_nav/carry']"
  end

  private

  def current_path
    URI.parse(page.current_url).path
  end

  def query_param(name)
    query = URI.parse(page.current_url).query
    return nil if query.blank?

    Rack::Utils.parse_query(query)[name]
  end
end
