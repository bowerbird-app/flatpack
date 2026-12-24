# frozen_string_literal: true

require "test_helper"

class ModalHeaderNavDemoTest < ActionDispatch::IntegrationTest
  test "share folder demo draws copy and invite in the dialog header" do
    get "/demo/modals/header_nav"

    assert_response :success
    assert_select "#folder-modal[data-controller='flat-pack--modal']"
    assert_select "#open-folder"
    assert_select "#folder-modal .fp-modal--split"
    assert_select "#folder-modal .fp-modal__header-actions .fp-button-group--outlined"
    assert_select "#folder-modal .fp-modal__header-actions button.fp-copy-button", text: "Copy link"
    assert_select "#folder-modal .fp-modal__header-actions a[data-fp-style=ghost]", text: "Invite"
    assert_select "#folder-modal .fp-modal__header-actions .fp-button-group-menu__panel button.fp-menu-row.fp-copy-button", text: "Copy link"
    refute_select "#folder-modal .fp-button-group-menu__panel #copy-folder-link"
    refute_includes response.body, "recordable"
  end
end
