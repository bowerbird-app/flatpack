# frozen_string_literal: true

require "test_helper"

class SearchModalDemoTest < ActionDispatch::IntegrationTest
  test "search demo renders live and form modal examples" do
    get "/demo/search"

    assert_response :success
    assert_select "#modal-live-search.fp-search--modal button.fp-search__toggle[data-modal-id='modal-live-search-dialog']"
    assert_select "#modal-live-search-dialog input[data-fp-modal-initial-focus]"
    assert_select "#modal-live-search-dialog [data-flat-pack--search-target='dropdown'].relative"
    assert_select "#modal-form-search-form" do
      assert_select "#modal-form-search.fp-search--modal"
      assert_select "#modal-form-search-dialog input[name='modal_q']"
    end
  end

  test "modal form search reloads with the query" do
    get "/demo/search", params: {modal_q: "lamps"}

    assert_response :success
    assert_select "input[name='modal_q'][value='lamps']"
    assert_includes response.body, "Showing matches for lamps."
  end
end
