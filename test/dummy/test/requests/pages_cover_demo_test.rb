# frozen_string_literal: true

require "test_helper"

class PagesCoverDemoTest < ActionDispatch::IntegrationTest
  test "cover demo shows a page banner and a card banner" do
    get "/demo/cover"

    assert_response :success
    assert_includes response.body, "Across the page"
    assert_includes response.body, "No photo"
    assert_includes response.body, "On a card"
    assert_includes response.body, "fp-cover__image"
    assert_includes response.body, 'alt="A subscription box on a linen cloth"'
    assert_includes response.body, "fp-cover--align-start"
    assert_includes response.body, "fp-cover--align-end"
    refute_includes response.body, "padding_top: 1"
    assert_includes response.body, "fp-card--body-center"
    assert_includes response.body, "body_align: :center"
    assert_select "#cover-standalone-fallback .fp-cover__banner"
    assert_select "#cover-standalone-fallback .fp-cover__image", count: 0
    assert_select "#cover-card-photo .fp-card > .fp-cover .fp-cover__ring"
    assert_select "#cover-card-photo .fp-card > .flex-1 .fp-cover", count: 0
    assert_select "#cover-card-fallback .fp-cover__image", count: 0
    assert_includes response.body, 'href="/demo/cover"'
  end
end
