# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Shared
    class IconComponentTest < ViewComponent::TestCase
      setup do
        FlatPack.configuration = nil
      end

      teardown do
        FlatPack.configuration = nil
      end

      # --- SVG shell structure --------------------------------------------------

      def test_renders_an_svg_element
        render_inline(IconComponent.new(name: :search))
        assert_selector "svg"
      end

      def test_svg_has_correct_viewbox
        render_inline(IconComponent.new(name: :search))
        # Nokogiri lowercases attribute names in HTML fragment parsing
        assert_selector "svg[viewbox='0 0 24 24']"
      end

      def test_svg_is_aria_hidden
        render_inline(IconComponent.new(name: :search))
        assert_selector "svg[aria-hidden='true']"
      end

      def test_outline_stroke_width_uses_the_icon_token
        render_inline(IconComponent.new(name: :search))

        assert_includes rendered_content, 'stroke-width="var(--icon-stroke-width, 1.5)"'
      end

      # --- Stimulus controller wiring ------------------------------------------

      def test_does_not_mount_the_removed_icon_controller
        render_inline(IconComponent.new(name: :search))

        refute_selector "svg[data-controller*='flat-pack--icon']"
      end

      def test_name_value_uses_heroicons_canonical_name
        # :search maps to "magnifying-glass" via NAME_MAP
        render_inline(IconComponent.new(name: :search))
        assert_heroicon "magnifying-glass"
      end

      def test_dash_name_passed_through_directly
        render_inline(IconComponent.new(name: "chevron-down"))
        assert_heroicon "chevron-down"
      end

      def test_underscore_name_converted_to_dash
        render_inline(IconComponent.new(name: :chevron_left))
        assert_heroicon "chevron-left"
      end

      def test_default_variant_is_outline
        render_inline(IconComponent.new(name: :search))

        assert_heroicon "magnifying-glass"
        assert_selector "svg[fill='none'][stroke='currentColor'][stroke-width='var(--icon-stroke-width, 1.5)'][viewbox='0 0 24 24']"
      end

      def test_default_variant_uses_flat_pack_configuration
        FlatPack.configure { |config| config.default_icon_variant = :mini }

        render_inline(IconComponent.new(name: :search))

        assert_heroicon "magnifying-glass", variant: "mini", selector: "svg[viewbox='0 0 20 20'][fill='currentColor']"
        refute_selector "svg[stroke-width]"
      end

      def test_solid_variant_is_passed_through
        render_inline(IconComponent.new(name: :search, variant: :solid))

        assert_heroicon "magnifying-glass", variant: "solid", selector: "svg[fill='currentColor'][viewbox='0 0 24 24']"
        refute_selector "svg[stroke-width]"
        refute_selector "svg[stroke]"
      end

      def test_explicit_variant_overrides_configured_default
        FlatPack.configure { |config| config.default_icon_variant = :micro }

        render_inline(IconComponent.new(name: :search, variant: :solid))

        assert_heroicon "magnifying-glass", variant: "solid", selector: "svg[viewbox='0 0 24 24'][fill='currentColor']"
        refute_selector "svg[stroke-width]"
      end

      def test_micro_variant_sets_micro_viewbox
        render_inline(IconComponent.new(name: :search, variant: :micro))

        assert_heroicon "magnifying-glass", variant: "micro", selector: "svg[viewbox='0 0 16 16'][fill='currentColor']"
        refute_selector "svg[stroke-width]"
      end

      # --- Size classes ---------------------------------------------------------

      def test_default_size_is_md
        render_inline(IconComponent.new(name: :search))
        assert_selector "svg.w-5.h-5"
      end

      def test_sm_size
        render_inline(IconComponent.new(name: :search, size: :sm))
        assert_selector "svg.w-4.h-4"
      end

      def test_renders_as_block_to_avoid_baseline_gap
        render_inline(IconComponent.new(name: :chevron_down))

        assert_selector "svg.block.shrink-0"
        refute_includes rendered_content, "inline-block"
      end

      def test_magnifying_glass_gets_optical_nudge
        render_inline(IconComponent.new(name: :search))

        assert_includes CGI.unescapeHTML(rendered_content), "-translate-y-0.5"
      end

      def test_optical_nudge_true_matches_the_default_markup
        render_inline(IconComponent.new(name: "magnifying-glass"))
        default_markup = rendered_content

        render_inline(IconComponent.new(name: "magnifying-glass", optical_nudge: true))

        assert_equal default_markup, rendered_content
        assert_includes CGI.unescapeHTML(rendered_content), "-translate-y-0.5"
      end

      def test_optical_nudge_false_omits_the_class
        render_inline(IconComponent.new(name: "magnifying-glass", optical_nudge: false))

        assert_selector "svg.block.shrink-0.w-5.h-5"
        refute_includes rendered_content, "translate-y-0.5"
      end

      def test_invalid_optical_nudge_raises
        error = assert_raises(ArgumentError) do
          IconComponent.new(name: "magnifying-glass", optical_nudge: :no)
        end

        assert_match(/optical_nudge/, error.message)
      end

      def test_search_alias_gets_the_same_optical_nudge
        render_inline(IconComponent.new(name: "magnifying-glass-plus"))

        assert_includes CGI.unescapeHTML(rendered_content), "-translate-y-0.5"
      end

      def test_symmetric_icons_are_not_nudged
        render_inline(IconComponent.new(name: :chevron_down))

        refute_includes rendered_content, "translate-y-0.5"
      end

      def test_handle_heavy_icons_get_the_same_optical_nudge
        %w[paper-airplane pencil pencil-square arrow-up-tray arrow-down-tray].each do |name|
          render_inline(IconComponent.new(name: name))

          assert_includes CGI.unescapeHTML(rendered_content), "-translate-y-0.5", name
        end
      end

      def test_send_alias_gets_the_paper_airplane_nudge
        render_inline(IconComponent.new(name: :send))

        assert_includes CGI.unescapeHTML(rendered_content), "-translate-y-0.5"
        assert_heroicon "paper-airplane"
      end

      def test_left_right_travel_icons_are_directional
        render_inline(IconComponent.new(name: "chevron-left"))
        assert_heroicon "chevron-left", selector: "svg.fp-icon-directional"

        render_inline(IconComponent.new(name: "arrow-right"))
        assert_heroicon "arrow-right", selector: "svg.fp-icon-directional"
      end

      def test_alignment_icons_are_directional
        render_inline(IconComponent.new(name: "align-left"))
        assert_heroicon "bars-3-bottom-left", selector: "svg.fp-icon-directional"
      end

      def test_vertical_chevrons_and_marks_are_not_directional
        %w[chevron-down chevron-up x-mark check].each do |name|
          render_inline(IconComponent.new(name: name))

          refute_includes rendered_content, "fp-icon-directional", name
        end
      end

      def test_chat_bubble_tails_are_not_directional
        render_inline(IconComponent.new(name: :chat))

        assert_heroicon "chat-bubble-left-ellipsis"
        refute_includes rendered_content, "fp-icon-directional"
      end

      def test_lg_size
        render_inline(IconComponent.new(name: :search, size: :lg))
        assert_selector "svg.w-6.h-6"
      end

      def test_xl_size
        render_inline(IconComponent.new(name: :search, size: :xl))
        assert_selector "svg.w-8.h-8"
      end

      def test_invalid_size_raises
        assert_raises(ArgumentError) { IconComponent.new(name: :search, size: :xxl) }
      end

      # --- NAME_MAP coverage ---------------------------------------------------

      def test_cog_maps_to_cog_6_tooth
        render_inline(IconComponent.new(name: :cog))
        assert_heroicon "cog-6-tooth"
      end

      def test_menu_maps_to_bars_3
        render_inline(IconComponent.new(name: :menu))
        assert_heroicon "bars-3"
      end

      def test_dashboard_maps_to_squares_2x2
        render_inline(IconComponent.new(name: :dashboard))
        assert_heroicon "squares-2x2"
      end

      def test_chat_maps_to_chat_bubble_left_ellipsis
        render_inline(IconComponent.new(name: :chat))
        assert_heroicon "chat-bubble-left-ellipsis"
      end

      def test_unknown_name_passes_through_unchanged
        # Names not in NAME_MAP are passed directly (heroicons may handle them)
        render_inline(IconComponent.new(name: "academic-cap"))
        assert_heroicon "academic-cap"
      end

      def test_github_renders_the_brand_mark
        render_inline(IconComponent.new(name: "github"))

        inner = FlatPack::BrandIcons.fetch("outline", "github")
        assert_includes rendered_content, inner
        refute_heroicon "code-bracket-square"
      end

      def test_brand_icons_render_in_every_variant
        %w[pinterest facebook instagram x linkedin threads tiktok youtube bluesky whatsapp reddit github].each do |name|
          FlatPack::BrandIcons::VARIANTS.each do |variant|
            render_inline(IconComponent.new(name: name, variant: variant.to_sym))
            inner = FlatPack::BrandIcons.fetch(variant, name)
            assert_includes rendered_content, inner, "#{variant} #{name}"
          end
        end
      end

      def test_color_false_keeps_the_monochrome_brand_markup
        render_inline(IconComponent.new(name: "facebook", variant: :solid, color: false))

        assert_includes rendered_content, FlatPack::BrandIcons.fetch("solid", "facebook")
        refute_includes rendered_content, "#0866FF"
        assert_selector "svg[fill='currentColor']"
      end

      def test_color_true_renders_brand_fills_and_a_24_viewbox
        render_inline(IconComponent.new(name: "facebook", color: true, variant: :mini))

        assert_includes rendered_content, "#0866FF"
        assert_includes rendered_content, 'fill="#FFFFFF"'
        render_inline(IconComponent.new(name: "pinterest", color: true))
        assert_includes rendered_content, 'fill="#FFFFFF"'
        render_inline(IconComponent.new(name: "linkedin", color: true))
        assert_includes rendered_content, 'fill="#FFFFFF"'
        assert_selector "svg[viewbox='0 0 24 24'][fill='none']"
        refute_includes rendered_content, FlatPack::BrandIcons.fetch("mini", "facebook")
      end

      def test_color_true_adapts_current_color_marks
        %w[x threads github tiktok].each do |name|
          render_inline(IconComponent.new(name: name, color: true))
          assert_includes rendered_content, 'fill="currentColor"', name
        end
      end

      def test_color_true_gives_instagram_unique_gradient_ids
        render_inline(IconComponent.new(name: "instagram", color: true))
        first = rendered_content
        render_inline(IconComponent.new(name: "instagram", color: true))
        second = rendered_content

        first_id = first[/id="(fp-instagram-[^"]+)"/, 1]
        second_id = second[/id="(fp-instagram-[^"]+)"/, 1]
        assert_predicate first_id, :present?
        refute_equal first_id, second_id
        refute_includes first, FlatPack::BrandIcons::GRADIENT_TOKEN
      end

      def test_color_true_raises_for_a_non_brand_icon
        error = assert_raises(ArgumentError) do
          IconComponent.new(name: "heart", color: true)
        end

        assert_match(/brand marks/, error.message)
      end

      def test_invalid_color_raises
        error = assert_raises(ArgumentError) do
          IconComponent.new(name: "github", color: :yes)
        end

        assert_match(/color/, error.message)
      end

      def test_custom_icons_render_in_every_variant
        %w[aspect-tall aspect-portrait aspect-square aspect-landscape].each do |name|
          FlatPack::CustomIcons::VARIANTS.each do |variant|
            render_inline(IconComponent.new(name: name, variant: variant.to_sym))
            inner = FlatPack::CustomIcons.fetch(variant, name)
            assert_includes rendered_content, inner, "#{variant} #{name}"
          end
        end
      end

      def test_square_alias_still_maps_to_rectangle_stack
        render_inline(IconComponent.new(name: "square"))

        assert_heroicon "rectangle-stack"
        refute_includes rendered_content, FlatPack::CustomIcons.fetch("outline", "aspect-square")
      end

      # --- Extra HTML attributes -----------------------------------------------

      def test_accepts_extra_class
        render_inline(IconComponent.new(name: :search, class: "text-red-500"))
        assert_selector "svg.text-red-500"
      end

      def test_hidden_class_wins_over_block
        render_inline(IconComponent.new(name: "eye-slash", class: "hidden"))

        assert_selector "svg.hidden"
        class_attr = page.find("svg")[:class].to_s
        refute_match(/(?:^|\s)block(?:\s|$)/, class_attr)
      end

      def test_accepts_data_attributes
        render_inline(IconComponent.new(name: :search, data: {testid: "my-icon"}))
        assert_selector "svg[data-testid='my-icon']"
      end

      def test_nil_data_does_not_raise
        render_inline(IconComponent.new(name: :search, data: nil))
        assert_heroicon "magnifying-glass"
        refute_selector "svg[data-controller]"
      end

      def test_accepts_fp_red_dot_utility_class
        render_inline(IconComponent.new(name: :search, class: "fp-red-dot"))

        assert_selector "svg.fp-red-dot circle.fp-red-dot-indicator"
        assert_heroicon "magnifying-glass", selector: "svg.fp-red-dot"
      end

      def test_unknown_name_raises_in_test
        error = assert_raises(ArgumentError) { render_inline(IconComponent.new(name: "not-a-real-icon")) }

        assert_includes error.message, "not-a-real-icon"
      end

      def test_unknown_name_warns_and_renders_an_empty_svg_in_production
        warnings = []
        logger = Object.new
        logger.define_singleton_method(:warn) { |message| warnings << message }
        with_rails_env("production", logger) do
          render_inline(IconComponent.new(name: "not-a-real-icon"))
        end

        assert_includes warnings.join, '[FlatPack] Unknown icon: "not-a-real-icon"'
        assert_selector "svg.w-5.h-5[viewbox='0 0 24 24'][fill='none'][stroke='currentColor']"
        refute_selector "svg path"
      end

      def with_rails_env(name, logger)
        singleton = Rails.singleton_class
        original_env = Rails.method(:env)
        original_logger = Rails.method(:logger)
        singleton.define_method(:env) { ActiveSupport::StringInquirer.new(name) }
        singleton.define_method(:logger) { logger }
        yield
      ensure
        singleton.define_method(:env) { original_env.call }
        singleton.define_method(:logger) { original_logger.call }
      end

      def test_animate_opts_into_svg_motion
        render_inline(IconComponent.new(name: :bell, animate: :wiggle, trigger: :hover))

        assert_selector "svg[data-controller='flat-pack--svg-motion']"
        refute_selector "svg[data-controller*='flat-pack--icon']"
        assert_selector "svg[data-flat-pack--svg-motion-state-value='play']"
        assert_selector "svg[data-flat-pack--svg-motion-trigger-value='hover']"
        assert_selector "svg.fp-icon-motion.cursor-pointer"
        assert_includes rendered_content, "rotate"
      end

      def test_mount_trigger_does_not_add_a_pointer_cursor
        render_inline(IconComponent.new(name: "arrow-path", animate: :spin, trigger: :mount))

        assert_selector "svg[data-flat-pack--svg-motion-trigger-value='mount']"
        refute_selector "svg.cursor-pointer"
      end

      def test_unknown_animate_or_trigger_raises
        assert_raises(ArgumentError) { IconComponent.new(name: :bell, animate: :bounce) }
        assert_raises(ArgumentError) { IconComponent.new(name: :bell, animate: :pop, trigger: :scroll) }
      end
    end
  end
end
