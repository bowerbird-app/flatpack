# frozen_string_literal: true

require "test_helper"

class IconsDemoTest < ActionDispatch::IntegrationTest
  test "the icons demo draws brand marks next to Heroicons" do
    get "/demo/icons"

    assert_response :success
    assert_includes response.body, "Brand marks"
    assert_includes response.body, FlatPack::BrandIcons.fetch("outline", "github")
    assert_includes response.body, FlatPack::BrandIcons.fetch("solid", "instagram")
    assert_includes response.body, "Color brand icons"
    assert_includes response.body, "#0866FF"
    assert_includes response.body, "#E60023"
    instagram_ids = response.body.scan(/id="(fp-instagram-[^"]+)"/).flatten
    assert_operator instagram_ids.uniq.size, :>=, 2
    assert_includes response.body, FlatPack::Heroicons.fetch("outline", "heart")
    refute_includes response.body, FlatPack::Heroicons.fetch("outline", "code-bracket-square")
  end

  test "the icons demo draws the custom aspect frames" do
    get "/demo/icons"

    assert_response :success
    assert_includes response.body, "Aspect frames"
    assert_includes response.body, FlatPack::CustomIcons.fetch("outline", "aspect-tall")
    assert_includes response.body, FlatPack::CustomIcons.fetch("solid", "aspect-square")
    assert_includes response.body, FlatPack::CustomIcons.fetch("mini", "aspect-portrait")
    assert_includes response.body, FlatPack::CustomIcons.fetch("micro", "aspect-landscape")
  end
end
