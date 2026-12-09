# frozen_string_literal: true

require "test_helper"

class SelectMenuTest < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "a searchable multiselect inside an accordion opens in the top layer and keeps every pick" do
    open_session_credits
    lead = session_field("Lead")
    lead.find("button").click

    menu = lead.find("[data-flat-pack--select-target='dropdown']")
    assert_equal "manual", menu["popover"]
    assert menu_open?(menu)

    %w[Vocals Guitar Violin].each do |label|
      menu.find("[role='option']", text: label).click
    end

    assert menu_open?(menu)
    assert_equal "true", lead.find("button")["aria-expanded"]
    assert_equal %w[vocals guitar violin], hidden_values(lead)
    assert option_is_topmost("violin"), "violin option is covered or clipped"

    page.execute_script(<<~JS)
      document.querySelector("h1").dispatchEvent(new MouseEvent("click", { bubbles: true, cancelable: true }))
    JS

    assert_equal "false", lead.find("button")["aria-expanded"]
    assert lead.has_css?("[data-flat-pack--select-target='dropdown'].hidden", visible: :all, wait: 2)
    assert_not menu_open?(menu)
  end

  test "the menu flips above the field when the field sits near the bottom" do
    open_session_credits
    bass = session_field("Bass")
    page.execute_script(<<~JS, bass.native)
      const rect = arguments[0].getBoundingClientRect()
      window.scrollBy(0, rect.bottom - window.innerHeight + 24)
    JS
    bass.find("button").click

    tops = page.evaluate_script(<<~JS)
      (() => {
        const field = [...document.querySelectorAll("#session-credits-content .flat-pack-select-wrapper")]
          .find((node) => node.querySelector("label")?.textContent === "Bass")
        const menu = field.querySelector("[data-flat-pack--select-target='dropdown']")
        const trigger = field.querySelector("button")
        return {
          menu: menu.getBoundingClientRect().top,
          trigger: trigger.getBoundingClientRect().top,
          open: menu.matches(":popover-open")
        }
      })()
    JS

    assert tops["open"]
    assert_operator tops["menu"], :<, tops["trigger"]
  end

  private

  def open_session_credits
    visit "/demo/forms/select"
    assert_selector "#session-credits-content[style*='max-height']", visible: :all
    header = find("[aria-controls='session-credits-content']")
    header.click if header["aria-expanded"] == "false"
    assert_selector "#session-credits-content .flat-pack-select-trigger"
  end

  def session_field(label)
    find("#session-credits-content .flat-pack-select-wrapper", text: label)
  end

  def hidden_values(field)
    field.all("input[type='hidden']", visible: :all).map(&:value).reject(&:empty?)
  end

  def menu_open?(menu)
    page.evaluate_script("arguments[0].matches(':popover-open')", menu.native)
  end

  def option_is_topmost(value)
    page.evaluate_script(<<~JS, value)
      (() => {
        const menu = document.querySelector("#session-credits-content [data-flat-pack--select-target='dropdown']")
        const option = menu.querySelector(`[data-value='${arguments[0]}']`)
        const box = option.getBoundingClientRect()
        const target = document.elementFromPoint(box.x + 12, box.y + (box.height / 2))
        return menu.contains(target)
      })()
    JS
  end
end
