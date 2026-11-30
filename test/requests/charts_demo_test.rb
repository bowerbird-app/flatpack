# frozen_string_literal: true

require "test_helper"

class ChartsDemoTest < ActionDispatch::IntegrationTest
  test "charts overview page renders integer ticks example" do
    get "/demo/charts"

    assert_response :success
    assert_includes response.body, "Integer ticks"
    assert_includes response.body, "Jobs per day"
    assert_includes response.body, "data-flat-pack--chart-integer-ticks-value=\"true\""
    assert_includes response.body, "integer_ticks: true"
    assert_includes response.body, "Compact ticks"
    assert_includes response.body, "Plays"
    assert_includes response.body, "data-flat-pack--chart-compact-ticks-value=\"true\""
    assert_includes response.body, "compact_ticks: true"
    assert_includes response.body, "Daily labels"
    assert_includes response.body, "Daily plays"
    assert_includes response.body, "data-flat-pack--chart-max-category-labels-value=\"8\""
    assert_includes response.body, "max_category_labels: 8"
    assert_includes response.body, "Oct 2"
    assert_includes response.body, "Nov 30"
  end
end
