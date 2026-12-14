# frozen_string_literal: true

require "test_helper"

class FieldHeightDemoTest < ActionDispatch::IntegrationTest
  test "single-line fields render beside a medium button" do
    get "/demo/forms/field_height"

    assert_response :success
    assert_includes response.body, "Same height"
    %w[email name role password search phone url number date time datetime icon].each do |id|
      assert_includes response.body, %(data-pair="#{id}-standard")
      assert_includes response.body, %(data-pair="#{id}-pill")
    end
    assert_includes response.body, %(data-pair="city-standard")
    assert_includes response.body, %(data-pair="notes-standard")
    refute_includes response.body, %(data-pair="notes-pill")
    refute_includes response.body, %(data-pair="city-pill")
    assert_includes response.body, "py-[var(--form-control-padding-y)]"
    assert_includes response.body, "py-[var(--button-padding-y-md)]"
    assert_includes response.body, "py-[var(--form-control-padding-y-sm)]"
    assert_includes response.body, "py-[var(--button-padding-y-sm)]"
    assert_includes response.body, "py-[var(--form-control-padding-y-lg)]"
    assert_includes response.body, "py-[var(--button-padding-y-lg)]"
    assert_includes response.body, "fp-type-size-sm"
    assert_includes response.body, "fp-type-size-lg"
    assert_includes response.body, "rounded-[var(--form-control-round-radius)]"
    assert_includes response.body, "rounded-[var(--button-round-border-radius)]"
    assert_includes response.body, "fp-type-control"
    %i[sm md lg].each do |size|
      assert_includes response.body, %(data-pair="email-#{size}-standard")
      assert_includes response.body, %(data-pair="email-#{size}-pill")
    end
    assert_includes response.body, %(data-pair="hero-email")
    assert_includes response.body, %(data-pair="password-lg")
    assert_includes response.body, %(data-pair="select-lg")
  end
end
