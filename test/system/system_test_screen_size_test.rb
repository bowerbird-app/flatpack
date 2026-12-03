# frozen_string_literal: true

require "test_helper"

class SystemTestScreenSizeTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 800] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "the next example starts at the size this class declared" do
    page.current_window.resize_to(375, 700)
    leaked = page.driver.browser.manage.window.size
    assert_equal 375, leaked.width

    setup

    restored = page.driver.browser.manage.window.size
    assert_equal 1280, restored.width
    assert_equal 800, restored.height
  end
end
