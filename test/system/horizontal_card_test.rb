# frozen_string_literal: true

require "test_helper"

class HorizontalCardTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "horizontal cards split beside the copy on a desktop grid" do
    visit "/demo/cards"
    assert_selector "#horizontal-split .fp-card--featured", text: "Harbour stool"
    assert_selector "#horizontal-split .fp-card--horizontal", count: 2

    layout = card_layout("#horizontal-split .fp-card--horizontal")
    assert_operator layout.fetch("cardWidth"), :>=, 384
    assert_operator layout.fetch("mediaRight"), :<=, layout.fetch("copyLeft") + 1
    assert_operator layout.fetch("mediaTop"), :<=, layout.fetch("copyTop") + 8
    refute_equal "var(--text-4xl)", layout.fetch("titleSizeToken")
  end

  test "horizontal cards stack on a narrow phone" do
    page.driver.browser.manage.window.resize_to(375, 900)
    visit "/demo/cards"
    assert_selector "#horizontal-split .fp-card--horizontal", count: 2

    layout = card_layout("#horizontal-split .fp-card--horizontal")
    assert_operator layout.fetch("cardWidth"), :<, 384
    assert_operator layout.fetch("mediaBottom"), :<=, layout.fetch("copyTop") + 1
    assert_operator layout.fetch("headerTop"), :>=, layout.fetch("mediaTop") - 1
    assert_operator layout.fetch("headerBottom"), :<=, layout.fetch("mediaBottom") + 1
  end

  private

  def card_layout(selector)
    page.evaluate_script(<<~JS)
      (() => {
        const card = document.querySelector(#{selector.to_json})
        const media = card.querySelector(".fp-card__horizontal-media")
        const copy = card.querySelector(".fp-card__horizontal-copy")
        const title = card.querySelector(".fp-card__title")
        const header = card.querySelector("[data-fp-card-part='header']")
        const cardBox = card.getBoundingClientRect()
        const mediaBox = media.getBoundingClientRect()
        const copyBox = copy.getBoundingClientRect()
        const headerBox = header.getBoundingClientRect()
        return {
          cardWidth: cardBox.width,
          mediaRight: mediaBox.right,
          mediaTop: mediaBox.top,
          mediaBottom: mediaBox.bottom,
          copyLeft: copyBox.left,
          copyTop: copyBox.top,
          headerTop: headerBox.top,
          headerBottom: headerBox.bottom,
          titleSizeToken: getComputedStyle(title).getPropertyValue("--card-title-size").trim()
        }
      })()
    JS
  end
end
