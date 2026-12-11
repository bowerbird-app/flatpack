# frozen_string_literal: true

require "test_helper"

module FlatPack
  class ReturnToMiddlewareTest < ActiveSupport::TestCase
    test "a same-origin redirect gains the safe return_to" do
      status, headers = invoke(302, "/next", {"return_to" => "/home"})

      assert_equal 302, status
      assert_equal "/next?return_to=%2Fhome", headers["Location"]
    end

    test "an existing query is kept" do
      _status, headers = invoke(303, "/next?x=1", {"return_to" => "/home"})

      assert_equal "/next?x=1&return_to=%2Fhome", headers["Location"]
    end

    test "a same-host absolute redirect gains the parameter" do
      _status, headers = invoke(302, "http://www.example.com/next", {"return_to" => "/home"})

      assert_equal "http://www.example.com/next?return_to=%2Fhome", headers["Location"]
    end

    test "the anchor path is left alone, including its query and fragment" do
      _status, headers = invoke(302, "/home?tab=1#panel", {"return_to" => "/home"})

      assert_equal "/home?tab=1#panel", headers["Location"]
    end

    test "a trailing slash still counts as the anchor" do
      _status, headers = invoke(302, "/home/", {"return_to" => "http://www.example.com/home?x=1#y"})

      assert_equal "/home/", headers["Location"]
    end

    test "an explicit return_to on the redirect is left alone" do
      _status, headers = invoke(302, "/next?return_to=%2Fother", {"return_to" => "/home"})

      assert_equal "/next?return_to=%2Fother", headers["Location"]
    end

    test "an external redirect is left alone" do
      _status, headers = invoke(302, "https://evil.com/next", {"return_to" => "/home"})

      assert_equal "https://evil.com/next", headers["Location"]
    end

    test "a different port is left alone" do
      _status, headers = invoke(302, "http://www.example.com:3000/next", {"return_to" => "/home"})

      assert_equal "http://www.example.com:3000/next", headers["Location"]
    end

    test "a protocol-relative redirect is left alone" do
      _status, headers = invoke(302, "//evil.com/next", {"return_to" => "/home"})

      assert_equal "//evil.com/next", headers["Location"]
    end

    test "unsafe return_to values are not copied onto the redirect" do
      ["//evil.com", "https://evil.com", "javascript:alert(1)", "/\\evil.com", "", "toasts"].each do |value|
        _status, headers = invoke(302, "/next", {"return_to" => value})

        assert_equal "/next", headers["Location"], value.inspect
        refute_includes headers["Location"], "evil.com"
      end
    end

    test "a post body return_to is copied" do
      _status, headers = invoke(302, "/next", {"return_to" => "/home"}, method: "POST")

      assert_equal "/next?return_to=%2Fhome", headers["Location"]
    end

    test "a successful response and a 304 are left alone" do
      [200, 304].each do |status|
        returned, headers = invoke(status, "/next", {"return_to" => "/home"})

        assert_equal status, returned
        assert_equal "/next", headers["Location"]
      end
    end

    test "a redirect with no return_to is left alone" do
      _status, headers = invoke(302, "/next", {})

      assert_equal "/next", headers["Location"]
    end

    test "a controller that deletes return_to is not overridden by the raw query" do
      _status, headers = invoke(302, "/next", {"return_to" => "/home"}, controller_return_to: nil)

      assert_equal "/next", headers["Location"]
    end

    test "a controller that rewrites return_to wins over the raw query" do
      _status, headers = invoke(
        302,
        "/next",
        {"return_to" => "/home"},
        controller_return_to: "/studio"
      )

      assert_equal "/next?return_to=%2Fstudio", headers["Location"]
    end

    test "a raw return_to is ignored when the request has no controller" do
      app = lambda do |_env|
        [302, {"Content-Type" => "text/html", "Location" => "/next"}, ["ok"]]
      end
      env = Rack::MockRequest.env_for(
        "http://www.example.com/start",
        params: {"return_to" => "/home"}
      )
      _status, headers, _body = FlatPack::ReturnTo::Middleware.new(app).call(env)

      assert_equal "/next", headers["Location"]
    end

    private

    def invoke(status, location, params, method: "GET", controller_return_to: :from_request)
      published = controller_return_to
      published = params["return_to"] if published == :from_request
      app = lambda do |env|
        request = ActionDispatch::Request.new(env)
        request.controller_instance = ControllerDouble.new(published)
        [status, {"Content-Type" => "text/html", "Location" => location}, ["ok"]]
      end
      env = Rack::MockRequest.env_for("http://www.example.com/start", method: method, params: params)
      FlatPack::ReturnTo::Middleware.new(app).call(env)
    end

    class ControllerDouble
      def initialize(return_to)
        @return_to = return_to
      end

      def params
        {return_to: @return_to}
      end
    end
  end
end
