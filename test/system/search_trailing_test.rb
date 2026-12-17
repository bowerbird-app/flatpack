# frozen_string_literal: true

require "test_helper"

class SearchTrailingTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "the scope menu filters local results and stays clear of the X" do
    visit "/demo/search#scope"

    within "div#scope-search" do
      assert_clear_sits_before_the_slot
      fill_in "q", with: "o"
      assert_selector "[data-flat-pack--search-target='results'] a", text: "Modal"
      find("select[name='scope']").select("Controls")
      assert_no_selector "[data-flat-pack--search-target='results'] a", text: "Modal"
      assert_selector "[data-flat-pack--search-target='results'] a", text: "Buttons"
      assert_selector "[data-flat-pack--search-target='results'] a", text: "Forms"
    end

    %w[scope-sm scope-lg scope-round scope-open].each do |element_id|
      within "div##{element_id}" do
        assert_clear_sits_before_the_slot
      end
    end
  end

  test "a collapsed trailing search stays square, then opens around the menu" do
    visit "/demo/search#scope"

    within "div#scope-collapsed" do
      toggle = find("button.fp-search__toggle")
      assert_in_delta toggle.rect.width, toggle.rect.height, 2
      assert_selector "select[name='scope']", visible: :hidden
      toggle.click
      assert_selector "select[name='scope']", visible: :visible
    end
  end

  test "the filter count opens a modal and stays clear of the X" do
    visit "/demo/search#filters"

    within "div#filter-search" do
      assert_text "2"
      assert_clear_sits_before_the_slot(".fp-search__trailing button")
      find("button", text: "Filters").click
    end

    assert_text "In stock"
    assert_text "On sale"
  end

  private

  def assert_clear_sits_before_the_slot(slot = "select[name='scope']")
    clear = find("button[aria-label='Clear search']")
    trailing = find(slot)
    assert clear.rect.x + clear.rect.width <= trailing.rect.x + 1
  end
end
