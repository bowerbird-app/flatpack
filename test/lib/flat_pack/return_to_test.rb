# frozen_string_literal: true

require "test_helper"

module FlatPack
  class ReturnToTest < ActiveSupport::TestCase
    REJECTED = [
      "//evil.com",
      "https://evil.com/next",
      "javascript:alert(1)",
      "/\\evil.com",
      "/\\\\evil.com",
      "https://evil.com%2F.example.com",
      "https%3A%2F%2Fevil.com",
      "",
      "   ",
      "toasts"
    ].freeze

    test "a relative path and a same-host absolute url are kept" do
      request = request_for("/demo")

      assert_equal "/demo/page_nav", FlatPack::ReturnTo.safe_url(request, "/demo/page_nav")
      assert_equal "http://www.example.com/demo/forms", FlatPack::ReturnTo.safe_url(request, "http://www.example.com/demo/forms")
    end

    test "unsafe return_to values are dropped" do
      request = request_for("/demo")

      REJECTED.each do |value|
        assert_nil FlatPack::ReturnTo.safe_url(request, value), value.inspect
      end
      assert_nil FlatPack::ReturnTo.safe_url(request, nil)
      assert_nil FlatPack::ReturnTo.safe_url(request, ["/demo"])
    end

    test "origin_url reads the request param through the same check" do
      request = request_for("/demo", "return_to" => "/home")
      controller = Struct.new(:request, :params).new(request, {return_to: "/home"})

      assert_equal "/home", FlatPack::ReturnTo.origin_url(controller)
    end

    test "the anchor path ignores the query and the fragment" do
      assert FlatPack::ReturnTo.same_path?("/demo/page_nav/carry?x=1#panel", "/demo/page_nav/carry")
      assert FlatPack::ReturnTo.same_path?("http://www.example.com/demo/page_nav/carry/", "/demo/page_nav/carry")
      assert FlatPack::ReturnTo.same_path?("/", "http://www.example.com/")
      refute FlatPack::ReturnTo.same_path?("/demo/page_nav/carry", "/demo/page_nav/carry/next")
    end

    private

    def request_for(path, params = {})
      env = Rack::MockRequest.env_for("http://www.example.com#{path}", params: params)
      ActionDispatch::Request.new(env)
    end
  end
end
