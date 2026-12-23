# frozen_string_literal: true

require "test_helper"

class IconsDemoTest < ActionDispatch::IntegrationTest
  test "the icons demo draws brand marks next to Heroicons" do
    get "/demo/icons"

    assert_response :success
    assert_includes response.body, "Brand marks"
    assert_includes response.body, FlatPack::BrandIcons.fetch("outline", "github")
    assert_includes response.body, FlatPack::BrandIcons.fetch("solid", "instagram")
    assert_includes response.body, FlatPack::Heroicons.fetch("outline", "heart")
    refute_includes response.body, FlatPack::Heroicons.fetch("outline", "code-bracket-square")
  end
end
