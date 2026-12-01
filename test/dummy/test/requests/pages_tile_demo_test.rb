# frozen_string_literal: true

require "test_helper"

class PagesTileDemoTest < ActionDispatch::IntegrationTest
  test "tile demo renders a grid of pictures, icons, a check, and a folder" do
    get demo_tile_path

    assert_response :success
    assert_select "#tile-grid.grid"
    assert_select "label.fp-tile img[alt=''][src='/masonry/harbour.svg']"
    assert_select "img[src='/images/hero-stool.jpg']"
    assert_select "input#tile-harbour[type=checkbox][name='import_ids[]'][checked]"
    assert_select "input#tile-cliff[type=checkbox][name='import_ids[]']"
    assert_select "input#tile-cliff[checked]", count: 0
    assert_select "label.fp-tile .fp-tile__caption", text: "Notes.pdf"
    assert_select "label.fp-tile .fp-tile__icon svg"
    assert_select "a#tile-trips.fp-tile[href='/demo/tile']", text: "Trips"
    assert_select "a.fp-tile input", count: 0
    assert_includes response.body, "Pick a photo. Open a folder."
  end

  test "theme query renders the grid in the default and rounded themes" do
    get demo_tile_path(theme: "default")

    assert_response :success
    assert_select "html:not([data-theme])"
    assert_select "#tile-grid input[checked]"

    get demo_tile_path(theme: "rounded")

    assert_response :success
    assert_select "html[data-theme=rounded]"
    assert_select "a#tile-trips"
  end
end
