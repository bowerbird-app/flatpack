# frozen_string_literal: true

require "test_helper"

class CardOverlayDemoTest < ActionDispatch::IntegrationTest
  test "cards demo shows an overlay portrait and the scrim examples" do
    get "/demo/cards"

    assert_response :success
    assert_select "#card-overlay"
    assert_includes response.body, "Leave the lid open"
    assert_includes response.body, "See the build"
    assert_includes response.body, "Warm stone"
    assert_includes response.body, "Walk the field"
    assert_includes response.body, "After dusk"
    assert_includes response.body, 'data-fp-card-variant="overlay"'
    assert_includes response.body, 'data-fp-card-scrim="edges"'
    assert_includes response.body, 'data-fp-card-scrim="top"'
    assert_includes response.body, 'data-fp-card-scrim="bottom"'
    assert_includes response.body, 'data-fp-card-scrim="none"'
    assert_includes response.body, "--fp-card-aspect: 2 / 3"
    assert_includes response.body, "fp-on-media"
    assert_includes response.body, 'aria-label="See the build"'
  end
end
