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

  test "default loader stays off until the query opts in" do
    get "/demo/page_transition"

    assert_response :success
    refute_includes response.body, "fp-page-transition-loader"
  end

  test "kit loader renders on both shells" do
    get "/demo/page_transition", params: {loader: "default"}
    assert_response :success
    assert_includes response.body, "fp-page-transition-loader"
    assert_includes response.body, "fp-spinner"

    get "/demo/page_transition", params: {shell: "sidebar", loader: "default"}
    assert_response :success
    assert_includes response.body, "fp-page-transition-loader"
  end

  test "host loader uses the custom mark" do
    get "/demo/page_transition", params: {loader: "custom"}

    assert_response :success
    assert_includes response.body, "host-loader"
    assert_includes response.body, "Harbour wait"
  end
end
