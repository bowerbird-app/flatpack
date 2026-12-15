# frozen_string_literal: true

require "test_helper"

class PagesCardsSquareTileTest < ActionDispatch::IntegrationTest
  test "square tile demo pads a square photo and the title and note" do
    get "/demo/cards/media"

    assert_response :success
    assert_select "html[data-theme=rounded]"
    assert_select "#square-tile"
    assert_select "#square-tile-card"
    assert_includes response.body, "Harbour stool"
    assert_includes response.body, "Square photo. Room under the note."
    assert_includes response.body, "padding_top: 1"
    assert_includes response.body, "padding_bottom: 6"
    assert_includes response.body, 'data-fp-card-part="title"'
    assert_includes response.body, "padding_bottom: 1"
    assert_includes response.body, "pt-[var(--space-1)] px-[var(--card-padding-sm)] pb-[var(--space-1)]"
    assert_includes response.body, "pt-[var(--space-1)] px-[var(--card-padding-sm)] pb-[var(--space-6)]"
    assert_includes response.body, "FlatPack::Text::Component"
    assert_select "#square-tile-card p.fp-text" do |notes|
      assert_equal 1, notes.size
      classes = notes.first["class"].to_s
      assert_includes classes, "fp-text-pretty"
      assert_includes classes, "fp-type-body--sm"
    end
    assert_includes response.body, "overflow-hidden aspect-square"
    assert_includes response.body, 'alt="Harbour stool"'
  end

  test "cards media demo can drop the rounded theme" do
    get "/demo/cards/media?theme=default"

    assert_response :success
    assert_select "html:not([data-theme])"
    assert_select "#square-tile-card"
  end

  test "an unknown cards media theme stays rounded" do
    get "/demo/cards/media?theme=ocean"

    assert_response :success
    assert_select "html[data-theme=rounded]"
  end
end
