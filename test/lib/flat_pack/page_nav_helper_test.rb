# frozen_string_literal: true

require "test_helper"

class PageNavHelperProbesController < ApplicationController
  def bare
    render inline: "A<%= flat_pack_page_nav %>B<%= flat_pack_page_nav_tag %>", layout: false
  end

  def replace
    render inline: <<~ERB, layout: false
      <% flat_pack_page_nav(back_href: "/first", anchor_href: "/first") %>
      <% flat_pack_page_nav(anchor_href: "/second") %>
      <%= flat_pack_page_nav_tag %>
    ERB
  end

  def unknown
    helpers.flat_pack_page_nav(not_a_real_argument: true)
    head :ok
  end

  def deprecated_back
    helpers.flat_pack_page_nav(back_label: "Back")
    head :ok
  end

  def deprecated_anchor
    helpers.flat_pack_page_nav(anchor_label: "Close")
    head :ok
  end

  def explicit_anchor
    helpers.flat_pack_page_nav(anchor_href: "/demo/page_nav")
    render inline: "<%= flat_pack_page_nav_tag %>", layout: false
  end

  def carried
    render inline: "<%= flat_pack_page_nav_tag %>", layout: false
  end

  def host_controller
    helpers.flat_pack_page_nav(anchor_href: "/demo/page_nav", data: {controller: "host"})
    render inline: "<%= flat_pack_page_nav_tag %>", layout: false
  end

  def round_links
    helpers.flat_pack_page_nav(round: true, style: :ghost) do |nav|
      nav.with_back
      nav.with_link(href: "/home", icon: "home", tooltip: "Home")
      nav.with_link(href: "/admin", icon: "squares-2x2", tooltip: "Admin")
      nav.with_close(href: "/close", tooltip: "Close")
      nav.with_action(icon: "plus", icon_only: true, href: "/add", aria: {label: "Add"})
    end
    render inline: "<%= flat_pack_page_nav_tag %>", layout: false
  end

  def custom_close
    helpers.flat_pack_page_nav { |nav| nav.with_close(href: "/close", tooltip: "Close") }
    render inline: "<%= flat_pack_page_nav_tag %>", layout: false
  end

  def removed_show_back
    helpers.flat_pack_page_nav(show_back: false)
    head :ok
  end

  def removed_right_slot
    helpers.flat_pack_page_nav(right_slot: "end")
    head :ok
  end

  def unsafe_link
    helpers.flat_pack_page_nav do |nav|
      nav.with_link(href: "javascript:alert(1)", icon: "home", tooltip: "Home")
    end
    render inline: "<%= flat_pack_page_nav_tag %>", layout: false
  end

  def removed_secondary
    helpers.flat_pack_page_nav(secondary_anchor_href: "/secondary")
    head :ok
  end
end

