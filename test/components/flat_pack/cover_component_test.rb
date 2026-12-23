# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Cover
    class ComponentTest < ViewComponent::TestCase
      def test_renders_a_cover_image_and_a_neutral_banner_without_one
        render_inline(Component.new(src: "/images/hero-stool.jpg", alt: "Oak stool"))

        image = page.find(".fp-cover__image")
        assert_equal "/images/hero-stool.jpg", image[:src]
        assert_equal "Oak stool", image[:alt]
        assert_includes page.find(".fp-cover")[:style], "--fp-cover-aspect: 3 / 1"
        assert_includes page.find(".fp-cover")[:style], "--fp-cover-radius: var(--media-radius)"
        refute_includes page.find(".fp-cover")[:class], "fp-cover--background-"
        assert_selector ".fp-cover__banner"
        refute_selector ".fp-cover__dock"

        render_inline(Component.new)

        assert_selector ".fp-cover__banner"
        refute_selector ".fp-cover__image"
        refute_selector ".fp-cover__dock"
      end

      def test_overlap_straddles_the_banner_and_aligns
        render_inline(Component.new(src: "/images/hero-stool.jpg", alt: "")) do |cover|
          cover.overlap { "<span class=\"mark\">JP</span>".html_safe }
        end

        assert_selector ".fp-cover__dock .fp-cover__ring .mark", text: "JP"
        refute_selector ".fp-cover__banner .mark"
        refute_includes page.find(".fp-cover")[:class].to_s, "fp-cover--align-"

        render_inline(Component.new(align: :start)) do |cover|
          cover.overlap { "<span class=\"mark\">HS</span>".html_safe }
        end
        assert_includes page.find(".fp-cover")[:class], "fp-cover--align-start"

        render_inline(Component.new(align: :end)) do |cover|
          cover.overlap { "<span class=\"mark\">HS</span>".html_safe }
        end
        assert_includes page.find(".fp-cover")[:class], "fp-cover--align-end"
      end

      def test_height_replaces_the_aspect_ratio_class
        render_inline(Component.new(height: :md, aspect_ratio: "16/9"))

        assert_includes page.find(".fp-cover")[:class], "fp-cover--height-md"
        assert_includes page.find(".fp-cover")[:style], "--fp-cover-aspect: 16 / 9"
      end

      def test_background_and_radius_steps
        render_inline(Component.new(background: :shaded, radius: :xl))

        root = page.find(".fp-cover")
        assert_includes root[:class], "fp-cover--background-shaded"
        assert_includes root[:style], "--fp-cover-radius: var(--radius-xl)"

        render_inline(Component.new(background: :none, radius: :none))
        root = page.find(".fp-cover")
        assert_includes root[:class], "fp-cover--background-none"
        assert_includes root[:style], "--fp-cover-radius: 0px"
      end

      def test_keeps_a_caller_style
        render_inline(Component.new(style: "color: red"))

        style = page.find(".fp-cover")[:style]
        assert_includes style, "color: red"
        assert_includes style, "--fp-cover-radius:"
      end

      def test_rejects_bad_inputs
        assert_raises(ArgumentError) { Component.new(align: :middle) }
        assert_raises(ArgumentError) { Component.new(align: 1) }
        assert_raises(ArgumentError) { Component.new(background: :gradient) }
        assert_raises(ArgumentError) { Component.new(radius: :xs) }
        assert_raises(ArgumentError) { Component.new(height: :viewport) }
        assert_raises(ArgumentError) { Component.new(aspect_ratio: "wide") }
        assert_raises(ArgumentError) { Component.new(alt: 1) }
        assert_raises(ArgumentError) { Component.new(src: 1) }

        unsafe = assert_raises(ArgumentError) { Component.new(src: "javascript:alert(1)") }
        assert_includes unsafe.message, "Unsafe URL"
      end

      def test_blank_src_renders_the_fallback_banner
        render_inline(Component.new(src: "  "))

        refute_selector ".fp-cover__image"
      end

      def test_card_slot_keeps_the_emblem_out_of_the_body
        render_inline(FlatPack::Card::Component.new(padding: :none, body_align: :center)) do |card|
          card.cover(src: "/images/hero-stool.jpg", alt: "Oak stool") do |cover|
            cover.overlap { "<span class=\"mark\">JP</span>".html_safe }
          end
          card.body { "June Park" }
        end

        html = page.native.to_html
        assert_includes html, "fp-card--body-center"
        assert_includes html, "overflow-visible"
        refute_includes page.find(".fp-card")[:class], "overflow-hidden"
        assert html.index("fp-cover") < html.index("June Park")
        refute_includes page.find(".fp-card > .flex-1").native.to_html, "fp-cover"
        assert_selector ".fp-card > .fp-cover .fp-cover__ring .mark"
        assert_equal "June Park", page.find(".fp-card > .flex-1").text
      end

      def test_card_without_a_cover_does_not_render_one
        render_inline(FlatPack::Card::Component.new) do |card|
          card.body { "Note" }
        end

        refute_selector ".fp-cover"
        assert_includes page.find(".fp-card")[:class], "overflow-visible"
      end

      def test_media_still_clips_the_card_when_a_cover_is_also_set
        render_inline(FlatPack::Card::Component.new) do |card|
          card.cover(src: "/images/hero-stool.jpg", alt: "")
          card.media { "Photo" }
        end

        assert_includes page.find(".fp-card")[:class], "overflow-hidden"
        assert_selector ".fp-card > .fp-cover"
      end

      def test_featured_card_without_a_cover_keeps_its_grid
        render_inline(FlatPack::Card::Component.new(variant: :featured)) do |card|
          card.body { "Short" }
        end

        assert_selector ".fp-card__featured-grid"
        refute_selector ".fp-cover"
      end

      def test_kit_css_clips_the_banner_and_pulls_the_emblem_up_by_half
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read

        assert_includes css, ".fp-cover__ring"
        assert_includes css, "margin-top: var(--fp-cover-overlap-offset, -1.25rem);"
        assert_includes css, ".fp-cover:has(.fp-cover__ring .h-6.w-6)"
        assert_includes css, "--fp-cover-overlap-offset: -0.75rem;"
        assert_includes css, ".fp-cover:has(.fp-cover__ring .h-8.w-8)"
        assert_includes css, "--fp-cover-overlap-offset: -1rem;"
        assert_includes css, ".fp-cover:has(.fp-cover__ring .h-10.w-10)"
        assert_includes css, "--fp-cover-overlap-offset: -1.25rem;"
        assert_includes css, ".fp-cover:has(.fp-cover__ring .h-12.w-12)"
        assert_includes css, "--fp-cover-overlap-offset: -1.5rem;"
        assert_includes css, ".fp-cover:has(.fp-cover__ring .h-16.w-16)"
        assert_includes css, "--fp-cover-overlap-offset: -2rem;"
        assert_includes css, ".fp-cover:has(.fp-cover__ring .h-24.w-24)"
        assert_includes css, "--fp-cover-overlap-offset: -3rem;"
        refute_includes css, "translate: 0 -50%;"
        assert_includes css, "margin-inline: auto;"
        refute_includes css, "justify-content: center"
        assert_includes css, "--flat-pack-surface-fill, var(--surface-background-color)"
        assert_includes css, "border-start-start-radius: max(0px, calc(var(--card-radius) - var(--card-border-width)));"
        assert_includes css, ".fp-card--body-center:not(.fp-card--featured, .fp-card--horizontal):has(> .fp-cover) > .flex-1"
        assert_includes css, "text-align: center;"
        refute_includes css, ".fp-cover {\n  overflow: hidden"
      end
    end
  end
end
