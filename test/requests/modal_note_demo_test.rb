# frozen_string_literal: true

require "test_helper"

class ModalNoteDemoTest < ActionDispatch::IntegrationTest
  test "the save demo is a navigable modal on a page without a toast region" do
    get demo_modal_note_path

    assert_response :success
    assert_select "#note-modal[data-controller='flat-pack--modal flat-pack--navigable']"
    assert_select "#note-status", text: "Not saved"
    assert_select "#write-note"
    assert_select ".fp-toast-region", count: 0
  end

  test "the screen is a form inside the modal frame" do
    get demo_modal_note_edit_path

    assert_response :success
    assert_select "turbo-frame#note-modal-screen"
    assert_select "form[action='#{demo_modal_note_path}']"
    assert_select "input[name='note[title]']"
    assert_includes response.body, 'data-fp-nav="push"'
    refute_includes response.body, 'data-fp-nav="close"'
  end

  test "a blank title renders the screen with an error" do
    patch demo_modal_note_path, params: {note: {title: "  "}, screen: "edit"}

    assert_response :unprocessable_entity
    assert_equal "text/html", response.media_type
    assert_select "turbo-frame#note-modal-screen"
    assert_includes response.body, "Add a title."
    refute_includes response.body, "flat_pack_modal_close"
  end

  test "a saved title closes the modal, toasts, and replaces the badge" do
    patch demo_modal_note_path, params: {note: {title: "Evening plans"}, screen: "detail"}

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, 'action="flat_pack_modal_close"'
    assert_includes response.body, 'target="note-modal"'
    assert_includes response.body, "Note saved"
    assert_includes response.body, 'action="replace"'
    assert_includes response.body, 'target="note-status"'
    assert_includes response.body, "Saved"
  end

  test "a broken screen is a server error" do
    get demo_modal_note_broken_path

    assert_response :internal_server_error
  end
end
