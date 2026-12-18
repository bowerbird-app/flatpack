# frozen_string_literal: true

require "test_helper"

class PhoneInputTest < ActionDispatch::SystemTestCase
  parallelize(workers: 1)
  Capybara.default_max_wait_time = 5

  driven_by :selenium, using: :headless_chrome, screen_size: [1280, 900] do |options|
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--disable-gpu")
  end

  test "search filters by name, code, and dial code, and the keyboard selects a country" do
    visit "/demo/forms/phone_input"
    open_countries

    fill_in "studio-phone_country_search", with: "Australia"
    assert_selector "[role='option']", text: "Australia"
    assert_no_selector "[role='option']", text: "Bahamas"

    fill_in "studio-phone_country_search", with: "gb"
    assert_selector "[role='option']", text: "United Kingdom"
    assert_no_selector "[role='option']", text: "Australia"

    fill_in "studio-phone_country_search", with: "+64"
    assert_selector "[role='option']", text: "New Zealand"

    find("#studio-phone_country_search").send_keys(:escape)
    assert_no_selector "#studio-phone_country_search"
    assert_equal "studio-phone_country_trigger", page.evaluate_script("document.activeElement.id")

    find("#studio-phone_country_trigger").send_keys(:arrow_down)
    find("#studio-phone_country_search").send_keys(:arrow_down, :enter)
    assert_equal "GB", find("#studio-phone_country", visible: :all).value
    assert_selector "#studio-phone_country_trigger", text: "GB +44"
  end

  test "pasting an international number selects the country and both fields submit" do
    visit "/demo/forms/phone_input"
    assert_equal "US", find("#studio-phone_country", visible: :all).value

    page.execute_script(<<~JS)
      const input = document.getElementById("studio-phone")
      input.focus()
      input.value = "0412 345 678"
      input.dispatchEvent(new InputEvent("input", { bubbles: true, inputType: "insertText" }))
    JS
    assert_equal "US", find("#studio-phone_country", visible: :all).value

    page.execute_script(<<~JS)
      const input = document.getElementById("studio-phone")
      input.focus()
      input.value = "+61 412 345 678"
      input.dispatchEvent(new InputEvent("input", { bubbles: true, inputType: "insertFromPaste", data: "+61 412 345 678" }))
    JS

    assert_equal "412 345 678", find("#studio-phone").value
    assert_equal "AU", find("#studio-phone_country", visible: :all).value
    assert_selector "#studio-phone_country_trigger", text: "AU +61"

    click_button "Save number"
    assert_selector "#phone-submission", text: "AU 412 345 678"
  end

  private

  def open_countries
    find("#studio-phone_country_trigger").click
    assert_selector "#studio-phone_country_search"
  end
end
