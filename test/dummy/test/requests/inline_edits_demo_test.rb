# frozen_string_literal: true

require "test_helper"

class InlineEditsDemoTest < ActionDispatch::IntegrationTest
  test "inline edit demo renders each flavour" do
    get "/demo/inline_edit"

    assert_response :success
    assert_includes response.body, 'data-controller="flat-pack--inline-edit"'
    assert_includes response.body, "Summer field kit"
    assert_includes response.body, "Ridge light"
    assert_includes response.body, "Meadow kit"
    assert_includes response.body, "--inline-edit-radius: var(--radius-full)"
    assert_includes response.body, "On a dark field"
    assert_includes response.body, "Coast path notes"
    assert_includes response.body, "A long weekend pack you can still carry up the ridge"
    assert_includes response.body, "Untitled kit"
    assert_includes response.body, "fp-inline-edit--cue-highlight"
    assert_includes response.body, "fp-inline-edit--cue-underline"
    assert_includes response.body, "Leave at dawn"
    assert_includes response.body, "Write as you walk"
    assert_includes response.body, "Notebook name"
    assert_includes response.body, "This save will fail"
    assert_includes response.body, "Night watch"
    assert_includes response.body, "Pack the ridge before the weather turns"
    assert_includes response.body, "fp-inline-edit--placement-top-right"
    assert_includes response.body, "fp-inline-edit--placement-bottom-left"
    assert_includes response.body, "fp-inline-edit--placement-top-left"
    assert_includes response.body, "fp-inline-edit--placement-bottom-right"
    assert_includes response.body, "flat-pack-richtext-bubble-menu"
    assert_includes response.body, "data-flat-pack-inline-edit-toolbar"
    assert_includes response.body, demo_inline_edit_fail_path
    refute_includes response.body, "flat-pack-content-editor-actions"
  end

  test "bench page shares one rich toolbar and keeps plain status marks" do
    get "/demo/inline_edit/bench"

    assert_response :success
    assert_equal 40, response.body.scan('data-flat-pack--inline-edit-name-value="bench[plain_').size
    assert_equal 20, response.body.scan('data-flat-pack--inline-edit-name-value="bench[rich_').size
    assert_includes response.body, "fp-inline-edit__status"
    assert_equal 1, response.body.scan("data-flat-pack-inline-edit-toolbar").size
    assert_equal 1, response.body.scan("flat-pack-richtext-bubble-menu").size
    assert_includes response.body, "title=\"Bold\""
    plain_at = response.body.index("id=\"plain-bench\"")
    rich_at = response.body.index("id=\"rich-bench\"")
    template_at = response.body.index("data-flat-pack-inline-edit-toolbar")
    assert_operator plain_at, :<, rich_at
    assert_operator rich_at, :<, template_at
  end

  test "turbo frame response carries its own toolbar template" do
    get "/demo/inline_edit/frame", headers: {"Turbo-Frame" => "inline-edit-bench"}

    assert_response :success
    assert_includes response.body, "turbo-frame"
    assert_equal 2, response.body.scan('data-flat-pack--inline-edit-name-value="bench[frame_').size
    assert_equal 1, response.body.scan("data-flat-pack-inline-edit-toolbar").size
    assert_equal 1, response.body.scan("flat-pack-richtext-bubble-menu").size
  end

  test "save endpoint returns a turbo stream" do
    patch "/demo/inline_edit",
      params: {kit: {title: "New kit"}},
      headers: {"Accept" => "text/vnd.turbo-stream.html"}

    assert_response :success
    assert_includes response.media_type, "turbo-stream"
    assert_includes response.body, "Saved: New kit"
  end

  test "fail endpoint is unprocessable" do
    patch "/demo/inline_edit/fail",
      params: {kit: {title: "Nope"}},
      headers: {"Accept" => "text/vnd.turbo-stream.html"}

    assert_response :unprocessable_entity
  end
end
