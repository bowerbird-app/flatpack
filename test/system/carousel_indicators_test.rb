# frozen_string_literal: true

require "test_helper"

class CarouselIndicatorsTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "below indicators sit under the slide and still navigate" do
    visit "/demo/carousel"

    assert_selector "#carousel-indicators-below [data-flat-pack--carousel-target='counter']", text: "1 / 4", visible: :all
    root = find("#carousel-indicators-below")
    viewport = root.find("[data-flat-pack--carousel-target='viewport']")
    assert_not viewport.has_css?("button[data-flat-pack--carousel-target='indicator']", visible: :all)

    below = page.evaluate_script(<<~JS)
      (() => {
        const root = document.getElementById("carousel-indicators-below")
        const viewport = root.querySelector("[data-flat-pack--carousel-target='viewport']")
        const dot = root.querySelector("[data-flat-pack--carousel-target='indicator']")
        const viewportBox = viewport.getBoundingClientRect()
        const dotBox = dot.getBoundingClientRect()
        return dotBox.top >= viewportBox.bottom - 1
      })()
    JS
    assert below

    dots = root.all("button[data-flat-pack--carousel-target='indicator']", visible: :all)
    assert_equal "true", dots[0]["aria-current"]
    dots[1].click

    dots = root.all("button[data-flat-pack--carousel-target='indicator']", visible: :all)
    assert_equal "false", dots[0]["aria-current"]
    assert_equal "true", dots[1]["aria-current"]
    slides = root.all("[data-flat-pack--carousel-target='slide']", visible: :all)
    assert_equal "true", slides[0]["aria-hidden"]
    assert_equal "false", slides[1]["aria-hidden"]

    root.find("button[data-action='click->flat-pack--carousel#next']").click
    dots = root.all("button[data-flat-pack--carousel-target='indicator']", visible: :all)
    assert_equal "true", dots[2]["aria-current"]
  end
end
