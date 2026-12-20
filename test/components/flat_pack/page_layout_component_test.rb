# frozen_string_literal: true

require "test_helper"

module FlatPack
  module PageLayout
    class ComponentTest < ViewComponent::TestCase
      def test_renders_a_top_aligned_column_with_landmarks
        render_inline(Component.new(id: "notes")) do |layout|
          layout.top_nav { "Field notes" }
          layout.footer { "End" }
          "Story"
        end

        assert_selector "#notes.fp-page-layout[data-fp-page-layout-width='default'][data-fp-page-layout-align='top'][data-fp-page-layout-top-nav-width='content']"
        assert_selector "header", text: "Field notes"
        assert_selector "main.fp-page-layout-main.fp-layout-content .fp-layout-column", text: "Story"
        assert_selector "footer.fp-page-layout-footer", text: "End"
        assert_selector ".fp-layout-top-nav[data-flat-pack-content-scroll='below'][data-controller='flat-pack--top-nav']", text: "Field notes"
        refute_selector "[data-flat-pack-top-nav-floating]"
        refute_selector ".fp-layout-scroll"
        refute_selector ".fp-backdrop"
        refute_selector "[data-controller='flat-pack--sidebar-layout']"
        refute_includes page.native.to_html, "<script"
        refute_includes page.native.to_html, "localStorage"
        refute_includes page.native.to_html, "style="
      end

      def test_omitted_slots_leave_main_only
        render_inline(Component.new) { "Story" }

        assert_selector "main", text: "Story"
        refute_selector "header"
        refute_selector "footer"
        refute_selector ".fp-backdrop"
        refute_selector ".fp-layout-page-surface"
      end

      def test_width_sets_the_named_measure
        %i[narrow default wide full].each do |width|
          render_inline(Component.new(width: width)) { "Story" }

          assert_selector "[data-fp-page-layout-width='#{width}']"
        end
      end

      def test_width_accepts_the_string_form
        render_inline(Component.new(width: "narrow")) { "Story" }

        assert_selector "[data-fp-page-layout-width='narrow']"
      end

      def test_width_rejects_unknown_values
        [":nope", :fixed, "40rem", "w-full", "max-w-xl"].each do |width|
          error = assert_raises(ArgumentError) { Component.new(width: width) }
          assert_equal "width must be :narrow, :default, :wide, or :full", error.message
        end
      end

      def test_center_aligns_main_in_the_viewport
        render_inline(Component.new(align: :center)) { "Welcome" }

        assert_selector "[data-fp-page-layout-align='center'] main", text: "Welcome"
      end

      def test_align_accepts_the_string_form
        render_inline(Component.new(align: "center")) { "Welcome" }

        assert_selector "[data-fp-page-layout-align='center']"
      end

      def test_align_rejects_unknown_values
        error = assert_raises(ArgumentError) { Component.new(align: :left) }

        assert_equal "align must be :top or :center", error.message
      end

      def test_content_scroll_behind_overlays_the_page
        render_inline(Component.new(content_scroll: :behind)) do |layout|
          layout.top_nav { "Field notes" }
          "Story"
        end

        assert_selector ".fp-layout-top-nav[data-flat-pack-content-scroll='behind'] header", text: "Field notes"
        assert_selector "[data-flat-pack-layout-scroll='page'] .fp-layout-page"
        assert_selector "main.fp-layout-scroll", text: "Story"
        assert_selector ".fp-layout-page-surface[aria-hidden='true']"
        assert_selector "header", count: 1
      end

      def test_default_bar_sits_above_the_page
        render_inline(Component.new) do |layout|
          layout.top_nav { "Field notes" }
          "Story"
        end

        assert_selector "[data-flat-pack-content-scroll='below']", text: "Field notes"
        refute_selector ".fp-layout-scroll"
        refute_selector "[data-flat-pack-layout-scroll]"
        refute_selector ".fp-layout-page-surface"
      end

      def test_top_nav_keeps_one_header_landmark
        nav = FlatPack::TopNav::Component.new
        nav.left { "Field notes" }

        render_inline(Component.new(content_scroll: :behind)) do |layout|
          layout.top_nav { nav.render_in(vc_test_controller.view_context).to_s.html_safe }
          "Story"
        end

        assert_selector ".fp-layout-top-nav > .fp-page-layout-top-nav-column > header.fp-top-nav", count: 1
        assert_selector "header", count: 1
      end

      def test_content_width_constrains_the_slot_without_naming_top_nav
        render_inline(Component.new) do |layout|
          layout.top_nav { %(<div class="host-mark">Field notes</div>).html_safe }
          "Story"
        end

        assert_selector "[data-fp-page-layout-top-nav-width='content'] .fp-layout-top-nav > .fp-page-layout-top-nav-column > header .host-mark", text: "Field notes"
        refute_selector ".fp-page-layout-top-nav-column.fp-top-nav"
        refute_includes page.native.to_html, "fp-top-nav__"
      end

      def test_full_top_nav_width_leaves_the_slot_full_bleed
        render_inline(Component.new(top_nav_width: :full)) do |layout|
          layout.top_nav { "Field notes" }
          "Story"
        end

        assert_selector "[data-fp-page-layout-top-nav-width='full'] .fp-layout-top-nav > header", text: "Field notes"
        refute_selector ".fp-page-layout-top-nav-column"
      end

      def test_top_nav_width_accepts_the_string_form
        render_inline(Component.new(top_nav_width: "full")) { "Story" }

        assert_selector "[data-fp-page-layout-top-nav-width='full']"
      end

      def test_top_nav_width_rejects_unknown_values
        error = assert_raises(ArgumentError) { Component.new(top_nav_width: :fixed) }

        assert_equal "top_nav_width must be :content or :full", error.message
      end

      def test_content_scroll_behind_without_a_slot_stays_flush
        render_inline(Component.new(content_scroll: :behind)) { "Story" }

        refute_selector "[data-flat-pack-content-scroll]"
        refute_selector ".fp-layout-scroll"
        refute_selector ".fp-layout-page-surface"
      end

      def test_floating_top_nav_is_an_unknown_keyword
        error = assert_raises(ArgumentError) { Component.new(floating_top_nav: "yes") }

        assert_match(/unknown keyword: :?floating_top_nav/, error.message)
      end

      def test_content_scroll_rejects_unknown_values
        error = assert_raises(ArgumentError) { Component.new(content_scroll: :page) }

        assert_equal "content_scroll must be :behind or :below", error.message
      end

      def test_background_renders_backdrop_behind_the_page
        render_inline(Component.new(content_scroll: :behind)) do |layout|
          layout.background { %(<img src="/images/hero-packaging.jpg" alt="">).html_safe }
          layout.top_nav { "Field notes" }
          "Story"
        end

        assert_selector "[data-flat-pack-layout-background='true'].fp-layout-main"
        assert_selector ".fp-backdrop[aria-hidden='true']"
        assert_selector ".fp-backdrop-media img[alt=''][src='/images/hero-packaging.jpg']"
        assert_selector ".fp-backdrop-tint"
        refute_selector ".fp-layout-page-surface"

        html = page.native.to_html
        assert_operator html.index("fp-backdrop"), :<, html.index("Story")
      end

      def test_window_scroll_does_not_use_the_pane_bar
        render_inline(Component.new) { "Story" }

        refute_includes page.native.to_html, "fp-pane-scroll"
      end

      def test_page_transition_clear_hides_the_footer_with_the_column
        css = File.read(File.expand_path("../../../app/assets/stylesheets/flat_pack/application.css", __dir__))
        rule = css[/html\[data-fp-page-transition="clearing"\][^{]+\{/]

        assert_includes rule, "main.fp-page-layout-main"
        assert_includes rule, "footer.fp-page-layout-footer"
        assert_includes css, "visibility: hidden;"
        assert_includes css, "html:has(.fp-page-transition-loader) .turbo-progress-bar"
        assert_includes css, "prefers-reduced-motion"
      end

      def test_page_transition_defaults_to_none
        render_inline(Component.new) { "Story" }

        refute_includes page.native.to_html, "flat-pack--page-transition"
        refute_includes page.native.to_html, "data-fp-page-transition"
      end

      def test_page_transition_clear_attaches_the_controller
        render_inline(Component.new(page_transition: :clear, data: {controller: "notes"})) { "Story" }

        assert_equal "notes flat-pack--page-transition", page.find(".fp-page-layout")["data-controller"]
      end

      def test_page_transition_accepts_a_string
        render_inline(Component.new(page_transition: "clear")) { "Story" }

        assert_equal "flat-pack--page-transition", page.find(".fp-page-layout")["data-controller"]
      end

      def test_page_transition_rejects_unknown_values
        error = assert_raises(ArgumentError) { Component.new(page_transition: :slide) }

        assert_equal "page_transition must be :none or :clear", error.message
      end

      def test_page_transition_loader_defaults_off
        render_inline(Component.new(page_transition: :clear)) { "Story" }

        refute_selector ".fp-page-transition-loader", visible: :all
      end

      def test_page_transition_loader_renders_the_kit_spinner
        render_inline(Component.new(page_transition: :clear, page_transition_loader: true)) { "Story" }

        assert_selector ".fp-page-transition-loader[hidden][role='status'] .fp-spinner[aria-hidden='true']", visible: :all
        assert_selector ".fp-page-transition-loader-label", text: "Loading", visible: :all
      end

      def test_page_transition_loader_slot_replaces_the_default
        render_inline(Component.new(page_transition: :clear)) do |layout|
          layout.page_transition_loader { "Harbour wait" }
          "Story"
        end

        assert_selector ".fp-page-transition-loader", text: "Harbour wait", visible: :all
        refute_selector ".fp-page-transition-loader .fp-spinner", visible: :all
        assert_selector ".fp-page-transition-loader .sr-only", text: "Loading", visible: :all
      end

      def test_page_transition_loader_needs_clear
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(page_transition_loader: true)) { "Story" }
        end

        assert_equal "page_transition_loader needs page_transition: :clear", error.message
      end

      def test_page_transition_loader_rejects_non_booleans
        error = assert_raises(ArgumentError) { Component.new(page_transition: :clear, page_transition_loader: :spin) }

        assert_equal "page_transition_loader must be true or false", error.message
      end
    end
  end
end
