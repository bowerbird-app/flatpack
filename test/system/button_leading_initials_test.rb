# frozen_string_literal: true

require "test_helper"

class ButtonLeadingInitialsTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "two-letter initials stay inside the leading avatar at every button size" do
    visit "/demo/buttons#leading-sizes"

    overflows = page.evaluate_script(<<~JS)
      [...document.querySelectorAll("#leading-sizes button")].map((button) => {
        const avatar = button.querySelector(".fp-button__leading > :first-child")
        const letters = avatar.querySelector("span")
        const range = document.createRange()
        range.selectNodeContents(letters)
        const rect = range.getBoundingClientRect()
        const box = avatar.getBoundingClientRect()
        const cx = box.left + box.width / 2
        const cy = box.top + box.height / 2
        const radius = box.width / 2
        const points = [
          [rect.left, rect.top],
          [rect.right, rect.top],
          [rect.left, rect.bottom],
          [rect.right, rect.bottom]
        ]
        const overflow = Math.max(...points.map(([x, y]) => {
          return Math.hypot(x - cx, y - cy) - radius
        }))
        return { id: button.id, initials: letters.textContent, overflow }
      })
    JS

    assert_equal 12, overflows.length
    overflows.each do |row|
      assert row.fetch("overflow") <= 0, "#{row["id"]} #{row["initials"]} overflows the circle by #{row["overflow"]}px"
    end
  end
end
