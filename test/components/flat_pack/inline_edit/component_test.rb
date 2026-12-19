# frozen_string_literal: true

require "test_helper"

module FlatPack
  module InlineEdit
    class ComponentTest < ViewComponent::TestCase
      def test_renders_stimulus_controller
        render_inline(Component.new(name: "kit[title]", value: "Trail kit"))

        assert_selector "[data-controller='flat-pack--inline-edit']"
      end

      def test_status_icon_is_decorative_and_not_a_tab_stop
        render_inline(Component.new(tag: :h1, name: "kit[title]", value: "Trail kit"))

        assert_selector ".fp-inline-edit__status[aria-hidden='true'][data-flat-pack--inline-edit-target='state'][data-controller='flat-pack--tooltip']", visible: :all
        assert_selector ".fp-inline-edit__status[data-flat-pack--tooltip-placement-value='top'] [role='tooltip']", visible: :all
        assert_selector ".fp-inline-edit__glyph--pencil svg", visible: :all
        assert_selector ".fp-inline-edit__glyph--spinner .fp-spinner", visible: :all
        assert_selector ".fp-inline-edit__glyph--check svg", visible: :all
        assert_selector ".fp-inline-edit__glyph--alert svg", visible: :all
        refute_selector ".fp-inline-edit__status[title]", visible: :all
        refute_selector ".fp-inline-edit__status [tabindex]", visible: :all
        refute_selector ".fp-inline-edit__status button", visible: :all
        refute_selector ".fp-inline-edit__status a", visible: :all
        refute_selector ".fp-inline-edit__state", visible: :all
        refute_includes rendered_content, "Editing"
        assert_selector ".fp-inline-edit__surface[tabindex='0']"
        assert_equal 1, page.native.css("[tabindex]").size
      end

      def test_highlight_is_one_box_and_status_sits_inside
        css = File.read(FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/inline_edit.css"))
        status_rule = css[/  \.fp-inline-edit__status \{.*?\n  \}/m]

        assert_includes status_rule, "position: absolute"
        refute_includes status_rule, "transform: translateY"
        refute_includes css, "box-decoration-break: clone"
        assert_includes css, ".fp-inline-edit.is-editing .fp-inline-edit__surface.is-empty::before,\n  .fp-inline-edit__surface.is-empty:focus::before"
        assert_includes css, "content: none;"
        assert_includes css, "min-height: 1lh;"
        assert_includes css, "min-width: var(--inline-edit-min-width);"
        variables = File.read(FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css"))
        assert_includes variables, "--inline-edit-min-width: 8ch;"
        assert_includes css, "padding-inline-end: calc(var(--fp-inline-edit-pad-inline) + var(--fp-inline-edit-gutter))"
        assert_includes css, "padding-block-end: calc(var(--fp-inline-edit-pad-block) + var(--fp-inline-edit-gutter))"
        assert_includes css, "--fp-inline-edit-gutter: calc(var(--inline-edit-status-size) + (2 * var(--inline-edit-status-inset)))"
        layer_note = "/* Unlayered so these beat a host preflight"
        layered = css.split(layer_note, 2).first
        unlayered = css.split(layer_note, 2).last
        top_clamp = "top: clamp(0px, calc(50% - (var(--inline-edit-status-size) / 2)), var(--inline-edit-status-inset));"
        assert_includes unlayered, ".fp-inline-edit--placement-top-right .fp-inline-edit__status,\n.fp-inline-edit--placement-top-left .fp-inline-edit__status {\n  #{top_clamp}"
        refute_includes layered, top_clamp
        refute_includes css, "top: var(--inline-edit-status-inset)"
        assert_includes css, "bottom: var(--inline-edit-status-inset)"
        assert_includes css, "translate: none"
        assert_includes css, ".fp-inline-edit--cue-highlight:not(.fp-inline-edit--wrapped):not(.is-error):not(.is-editing):hover"
        assert_includes css, ".fp-inline-edit--cue-underline:not(.is-editing):hover .fp-inline-edit__surface"
        assert_includes css, ".fp-inline-edit.is-state-saving .fp-inline-edit__glyph--spinner"
        assert_includes css, "color: var(--toast-success-icon-color)"
        assert_includes css, "color: var(--toast-danger-icon-color)"
        refute_includes css, "color-mix(in oklab, var(--color-success-background-color)"
        refute_includes css, "var(--inline-edit-error-color)"
        reduce = css[/prefers-reduced-motion: reduce.*?transform: none;/m]
        assert_includes reduce, "transition: none"
        assert_includes reduce, "transform: none"
        refute_includes css, ".fp-inline-edit__tick"
      end

      def test_cues_follow_the_text_colour
        css = File.read(FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/inline_edit.css"))
        variables = File.read(FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css"))

        assert_includes css, "caret-color: var(--inline-edit-caret-color);"
        refute_includes css, "caret-color: var(--inline-edit-focus-color)"
        assert_includes variables, "--inline-edit-caret-color: currentColor;"
        assert_includes variables, "--inline-edit-caret-color: var(--inline-edit-caret-color);"
        assert_includes variables, "--inline-edit-hover-bg: color-mix(in oklab, currentColor 12%, transparent);"
        assert_includes variables, "--inline-edit-status-size: clamp(1.5rem, 0.7em, 3rem);"
        assert_includes variables, "--inline-edit-radius: var(--radius-sm);"
        assert_includes variables, "--inline-edit-radius: var(--radius-xl);"
        assert_includes css, "border-radius: var(--inline-edit-radius);"
        refute_includes css, "border-radius: var(--radius-sm);"
        assert_includes variables, "--inline-edit-focus-color: var(--color-primary);"
        refute_includes variables, "color-mix(in oklab, var(--surface-content-color) 7%, transparent)"
        refute_includes variables, "color-mix(in oklab, var(--surface-content-color) 9%, transparent)"
        assert_includes css, "background-color: color-mix(in oklab, currentColor 16%, transparent);"
        assert_includes css, "border: 1px solid color-mix(in oklab, currentColor 32%, transparent);"
        assert_includes css, "color: currentColor;"
        refute_includes css, "background-color: var(--surface-background-color);"
        refute_includes css, "color: var(--surface-muted-content-color);"
        assert_includes css, "color: var(--toast-success-icon-color)"
        assert_includes css, "color: var(--toast-danger-icon-color)"
      end

      def test_renders_heading_tag_with_value
        render_inline(Component.new(tag: :h1, name: "kit[title]", value: "Trail kit", label: "Kit title"))

        assert_selector "h1.fp-inline-edit__surface[role='textbox'][aria-label='Kit title']", text: "Trail kit"
        refute_selector "h1[aria-multiline]"
      end

      def test_hidden_input_syncs_name_and_value
        render_inline(Component.new(name: "kit[title]", value: "Trail kit"))

        assert_selector "input[type='hidden'][name='kit[title]'][value='Trail kit'][data-flat-pack--inline-edit-target='field']", visible: :all
      end

      def test_omits_update_url_value_when_form_only
        render_inline(Component.new(name: "kit[title]", value: "Trail kit"))

        refute_selector "[data-flat-pack--inline-edit-update-url-value]"
      end

      def test_sets_update_url_and_method
        render_inline(Component.new(name: "kit[title]", value: "Trail kit", update_url: "/kits/1", method: :put))

        assert_selector "[data-flat-pack--inline-edit-update-url-value='/kits/1']"
        assert_selector "[data-flat-pack--inline-edit-method-value='put']"
      end

      def test_rejects_unsafe_update_url
        error = assert_raises(ArgumentError) do
          Component.new(name: "kit[title]", update_url: "javascript:alert(1)")
        end

        assert_match(/update_url/, error.message)
      end

      def test_accepts_relative_update_url
        render_inline(Component.new(name: "kit[title]", update_url: "/kits/1"))

        assert_selector "[data-flat-pack--inline-edit-update-url-value='/kits/1']"
      end

      def test_plain_mode_is_multiline
        render_inline(Component.new(name: "kit[note]", mode: :plain, tag: :p, value: "Bring socks"))

        assert_selector "p[aria-multiline='true']"
        assert_selector ".fp-inline-edit--plain"
      end

      def test_rich_mode_renders_bubble_toolbar
        render_inline(Component.new(name: "kit[intro]", mode: :rich, value: "<p>Hello</p>"))

        html = rendered_content
        assert_selector "template[data-flat-pack-inline-edit-toolbar]", visible: :all
        assert_includes html, "flat-pack-richtext-bubble-menu"
        assert_includes html, "data-flat-pack--inline-edit-target=\"bubble\""
        assert_includes html, "data-command=\"bold\""
        assert_includes html, "title=\"Bold\""
        refute_selector ".fp-inline-edit .flat-pack-richtext-bubble-menu", visible: :all
        refute_selector "button[data-flat-pack--content-editor-target]", visible: :all
        refute_selector ".flat-pack-content-editor-actions"
      end

      def test_rich_fields_share_one_toolbar_template
        html = vc_test_controller.view_context.render(inline: <<~ERB)
          <%= render FlatPack::InlineEdit::Component.new(name: "kit[one]", mode: :rich, value: "<p>One</p>") %>
          <%= render FlatPack::InlineEdit::Component.new(name: "kit[two]", mode: :rich, value: "<p>Two</p>") %>
          <%= render FlatPack::InlineEdit::Component.new(name: "kit[note]", mode: :plain, value: "Plain") %>
        ERB

        assert_equal 1, html.scan("data-flat-pack-inline-edit-toolbar").size
        assert_equal 1, html.scan("flat-pack-richtext-bubble-menu").size
        assert_includes html, "kit[one]"
        assert_includes html, "kit[two]"
        assert_includes html, "fp-inline-edit--plain"
      end

      def test_turbo_frame_request_gets_its_own_toolbar_template
        vc_test_request.headers["Turbo-Frame"] = "kit-notes"
        render_inline(Component.new(name: "kit[intro]", mode: :rich, value: "<p>Hello</p>"))

        assert_selector "template[data-flat-pack-inline-edit-toolbar]", visible: :all
        assert_includes rendered_content, "title=\"Bold\""
      ensure
        vc_test_request.headers["Turbo-Frame"] = nil
      end

      def test_text_mode_omits_bubble_toolbar
        render_inline(Component.new(name: "kit[title]", value: "Trail kit"))

        refute_selector "template[data-flat-pack-inline-edit-toolbar]", visible: :all
        refute_includes rendered_content, "flat-pack-richtext-bubble-menu"
      end

      def test_sanitizes_rich_html
        render_inline(Component.new(
          name: "kit[intro]",
          mode: :rich,
          value: "<p>Hi<script>alert(1)</script></p>"
        ))

        refute_selector "script"
        assert_selector ".fp-inline-edit__surface", text: "Hi"
      end

      def test_placeholder_and_empty_state
        render_inline(Component.new(name: "kit[title]", placeholder: "Untitled kit"))

        assert_selector ".fp-inline-edit__surface.is-empty[data-placeholder='Untitled kit'][aria-placeholder='Untitled kit']"
      end

      def test_required_and_maxlength_values
        render_inline(Component.new(name: "kit[title]", value: "Trail", required: true, maxlength: 40))

        assert_selector "[data-flat-pack--inline-edit-required-value='true']"
        assert_selector "[data-flat-pack--inline-edit-maxlength-value='40']"
        assert_selector ".fp-inline-edit__surface[aria-required='true']"
      end

      def test_default_cue_is_highlight
        render_inline(Component.new(name: "kit[title]", value: "Trail"))

        assert_selector ".fp-inline-edit--cue-highlight"
        refute_selector ".fp-inline-edit--cue-underline"
      end

      def test_default_placement_is_top_right
        render_inline(Component.new(name: "kit[title]", value: "Trail"))

        assert_selector ".fp-inline-edit--placement-top-right"
      end

      def test_placement_variants
        %i[top_right bottom_right top_left bottom_left].each do |placement|
          render_inline(Component.new(name: "kit[title]", value: "Trail", placement: placement))
          tooltip_placement = placement.to_s.start_with?("bottom") ? "bottom" : "top"
          assert_selector ".fp-inline-edit__status[data-flat-pack--tooltip-placement-value='#{tooltip_placement}']", visible: :all
          assert_selector ".fp-inline-edit--placement-#{placement.to_s.tr("_", "-")}"
        end
      end

      def test_rejects_unknown_placement
        error = assert_raises(ArgumentError) { Component.new(name: "kit[title]", placement: :middle) }
        assert_match(/placement/, error.message)
      end

      def test_cue_variants
        render_inline(Component.new(name: "kit[title]", value: "Trail", cue: :tint))
        assert_selector ".fp-inline-edit--cue-tint"

        render_inline(Component.new(name: "kit[title]", value: "Trail", cue: :underline))
        assert_selector ".fp-inline-edit--cue-underline"

        render_inline(Component.new(name: "kit[title]", value: "Trail", cue: :none))
        assert_selector ".fp-inline-edit--cue-none"

        render_inline(Component.new(name: "kit[title]", value: "Trail", cue: :highlight))
        assert_selector ".fp-inline-edit--cue-highlight"
      end

      def test_save_on_blur_default
        render_inline(Component.new(name: "kit[title]", value: "Trail"))

        assert_selector "[data-flat-pack--inline-edit-save-on-blur-value='true']"
      end

      def test_live_region_stays_and_status_icon_is_not_a_second_stop
        render_inline(Component.new(name: "kit[title]", value: "Trail"))

        assert_selector "[data-flat-pack--inline-edit-target='live'][aria-live='polite']", visible: :all
        assert_selector ".fp-inline-edit__status[data-flat-pack--inline-edit-target='state']", visible: :all
        refute_selector "[data-flat-pack--inline-edit-target='spinner']", visible: :all
        refute_selector "[data-flat-pack--inline-edit-target='tick']", visible: :all
        refute_selector "[data-flat-pack--inline-edit-target='status']", visible: :all
        assert_equal 1, page.native.css("[tabindex]").size
      end

      def test_wraps_block_and_keeps_inner_heading
        render_inline(Component.new(name: "kit[title]", update_url: "/kits/1")) do
          "<div class='page-title'><h1>Coast path</h1></div>".html_safe
        end

        assert_selector ".fp-inline-edit--wrapped h1", text: "Coast path"
        refute_selector ".fp-inline-edit--wrapped > h1.fp-inline-edit__surface"
      end

      def test_host_class_lands_on_the_tag
        render_inline(Component.new(tag: :h1, name: "kit[title]", value: "Trail", class: "font-semibold"))

        assert_selector "h1.fp-inline-edit__surface.font-semibold"
      end

      def test_requires_name
        assert_raises(ArgumentError) { Component.new(name: "") }
      end

      def test_rejects_unknown_mode
        error = assert_raises(ArgumentError) { Component.new(name: "kit[title]", mode: :fancy) }
        assert_match(/mode/, error.message)
      end

      def test_rejects_unknown_tag
        error = assert_raises(ArgumentError) { Component.new(name: "kit[title]", tag: :section) }
        assert_match(/tag/, error.message)
      end

      def test_rejects_unknown_cue
        error = assert_raises(ArgumentError) { Component.new(name: "kit[title]", cue: :glow) }
        assert_match(/cue/, error.message)
      end

      def test_radius_defaults_to_the_theme_token
        render_inline(Component.new(name: "kit[title]", value: "Trail"))

        refute_includes page.native.to_html, "--inline-edit-radius"
      end

      def test_radius_sets_the_token_on_the_field
        render_inline(Component.new(name: "kit[title]", value: "Trail", radius: :full, style: "color: white"))

        html = page.native.to_html
        assert_includes html, "color: white"
        assert_includes html, "--inline-edit-radius: var(--radius-full)"
      end

      def test_radius_steps
        {none: "0", sm: "var(--radius-sm)", md: "var(--radius-md)", lg: "var(--radius-lg)"}.each do |step, value|
          render_inline(Component.new(name: "kit[title]", value: "Trail", radius: step))
          assert_includes page.native.to_html, "--inline-edit-radius: #{value}"
        end
      end

      def test_rejects_unknown_radius
        error = assert_raises(ArgumentError) { Component.new(name: "kit[title]", radius: :xxl) }
        assert_match(/radius/, error.message)
      end

      def test_rejects_unknown_method
        error = assert_raises(ArgumentError) { Component.new(name: "kit[title]", method: :delete) }
        assert_match(/method/, error.message)
      end

      def test_default_tag_is_span_for_text
        render_inline(Component.new(name: "kit[title]", value: "Trail"))

        assert_selector "span.fp-inline-edit__surface"
      end

      def test_default_tag_is_div_for_rich
        render_inline(Component.new(name: "kit[intro]", mode: :rich, value: "<p>Hi</p>"))

        assert_selector "div.fp-inline-edit__surface"
      end
    end
  end
end
