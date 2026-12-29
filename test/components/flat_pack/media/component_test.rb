# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Media
    class ComponentTest < ViewComponent::TestCase
      def test_cover_omits_h_auto
        render_inline(Component.new(src: "/a.jpg", alt: "Cover", width: 800, height: 320, cover: true))

        refute_includes page.find("img[alt='Cover']")[:class], "h-auto"
        assert_includes page.find("img[alt='Cover']")[:class], "fp-media__image"
      end

      def test_rejects_a_non_boolean_cover
        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "Cover", width: 80, height: 40, cover: :fill)
        end

        assert_match(/Invalid cover/, error.message)
      end

      def test_renders_a_lazy_image_with_reserved_ratio
        render_inline(Component.new(src: "https://example.com/harbour.jpg", alt: "Harbour at dusk", width: 1120, height: 1400))

        assert_selector "div.fp-overlay.w-full"
        assert_includes page.native.to_html, "group/media"
        assert_selector "img.fp-media__image.h-auto[src='https://example.com/harbour.jpg'][alt='Harbour at dusk']"
        assert_selector "img[width='1120'][height='1400'][loading='lazy'][decoding='async']"
        html = page.native.to_html
        assert_includes html, "aspect-ratio: 1120 / 1400"
        assert_selector "div.fp-overlay > div.contents > div.fp-media__frame > img.fp-media__image"
        refute_includes page.find("img.fp-media__image")[:class], "rounded-[var(--media-radius)]"
        refute_includes page.find("img.fp-media__image")[:class], "outline"
        refute_includes page.find("img.fp-media__image")[:class], "bg-[var(--surface-muted-background-color)]"
        refute_selector "a"
        image = page.find("img.fp-media__image")
        refute image[:fetchpriority]
        refute image[:srcset]
        refute image[:sizes]
      end

      def test_priority_false_keeps_lazy_loading
        render_inline(Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, priority: false))

        image = page.find("img.fp-media__image")
        assert_equal "lazy", image[:loading]
        refute image[:fetchpriority]
      end

      def test_priority_true_loads_eagerly_with_high_fetchpriority
        render_inline(Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, priority: true))

        image = page.find("img.fp-media__image")
        assert_equal "eager", image[:loading]
        assert_equal "high", image[:fetchpriority]
        assert_equal "async", image[:decoding]
      end

      def test_rejects_a_non_boolean_priority
        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, priority: :high)
        end

        assert_match(/Invalid priority/, error.message)
      end

      def test_srcset_and_sizes_render_when_provided
        srcset = "/harbour-400.jpg 400w, /harbour-800.jpg 800w"
        render_inline(Component.new(
          src: "/harbour-800.jpg",
          alt: "Harbour",
          width: 800,
          height: 600,
          srcset: srcset,
          sizes: "(max-width: 600px) 100vw, 800px"
        ))

        image = page.find("img.fp-media__image")
        assert_equal srcset, image[:srcset]
        assert_equal "(max-width: 600px) 100vw, 800px", image[:sizes]
      end

      def test_srcset_keeps_density_descriptors_and_commas_in_urls
        srcset = "https://cdn.example/img?w=400,fit=crop 1x, https://cdn.example/img?w=800,fit=crop 2x"
        render_inline(Component.new(src: "https://cdn.example/img?w=800,fit=crop", alt: "Harbour", width: 800, height: 600, srcset: srcset))

        assert_equal srcset, page.find("img.fp-media__image")[:srcset]
      end

      def test_srcset_and_sizes_are_omitted_when_nil_or_blank
        render_inline(Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, srcset: nil, sizes: nil))
        image = page.find("img.fp-media__image")
        refute image[:srcset]
        refute image[:sizes]

        render_inline(Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, srcset: "  ", sizes: ""))
        image = page.find("img.fp-media__image")
        refute image[:srcset]
        refute image[:sizes]
      end

      def test_rejects_non_string_srcset_or_sizes
        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, srcset: ["/a.jpg"])
        end
        assert_match(/srcset must be a String/, error.message)

        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "Harbour", width: 80, height: 80, sizes: 800)
        end
        assert_match(/sizes must be a String/, error.message)
      end

      def test_rejects_unsafe_srcset_urls
        error = assert_raises(ArgumentError) do
          Component.new(
            src: "/a.jpg",
            alt: "Harbour",
            width: 80,
            height: 80,
            srcset: "/ok.jpg 400w, javascript:alert(1) 800w"
          )
        end
        assert_match(/Invalid srcset/, error.message)

        error = assert_raises(ArgumentError) do
          Component.new(
            src: "/a.jpg",
            alt: "Harbour",
            width: 80,
            height: 80,
            srcset: "javascript:alert(1) 1x, /ok.jpg 2x"
          )
        end
        assert_match(/Invalid srcset/, error.message)
      end

      def test_priority_srcset_and_sizes_combine_with_cover_radius_and_items
        srcset = "/harbour-400.jpg 400w, /harbour-800.jpg 800w"
        render_inline(Component.new(
          src: "/harbour-800.jpg",
          alt: "Harbour",
          width: 800,
          height: 600,
          radius: :lg,
          cover: true,
          priority: true,
          srcset: srcset,
          sizes: "100vw"
        )) do |media|
          media.with_item(placement: :bottom_left, inset: :sm) { "Save" }
        end

        image = page.find("img.fp-media__image")
        assert_equal "eager", image[:loading]
        assert_equal "high", image[:fetchpriority]
        assert_equal srcset, image[:srcset]
        assert_equal "100vw", image[:sizes]
        refute_includes image[:class], "h-auto"
        assert_selector "div.fp-media__frame.fp-media-radius-lg"
        assert_selector "[data-fp-placement='bottom_left']", text: "Save"
      end

      def test_forwards_items_to_overlay
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour at dusk", width: "1120", height: "1400")) do |media|
          media.with_item(placement: :bottom_left, inset: :sm) { "JPG · 1120×1400 · 4:5" }
          media.with_item(placement: :top_right, inset: :lg) { "Save" }
        end

        assert_selector "[data-fp-placement='bottom_left'][data-fp-inset='sm']", text: "JPG · 1120×1400 · 4:5"
        assert_selector "[data-fp-placement='top_right'][data-fp-inset='lg']", text: "Save"
        assert_includes page.find("[data-fp-inset='sm']")[:class], "bottom-[var(--fp-overlay-item-inset)]"
        assert_includes page.find("[data-fp-inset='lg']")[:class], "top-[var(--fp-overlay-item-inset)]"
      end

      def test_item_keeps_a_badge
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour at dusk", width: 1120, height: 1400)) do |media|
          media.with_item(placement: :bottom_left, inset: :sm) do
            vc_test_controller.view_context.render(
              FlatPack::Badge::Component.new(text: "JPG · 1120×1400 · 4:5", size: :xs)
            )
          end
        end

        badge = page.find("[data-fp-placement='bottom_left']", text: "JPG · 1120×1400 · 4:5")
        assert_includes badge.native.to_html, "rounded-[var(--badge-radius)]"
      end

      def test_accepts_relative_src_and_empty_alt
        render_inline(Component.new(src: "/masonry/studio.svg", alt: "", width: 80, height: 80))

        assert_selector "img[alt=''][src='/masonry/studio.svg']"
      end

      def test_merges_root_attributes
        render_inline(Component.new(src: "/masonry/studio.svg", alt: "Studio", width: 80, height: 80, id: "studio-still", class: "mt-4", data: {testid: "still"}))

        assert_selector "div#studio-still.fp-overlay.w-full.mt-4[data-testid='still']"
      end

      def test_rejects_a_link_or_caption_argument
        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "A", width: 10, height: 10, href: "/a")
        end
        assert_match(/href or caption/, error.message)

        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "A", width: 10, height: 10, caption: "Harbour")
        end
        assert_match(/href or caption/, error.message)
      end

      def test_rejects_unsafe_src
        error = assert_raises(ArgumentError) do
          Component.new(src: "javascript:alert(1)", alt: "Bad", width: 100, height: 100)
        end
        assert_match(/Invalid src/, error.message)
      end

      def test_rejects_non_string_alt
        error = assert_raises(ArgumentError) do
          Component.new(src: "https://example.com/a.jpg", alt: nil, width: 100, height: 100)
        end
        assert_match(/alt must be a String/, error.message)
      end

      def test_rejects_non_positive_dimensions
        error = assert_raises(ArgumentError) do
          Component.new(src: "https://example.com/a.jpg", alt: "A", width: 0, height: 100)
        end
        assert_match(/width must be a positive integer/, error.message)

        error = assert_raises(ArgumentError) do
          Component.new(src: "https://example.com/a.jpg", alt: "A", width: 100, height: -4)
        end
        assert_match(/height must be a positive integer/, error.message)
      end

      def test_card_inner_radius_is_on_the_frame
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour", width: 80, height: 80, radius: :card_inner))

        assert_selector "div.fp-media__frame.fp-card-inner-radius"
        refute_includes page.find("div.fp-media__frame")[:class], "rounded-[var(--media-radius)]"
        refute_includes page.find("img.fp-media__image")[:class], "fp-card-inner-radius"
      end

      def test_card_inner_radius_accepts_a_string
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour", width: 80, height: 80, radius: "card_inner"))

        assert_selector "div.fp-media__frame.fp-card-inner-radius"
      end

      {
        none: "fp-media-radius-none",
        xs: "fp-media-radius-xs",
        sm: "fp-media-radius-sm",
        md: "fp-media-radius-md",
        lg: "fp-media-radius-lg",
        xl: "fp-media-radius-xl"
      }.each do |radius, css_class|
        define_method("test_#{radius}_radius_is_on_the_frame") do
          render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour", width: 80, height: 80, radius: radius))

          assert_selector "div.fp-media__frame.#{css_class}"
          refute_includes page.find("div.fp-media__frame")[:class], "fp-card-inner-radius"
          refute_includes page.find("img.fp-media__image")[:class], css_class
        end
      end

      def test_omitted_radius_keeps_the_plain_frame
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour", width: 80, height: 80))

        frame_class = page.find("div.fp-media__frame")[:class]
        assert_equal "fp-media__frame", frame_class
        refute_includes frame_class, "fp-media-radius-"
        refute_includes frame_class, "fp-card-inner-radius"
      end

      def test_rejects_an_unknown_radius
        error = assert_raises(ArgumentError) do
          Component.new(src: "/a.jpg", alt: "A", width: 10, height: 10, radius: :media)
        end
        assert_match(/Invalid radius/, error.message)
        assert_match(/:card_inner/, error.message)
        assert_match(/:lg/, error.message)
        assert_match(/nil/, error.message)
        refute_match(/:media\b/, error.message.split("Must be").last)
      end

      def test_frame_radius_modifiers_set_media_radius_not_border_radius
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        frame_rule = css[/^\.fp-media__frame \{[^}]+\}/m]

        assert frame_rule, "missing a top-level .fp-media__frame rule"
        assert_includes frame_rule, "overflow: hidden;"
        assert_includes frame_rule, "border-radius: var(--media-radius);"

        {
          "none" => "0",
          "xs" => "var(--radius-xs)",
          "sm" => "var(--radius-sm)",
          "md" => "var(--radius-md)",
          "lg" => "var(--radius-lg)",
          "xl" => "var(--radius-xl)"
        }.each do |step, token|
          rule = css[/\.fp-media__frame\.fp-media-radius-#{step} \{[^}]+\}/m]
          assert rule, "missing .fp-media__frame.fp-media-radius-#{step}"
          assert_includes rule, "--media-radius: #{token};"
          refute_match(/border-radius:/, rule)
        end

        card_inner = css[/\.fp-media__frame\.fp-card-inner-radius \{[^}]+\}/m]
        assert_includes card_inner, "border-radius: var(--card-inner-radius);"
        refute_includes card_inner, "--media-radius:"
      end

      def test_overlay_item_stays_outside_the_frame
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour", width: 80, height: 80, radius: :card_inner)) do |media|
          media.with_item(placement: :top_left, inset: :sm) { "Save" }
        end

        assert_selector "div.fp-media__frame.fp-card-inner-radius"
        assert_selector "[data-fp-placement='top_left']", text: "Save"
        refute_selector "div.fp-media__frame [data-fp-placement='top_left']"
      end

      def test_lg_radius_keeps_overlay_items_outside_the_frame
        render_inline(Component.new(src: "/masonry/harbour.svg", alt: "Harbour", width: 80, height: 80, radius: :lg)) do |media|
          media.with_item(placement: :top_right, inset: :sm) { "Save" }
        end

        assert_selector "div.fp-media__frame.fp-media-radius-lg"
        assert_selector "[data-fp-placement='top_right']", text: "Save"
        refute_selector "div.fp-media__frame [data-fp-placement='top_right']"
        refute_selector "div.fp-media__frame [data-fp-card-media-part]"
      end

      def test_rejects_unknown_placement
        error = assert_raises(ArgumentError) do
          render_inline(Component.new(src: "/a.jpg", alt: "A", width: 40, height: 40)) do |media|
            media.with_item(placement: :diagonal) { "No" }
          end
        end
        assert_match(/Invalid placement/, error.message)
      end
    end
  end
end
