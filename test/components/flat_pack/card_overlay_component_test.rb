# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Card
    class OverlayComponentTest < ViewComponent::TestCase
      def test_overlay_layers_media_behind_header_body_and_footer
        render_inline(Component.new(variant: :overlay, aspect_ratio: "2/3", padding: :lg)) do |card|
          card.media do |media|
            media.image(src: "/images/hero-stool.jpg", alt: "Stool", width: 800, height: 600)
          end
          card.header { "Studio notes" }
          card.body { "Leave the lid open" }
          card.footer { "See the build" }
        end

        card = page.find(".fp-card")
        classes = card[:class].to_s.split
        assert_includes classes, "fp-card--overlay"
        assert_includes classes, "overflow-hidden"
        assert_equal "overlay", card["data-fp-card-variant"]
        assert_equal "edges", card["data-fp-card-scrim"]
        assert_includes card[:style], "--fp-card-aspect: 2 / 3"

        html = page.native.to_html
        assert_operator html.index("fp-card__overlay-media"), :<, html.index("fp-card__overlay-content")
        content = page.find(".fp-card__overlay-content")
        assert_includes content[:class], "fp-on-media"
        assert_equal "Studio notes", content.find("[data-fp-card-part='header']").text
        assert_equal "Leave the lid open", content.find("[data-fp-card-part='body']").text
        assert_equal "See the build", content.find("[data-fp-card-part='footer']").text

        image = page.find(".fp-card__overlay-media img")
        assert_equal "Stool", image[:alt]
        assert_includes image[:class], "object-cover"
        refute_includes image[:class], "h-auto"
        refute_includes page.find("[data-fp-card-part='header'] > div")[:class].to_s, "border-b"
        refute_includes page.find("[data-fp-card-part='footer'] > div")[:class].to_s, "border-t"
      end

      def test_scrim_options_set_the_data_attribute
        {
          none: "none",
          edges: "edges",
          top: "top",
          bottom: "bottom"
        }.each do |scrim, value|
          render_inline(Component.new(variant: :overlay, scrim: scrim)) { "Note" }

          assert_equal value, page.find(".fp-card")["data-fp-card-scrim"]
        end
      end

      def test_string_scrim_and_variant_are_accepted
        render_inline(Component.new(variant: "overlay", scrim: "top", aspect_ratio: "16 / 9")) { "Note" }

        card = page.find(".fp-card")
        assert_equal "overlay", card["data-fp-card-variant"]
        assert_equal "top", card["data-fp-card-scrim"]
        assert_includes card[:style], "--fp-card-aspect: 16 / 9"
      end

      def test_omitted_aspect_ratio_does_not_emit_the_variable
        render_inline(Component.new(variant: :overlay)) { "Note" }

        refute_includes page.find(".fp-card")[:style].to_s, "--fp-card-aspect"
        assert_includes page.find(".fp-card")[:class], "fp-card--overlay"
      end

      def test_default_frame_omits_the_attribute
        render_inline(Component.new(variant: :overlay)) { "Note" }

        card = page.find(".fp-card")
        assert_nil card["data-fp-card-frame"]
        refute_includes page.native.to_html, "data-fp-card-frame"

        render_inline(Component.new(variant: :overlay, frame: nil)) { "Note" }
        assert_nil page.find(".fp-card")["data-fp-card-frame"]

        render_inline(Component.new(variant: :overlay, frame: :none)) { "Note" }
        assert_nil page.find(".fp-card")["data-fp-card-frame"]
      end

      def test_frame_options_set_the_data_attribute
        {
          sm: "sm",
          md: "md",
          lg: "lg"
        }.each do |frame, value|
          render_inline(Component.new(variant: :overlay, frame: frame)) { "Note" }

          assert_equal value, page.find(".fp-card")["data-fp-card-frame"]
        end
      end

      def test_string_frame_is_accepted
        render_inline(Component.new(variant: "overlay", frame: "md")) { "Note" }

        assert_equal "md", page.find(".fp-card")["data-fp-card-frame"]
      end

      def test_framed_overlay_records_an_explicit_border_width
        render_inline(Component.new(variant: :overlay, frame: :md, border: :default, radius: :xxxl)) { "Note" }

        card = page.find(".fp-card")
        assert_equal "md", card["data-fp-card-frame"]
        assert_includes card[:style], "--card-radius: var(--radius-xxxl)"
        assert_includes card[:style], "--card-border-width: 1px"

        render_inline(Component.new(variant: :overlay, frame: :lg, border: :none)) { "Note" }
        assert_includes page.find(".fp-card")[:style], "--card-border-width: 0px"

        render_inline(Component.new(variant: :overlay, frame: :sm)) { "Note" }
        refute_includes page.find(".fp-card")[:style].to_s, "--card-border-width"
      end

      def test_non_overlay_ignores_frame
        render_inline(Component.new(frame: :md)) { "Note" }

        html = page.native.to_html
        refute_includes html, "data-fp-card-frame"
        refute_includes html, "fp-card--overlay"

        render_inline(Component.new(variant: :featured, frame: :lg)) do |card|
          card.media { "Photo" }
          card.body { "Copy" }
        end

        featured = page.find(".fp-card")
        assert_includes featured[:class], "fp-card--featured"
        assert_nil featured["data-fp-card-frame"]
      end

      def test_invalid_frame_raises
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(variant: :overlay, frame: :xl))
        end

        assert_includes error.message, "Invalid frame"
      end

      def test_invalid_scrim_raises
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(variant: :overlay, scrim: :middle))
        end

        assert_includes error.message, "Invalid scrim"
      end

      def test_invalid_variant_raises
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(variant: :hero))
        end

        assert_includes error.message, "Invalid variant"
      end

      def test_invalid_aspect_ratio_raises
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(variant: :overlay, aspect_ratio: "wide"))
        end

        assert_includes error.message, "aspect_ratio must look like"
      end

      def test_default_and_featured_ignore_overlay_arguments
        render_inline(Component.new(scrim: :edges, aspect_ratio: "2/3")) do |card|
          card.media { "Photo" }
          card.header { "Top" }
          card.body { "Middle" }
          card.footer { "Bottom" }
        end

        default_html = page.native.to_html
        refute_includes default_html, "fp-card--overlay"
        refute_includes default_html, "fp-on-media"
        refute_includes default_html, "data-fp-card-scrim"
        refute_includes default_html, "data-fp-card-variant"
        refute_includes default_html, "--fp-card-aspect"
        assert_includes page.find(".fp-card")[:class], "flex"
        assert_includes page.find(".fp-card")[:class], "flex-col"

        render_inline(Component.new(variant: :featured, scrim: :bottom, aspect_ratio: "4/5")) do |card|
          card.media { "Photo" }
          card.body { "Copy" }
        end

        featured = page.find(".fp-card")
        assert_includes featured[:class], "fp-card--featured"
        refute_includes featured[:class], "fp-card--overlay"
        assert_equal "featured", featured["data-fp-card-variant"]
        assert_nil featured["data-fp-card-scrim"]
        refute_includes featured[:style].to_s, "--fp-card-aspect"
        refute_includes page.native.to_html, "fp-on-media"
      end

      def test_hero_overlay_markup_and_css_stay_separate
        render_inline(FlatPack::Hero::Component.new(
          variant: :centered_image,
          headline: "Welcome",
          description: "On the photo.",
          background_image_url: "/images/hero-stool.jpg"
        ))

        html = page.native.to_html
        assert_includes html, "fp-hero-overlay"
        refute_includes html, "fp-on-media"
        refute_includes html, "fp-card--overlay"

        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        hero = css[/\.fp-hero-overlay \{.*?\n\}/m]
        refute_nil hero
        refute_includes hero, "fp-on-media"
        assert_includes hero, "--button-secondary-border-color: var(--hero-overlay-button-secondary-border-color);"
        assert_includes hero, "min-height: var(--hero-overlay-min-height);"

        on_media = css[/\.fp-on-media \{.*?\n\}/m]
        assert_includes on_media, "--surface-content-color: var(--hero-overlay-text-color);"
        assert_includes on_media, "--surface-muted-content-color: var(--hero-overlay-muted-text-color);"
        assert_includes on_media, "--button-secondary-background-color: var(--hero-overlay-button-secondary-background-color);"
        assert_includes on_media, "--button-secondary-border-color: var(--hero-overlay-button-secondary-border-color);"
        assert_includes css, '.fp-card--overlay[data-fp-card-scrim="edges"]::before'
        assert_includes css, '.fp-card--overlay[data-fp-card-scrim="top"]::before'
        assert_includes css, '.fp-card--overlay[data-fp-card-scrim="bottom"]::before'
        assert_includes css, '.fp-card--overlay[data-fp-card-scrim="none"]::before'
        assert_includes css, '.fp-card--overlay[data-fp-card-frame="sm"]'
        assert_includes css, "--fp-card-frame: 0.25rem;"
        assert_includes css, '.fp-card--overlay[data-fp-card-frame="md"]'
        assert_includes css, "--fp-card-frame: 0.5rem;"
        assert_includes css, '.fp-card--overlay[data-fp-card-frame="lg"]'
        assert_includes css, "--fp-card-frame: 0.75rem;"
        assert_includes css, "inset: var(--fp-card-frame);"
        assert_includes css, "--fp-card-frame-radius: max(0px, calc(var(--card-radius) - var(--card-border-width, 0px) - var(--fp-card-frame)));"
        assert_includes css, "aspect-ratio: var(--fp-card-aspect, auto);"
        assert_includes css, "object-fit: cover;"
        assert_includes css, ".fp-card__overlay-content > [data-fp-card-part=\"body\"] > * {\n  flex: 0 0 auto;"
        refute_includes css, "justify-content: center"

        variables = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css").read
        assert_includes variables, "--media-scrim-top: linear-gradient(to bottom, rgb(0 0 0 / 0.72)"
        assert_includes variables, "--media-scrim-bottom: linear-gradient(to top, rgb(0 0 0 / 0.8)"
        refute_includes variables[/--media-scrim-top: linear-gradient.*$/], "--color-primary"
        refute_includes variables[/--media-scrim-bottom: linear-gradient.*$/], "--color-primary"
      end
    end
  end
end
