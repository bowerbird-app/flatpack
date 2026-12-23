# frozen_string_literal: true

require "test_helper"

class PageNavModalDemoTest < ActionDispatch::IntegrationTest
  test "packing list demo opens a navigable modal" do
    get "/demo/modals/page_nav"

    assert_response :success
    assert_select "#weekender-modal[data-controller='flat-pack--modal flat-pack--navigable']"
    assert_select "#open-weekender"
    assert_includes response.body, "Pack for the weekend"
    refute_includes response.body, "data-fp-screen-header-actions"
  end

  test "list screen registers share and pack in the header slot" do
    get "/demo/modals/page_nav/list"

    assert_response :success
    assert_select "turbo-frame#weekender-modal-screen"
    assert_select "[data-fp-screen][data-title='Weekender']"
    assert_select "[data-fp-screen-header-actions] .fp-button-group--outlined[data-fp-style=default]"
    assert_select "[data-fp-screen-header-actions] a[data-fp-style=ghost].fp-control-size-md", text: "Share"
    assert_select "[data-fp-screen-header-actions] a[data-fp-style=ghost].fp-control-size-md", text: "Pack"
    assert_select "[data-fp-screen-header-actions] .fp-control-size-sm", count: 0
    assert_includes response.body, "fp-button-group-menu"
    assert_includes response.body, 'data-fp-nav="push"'
    refute_includes response.body, "recordable"
  end

  test "day kit screen registers a different group" do
    get "/demo/modals/page_nav/kit"

    assert_response :success
    assert_select "[data-fp-screen][data-title='Day kit']"
    assert_select "[data-fp-screen-header-actions] a", text: "Stow"
    assert_select "[data-fp-screen-header-actions] a", text: "Add socks"
    refute_includes response.body, ">Share<"
  end

  test "packed screen opts in and renders no header group" do
    get "/demo/modals/page_nav/packed"

    assert_response :success
    assert_select "[data-fp-screen][data-title='All packed']"
    assert_includes response.body, "Nothing left in the header."
    refute_includes response.body, "data-fp-screen-header-actions"
    refute_includes response.body, "fp-button-group"
  end

  test "solid screen overrides the ghost outlined default" do
    get "/demo/modals/page_nav/solid"

    assert_response :success
    assert_select "[data-fp-screen][data-title='Filled buttons']"
    assert_select "[data-fp-screen-header-actions] a[data-fp-style=secondary]", text: "Share"
    assert_select "[data-fp-screen-header-actions] a[data-fp-style=primary]", text: "Pack"
    refute_includes response.body, "fp-button-group--outlined"
  end
end