class PageNavHelperTest < ActionDispatch::IntegrationTest
  setup do
    host! "www.example.com"
  end

  test "spec rejects unknown keys and deprecated labels" do
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(not_a_real_argument: true) }
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(back_label: "Back") }
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(anchor_label: "Close") }
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(system_arguments: {class: "x"}) }
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(secondary_anchor_href: "/secondary") }
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(show_back: false) }
    assert_raises(ArgumentError) { FlatPack::PageNav::Spec.new(right_slot: "end") }
  end

  test "spec keeps a non-blank anchor and fills a missing one" do
    kept = FlatPack::PageNav::Spec.new(anchor_href: "/keep", back_tooltip: "Back")

    assert_same kept, kept.with_inbound_anchor("/other")
    assert_same kept, kept.with_inbound_anchor("")
    assert_same kept, kept.with_inbound_anchor(nil)
    assert_equal "/keep", kept.anchor_href
    assert_equal [:back, :close], kept.items.map(&:kind)

    filled = FlatPack::PageNav::Spec.new(back_tooltip: "Back").with_inbound_anchor("/demo/page_nav")

    assert_equal "/demo/page_nav", filled.anchor_href
    assert_equal "Back", filled.items.first.options[:tooltip]
    assert_equal "/demo/page_nav", filled.items.first.options[:fallback_url]
    assert_equal "/demo/page_nav", filled.items.last.options[:href]
    assert_nil filled.to_component_kwargs[:anchor_href]
  end

  test "inbound back fallback does not create a close control" do
    kept = FlatPack::PageNav::Spec.new(anchor_href: "/keep")

    assert_same kept, kept.with_inbound_back_fallback("/other")
    assert_same kept, kept.with_inbound_back_fallback("")
    assert_same kept, kept.with_inbound_back_fallback(nil)

    filled = FlatPack::PageNav::Spec.new(back_tooltip: "Back").with_inbound_back_fallback("/demo/page_nav")

    assert_nil filled.anchor_href
    assert_equal [:back], filled.items.map(&:kind)
    assert_equal "/demo/page_nav", filled.items.first.options[:fallback_url]
    assert_equal "Back", filled.items.first.options[:tooltip]
  end

  test "spec accepts component keywords and html attributes" do
    spec = FlatPack::PageNav::Spec.new(
      back_href: "/studio",
      round: true,
      class: "custom-page-nav",
      id: "page-nav",
      data: {testid: "page-nav"},
      aria: {describedby: "title"}
    )

    assert_equal "/studio", spec.items.first.options[:href]
    assert_equal true, spec.to_component_kwargs[:round]
    assert_nil spec.to_component_kwargs[:back_href]
    assert_equal "custom-page-nav", spec.to_component_kwargs[:class]
    assert_equal "page-nav", spec.to_component_kwargs[:id]
    assert_equal({testid: "page-nav"}, spec.to_component_kwargs[:data])
    assert_equal({describedby: "title"}, spec.to_component_kwargs[:aria])
  end

  test "spec stores called items in order and does not insert a close when an anchor is filled" do
    spec = FlatPack::PageNav::Spec.new(round: true, back_tooltip: "Back") do |nav|
      nav.with_back
      nav.with_link(href: "/home", icon: "home", tooltip: "Home")
      nav.with_link(href: "/admin", icon: "squares-2x2", tooltip: "Admin")
    end

    assert_equal true, spec.to_component_kwargs[:round]
    assert_equal [:back, :link, :link], spec.items.map(&:kind)
    assert_equal "/home", spec.items[1].options[:href]
    assert_equal "/admin", spec.items[2].options[:href]

    filled = spec.with_inbound_anchor("/demo/page_nav")

    assert_equal "/demo/page_nav", filled.anchor_href
    assert_equal true, filled.to_component_kwargs[:round]
    assert_equal spec.items.map(&:kind), filled.items.map(&:kind)
    assert_equal [], spec.to_component_kwargs.keys & [:anchor_href]
  end

  test "unknown key raises from the helper" do
    with_page_nav_routes do
      assert_raises(ArgumentError) { get "/demo/page_nav_helper/unknown" }
    end
  end

  test "deprecated labels raise from the helper" do
    with_page_nav_routes do
      assert_raises(ArgumentError) { get "/demo/page_nav_helper/deprecated_back" }
      assert_raises(ArgumentError) { get "/demo/page_nav_helper/deprecated_anchor" }
    end
  end

  test "a call with no kwargs renders the back button and returns nil" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/bare"

      assert_response :success
      assert_match(/\AAB<nav/, response.body)
      assert_select "button[data-action='click->flat-pack--page-nav#back']"
      assert_select "nav[data-controller='flat-pack--page-nav']"
    end
  end

  test "a second call replaces the first" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/replace"

      assert_response :success
      assert_select "a[href='/second']"
      assert_select "a[href='/first']", count: 0
      assert_select "button[data-action='click->flat-pack--page-nav#back']"
    end
  end

  test "an explicit anchor attaches the return_to controller and wins over the query" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/explicit_anchor", params: {return_to: "/other"}

      assert_response :success
      assert_select "nav[data-controller~='flat-pack--return-to'][data-flat-pack--return-to-anchor-value='/demo/page_nav']"
      assert_select "nav[data-controller~='flat-pack--page-nav']"
      assert_select "a[href='/other']", count: 0
    end
  end

  test "a host controller stays beside the return_to controller" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/host_controller"

      assert_response :success
      assert_select "nav[data-controller~='host'][data-controller~='flat-pack--return-to'][data-controller~='flat-pack--page-nav']"
    end
  end

  test "the helper passes round and item order through to the tag" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/round_links"

      assert_response :success
      assert_select "a[href='/home'][aria-label='Home']"
      assert_select "a[href='/admin'][aria-label='Admin']"
      assert_select "a[href='/close'][aria-label='Close']"
      assert_select "a[href='/add'][aria-label='Add']"
      assert_select "a[href='/home'][data-fp-style='ghost']"
      assert_select "button[data-action='click->flat-pack--page-nav#back']"
      assert_match(/rounded-\[var\(--button-round-border-radius\)\]/, response.body)
      back = response.body.index("flat-pack--page-nav#back")
      home = response.body.index('href="/home"')
      admin = response.body.index('href="/admin"')
      close = response.body.index('href="/close"')
      add = response.body.index('href="/add"')
      assert_equal [back, home, admin, close, add], [back, home, admin, close, add].sort
    end
  end

  test "a custom block replaces the default back control" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/custom_close"

      assert_response :success
      assert_select "a[href='/close'][aria-label='Close']"
      assert_select "button[data-action='click->flat-pack--page-nav#back']", count: 0
    end
  end

  test "the helper rejects an unsafe link and removed structure arguments" do
    with_page_nav_routes do
      error = assert_raises(ActionView::Template::Error) { get "/demo/page_nav_helper/unsafe_link" }
      assert_match(/Unsafe URL detected/, error.message)
      assert_kind_of ArgumentError, error.cause

      error = assert_raises(ArgumentError) { get "/demo/page_nav_helper/removed_secondary" }
      assert_match(/secondary_anchor_href/, error.message)

      error = assert_raises(ArgumentError) { get "/demo/page_nav_helper/removed_show_back" }
      assert_match(/show_back/, error.message)

      error = assert_raises(ArgumentError) { get "/demo/page_nav_helper/removed_right_slot" }
      assert_match(/right_slot/, error.message)
    end
  end

  test "an omitted anchor uses a valid return_to on the controller" do
    with_page_nav_routes do
      get "/demo/page_nav_helper/carried", params: {return_to: "/demo/page_nav"}

      assert_response :success
      assert_select "nav[data-flat-pack--return-to-anchor-value='/demo/page_nav']"
      assert_select "a[aria-label='Close'][href='/demo/page_nav']"
      assert_select "button[data-action='click->flat-pack--page-nav#back']"

      get "/demo/page_nav_helper/carried"

      assert_response :success
      assert_equal "", response.body
    end
  end

  test "turning off close from return_to leaves the inbound close off" do
    with_page_nav_close_from_return_to(false) do
      with_page_nav_routes do
        get "/demo/page_nav_helper/carried", params: {return_to: "/demo/page_nav"}

        assert_response :success
        assert_select "a[aria-label='Close']", count: 0
        assert_select "a[href='/demo/page_nav']", count: 0
        assert_select "[data-controller~='flat-pack--return-to']", count: 0
        assert_select "nav[data-flat-pack--return-to-anchor-value]", count: 0
        assert_select "button[data-action='click->flat-pack--page-nav#back']"
        assert_select "nav[data-flat-pack--page-nav-fallback-url-value='/demo/page_nav']"
      end
    end
  end

  test "turning off close from return_to still shows an explicit close" do
    with_page_nav_close_from_return_to(false) do
      with_page_nav_routes do
        get "/demo/page_nav_helper/explicit_anchor", params: {return_to: "/other"}

        assert_response :success
        assert_select "a[aria-label='Close'][href='/demo/page_nav']"
        assert_select "nav[data-controller~='flat-pack--return-to'][data-flat-pack--return-to-anchor-value='/demo/page_nav']"
        assert_select "button[data-action='click->flat-pack--page-nav#back']"
        assert_select "a[href='/other']", count: 0
      end
    end
  end

  private

  def with_page_nav_close_from_return_to(value)
    previous = FlatPack.configuration.page_nav_close_from_return_to
    FlatPack.configuration.page_nav_close_from_return_to = value
    yield
  ensure
    FlatPack.configuration.page_nav_close_from_return_to = previous
  end

  def with_page_nav_routes
    with_routing do |set|
      set.draw do
        get "/demo/page_nav_helper/bare", to: "page_nav_helper_probes#bare"
        get "/demo/page_nav_helper/replace", to: "page_nav_helper_probes#replace"
        get "/demo/page_nav_helper/unknown", to: "page_nav_helper_probes#unknown"
        get "/demo/page_nav_helper/deprecated_back", to: "page_nav_helper_probes#deprecated_back"
        get "/demo/page_nav_helper/deprecated_anchor", to: "page_nav_helper_probes#deprecated_anchor"
        get "/demo/page_nav_helper/explicit_anchor", to: "page_nav_helper_probes#explicit_anchor"
        get "/demo/page_nav_helper/carried", to: "page_nav_helper_probes#carried"
        get "/demo/page_nav_helper/host_controller", to: "page_nav_helper_probes#host_controller"
        get "/demo/page_nav_helper/round_links", to: "page_nav_helper_probes#round_links"
        get "/demo/page_nav_helper/custom_close", to: "page_nav_helper_probes#custom_close"
        get "/demo/page_nav_helper/unsafe_link", to: "page_nav_helper_probes#unsafe_link"
        get "/demo/page_nav_helper/removed_secondary", to: "page_nav_helper_probes#removed_secondary"
        get "/demo/page_nav_helper/removed_show_back", to: "page_nav_helper_probes#removed_show_back"
        get "/demo/page_nav_helper/removed_right_slot", to: "page_nav_helper_probes#removed_right_slot"
      end

      yield
    end
  end
end
