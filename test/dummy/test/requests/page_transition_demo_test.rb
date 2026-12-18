# frozen_string_literal: true

require "test_helper"

class PageTransitionDemoTest < ActionDispatch::IntegrationTest
  test "page shell opts into the clear transition" do
    get "/demo/page_transition"

    assert_response :success
    assert_includes response.body, "flat-pack--page-transition"
    assert_includes response.body, "Harbour"
    refute_includes response.body, "flat-pack--sidebar-layout"
  end

  test "sidebar shell keeps both controllers" do
    get "/demo/page_transition", params: {shell: "sidebar"}

    assert_response :success
    assert_includes response.body, "flat-pack--sidebar-layout flat-pack--page-transition"
    assert_includes response.body, "Rail"
  end
end
