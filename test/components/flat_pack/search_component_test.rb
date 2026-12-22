# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Search
    class ComponentTest < ViewComponent::TestCase
      def test_renders_search_input
        render_inline(Component.new)

        assert_selector "input[type='text'][name='q'][placeholder='Search...']"
      end

      def test_renders_with_custom_name_placeholder_and_value
        render_inline(Component.new(
          name: "query",
          placeholder: "Search components...",
          value: "flatpack"
        ))

        assert_selector "input[type='text'][name='query'][placeholder='Search components...'][value='flatpack']"
        assert_selector "button[aria-label='Clear search']:not(.hidden)"
      end

      def test_renders_search_icon
        render_inline(Component.new)

        assert_heroicon "magnifying-glass"
        assert_selector "span.inset-y-0.items-center svg.block.shrink-0"
        refute_includes CGI.unescapeHTML(rendered_content), "translate-y-0.5"
      end

      def test_merges_custom_classes
        render_inline(Component.new(class: "custom-search-wrapper"))

        assert_selector "div.custom-search-wrapper"
      end

      def test_renders_live_search_configuration
        render_inline(Component.new(
          search_url: "/demo/search_results",
          no_results_text: "Nothing found"
        ))

        assert_selector "div[data-controller='flat-pack--search-input flat-pack--search']"
        assert_selector "input[data-flat-pack--search-target='input'][data-flat-pack--search-input-target='input']"
        assert_selector "div[data-flat-pack--search-target='dropdown'].hidden"
        assert_selector "div[data-flat-pack--search-target='noResults']", text: "Nothing found"
        assert_selector "button.hidden[data-flat-pack--search-input-target='clearButton'][aria-label='Clear search']"
      end

      def test_renders_local_items_configuration
        render_inline(Component.new(
          items: [
            {title: "Accordion", description: "Grouped panels", url: "/demo/accordion"}
          ],
          no_results_text: "Nothing found"
        ))

        assert_selector "div[data-controller='flat-pack--search-input flat-pack--search']"
        assert_selector "div[data-flat-pack--search-items-value]"
        assert_includes rendered_content, "Accordion"
        assert_includes rendered_content, "/demo/accordion"
        assert_selector "div[data-flat-pack--search-target='dropdown'].hidden"
        assert_selector "div[data-flat-pack--search-target='noResults']", text: "Nothing found"
      end

      def test_raises_error_with_unsafe_search_url
        assert_raises(ArgumentError) do
          Component.new(search_url: "javascript:alert('xss')")
        end
      end

      def test_default_size_is_md
        render_inline(Component.new)

        html = page.native.to_html
        assert_includes html, "py-[var(--search-padding-y-md)]"
        assert_includes html, "pl-[var(--search-padding-inline-md)]"
        assert_includes html, "pr-[var(--search-padding-inline-md)]"
        assert_includes html, "text-sm"
        assert_selector "span.left-3"
        assert_selector "button.right-3"
        assert_selector "svg.w-4.h-4"
      end

      def test_renders_small_size
        render_inline(Component.new(size: :sm))

        html = page.native.to_html
        assert_includes html, "py-[var(--search-padding-y-sm)]"
        assert_includes html, "pl-[var(--search-padding-inline-sm)]"
        assert_includes html, "pr-[var(--search-padding-inline-sm)]"
        assert_includes html, "text-xs"
        assert_selector "span.left-2"
        assert_selector "button.right-2"
        assert_selector "svg.w-4.h-4"
      end

      def test_renders_large_size
        render_inline(Component.new(size: :lg))

        html = page.native.to_html
        assert_includes html, "py-[var(--search-padding-y-lg)]"
        assert_includes html, "pl-[var(--search-padding-inline-lg)]"
        assert_includes html, "pr-[var(--search-padding-inline-lg)]"
        assert_includes html, "text-base"
        assert_selector "span.left-4"
        assert_selector "button.right-4"
        assert_selector "svg.w-5.h-5"
      end

      def test_raises_error_for_invalid_size
        assert_raises(ArgumentError) do
          Component.new(size: :xl)
        end
      end

      def test_default_render_is_not_collapsible
        render_inline(Component.new)

        refute_selector ".fp-search--collapsible"
        refute_includes rendered_content, "flat-pack--search-collapse"
        assert_selector "div.fp-search.w-full.max-w-md"
        refute_selector ".fp-search--round"
        assert_selector "input.fp-search__input"
        html = CGI.unescapeHTML(rendered_content)
        refute_includes html, "rounded-[var(--form-control-radius)]"
        refute_includes html, "rounded-[var(--search-input-radius)]"
      end

      def test_default_dropdown_keeps_menu_radius
        render_inline(Component.new(
          items: [{title: "Buttons", url: "/demo/buttons"}]
        ))

        html = CGI.unescapeHTML(rendered_content)
        assert_includes html, "rounded-[var(--menu-radius)]"
        refute_selector ".fp-search--round"
      end

      def test_round_adds_modifier_on_expanded_search
        render_inline(Component.new(
          round: true,
          items: [{title: "Buttons", url: "/demo/buttons"}]
        ))

        assert_selector "div.fp-search.fp-search--round"
        assert_selector "input.fp-search__input"
        html = CGI.unescapeHTML(rendered_content)
        assert_includes html, "rounded-[var(--menu-radius)]"
        refute_includes html, "rounded-[var(--radius-full)]"
        refute_includes html, "rounded-[var(--form-control-radius)]"
      end

      def test_round_adds_modifier_on_collapsible_search
        render_inline(Component.new(collapsible: true, round: true, id: "round-search"))

        assert_selector "div.fp-search.fp-search--collapsible.fp-search--round"
        assert_selector "input.fp-search__input"
        html = CGI.unescapeHTML(rendered_content)
        refute_includes html, "rounded-[var(--form-control-radius)]"
      end

      def test_collapsible_default_is_not_round
        render_inline(Component.new(collapsible: true, id: "plain-collapse"))

        assert_selector "div.fp-search.fp-search--collapsible"
        refute_selector ".fp-search--round"
      end

      def test_invalid_round_raises
        assert_raises(ArgumentError) do
          Component.new(round: :pill)
        end
      end

      def test_default_omits_submit_on_clear_value
        render_inline(Component.new)

        refute_includes rendered_content, "submit-on-clear"
        refute_includes rendered_content, "submit_on_clear"
      end

      def test_submit_on_clear_false_omits_the_value_attribute
        render_inline(Component.new(submit_on_clear: false))

        refute_includes rendered_content, "submit-on-clear"
      end

      def test_submit_on_clear_adds_the_value_on_a_plain_field
        render_inline(Component.new(submit_on_clear: true))

        assert_selector "div[data-controller='flat-pack--search-input'][data-flat-pack--search-input-submit-on-clear-value='true']"
        refute_selector "div.fp-search--collapsible"
      end

      def test_submit_on_clear_adds_the_value_on_a_collapsible_field
        render_inline(Component.new(collapsible: true, submit_on_clear: true, id: "clear-submit"))

        assert_selector "div.fp-search--collapsible[data-controller='flat-pack--search-collapse flat-pack--search-input'][data-flat-pack--search-input-submit-on-clear-value='true']"
      end

      def test_invalid_submit_on_clear_raises
        assert_raises(ArgumentError) do
          Component.new(submit_on_clear: :always)
        end
      end

      def test_collapsible_round_toggle_skips_the_optical_nudge
        render_inline(Component.new(collapsible: true, round: true, id: "round-search"))

        toggle = page.find("button.fp-search__toggle svg")
        field = page.find(".fp-search__icon svg")

        refute_includes toggle[:class].to_s, "translate-y-0.5"
        refute_includes field[:class].to_s, "translate-y-0.5"
      end

      def test_field_icon_stays_centered_with_and_without_a_trailing_slot
        %i[sm md lg].each do |size|
          render_inline(Component.new(size: size, round: size == :lg, id: "plain-#{size}"))

          icon = page.find("span.inset-y-0.items-center svg")
          refute_includes icon[:class].to_s, "translate-y"

          render_inline(Component.new(size: size, id: "slot-#{size}")) do |search|
            search.with_trailing { scope_select }
          end

          icon = page.find(".fp-search__query span.inset-y-0.items-center svg")
          refute_includes icon[:class].to_s, "translate-y"
        end

        render_inline(Component.new(collapsible: true, collapsed: false, round: true, id: "open-slot")) do |search|
          search.with_trailing { scope_select }
        end

        icon = page.find(".fp-search__icon svg")
        refute_includes icon[:class].to_s, "translate-y"
        assert_selector ".fp-search__field > .fp-search__icon"
      end

      def test_collapsible_renders_a_round_search_button
        render_inline(Component.new(collapsible: true, id: "kit-search"))

        assert_selector "div.fp-search--collapsible[data-fp-collapsed='true'][data-fp-grow='end'][data-fp-size='md']"
        assert_selector "div[data-controller='flat-pack--search-collapse flat-pack--search-input']"
        assert_selector "button.fp-search__toggle[aria-expanded='false'][aria-controls='kit-search-field'][aria-label='Search']"
        html = CGI.unescapeHTML(rendered_content)
        assert_includes html, "rounded-[var(--button-round-border-radius)]"
        assert_includes html, "h-[var(--button-round-size-md)]"
        assert_includes html, "w-[var(--button-round-size-md)]"
        assert_selector "div.fp-search__field[inert]"
        assert_selector "input#kit-search-field[data-flat-pack--search-collapse-target='input']"
        refute_selector "div.fp-search--collapsible[aria-label]"
      end

      def test_collapsed_false_starts_expanded
        render_inline(Component.new(collapsible: true, collapsed: false, id: "open-search"))

        assert_selector "div[data-fp-collapsed='false']"
        assert_selector "button[aria-expanded='true'][inert]"
        refute_selector "div.fp-search__field[inert]"
        assert_selector "button[data-flat-pack--search-input-target='clearButton']:not(.hidden)[aria-label='Close search']"
        assert_selector "div[data-flat-pack--search-input-collapsible-value='true'][data-flat-pack--search-input-clear-label-value='Clear search'][data-flat-pack--search-input-close-label-value='Close search']"
        assert_selector "div[data-action*='flat-pack--search-input:close->flat-pack--search-collapse#close']"
      end

      def test_collapsible_empty_expanded_keeps_the_close_button_visible
        render_inline(Component.new(collapsible: true, collapsed: false, id: "empty-open"))

        assert_selector "button[data-flat-pack--search-input-target='clearButton']:not(.hidden)[aria-label='Close search']"
        refute_selector "button.hidden[data-flat-pack--search-input-target='clearButton']"
      end

      def test_collapsible_with_text_labels_the_button_clear
        render_inline(Component.new(collapsible: true, collapsed: false, value: "lamps", id: "filled-open"))

        assert_selector "button[data-flat-pack--search-input-target='clearButton']:not(.hidden)[aria-label='Clear search']"
      end

      def test_collapsible_whitespace_labels_the_button_close
        render_inline(Component.new(collapsible: true, collapsed: false, value: "  ", id: "spaces-open"))

        assert_selector "button[data-flat-pack--search-input-target='clearButton']:not(.hidden)[aria-label='Close search']"
      end

      def test_plain_search_still_hides_the_clear_button_when_empty
        render_inline(Component.new)

        assert_selector "button.hidden[data-flat-pack--search-input-target='clearButton'][aria-label='Clear search']"
        refute_selector "[data-flat-pack--search-input-collapsible-value]"
      end

      def test_modal_search_still_hides_the_clear_button_when_empty
        render_inline(Component.new(modal: true, id: "phone-empty"))

        assert_selector "#phone-empty-dialog button.hidden[data-flat-pack--search-input-target='clearButton'][aria-label='Clear search']"
        refute_selector "#phone-empty-dialog [data-flat-pack--search-input-collapsible-value]"
      end

      def test_a_value_stays_open
        render_inline(Component.new(collapsible: true, collapsed: true, value: "lamps", id: "filled-search"))

        assert_selector "div[data-fp-collapsed='false']"
        assert_selector "input[value='lamps']"
        refute_selector "div.fp-search__field[inert]"
      end

      def test_grow_start_and_custom_label
        render_inline(Component.new(collapsible: true, grow: :start, aria: {label: "Find orders"}, id: "edge-search"))

        assert_selector "div[data-fp-grow='start']"
        assert_selector "button[aria-label='Find orders']"
        assert_selector ".fp-search__icon"
        refute_selector ".fp-search__icon.left-3"
        assert_selector "button.left-3"
        refute_selector "button.right-3"
      end

      def test_collapsible_icon_matches_the_round_button_at_every_size
        %i[sm md lg].each do |size|
          %i[end start].each do |grow|
            render_inline(Component.new(collapsible: true, size: size, grow: grow, id: "#{grow}-#{size}"))

            painted = FlatPack::Shared::IconComponent::SIZES.fetch(
              FlatPack::Button::Component.painted_icon_size(size)
            )
            toggle = page.find("button.fp-search__toggle svg")
            field = page.find(".fp-search__icon svg")
            painted.split.each do |css_class|
              assert_includes toggle[:class].split, css_class
              assert_includes field[:class].split, css_class
            end
            assert_equal toggle[:class].split.grep(/\A[wh]-/).sort, field[:class].split.grep(/\A[wh]-/).sort
          end
        end
      end

      def test_collapsible_shell_transitions_the_properties_that_clamp_width
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        shell = css[/\.fp-search--collapsible \{.*?\}/m]
        transition = shell[/transition-property:[^;]+/]

        refute_nil transition
        %w[width max-width min-width flex-grow flex-shrink flex-basis height].each do |property|
          assert_includes transition, property
        end
        assert_includes shell, "transition-duration: var(--duration-base);"
        assert_includes shell, "transition-timing-function: var(--easing-standard);"
        assert_includes css, ".fp-search--collapsible[data-fp-grow=\"start\"] .fp-search__icon"
        assert_includes css, ".fp-search--collapsible[data-fp-size=\"lg\"] .fp-search__icon"

        reduced = css[/@media \(prefers-reduced-motion: reduce\) \{\s*\.fp-search--collapsible,/m]
        refute_nil reduced
      end

      def test_invalid_grow_raises
        assert_raises(ArgumentError) do
          Component.new(collapsible: true, grow: :left)
        end
      end

      def test_search_result_rows_use_roomy_padding
        controller = FlatPack::Engine.root.join("app/javascript/flat_pack/controllers/search_controller.js").read

        assert_includes controller, 'link.className = "block rounded-[var(--dropdown-item-radius)] px-[var(--search-result-padding-x)] py-[var(--search-result-padding-y)] '
        refute_includes controller, 'link.className = "block px-3 py-2 '
      end

      def test_input_radius_is_painted_in_flatpack_css
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read
        variables = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css").read
        rounded = variables[/\[data-theme~="rounded"\]\s*\{(.*?)\}/m, 1]
        toggle = css[/\.fp-search--collapsible \.fp-search__toggle \{.*?\}/m]

        assert_includes css, ".fp-search__input {\n  border-radius: var(--search-input-radius);\n}"
        assert_includes css, ".fp-search--round {\n  --search-input-radius: var(--radius-full);\n}"
        assert_includes toggle, "border-radius: var(--search-input-radius);"
        assert_match(/--search-input-radius:\s*var\(--radius-full\)/, rounded)
        assert_match(/--search-input-radius:\s*var\(--form-control-radius\)/, variables)

        render_inline(Component.new(
          collapsible: true,
          items: [{title: "Buttons", url: "/demo/buttons"}],
          id: "radius-search"
        ))
        html = CGI.unescapeHTML(rendered_content)
        assert_includes html, "focus:ring-inset"
        assert_includes html, "rounded-[var(--menu-radius)]"
        refute_includes html, "rounded-[var(--search-input-radius)]"
      end

      def test_plain_search_has_no_trailing_shell
        render_inline(Component.new(value: "lamps"))

        refute_selector ".fp-search--with-trailing"
        refute_selector ".fp-search__query"
        refute_selector ".fp-search__trailing"
        assert_selector "div.fp-search > input.fp-search__input"
        assert_selector "div.fp-search > button[aria-label='Clear search'].right-3"
        html = CGI.unescapeHTML(rendered_content)
        assert_includes html, "border-[var(--search-input-border-color)]"
        assert_includes html, "focus:ring-inset"
      end

      def test_trailing_slot_joins_the_shell_and_keeps_clear_beside_the_input
        render_inline(Component.new(value: "lamps")) do |search|
          search.with_trailing { scope_select }
        end

        assert_selector "div.fp-search.fp-search--with-trailing"
        assert_selector ".fp-search__query > input.fp-search__input[value='lamps']"
        assert_selector ".fp-search__query > button.right-3[aria-label='Clear search']"
        assert_selector ".fp-search__query + .fp-search__trailing > select[name='scope']"
        refute_selector ".fp-search__trailing button[aria-label='Clear search']"
        refute_selector ".fp-search__query select"
        html = CGI.unescapeHTML(rendered_content)
        refute_includes html, "border-[var(--search-input-border-color)]"
        refute_includes html, "focus:ring-inset"
        refute_includes html, "rounded-[var(--search-input-radius)]"
      end

      def test_trailing_keeps_size_insets_on_the_clear_button
        {sm: "right-2", md: "right-3", lg: "right-4"}.each do |size, inset|
          render_inline(Component.new(size: size, value: "q")) do |search|
            search.with_trailing { scope_select }
          end

          assert_selector ".fp-search--with-trailing .fp-search__query > button.#{inset}"
        end
      end

      def test_round_trailing_keeps_the_round_modifier
        render_inline(Component.new(round: true)) do |search|
          search.with_trailing { scope_select }
        end

        assert_selector "div.fp-search.fp-search--round.fp-search--with-trailing"
        html = CGI.unescapeHTML(rendered_content)
        refute_includes html, "rounded-[var(--radius-full)]"
        refute_includes html, "rounded-[var(--search-input-radius)]"
      end

      def test_collapsible_trailing_keeps_a_square_toggle_and_the_slot_in_the_field
        render_inline(Component.new(collapsible: true, collapsed: false, round: true, id: "open-trailing")) do |search|
          search.with_trailing { scope_select }
        end

        assert_selector "div.fp-search--collapsible.fp-search--with-trailing.fp-search--round[data-fp-collapsed='false']"
        assert_selector "button.fp-search__toggle"
        assert_selector ".fp-search__field > .fp-search__icon"
        assert_selector ".fp-search__field > .fp-search__query > input"
        assert_selector ".fp-search__field > .fp-search__trailing > select[name='scope']"
        refute_selector ".fp-search__query .fp-search__icon"
      end

      def test_live_search_reads_trailing_controls_on_change
        render_inline(Component.new(items: [
          {title: "Buttons", url: "/demo/buttons", scope: "controls"}
        ])) do |search|
          search.with_trailing { scope_select }
        end

        assert_selector ".fp-search__trailing[data-flat-pack--search-target='trailing'][data-action='change->flat-pack--search#search']"
        items = JSON.parse(page.find("[data-flat-pack--search-items-value]")["data-flat-pack--search-items-value"])
        assert_equal "controls", items.first["scope"]
        assert_equal "Buttons", items.first["title"]
      end

      def test_local_items_keep_scalar_keys_and_drop_blanks_and_objects
        render_inline(Component.new(items: [
          {title: "Buttons", url: "/demo/buttons", scope: "controls", category: "ui", label: "Buttons", extra: {nested: true}, blank: ""}
        ]))

        items = JSON.parse(page.find("[data-flat-pack--search-items-value]")["data-flat-pack--search-items-value"])
        item = items.first
        assert_equal "controls", item["scope"]
        assert_equal "ui", item["category"]
        assert_equal "Buttons", item["label"]
        assert_equal "/demo/buttons", item["url"]
        refute item.key?("extra")
        refute item.key?("blank")
      end

      def test_trailing_without_live_search_is_markup_only
        render_inline(Component.new) do |search|
          search.with_trailing { scope_select }
        end

        assert_selector ".fp-search__trailing > select[name='scope']"
        refute_selector "[data-flat-pack--search-target='trailing']"
        refute_includes rendered_content, "flat-pack--search#"
      end

      def test_trailing_shell_reuses_search_tokens
        css = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css").read

        assert_includes css, ".fp-search--with-trailing:not(.fp-search--collapsible)"
        assert_includes css, "border-radius: var(--search-input-radius);"
        assert_includes css, "box-shadow: inset 0 0 0 2px var(--search-input-focus-ring-color);"
        assert_includes css, "border-left: 1px solid var(--search-input-border-color);"
        assert_includes css, "calc(var(--search-expanded-width) + 8rem)"
        assert_includes css, ".fp-search__input {\n  border-radius: var(--search-input-radius);\n}"
        assert_includes css, ".fp-search--modal .fp-search__toggle"
      end

      def test_default_render_is_not_modal
        render_inline(Component.new)

        refute_selector ".fp-search--modal"
        refute_includes rendered_content, "flat-pack--search-modal"
        refute_selector "[data-fp-modal-initial-focus]"
      end

      def test_modal_renders_icon_trigger_and_top_aligned_dialog
        render_inline(Component.new(modal: true, id: "phone-search", placeholder: "Find pages"))

        assert_selector "div#phone-search.fp-search.fp-search--modal[data-controller='flat-pack--search-modal']"
        assert_selector "button.fp-search__toggle[aria-label='Search'][aria-haspopup='dialog'][aria-expanded='false'][aria-controls='phone-search-dialog'][data-modal-id='phone-search-dialog']"
        assert_selector "#phone-search-dialog[data-controller='flat-pack--modal']"
        assert_selector "#phone-search-dialog .items-start"
        refute_selector "#phone-search-dialog .sm\\:items-center"
        assert_selector "#phone-search-dialog input#phone-search-field[name='q'][placeholder='Find pages'][data-fp-modal-initial-focus]"
        assert_selector "#phone-search-dialog .fp-search.max-w-none.flex-col.items-stretch"
        assert_selector "#phone-search-dialog .fp-search__query.relative input#phone-search-field"
        refute_selector "#phone-search-dialog .max-w-md"
        html = CGI.unescapeHTML(rendered_content)
        assert_includes html, "rounded-[var(--button-round-border-radius)]"
        refute_selector ".fp-search--collapsible"
      end

      def test_modal_live_results_render_in_flow
        render_inline(Component.new(
          modal: true,
          id: "live-modal-search",
          items: [{title: "Buttons", url: "/demo/buttons"}]
        ))

        dropdown = page.find("#live-modal-search-dialog [data-flat-pack--search-target='dropdown']")
        assert_includes dropdown[:class], "relative"
        refute_includes dropdown[:class], "absolute"
        refute_includes dropdown[:class], "overflow-hidden"
        results = page.find("#live-modal-search-dialog [data-flat-pack--search-target='results']")
        refute_includes results[:class].to_s, "max-h-72"
        refute_includes results[:class].to_s, "overflow-y-auto"
      end

      def test_modal_keeps_trailing_slot_and_submit_on_clear
        render_inline(Component.new(modal: true, submit_on_clear: true, id: "slot-modal")) do |search|
          search.with_trailing { scope_select }
        end

        assert_selector "#slot-modal-dialog .fp-search--with-trailing select[name='scope']"
        assert_selector "#slot-modal-dialog [data-flat-pack--search-input-submit-on-clear-value='true']"
      end

      def test_invalid_modal_raises
        error = assert_raises(ArgumentError) { Component.new(modal: :dialog) }

        assert_match "Invalid modal", error.message
      end

      def test_modal_and_collapsible_cannot_combine
        error = assert_raises(ArgumentError) { Component.new(modal: true, collapsible: true) }

        assert_match "modal: true cannot be combined with collapsible: true", error.message
      end

      private

      def scope_select
        '<select name="scope"><option value="">All</option><option value="controls">Controls</option></select>'.html_safe
      end
    end
  end
end
