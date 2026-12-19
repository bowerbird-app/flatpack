# frozen_string_literal: true

require "test_helper"

class PageNavHistoryTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "in-app back uses history after a Turbo visit" do
    visit "/demo/page_nav/carry"
    click_link "Next"

    assert_text "Keep going"
    find("nav.flat-pack-page-nav button[aria-label='Go back']").click

    assert_text "Come back here"
    assert_equal "/demo/page_nav/carry", URI.parse(page.current_url).path
  end

  test "a direct visit with a fallback does not history.back out of the app" do
    visit "/demo/page_nav/carry/next?return_to=/demo/page_nav/carry"

    assert_text "Keep going"
    find("nav.flat-pack-page-nav button[aria-label='Go back']").click

    assert_text "Come back here"
    assert_equal "/demo/page_nav/carry", URI.parse(page.current_url).path
  end

  test "a direct visit with a back href follows the href" do
    visit "/demo/page_nav"

    find("a[href='/demo'][aria-label='Go back']").click

    assert_current_path "/demo"
  end

  test "reload back still returns to the previous in-app page" do
    visit "/demo/page_nav/carry"
    click_link "Next"
    page.execute_script(<<~JS)
      const nav = document.querySelector("nav.flat-pack-page-nav")
      nav.setAttribute("data-flat-pack--page-nav-reload-value", "true")
    JS

    find("nav.flat-pack-page-nav button[aria-label='Go back']").click

    assert_text "Come back here"
    assert_equal "/demo/page_nav/carry", URI.parse(page.current_url).path
  end
end
