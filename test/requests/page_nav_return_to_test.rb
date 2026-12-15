# frozen_string_literal: true

require "test_helper"

class PageNavReturnToTest < ActionDispatch::IntegrationTest
  REJECTED_RETURN_TO = [
    "//evil.com",
    "https://evil.com",
    "javascript:alert(1)",
    "/\\evil.com",
    "/\\\\evil.com",
    "https://evil.com%2F.example.com",
    "https%3A%2F%2Fevil.com",
    ""
  ].freeze
  TURBO_HTML = "text/vnd.turbo-stream.html, text/html, application/xhtml+xml"

  setup do
    host! "www.example.com"
  end

  test "page nav demo shows a hidden back control and a back link" do
    get "/demo/page_nav"

    assert_response :success
    assert_includes response.body, "Custom order"
    assert_includes response.body, "The back icon is a link."
    refute_includes response.body, "show_back:"
    refute_includes response.body, "right_slot"
    refute_includes response.body, "anchor_url"
  end

  test "the carry screen keeps its own anchor and does not bake return_to into the next link" do
    get demo_page_nav_carry_path, params: {return_to: "/demo/forms"}

    assert_response :success
    assert_select "div.mb-4 > nav.flat-pack-page-nav a[href='/demo/page_nav/carry']"
    assert_select "nav.flat-pack-page-nav a[href='/demo/forms']", count: 0
    assert_select "a[href='/demo/page_nav/carry/next']"
    assert_select "a[href*='return_to']", count: 0
    assert_select "nav[data-controller~='flat-pack--return-to'][data-flat-pack--return-to-anchor-value='/demo/page_nav/carry']"
    assert_select "nav[data-controller~='flat-pack--page-nav'][data-flat-pack--page-nav-fallback-url-value='/demo/page_nav/carry']"
    assert_includes response.body, "Come back here"
  end

  test "no page nav call and no return_to renders nothing" do
    get demo_page_nav_carry_next_path

    assert_response :success
    assert_select "nav.flat-pack-page-nav", count: 0
    assert_select "input[name=return_to]", count: 0
    assert_includes response.body, "Keep going"
  end

  test "an omitted anchor uses a valid relative return_to" do
    get demo_page_nav_carry_next_path, params: {return_to: "/demo/page_nav/carry"}

    assert_response :success
    assert_select "nav.flat-pack-page-nav a[href='/demo/page_nav/carry']"
    assert_select "nav[data-flat-pack--return-to-anchor-value='/demo/page_nav/carry']"
    assert_select "nav[data-flat-pack--page-nav-fallback-url-value='/demo/page_nav/carry']"
    assert_select "form[action='/demo/page_nav/carry/save']" do
      assert_select "input[name=return_to]", count: 0
      assert_select "button[type=submit]", text: "Save and continue"
    end
  end

  test "turning off close from return_to keeps back and omits the close link" do
    previous = FlatPack.configuration.page_nav_close_from_return_to
    FlatPack.configuration.page_nav_close_from_return_to = false

    get demo_page_nav_carry_next_path, params: {return_to: "/demo/page_nav/carry"}

    assert_response :success
    assert_select "nav.flat-pack-page-nav a[href='/demo/page_nav/carry']", count: 0
    assert_select "[data-controller~='flat-pack--return-to']", count: 0
    assert_select "button[data-action='click->flat-pack--page-nav#back']"
    assert_select "nav[data-flat-pack--page-nav-fallback-url-value='/demo/page_nav/carry']"
    assert_select "form[action='/demo/page_nav/carry/save']" do
      assert_select "input[name=return_to]", count: 0
    end
  ensure
    FlatPack.configuration.page_nav_close_from_return_to = previous
  end

  test "an omitted anchor uses a same-host absolute return_to" do
    url = "http://www.example.com/demo/page_nav/carry"

    get demo_page_nav_carry_next_path, params: {return_to: url}

    assert_response :success
    assert_select "nav.flat-pack-page-nav a[href='#{url}']"
    assert_select "nav[data-flat-pack--return-to-anchor-value='#{url}']"
  end

  test "rejected return_to values do not become the anchor" do
    REJECTED_RETURN_TO.each do |value|
      get demo_page_nav_carry_next_path, params: {return_to: value}

      assert_response :success
      assert_select "nav.flat-pack-page-nav", count: 0
      assert_select "[data-controller~='flat-pack--return-to']", count: 0
      refute_match(/href=(["'])#{Regexp.escape(value)}\1/, response.body) if value.present?
    end
  end

  test "a turbo form post that renders created html keeps the close link" do
    post demo_page_nav_carry_code_path,
      params: {return_to: "/demo/page_nav/carry"},
      headers: {"Accept" => TURBO_HTML}

    assert_response :created
    assert_equal "text/html", response.media_type
    assert_includes response.body, "Your code is ready"
    assert_includes response.body, "fp-live-7f3a"
    assert_select "nav.flat-pack-page-nav a[href='/demo/page_nav/carry']"
    assert_select "nav[data-flat-pack--return-to-anchor-value='/demo/page_nav/carry']"
  end

  test "a turbo form post that re-renders unprocessable html keeps the close link" do
    post demo_page_nav_carry_code_check_path,
      params: {return_to: "/demo/page_nav/carry"},
      headers: {"Accept" => TURBO_HTML}

    assert_response :unprocessable_entity
    assert_equal "text/html", response.media_type
    assert_includes response.body, "Add a name"
    assert_select "nav.flat-pack-page-nav a[href='/demo/page_nav/carry']"
    assert_select "nav[data-flat-pack--return-to-anchor-value='/demo/page_nav/carry']"
  end

  test "post with a valid return_to redirects onward and keeps it" do
    post demo_page_nav_carry_save_path, params: {return_to: "/demo/page_nav/carry"}

    assert_redirected_to "/demo/page_nav/carry/done?return_to=%2Fdemo%2Fpage_nav%2Fcarry"
  end

  test "turning off close from return_to still carries return_to on redirect" do
    previous = FlatPack.configuration.page_nav_close_from_return_to
    FlatPack.configuration.page_nav_close_from_return_to = false

    post demo_page_nav_carry_save_path, params: {return_to: "/demo/page_nav/carry"}

    assert_redirected_to "/demo/page_nav/carry/done?return_to=%2Fdemo%2Fpage_nav%2Fcarry"
  ensure
    FlatPack.configuration.page_nav_close_from_return_to = previous
  end

  test "a controller that leaves return_to alone keeps it on the redirect" do
    post demo_return_to_plain_path, params: {return_to: "/demo/page_nav/carry"}

    assert_redirected_to "/demo/page_nav/carry/done?return_to=%2Fdemo%2Fpage_nav%2Fcarry"
  end

  test "a before_action that deletes return_to keeps it off the redirect" do
    post demo_return_to_stripped_path, params: {return_to: "/demo/page_nav/carry"}

    assert_redirected_to "/demo/page_nav/carry/done"
    refute_includes response.location.to_s, "return_to"
  end

  test "a before_action that rewrites return_to is what the redirect carries" do
    post demo_return_to_rewritten_path, params: {return_to: "/demo/page_nav/carry"}

    assert_redirected_to "/demo/page_nav/carry/done?return_to=%2Fdemo%2Fforms"
  end

  test "post with a same-host absolute return_to keeps it on the redirect" do
    url = "http://www.example.com/demo/forms"

    post demo_page_nav_carry_save_path, params: {return_to: url}

    assert_redirected_to "/demo/page_nav/carry/done?return_to=#{CGI.escape(url)}"
  end

  test "post does not add return_to when the redirect target is the anchor" do
    post demo_page_nav_carry_save_path, params: {return_to: "/demo/page_nav/carry/done?tab=1#panel"}

    assert_redirected_to "/demo/page_nav/carry/done"
  end

  test "close redirects to the anchor without adding return_to again" do
    post demo_page_nav_carry_close_path, params: {return_to: "/demo/page_nav/carry?x=1#panel"}

    assert_redirected_to "/demo/page_nav/carry?x=1#panel"
  end

  test "post with a rejected return_to redirects onward without it" do
    REJECTED_RETURN_TO.each do |value|
      post demo_page_nav_carry_save_path, params: {return_to: value}

      assert_redirected_to "/demo/page_nav/carry/done"
      refute_includes response.location.to_s, "evil.com"
      refute_includes response.location.to_s, "javascript:"
    end
  end

  test "post with no return_to redirects onward" do
    post demo_page_nav_carry_save_path

    assert_redirected_to "/demo/page_nav/carry/done"
  end

  test "close with a rejected return_to uses the fallback" do
    post demo_page_nav_carry_close_path, params: {return_to: "https://evil.com"}

    assert_redirected_to "/demo/page_nav/carry"
    refute_includes response.location.to_s, "evil.com"
  end

  test "close with no return_to uses the fallback" do
    post demo_page_nav_carry_close_path

    assert_redirected_to "/demo/page_nav/carry"
  end

  test "redirect_to_return_to requires a fallback" do
    controller = PageNavFlowController.new

    assert_raises(ArgumentError) { controller.redirect_to_return_to(fallback: "") }
    assert_raises(ArgumentError) { controller.redirect_to_return_to(fallback: nil) }
  end
end
