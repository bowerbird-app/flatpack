# frozen_string_literal: true

require "test_helper"

class PagesDemoRoutesTest < ActionDispatch::IntegrationTest
  DEMO_PATHS = %w[
    /demo
    /demo/brand_theme
    /demo/brand_theme/dark
    /demo/buttons
    /demo/links
    /demo/buttons/pills
    /demo/buttons/segmented
    /demo/buttons/groups
    /demo/buttons/dropdowns
    /demo/buttons/trash
    /demo/buttons/copy
    /demo/billing
    /demo/billing/plan_summary
    /demo/billing/plan_picker
    /demo/billing/usage_meter
    /demo/billing/payment_method
    /demo/billing/invoice_list
    /demo/billing/status_alert
    /demo/forms
    /demo/forms/text_input
    /demo/forms/field_height
    /demo/forms/password_input
    /demo/forms/email_input
    /demo/forms/phone_input
    /demo/forms/search_input
    /demo/forms/url_input
    /demo/forms/text_area
    /demo/forms/number_input
    /demo/forms/date_input
    /demo/forms/date_range_input
    /demo/forms/date_time_input
    /demo/forms/time_input
    /demo/forms/file_input
    /demo/forms/image_input
    /demo/forms/checkbox
    /demo/forms/fieldset
    /demo/forms/radio_group
    /demo/forms/select
    /demo/forms/icon_picker
    /demo/forms/combobox
    /demo/collection_editor
    /demo/forms/nested_multiselect
    /demo/forms/switch
    /demo/forms/combined
    /demo/forms/unsaved_changes
    /demo/badges
    /demo/chips
    /demo/chip_groups
    /demo/color_swatches
    /demo/font_swatches
    /demo/overflow_row
    /demo/read_more
    /demo/collection
    /demo/stack
    /demo/cluster
    /demo/divider
    /demo/alerts
    /demo/notices
    /demo/cards
    /demo/cover
    /demo/cards/styles
    /demo/cards/media
    /demo/cards/composed
    /demo/cards/tones
    /demo/breadcrumbs
    /demo/navbar
    /demo/search
    /demo/picker
    /demo/sidebar_layout
    /demo/sidebar/basic
    /demo/sidebar/header
    /demo/sidebar/footer
    /demo/sidebar/badges
    /demo/sidebar/grouped
    /demo/sidebar/collapsible
    /demo/sidebar/collapsed
    /demo/sidebar/complete
    /demo/email/button
    /demo/email/card
    /demo/email/footer_links
    /demo/email/template_example
    /demo/modals
    /demo/modals/gallery_editor
    /demo/modals/header_nav
    /demo/modals/page_nav
    /demo/modals/page_nav/list
    /demo/modals/page_nav/kit
    /demo/modals/page_nav/packed
    /demo/drawer
    /demo/command_palette
    /demo/kbd
    /demo/skip_link
    /demo/stepper
    /demo/spinner
    /demo/popovers
    /demo/tooltips
    /demo/tabs
    /demo/tabs/pills
    /demo/tabs/stacked_pills
    /demo/toasts
    /demo/page_header
    /demo/page_title/display
    /demo/hero_title
    /demo/heading
    /demo/text
    /demo/type_scale
    /pages/hero/display
    /demo/section_title
    /demo/page_nav
    /demo/page_nav/carry
    /demo/page_nav/carry/next
    /demo/page_nav/carry/done
    /demo/text/content
    /demo/text/quote
    /demo/empty_state
    /demo/grid
    /demo/grid/movable_cards
    /demo/tile
    /demo/masonry
    /demo/collage
    /demo/motion
    /demo/backdrop
    /demo/backdrop/full
    /demo/page_layout
    /demo/page_transition
    /demo/overlay
    /demo/video_preview
    /demo/embed
    /demo/fab
    /demo/floating_frame
    /demo/floating_frame/page
    /demo/inline_edit
    /demo/pagination
    /demo/admin
    /demo/charts
    /demo/charts/types
    /demo/charts/composition
    /demo/charts/setup
    /demo/charts/default_filter
    /demo/modal_filter
    /demo/code_blocks
    /demo/avatars
    /demo/avatar_groups
    /demo/comments
    /demo/chat/demo
    /demo/chat/layout
    /demo/chat/panel
    /demo/chat/message_list
    /demo/chat/message_group
    /demo/chat/sent_message
    /demo/chat/received_message
    /demo/chat/file_message
    /demo/chat/link_card
    /demo/chat/images
    /demo/chat/system_message
    /demo/chat/inbox_row
    /demo/chat/attachment
    /demo/chat/date_divider
    /demo/chat/typing_indicator
    /demo/chat/composer
    /demo/carousel
    /demo/lightbox
    /demo/progress
    /demo/collapse
    /demo/accordion
    /demo/range_input
    /demo/skeletons
    /demo/list
    /demo/tree
    /demo/timeline
    /demo/timestamp
    /demo/local_time
    /demo/red_dot
    /demo/icons
    /demo/notification
    /mobile
    /mobile/bottom_nav
    /mobile/fab
  ].freeze

  test "unsaved changes demo wires the form controller and a default save button" do
    get "/demo/forms/unsaved_changes"

    assert_response :success
    assert_includes response.body, 'data-controller="flat-pack--unsaved-changes"'
    assert_includes response.body, 'data-flat-pack--unsaved-changes-target="submit"'
    assert_includes response.body, 'data-fp-style="default"'
    assert_includes response.body, "Save changes"
    assert_includes response.body, "Edit any field to see the Save button become primary."
    assert_equal 1, response.body.scan('data-flat-pack--unsaved-changes-unsaved-value="true"').size
    assert_includes response.body, 'id="starts-unsaved-form"'
    assert_includes response.body, ">Save<"
    assert_includes response.body, "These values came with the page. Save is primary until you save."
  end

  test "flash demo redirects with a notice and renders a toast" do
    get "/demo/flash", params: {as: "toast", key: "notice", return_to: "toasts"}

    assert_redirected_to "/demo/toasts?flash_as=toast"
    follow_redirect!

    assert_response :success
    assert_includes response.body, "Saved."
    assert_includes response.body, "fp-toast-region"
    assert_includes response.body, "flat-pack--toast"
    assert_includes response.body, "data-flat-pack--toast-timeout-value=\"5000\""
  end

  test "notice demo renders info, success, and a notice next to an alert" do
    get "/demo/notices"

    assert_response :success
    assert_includes response.body, "The take is in the library."
    assert_includes response.body, "The mix is still on this device."
    assert_includes response.body, "Nope. Try again."
    assert_includes response.body, "role=\"status\""
    assert_includes response.body, "role=\"alert\""
    assert_includes response.body, "flat-pack--alert#dismiss"
  end

  test "flash demo redirects with an alert and renders stacked alerts" do
    get "/demo/flash", params: {as: "alert", key: "both", return_to: "alerts"}

    assert_redirected_to "/demo/alerts?flash_as=alert"
    follow_redirect!

    assert_response :success
    assert_includes response.body, "Saved."
    assert_includes response.body, "Nope. Try again."
    assert_includes response.body, "gap-4"
    assert_includes response.body, "role=\"status\""
    assert_includes response.body, "role=\"alert\""
    refute_includes response.body, "fp-toast-region"
  end

  test "demo pages respond successfully" do
    DEMO_PATHS.each do |path|
      get path
      assert_response :success, "Expected #{path} to return success"
    end
  end

  test "dropdown demo shows host hooks and keep-open form" do
    get "/demo/buttons/dropdowns"

    assert_response :success
    assert_includes response.body, "Lists · 3"
    assert_includes response.body, "with_trigger_label"
    assert_includes response.body, "placement: :bottom_left"
    assert_select "[data-flat-pack--button-dropdown-placement-value='bottom_left'] #demo-add-to-list-menu[role='dialog']"
    assert_select "#demo-add-to-list-menu .fp-button-dropdown__form[data-flat-pack-dropdown-keep-open]:not([role])"
    refute_includes response.body, "role=\"none\""
    refute_includes response.body, "--dropdown-max-height: 384px"
    assert_includes response.body, "id=\"demo-long-dropdown-menu\""
    assert_select "svg.ms-auto"
    assert_includes response.body, "icon_position: :end"
    assert_select "[data-flat-pack-dropdown-keep-open='true']"
    assert_select "#demo-publish-row"
    assert_select "#demo-publish-status", text: "Draft"
    assert_select "#demo-publish-menu[role='menu'] form.contents[action='#{demo_buttons_dropdowns_publish_path}'][method='post'][data-turbo='true']", count: 2
    assert_select "#demo-publish-menu input[name='_method'][value='patch']", count: 2
    assert_select "#demo-publish-menu input[name='state'][value='live']", count: 1
    assert_select "#demo-publish-menu button[type='submit'][role='menuitem'][data-flat-pack-dropdown-keep-open='true']", text: "Publish"
    assert_select "#demo-publish-menu button[type='submit'][role='menuitem'][data-flat-pack-dropdown-keep-open='true']", text: "Unpublish"
    assert_select "#workspace-switcher-dropdown button[aria-haspopup='true'][aria-expanded='false']"
    assert_select "#workspace-switcher-dropdown span", text: "Northwind"
    assert_match(/max-md:sr-only">Northwind/, response.body)
    assert_select "#workspace-switcher-menu button[disabled]", text: /Ask an admin to add one/
    assert_select "#account-menu-dropdown button[aria-label='Account'][aria-haspopup='true'][aria-expanded='false']"
    assert_select "#account-menu-dropdown button[data-action='click->flat-pack--button-dropdown#toggle keydown.enter->flat-pack--button-dropdown#openFromKey keydown.space->flat-pack--button-dropdown#openFromKey']"
    assert_select "#account-menu-panel a[href='#account-menu']", text: "My profile"
    assert_select "#account-menu-panel form.contents[action='#{demo_buttons_dropdowns_sign_out_path}'][method='post']"
    assert_select "#account-menu-panel input[name='_method'][value='delete']"
    assert_select "#dropdown-share-modal a[href='https://example.com/docs'][target='_blank'][rel='noopener noreferrer']", text: "Open docs"
    assert_select "#dropdown-share-modal button[data-flat-pack--clipboard-text-value='https://example.com/takes/share'][data-flat-pack--clipboard-feedback-value='toast']", text: "Copy link"
    assert_select "#modal-header-collapse a.fp-menu-collapse__item[href='https://example.com/docs'][target='_blank'][rel='noopener noreferrer']", text: "Open docs"
    assert_select "#modal-header-collapse button.fp-menu-collapse__item[data-flat-pack--clipboard-text-value='https://example.com/takes/share']", text: "Copy link"
  end

  test "account menu sign out returns to the dropdown demo" do
    delete demo_buttons_dropdowns_sign_out_path

    assert_redirected_to demo_buttons_dropdowns_path(anchor: "account-menu")
    assert_equal "Signed out.", flash[:notice]
  end

  test "publish menu row updates the status and stays a turbo stream" do
    patch demo_buttons_dropdowns_publish_path, params: {state: "live"}, as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "demo-publish-status"
    assert_includes response.body, "Live"

    get "/demo/buttons/dropdowns"
    assert_select "#demo-publish-status", text: "Live"
  end

  test "date range input demo renders an optional preset name field" do
    get "/demo/forms/date_range_input"

    assert_response :success
    assert_includes response.body, "sitemap_period_preset"
    assert_includes response.body, "flat-pack--flatpack-date-picker-target=\"presetKeyField\""
  end

  test "fieldset demo names a group of fields" do
    get "/demo/forms/fieldset"

    assert_response :success
    assert_includes response.body, "<fieldset"
    assert_includes response.body, "<legend"
    assert_includes response.body, "Shipping address"
    assert_includes response.body, "Where should we send this order?"
    assert_includes response.body, "Add a street."
  end

  test "list demo renders orderable event listener example" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "Listen for Orderable Events"
    assert_includes response.body, "list:saved"
    assert_includes response.body, "list:error"
    assert_includes response.body, "id=\"orderable-list-stream\""
    assert_includes response.body, "orderable_response: :turbo_stream"
    assert_includes response.body, "data-flat-pack--list-orderable-orderable-response-value=\"turbo_stream\""
  end

  test "list demo renders key and value rows" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "<dl"
    assert_includes response.body, "flat-pack-list--key-value"
    assert_includes response.body, "--fp-list-key-width: 10rem"
    assert_includes response.body, "Guest code"
    assert_includes response.body, "morning-b"
    assert_includes response.body, "stack_below: :md"
    assert_includes response.body, "Session notes"
  end

  test "sidebar header demo shows a host version and the kit version" do
    get "/demo/sidebar/header"

    assert_response :success
    assert_includes response.body, "v2.4.0"
    assert_includes response.body, "v#{FlatPack::VERSION}"
  end

  test "list demo renders title and subtitle with kit type" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "Title and subtitle"
    assert_includes response.body, "fp-list-item-title"
    assert_includes response.body, "Take 3"
    assert_includes response.body, "Room tone, no talking."
    assert_includes response.body, "text-[length:var(--text-sm)]"
  end

  test "list demo renders ordered marker slots and icon steps" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "flat-pack-list"
    assert_includes response.body, "flat-pack-list-item-marker"
    assert_includes response.body, "Ordered with icons"
    assert_includes response.body, "Heat the pan"
  end

  test "list demo renders zero gap" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "Zero gap"
    assert_includes response.body, "spacing: :none"
  end

  test "list demo renders a divided list inside a card" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "In a card"
    assert_includes response.body, "id=\"divided-card\""
    assert_includes response.body, "id=\"card-menu\""
    assert_includes response.body, "flat-pack-list-divided"
    assert_includes response.body, "First take"
    assert_includes response.body, "Last take"
  end

  test "list demo renders a linked row with a menu beside it" do
    get "/demo/list"

    assert_response :success
    assert_select "#row-actions li.flat-pack-list-item--stretch", count: 3
    assert_select "#row-actions a.flat-pack-list-item-link", text: /Chorus/
    assert_select "#row-actions li > span.flat-pack-list-item-trailing", count: 3
    assert_select "#row-actions a.flat-pack-list-item-link .flat-pack-list-item-trailing", count: 0
    assert_select "#row-actions a.flat-pack-list-item-link button", count: 0
    assert_select "#row-actions .flat-pack-list-item-trailing button[aria-label='Actions for Chorus']"
  end

  test "list demo renders row alignment" do
    get "/demo/list"

    assert_response :success
    assert_includes response.body, "Row alignment"
    assert_includes response.body, "align: :center"
    assert_includes response.body, "items-center"
  end

  test "tables draggable demo renders event listener example" do
    get "/demo/tables/draggable"

    assert_response :success
    assert_includes response.body, "Listen for Table Events"
    assert_includes response.body, "table:reordered"
    assert_includes response.body, "flat-pack--table-sortable:saved"
  end

  test "tables basic demo renders filter and search control sections" do
    get "/demo/tables/basic"

    assert_response :success
    assert_includes response.body, "Table with Generic Filter Controls"
    assert_includes response.body, "Single Outer Frame with Multiple Table Controls"
    assert_includes response.body, "Search table rows..."
    assert_includes response.body, "Search both tables..."
  end

  test "avatars demo renders no tooltip example" do
    get "/demo/avatars"

    assert_response :success
    assert_includes response.body, "Avatar Tooltips (ERB)"
    assert_includes response.body, "No Tooltip"
    assert_includes response.body, "show_tooltip: false"
    assert_includes response.body, "On a shaded card"
    assert_includes response.body, "background: :surface"
    assert_includes response.body, "background: :primary"
  end

  test "modal filter demo renders inline filters table example" do
    get "/demo/modal_filter"

    assert_response :success
    assert_includes response.body, "Table Example with Inline Filters"
    assert_includes response.body, "Status"
    assert_includes response.body, "Category"
    assert_includes response.body, "Filter"
  end

  test "date input demo renders billing anchor date with native picker" do
    get "/demo/forms/date_input"

    assert_response :success
    assert_select "p[id^='birth_date_'][id$='_help_text']", text: "Future dates are not accepted for birth dates."
    assert_select "input[name='birth_date'][aria-describedby]"
    assert_includes response.body, "picker: :native"
    assert_includes response.body, "name: &quot;billing_anchor_date&quot;"
    assert_includes response.body, "component-method-variables-date_input-0"
  end

  test "date time input demo does not include the date range companion example" do
    get "/demo/forms/date_time_input"

    assert_response :success
    assert_includes response.body, "component-method-variables-date_time_input-0"
    refute_includes response.body, "Date Range Companion Example"
    refute_includes response.body, "component-method-variables-date_input-0"
  end

  test "nested multiselect demo renders controller example and sidebar link" do
    get "/demo/forms/nested_multiselect"

    assert_response :success
    assert_includes response.body, "Nested Multiselect"
    assert_includes response.body, 'data-controller="flat-pack--nested-multiselect"'
    assert_includes response.body, 'href="/demo/forms/nested_multiselect"'
    assert_includes response.body, "locations[]"
  end

  test "sidebar renders email section with new component links" do
    get "/demo/email/template_example"

    assert_response :success
    assert_includes response.body, "Email"
    assert_includes response.body, 'href="/demo/email/button"'
    assert_includes response.body, 'href="/demo/email/card"'
    assert_includes response.body, 'href="/demo/email/footer_links"'
    assert_includes response.body, 'href="/demo/email/template_example"'
  end

  test "admin demo renders pagination" do
    get "/demo/admin"

    assert_response :success
    assert_includes response.body, "Filter"
    assert_includes response.body, 'aria-label="Pagination"'
    assert_includes response.body, "?page=2"
  end

  test "buttons demo links to pill and group sibling pages" do
    get "/demo/buttons"

    assert_response :success
    assert_includes response.body, "Pill Buttons"
    assert_includes response.body, demo_buttons_pills_path
    assert_includes response.body, demo_buttons_groups_path
    assert_includes response.body, demo_buttons_segmented_path
    assert_includes response.body, demo_buttons_dropdowns_path
    assert_includes response.body, demo_buttons_trash_path
    assert_includes response.body, demo_buttons_copy_path
  end

  test "application layout sets viewport-fit cover" do
    get "/demo/buttons"

    assert_response :success
    assert_includes response.body, "viewport-fit=cover"
    assert_includes response.body, "Skip to content"
    assert_includes response.body, 'id="main"'
    assert_includes response.body, "demo-command-palette"
  end

  test "copy button demo renders string target and error examples" do
    get "/demo/buttons/copy"

    assert_response :success
    assert_includes response.body, "Copy Button"
    assert_includes response.body, "fp-copy-button"
    assert_includes response.body, 'id="copy-default"'
    assert_includes response.body, 'id="copy-error"'
    assert_includes response.body, "flat-pack--clipboard"
    assert_includes response.body, "copy-snippet"
  end

  test "trash button demo renders rest armed and row examples" do
    get "/demo/buttons/trash"

    assert_response :success
    assert_includes response.body, "Trash Button"
    assert_includes response.body, "fp-trash-button"
    assert_includes response.body, "data-fp-armed=\"true\""
    assert_includes response.body, "Harbour take"
    assert_includes response.body, "flat-pack--trash-button"
    assert_includes response.body, "trash-outlined-light"
    assert_includes response.body, "trash-outlined-dark"
    assert_includes response.body, "fp-trash-button--menu"
    assert_includes response.body, "data-turbo-frame=\"_top\""
  end

  test "buttons related demos render after theme tokens" do
    get "/demo/buttons"

    assert_response :success
    theme_at = response.body.index("id=\"theme-tokens\"")
    related_at = response.body.index("id=\"related-demos\"")

    assert theme_at, "expected Theme Tokens section"
    assert related_at, "expected Related demos section"
    assert_operator related_at, :>, theme_at
  end

  test "billing demo links to sibling billing pages" do
    get "/demo/billing"

    assert_response :success
    assert_includes response.body, "Billing Components"
    assert_includes response.body, demo_billing_plan_summary_path
    assert_includes response.body, demo_billing_plan_picker_path
    assert_includes response.body, demo_billing_usage_meter_path
    assert_includes response.body, demo_billing_payment_method_path
    assert_includes response.body, demo_billing_invoice_list_path
    assert_includes response.body, demo_billing_status_alert_path
    assert_includes response.body, "Plan Summary"
    assert_includes response.body, "Visa"
  end

  test "billing plan picker demo renders form columns padding and a custom footer" do
    get "/demo/billing/plan_picker"

    assert_response :success
    assert_includes response.body, "Subscribe"
    assert_includes response.body, "action=\"#{demo_billing_plan_picker_choose_path}\""
    assert_includes response.body, "Book a call"
    assert_includes response.body, "lg:grid-cols-4"
    assert_includes response.body, "data-fp-card-padding=\"lg\""
  end

  test "billing plan picker choose accepts the form" do
    post demo_billing_plan_picker_choose_path, params: {plan: "pro"}

    assert_redirected_to "#{demo_billing_plan_picker_path}#subscribe"
    follow_redirect!
    assert_includes response.body, "Pro it is."
  end

  test "billing plan summary demo renders status variants" do
    get "/demo/billing/plan_summary"

    assert_response :success
    assert_includes response.body, "Plan Summary"
    assert_includes response.body, demo_billing_path
    assert_includes response.body, "Active"
    assert_includes response.body, "Past due"
    assert_includes response.body, "Cancels at period end"
    assert_includes response.body, "Ends 1 Dec 2026"
    assert_includes response.body, "Changes to Basic on 1 Dec"
    assert_includes response.body, "Annual"
  end

  test "billing plan summary theme previews keep the requested theme" do
    get "/demo/billing/plan_summary?theme=default"

    assert_response :success
    assert_select "html:not([data-theme])"
    assert_select "body:not([data-controller])"
    assert_includes response.body, "Cancels at period end"

    get "/demo/billing/plan_summary?theme=rounded"

    assert_response :success
    assert_select "html[data-theme=rounded]"
    assert_select "body:not([data-controller])"
    assert_includes response.body, "Ends 1 Dec 2026"
  end

  test "collapse and accordion demos link to each other" do
    get "/demo/collapse"
    assert_response :success
    assert_includes response.body, demo_accordion_path

    get "/demo/accordion"
    assert_response :success
    assert_includes response.body, demo_collapse_path
  end

  test "pill buttons demo renders pill button examples" do
    get "/demo/buttons/pills"

    assert_response :success
    assert_includes response.body, "Pill Buttons"
    assert_includes response.body, "Same-page anchors without a reload"
    assert_includes response.body, 'data-controller="pill-buttons-demo"'
    assert_includes response.body, "pill-anchor-account"
    assert_includes response.body, 'data-action="pill-buttons-demo#activate"'
    assert_includes response.body, "/demo/tabs/pills#account"
    assert_includes response.body, "Team Members"
    assert_includes response.body, 'aria-current="page"'
    assert_includes response.body, "Flush or a track"
    assert_includes response.body, "track: true"

    get "/demo/tabs/pills"
    assert_response :success
    assert_includes response.body, "id=\"tabs-pill-flush\""
    assert_includes response.body, "id=\"tabs-pill-track-row\""
    assert_includes response.body, "track: true"
  end

  test "segmented and grouped button demos render examples" do
    get "/demo/buttons/segmented"

    assert_response :success
    assert_includes response.body, 'data-controller="segmented-buttons-demo"'
    assert_includes response.body, 'data-action="segmented-buttons-demo#activate"'
    assert_includes response.body, "indicator: :slide"
    assert_includes response.body, "flat-pack--slide-indicator"
    assert_includes response.body, 'data-action="segmented-buttons-demo#choose"'
    assert_includes response.body, "Showing"
    assert_includes response.body, 'aria-pressed="true"'
    assert_includes response.body, "The selected button uses the primary colour."
    assert_includes response.body, "The selected button matches a default button."
    assert_includes response.body, 'data-fp-style="primary"'
    assert_includes response.body, 'data-fp-style="default"'
    assert_includes response.body, 'data-fp-style="secondary"'
    assert_includes response.body, 'data-segmented-buttons-demo-active-style-value="primary"'
    assert_includes response.body, 'data-segmented-buttons-demo-active-style-value="default"'
    assert_includes response.body, 'data-segmented-buttons-demo-inactive-style-value="secondary"'
    assert_includes response.body, 'data-segmented-buttons-demo-active-press-class-value="fp-button-raised"'
    assert_includes response.body, 'data-segmented-buttons-demo-inactive-press-class-value="fp-button-flat"'
    refute_includes response.body, "active-classes-value"

    get "/demo/buttons/groups"

    assert_response :success
    assert_includes response.body, "Button Groups (Wrapped Together)"
    assert_includes response.body, "Left"
    assert_includes response.body, "Middle"
    assert_includes response.body, 'data-fp-style="primary"'
    assert_includes response.body, 'data-fp-style="secondary"'
    assert_includes response.body, 'data-segmented-buttons-demo-active-style-value="primary"'
    assert_includes response.body, 'data-segmented-buttons-demo-active-press-class-value="fp-button-raised"'
    assert_includes response.body, 'data-segmented-buttons-demo-inactive-press-class-value="fp-button-flat"'
    refute_includes response.body, "active-classes-value"
  end

  test "page nav demo renders icon-only navigation" do
    get "/demo/page_nav"

    assert_response :success
    assert_includes response.body, "Page Nav Component"
    assert_includes response.body, "flat-pack--page-nav#back"
    assert_includes response.body, heroicon_inner("x-mark")
    assert_includes response.body, heroicon_inner("plus")
  end

  test "demo shell keeps sidebar current item and scroll across visits" do
    get "/demo/sidebar/collapsible"

    assert_response :success
    assert_includes response.body, 'id="dummy-demo-sidebar"'
    assert_includes response.body, "data-turbo-permanent"
    assert_includes response.body, "function clearSidebarNav()"
    assert_includes response.body, "link.removeAttribute('aria-current')"
  end

  test "comments demo renders rich text composer examples" do
    get "/demo/comments"

    assert_response :success
    assert_includes response.body, "Rich Text Composer Variants"
    assert_includes response.body, "Rich text with toolbar"
    assert_includes response.body, "Rich text with bubble menu"
    assert_includes response.body, 'name="toolbar_comment[body]"'
    assert_includes response.body, 'name="bubble_comment[body]"'
    assert_includes response.body, 'data-controller="flat-pack--tiptap"'
  end

  test "collapse demo renders component variables tables" do
    get "/demo/collapse"

    assert_response :success
    assert_includes response.body, "Method Call"
    assert_includes response.body, "Variable"
    assert_includes response.body, "Accepts"
    assert_includes response.body, "Example"
    assert_includes response.body, "render FlatPack::Collapse::Component.new"
    assert_includes response.body, "left_slot"
    refute_includes response.body, "render FlatPack::Accordion::Component.new"
  end

  test "accordion demo renders accordion examples" do
    get "/demo/accordion"

    assert_response :success
    assert_includes response.body, "render FlatPack::Accordion::Component.new"
    assert_includes response.body, "Allow Multiple Open"
  end

  test "cards demo renders a featured cover example" do
    get "/demo/cards"

    assert_response :success
    assert_includes response.body, "Featured cover"
    assert_includes response.body, "fp-card--featured"
    assert_includes response.body, "data-fp-card-variant=\"featured\""
    assert_includes response.body, "Spring launch"
    assert_includes response.body, "Press kit: "
    assert_includes response.body, "Download kit"
    assert_includes response.body, "variant: :featured"
    assert_includes response.body, "fp-heading"
    share = response.body[/<button[^>]*aria-label="Share"[^>]*>.*?<\/button>/m]
    heart = response.body[/<button[^>]*aria-label="Add to list"[^>]*>.*?<\/button>/m]
    assert_includes share, 'data-fp-style="secondary"'
    assert_includes heart, 'data-fp-style="secondary"'
    assert_includes share, heroicon_inner("share")
    assert_includes heart, heroicon_inner("heart")
    assert_includes share, "h-[var(--button-round-size-md)]"
    assert_includes heart, "h-[var(--button-round-size-md)]"
    refute_includes share, 'data-fp-style="ghost"'
    assert_includes response.body, "Body align"
    assert_includes response.body, "fp-card--body-center"
    assert_includes response.body, "fp-card--body-end"
    assert_includes response.body, "body_align: :center"
    assert_includes response.body, "Harbour stool"
    assert_includes response.body, "fp-card--horizontal"
    assert_includes response.body, "data-fp-card-variant=\"horizontal\""
    assert_includes response.body, "variant: :horizontal"
    assert_includes response.body, "Side by side"
  end

  test "cards media demo renders media gallery example" do
    get "/demo/cards/media"

    assert_response :success
    assert_includes response.body, "Media Gallery Cards"
    assert_includes response.body, "IMG_4985.HEIC"
    assert_includes response.body, "View details for IMG_5644.HEIC"
    assert_includes response.body, "Select IMG_4985.HEIC"
    assert_includes response.body, "Edit IMG_4985.HEIC"
    assert_includes response.body, "Delete IMG_4985.HEIC"
    assert_includes response.body, "group-hover:opacity-100"
    assert_includes response.body, "has-[:checked]:ring-2"
    assert_includes response.body, "ring-[var(--color-primary)]"
    refute_includes response.body, "ring-indigo-600"
    refute_includes response.body, "ring-indigo-500"
    refute_includes response.body, "dark:ring-offset-gray-950"
    refute_includes response.body, "outline-black/5"
    assert_includes response.body, 'class="flex-1 overflow-hidden pointer-events-none px-3 py-2"'
    refute_includes response.body, "p-[var(--card-padding-md)] flex-1 overflow-hidden pointer-events-none px-3 py-2"
    assert_includes response.body, "&quot;style&quot; =&gt; &quot;background-color: transparent&quot;"
    refute_includes response.body, "style: &quot;background-color: transparent&quot;"
    assert_includes response.body, "Actions on hover"
    assert_includes response.body, "media.hover_actions"
    assert_includes response.body, "Cover actions"
    assert_includes response.body, "group/media"
    assert_includes response.body, "data-fp-card-media-part=\"hover-actions\""
    assert_includes response.body, "[@media(hover:hover)]:opacity-0"
    assert_includes response.body, "focus-within:opacity-100"
    assert_includes response.body, "id=\"card-media-image-radius\""
    assert_includes response.body, "fp-media-radius-lg"
    assert_includes response.body, "id=\"card-media-radius-lg\""
  end

  test "text area demo keeps the lazy tiptap addon off the entrypoint" do
    application = File.read(Rails.root.join("app/javascript/application.js"))
    refute_includes application, "tiptap_lazy_addon"
    assert_includes File.read(Rails.root.join("app/javascript/tiptap_demo_addons.js")), 'registerTiptapAddon("tiptap-image"'

    get "/demo/forms/text_area"

    assert_response :success
    assert_includes response.body, "tiptap_lazy_addon"
    assert_includes response.body, "lazy-highlight"
    assert_includes response.body, 'name="notes[body]"'
  end

  test "dummy importmap includes tiptap package pins" do
    importmap = File.read(Rails.root.join("config/importmap.rb"))

    assert_includes importmap, 'pin "@tiptap/core", to: "https://esm.sh/@tiptap/core@#{TIPTAP_VERSION}#{TIPTAP_CORE_DEPS}"'
    assert_includes importmap, 'pin "@tiptap/extension-bubble-menu", to: "https://esm.sh/@tiptap/extension-bubble-menu@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}"'
    assert_includes importmap, 'pin "@tiptap/extension-table-of-contents", to: "https://esm.sh/@tiptap/extension-table-of-contents@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}"'
    assert_includes importmap, 'pin "tiptap_lazy_addon", to: "tiptap_lazy_addon.js", preload: false'
    refute_includes importmap, "?external="
  end

  test "chat message group demo reveals times and last-message status" do
    get "/demo/chat/message_group"

    assert_response :success
    assert_includes response.body, "fp-chat-timestamp-reveal"
    assert_includes response.body, "flat-pack--chat-timestamp-reveal"
    assert_includes response.body, "Posted. Hover me for the time."
    assert_includes response.body, "Sent 2:30 PM"
    assert_includes response.body, "data-flat-pack-chat-group-status"

    page = Nokogiri::HTML(response.body)
    default_panel = page.at_css("#times-default")
    reveal_panel = page.at_css("#times-light")

    assert default_panel
    assert reveal_panel
    refute_includes default_panel.to_html, "fp-chat-timestamp-reveal"
    refute_includes default_panel.to_html, "Sent 2:30 PM"
    assert_includes default_panel.to_html, "Can you glance at the launch notes?"
    assert_includes reveal_panel.to_html, "fp-chat-timestamp-reveal"
    assert_includes reveal_panel.to_html, "Sent 2:30 PM"
  end

  test "chat layout demo renders a named height token" do
    get "/demo/chat/layout"

    assert_response :success
    assert_includes response.body, "Named height"
    assert_includes response.body, "h-[32rem]"
    assert_includes response.body, "height: :md"
  end

  test "chat demo keeps composer visible in full-height panel" do
    get "/demo/chat/demo"

    assert_response :success
    assert_includes response.body, "id=\"chat-demo-panel\""
    assert_includes response.body, "class=\"block h-full\""
    assert_includes response.body, "data-controller=\"flat-pack--chat-sender\""
    assert_includes response.body, "modal-id=\"chat-picker-images\""
    assert_includes response.body, "modal-id=\"chat-picker-files\""
    assert_includes response.body, "id=\"chat-picker-images\""
    assert_includes response.body, "id=\"chat-picker-files\""
    assert_includes response.body, "flat-pack:picker:confirm@document-&gt;flat-pack--chat-sender#handlePickerConfirm"
    assert_includes response.body, "data-flat-pack--chat-sender-optimistic-endpoint-value=\"/demo/chat_groups/"
    assert_includes response.body, "data-flat-pack--chat-sender-picker-ids-value=\"[&quot;chat-picker-images&quot;,&quot;chat-picker-files&quot;]\""
  end

  test "tooltips demo uses dummy app default icon variant" do
    get "/demo/tooltips"

    assert_response :success
    assert_includes response.body, heroicon_inner("link")
    assert_includes response.body, 'stroke-width="var(--icon-stroke-width, 1.5)"'
    assert_includes response.body, 'viewBox="0 0 24 24"'
  end

  test "chips demo includes removable callback example" do
    get "/demo/chips"

    assert_response :success
    assert_includes response.headers["Cache-Control"], "no-store"
    assert_includes response.body, 'id="removable-failed-callback-chips-container"'
    assert_includes response.body, 'data-flat-pack--chip-remove-url-value="/demo/chips/remove_callback"'
    assert_includes response.body, 'data-flat-pack--chip-remove-method-value="get"'
    assert_includes response.body, "data-flat-pack--chip-remove-params-value="
    assert_includes response.body, "&quot;tag&quot;:&quot;ruby&quot;,&quot;source&quot;:&quot;chips_demo&quot;"
    assert_includes response.body, "&quot;tag&quot;:&quot;rails&quot;,&quot;source&quot;:&quot;chips_demo&quot;"
    assert_includes response.body, 'data-flat-pack--chip-remove-method-value="post"'
    assert_includes response.body, "&quot;fail&quot;:true"
    assert_includes response.body, 'data-controller="flat-pack--chip-tag-input"'
    assert_includes response.body, "keydown-&gt;flat-pack--chip-tag-input#handleKeydown"
    assert_includes response.body, 'data-flat-pack--chip-tag-input-target="template"'
    assert_includes response.body, 'data-flat-pack--chip-tag-input-auto-submit-value="true"'
    assert_includes response.body, 'data-flat-pack--chip-tag-input-add-url-value="/demo/chips/add_callback"'
    assert_includes response.body, "&quot;mode&quot;:&quot;auto&quot;"
    assert_includes response.body, "&quot;tag&quot;:&quot;frontend&quot;,&quot;source&quot;:&quot;chips_demo_local&quot;"
    assert_includes response.body, "&quot;tag&quot;:&quot;api&quot;,&quot;source&quot;:&quot;chips_demo_auto&quot;"
    assert_includes response.body, "&quot;tag&quot;:&quot;__TAG_VALUE__&quot;,&quot;source&quot;:&quot;chips_demo_auto&quot;"
  end

  test "chip add callback endpoint accepts get and post" do
    get "/demo/chips/add_callback", params: {text: "API Platform", value: "api-platform", source: "chips_demo"}

    assert_response :success
    assert_includes response.headers["Cache-Control"], "no-store"
    assert_equal({"ok" => true, "method" => "GET", "params" => {"text" => "API Platform", "value" => "api-platform", "source" => "chips_demo"}}, JSON.parse(response.body))

    post "/demo/chips/add_callback", params: {text: "API Platform", value: "api-platform", source: "chips_demo"}, as: :json

    assert_response :success
    assert_includes response.headers["Cache-Control"], "no-store"
    assert_equal({"ok" => true, "method" => "POST", "params" => {"text" => "API Platform", "value" => "api-platform", "source" => "chips_demo"}}, JSON.parse(response.body))
  end

  test "chip add callback endpoint can reject an addition" do
    post "/demo/chips/add_callback", params: {text: "Blocked", value: "blocked", source: "chips_demo", fail: true}, as: :json

    assert_response :unprocessable_entity
    assert_equal({"ok" => false, "error" => "Add denied", "params" => {"text" => "Blocked", "value" => "blocked", "source" => "chips_demo"}}, JSON.parse(response.body))
  end

  test "chip removal callback endpoint accepts get and post" do
    get "/demo/chips/remove_callback", params: {tag: "ruby", source: "chips_demo"}

    assert_response :success
    assert_includes response.headers["Cache-Control"], "no-store"
    assert_equal({"ok" => true, "method" => "GET", "params" => {"tag" => "ruby", "source" => "chips_demo"}}, JSON.parse(response.body))

    post "/demo/chips/remove_callback", params: {tag: "ruby", source: "chips_demo"}, as: :json

    assert_response :success
    assert_includes response.headers["Cache-Control"], "no-store"
    assert_equal({"ok" => true, "method" => "POST", "params" => {"tag" => "ruby", "source" => "chips_demo"}}, JSON.parse(response.body))
  end

  test "chip removal callback endpoint can reject a removal" do
    post "/demo/chips/remove_callback", params: {tag: "ruby", source: "chips_demo", fail: true}, as: :json

    assert_response :unprocessable_entity
    assert_equal({"ok" => false, "error" => "Removal denied", "params" => {"tag" => "ruby", "source" => "chips_demo"}}, JSON.parse(response.body))
  end

  test "dummy layouts load the compiled application stylesheet" do
    get "/"

    assert_response :success
    assert_includes response.body, 'href="/assets/application-'
    assert_includes response.body, 'href="/assets/flat_pack/variables-'
    refute_includes response.body, 'href="/assets/tailwind-'
  end

  test "standalone chat message meta demo route is not exposed" do
    get "/demo/chat/message_meta"

    assert_response :not_found
  end

  test "picker demo renders reusable picker component examples" do
    get "/demo/picker"

    assert_response :success
    assert_includes response.body, "Required Data"
    assert_includes response.body, "Local items array"
    assert_includes response.body, "Remote search JSON"
    assert_includes response.body, "name</code> is required"
    assert_includes response.body, "signed_id: &quot;blob-signed-id-123&quot;"
    assert_includes response.body, "record_id: 42"
    assert_includes response.body, "&quot;kind&quot;: &quot;record&quot;"
    assert_includes response.body, "Open Local Picker"
    assert_includes response.body, "Open Auto-Confirm Picker"
    assert_includes response.body, "Open Image Picker"
    assert_includes response.body, "Open Folder Picker"
    assert_includes response.body, "Search Visibility"
    assert_includes response.body, "Explicit Hard Off"
    assert_includes response.body, "Thresholded Local Search"
    assert_includes response.body, "Built-in Form Submission"
    assert_includes response.body, "Items Height"
    assert_includes response.body, "items-height-min-content"
    assert_includes response.body, "items-height-max-content"
    assert_includes response.body, "items-height-fixed-height"
    assert_includes response.body, "searchable: false"
    assert_includes response.body, "minimum_searchable: 5"
    assert_includes response.body, "picker-demo-code-required-data-local-items"
    assert_includes response.body, "picker-demo-code-search-visibility-erb"
    assert_includes response.body, "picker-demo-code-field-output-erb"
    assert_includes response.body, "View ERB Code"
    assert_includes response.body, "View Controller Code"
    assert_includes response.body, "id=\"picker-demo-local\""
    assert_includes response.body, "id=\"picker-demo-built-in-form\""
    assert_includes response.body, "id=\"picker-demo-inline\""
    assert_includes response.body, "Flush Shell"
    assert_includes response.body, "id=\"picker-demo-flush\""
    assert_includes response.body, "id=\"toolbar\""
    assert_includes response.body, "id=\"picker-demo-toolbar\""
    assert_includes response.body, "data-flat-pack-picker-toolbar-row"
    assert_includes response.body, "picker-demo-code-toolbar-erb"
    assert_includes response.body, ">Upload<"
    assert_includes response.body, "variant: :flush"
    assert_includes response.body, "picker-demo-code-flush-erb"
    assert_includes response.body, "data-flat-pack-picker-variant=\"flush\""
    assert_includes response.body, "id=\"picker-demo-searchable-off\""
    assert_includes response.body, "id=\"picker-demo-minimum-searchable\""
    assert_includes response.body, "id=\"picker-demo-items-height-min\""
    assert_includes response.body, "id=\"picker-demo-items-height-max\""
    assert_includes response.body, "id=\"picker-demo-items-height-fixed\""
    assert_includes response.body, "id=\"picker-demo-images\""
    assert_includes response.body, "id=\"picker-demo-remote\""
    assert_includes response.body, "id=\"picker-demo-auto-confirm\""
    assert_includes response.body, "id=\"picker-demo-folders\""
    assert_includes response.body, "id=\"picker-demo-field\""
    assert_includes response.body, "id=\"picker-demo-empty-local\""
    assert_includes response.body, "id=\"picker-demo-empty-remote\""
    assert_includes response.body, "data-flat-pack-picker-empty-slot=\"true\""
    assert_includes response.body, "Nothing in the drawer"
    assert_includes response.body, "Add an asset"
    assert_includes response.body, "picker.with_empty"
    assert_includes response.body, "id=\"picker-inline-selected-field\""
    assert_includes response.body, "id=\"picker-auto-confirm-field\""
    assert_includes response.body, "id=\"picker-folder-field\""
    assert_includes response.body, "data-controller=\"picker-demo\""
    assert_includes response.body, "id=\"picker-demo-inline\""
    assert_includes response.body, "output_target: &quot;#picker-inline-selected-field&quot;"
    assert_includes response.body, "accepted_kinds: [:image]"
    assert_includes response.body, "output_target: &quot;#picker-auto-confirm-field&quot;"
    assert_includes response.body, "accepted_kinds: [:record]"
    assert_includes response.body, "output_target: &quot;#picker-folder-field&quot;"
    assert_includes response.body, "output_target: &quot;#picker-selected-assets-field&quot;"
    assert_includes response.body, "value_path: &quot;payload.record_id&quot;"
    assert_includes response.body, "demo_picker_submissions_path"
    assert_includes response.body, "modal: true"
    assert_includes response.body, "confirm_label: &quot;Use Inline Selection&quot;"
    assert_includes response.body, "results_layout: :grid"
    assert_includes response.body, "confirm_label: &quot;Use Asset&quot;"
    assert_includes response.body, "confirm_label: &quot;Use Folder&quot;"
    assert_includes response.body, "confirm_label: &quot;Store Selection&quot;"
    assert_includes response.body, "items_height: &quot;min-content&quot;"
    assert_includes response.body, "items_height: &quot;max-content&quot;"
    assert_includes response.body, "items_height: &quot;240px&quot;"
    assert_includes response.body, "selection_mode: :single"

    assert_select "#picker-demo-auto-confirm .mt-4.flex.items-center.justify-end.gap-2", count: 0
    assert_select "#picker-demo-auto-confirm button", text: "Use Asset", count: 0
    assert_select "#picker-demo-items-height-min .mt-4.flex.items-center.justify-end.gap-2", count: 1
    assert_select "#picker-demo-items-height-min button", text: "Close", count: 1
    assert_select "#picker-demo-items-height-min button", text: "Use Asset", count: 1
    assert_select "#picker-demo-flush.border-0.bg-transparent.shadow-none.rounded-none.p-0"
  end

  test "picker built-in form submission redirects back with controller params" do
    post "/demo/picker_submissions", params: {
      picker_assignment: {
        folder_record_id: "42"
      }
    }

    assert_redirected_to "/demo/picker#built-in-form"

    follow_redirect!
    assert_response :success
    assert_includes response.body, "Last Controller Payload"
    assert_includes response.body, "params[:picker_assignment][:folder_record_id]"
    assert_includes response.body, ">42<"
  end

  test "picker results pages follow next_page and stop at the end" do
    get "/demo/picker_results", params: {page: 1}

    assert_response :success
    first_page = JSON.parse(response.body)
    assert_equal 4, first_page.fetch("items").length
    assert_equal 2, first_page.dig("pagination", "next_page")

    get "/demo/picker_results"
    assert_equal first_page.fetch("items").map { |item| item.fetch("id") }, JSON.parse(response.body).fetch("items").map { |item| item.fetch("id") }

    get "/demo/picker_results", params: {page: 2}
    second_page = JSON.parse(response.body)
    assert_equal 4, second_page.fetch("items").length
    assert_equal 3, second_page.dig("pagination", "next_page")
    refute_equal first_page.fetch("items").map { |item| item.fetch("id") }, second_page.fetch("items").map { |item| item.fetch("id") }

    get "/demo/picker_results", params: {page: 8}
    last_page = JSON.parse(response.body)
    assert_equal 2, last_page.fetch("items").length
    assert_nil last_page.dig("pagination", "next_page")
  end

  test "picker page documents the remote page contract" do
    get "/demo/picker"

    assert_response :success
    assert_includes response.body, "picker-demo-remote-pages"
    assert_includes response.body, "search_mode: :remote"
    assert_includes response.body, "&quot;next_page&quot;: 2"
    assert_includes response.body, "pagination: { next_page: next_page }"
  end

  test "picker error endpoint fails until the query is hero" do
    get "/demo/picker"

    assert_response :success
    assert_includes response.body, "id=\"picker-demo-error-fallback\""
    assert_includes response.body, "id=\"picker-demo-error-slot\""
    assert_includes response.body, "Unable to load items"
    assert_includes response.body, "Nothing came back"
    assert_includes response.body, "data-flat-pack-picker-error-slot=\"true\""
    assert_includes response.body, "picker.with_error"
    assert_includes response.body, "demo_picker_results_error_path"

    get "/demo/picker_results_error"
    assert_response :internal_server_error

    get "/demo/picker_results_error", params: {q: "hero", kinds: "image,file,record"}
    assert_response :success
    labels = JSON.parse(response.body).fetch("items").map { |item| item.fetch("label") }
    assert_includes labels, "Homepage Hero"
  end

  test "picker results endpoint supports record kinds" do
    get "/demo/picker_results", params: {q: "brand", kinds: "record"}

    assert_response :success

    body = JSON.parse(response.body)
    assert_equal ["record"], body.fetch("items").map { |item| item.fetch("kind") }.uniq

    item = body.fetch("items").first
    assert_equal "Brand Assets", item.fetch("label")
    assert_equal "/Marketing/Brand Assets", item.fetch("path")
    assert_equal "Folder", item.fetch("badge")
    assert_equal({"record_type" => "Folder", "record_id" => 42}, item.fetch("payload"))
  end

  test "text input demo variable table includes value option" do
    get "/demo/forms/text_input"

    assert_response :success
    assert_includes response.body, ">value</td>"
    assert_includes response.body, "value: &quot;john.doe&quot;"
  end

  test "legacy inputs demo redirects to forms" do
    get "/demo/inputs"

    assert_redirected_to "/demo/forms"
  end

  test "text input demo includes help text in rendered examples and code snippets" do
    get "/demo/forms/text_input"

    assert_response :success
    assert_includes response.body, "help_text"
  end

  test "page title display demo renders cover titles" do
    get "/demo/page_title/display"

    assert_response :success
    assert_includes response.body, "fp-display"
    assert_includes response.body, "Northlight"
    assert_includes response.body, "A press kit for the Northlight collection"
    assert_includes response.body, "Stills, credits, and download packs"
    refute_includes response.body, "lg:text-6xl"
  end

  test "type scale demo shows 6xl 7xl 8xl and display" do
    get "/demo/type_scale"

    assert_response :success
    assert_includes response.body, "text-6xl"
    assert_includes response.body, "text-7xl"
    assert_includes response.body, "text-8xl"
    assert_includes response.body, "fp-display"
    assert_includes response.body, "3.75rem / 60px"
    assert_includes response.body, "4.5rem / 72px"
    assert_includes response.body, "6rem / 96px"
  end

  test "heading demo keeps level independent of size" do
    get "/demo/heading"

    assert_response :success
    assert_includes response.body, "fp-heading"
    assert_includes response.body, ">Verify your email</h2>"
    assert_includes response.body, ">Message sent</h1>"
    assert_includes response.body, ">Clip stats</h2>"
    assert_includes response.body, ">Heading H1</h1>"
    assert_includes response.body, ">Heading H6</h6>"
    assert_includes response.body, "fp-heading--2xl"
    assert_includes response.body, "fp-heading--lg"
    assert_includes response.body, "fp-heading--5xl"
    refute_includes response.body, "fp-section-title\">Verify your email"
  end

  test "text demo renders size ink and inline span" do
    get "/demo/text"

    assert_response :success
    assert_includes response.body, "fp-text"
    assert_includes response.body, "We sent a link to your inbox."
    assert_includes response.body, "The link expires in 30 minutes."
    assert_includes response.body, ">Saved</span>"
    assert_includes response.body, "text-[var(--surface-muted-content-color)]"
    assert_includes response.body, "text-[var(--color-primary)]"
    assert_includes response.body, "fp-heading"
  end

  test "hero title demo renders every size and wrapping copy" do
    get "/demo/hero_title"

    assert_response :success
    assert_includes response.body, "fp-hero-title--md"
    assert_includes response.body, "fp-hero-title--lg"
    assert_includes response.body, "fp-hero-title--xl"
    assert_includes response.body, "fp-hero-title--xxl"
    assert_includes response.body, "fp-display"
    assert_includes response.body, "font-size: var(--type-display-size)"
    assert_includes response.body, "A press kit for the Northlight collection"
    assert_includes response.body, "Northlight collection"
    assert_includes response.body, "title_size"
    refute_includes response.body, "lg:text-6xl"
  end

  test "hero display demo uses display size" do
    get "/pages/hero/display"

    assert_response :success
    assert_includes response.body, "fp-display"
    assert_includes response.body, "font-size: var(--type-display-size)"
    assert_includes response.body, "A press kit for the Northlight collection"
    refute_includes response.body, "lg:text-6xl"
  end

  test "page header demo includes all page title heading variants" do
    get "/demo/page_header"

    assert_response :success
    assert_includes response.body, ">Heading Variant H1</h1>"
    assert_includes response.body, ">Heading Variant H2</h2>"
    assert_includes response.body, ">Heading Variant H3</h3>"
    assert_includes response.body, ">Heading Variant H4</h4>"
    assert_includes response.body, ">Heading Variant H5</h5>"
    assert_includes response.body, ">Heading Variant H6</h6>"
    assert_includes response.body, "--page-title-h1-size"
    assert_includes response.body, "--page-title-h6-size"
    assert_includes response.body, "fp-display"
    assert_includes response.body, "A press kit for the Northlight collection"
    assert_includes response.body, "--display-size"
  end

  test "text content demo renders long-form marketing copy" do
    get "/demo/text/content"

    assert_response :success
    assert_includes response.body, ">Content</h1>"
    assert_includes response.body, ">A Mastered Workflow</h1>"
    assert_includes response.body, "fp-content"
    assert_includes response.body, "One-Click Distribution."
    assert_includes response.body, "No Publisher? No Problem."
    refute_includes response.body, "class=\"mt-2 text-4xl"
    assert_includes response.body, "Body is 18px."
    assert_includes response.body, ">content</td>"
    assert_includes response.body, ">h1 / p / ul</td>"
    assert_includes response.body, "**system_arguments"
  end

  test "range input demo variable table includes full option set" do
    get "/demo/range_input"

    assert_response :success
    assert_includes response.body, ">min</td>"
    assert_includes response.body, ">max</td>"
    assert_includes response.body, ">step</td>"
    assert_includes response.body, ">variant</td>"
    assert_includes response.body, ">start_icon</td>"
    assert_includes response.body, ">end_icon</td>"
    assert_includes response.body, ">ticks</td>"
    assert_includes response.body, ">preview_target</td>"
    assert_includes response.body, ">sample</td>"
    assert_includes response.body, "**system_arguments"
    assert_includes response.body, "fp-range-input-ticks"
    assert_includes response.body, "fp-range-input-sample"
    assert_includes response.body, "fp-range-input-tick"
    assert_includes response.body, "Aa"
    assert_includes response.body, "Embiggen"
  end

  test "notification demo renders the notification component examples" do
    get "/demo/notification"

    assert_response :success
    assert_includes response.body, "Notification Component"
    assert_includes response.body, "Badge states"
    assert_includes response.body, "Recent notifications"
    assert_includes response.body, "Plain inbox"
    assert_includes response.body, "style: :plain"
    assert_includes response.body, "Host row"
    assert_includes response.body, "data-controller=\"flat-pack--popover\""
    assert_includes response.body, "data-controller=\"flat-pack--timestamp\""
    assert_includes response.body, "Rollup notifications"
    assert_includes response.body, "flat-pack--notification-rollup"
    assert_includes response.body, "Build artifact uploaded"
    assert_includes response.body, "Build delivered"
    assert_includes response.body, "Code Example"
    assert_includes response.body, "rollup_notifications = ["
    assert_includes response.body, "See all notifications"
    assert_includes response.body, "9+"
    assert_includes response.body, "Short list"
    assert_includes response.body, "max-height: 9rem"
    assert_includes response.body, "Payment received"
    assert_includes response.body, "Studio invoice 1842 was paid."
    assert_includes response.body, "Invite accepted"
    assert_includes response.body, "Riley joined the session."
  end

  test "popover demo renders a wider gap" do
    get "/demo/popovers"

    assert_response :success
    assert_includes response.body, "Wider gap"
    assert_includes response.body, "data-flat-pack--popover-gap-value=\"28\""
    assert_includes response.body, "data-flat-pack--popover-gap-value=\"12\""
  end

  test "popover demo renders a capped height" do
    get "/demo/popovers"

    assert_response :success
    assert_includes response.body, "Capped height"
    assert_includes response.body, "max-height: 9rem"
  end

  test "red dot demo renders helper utility examples and helpers section" do
    get "/demo/red_dot"

    assert_response :success
    assert_includes response.body, "Red Dot Utility"
    assert_includes response.body, "Basic Usage"
    assert_includes response.body, "Theme And Positioning"
    assert_includes response.body, "fp-red-dot"
    assert_includes response.body, "Helpers"
    assert_includes response.body, "Local Time"
    assert_includes response.body, "Red Dot"
    assert_includes response.body, 'href="/demo/local_time"'
    assert_includes response.body, 'href="/demo/red_dot"'
  end

  test "progress demo variable table includes core options" do
    get "/demo/progress"

    assert_response :success
    assert_includes response.body, ">value</td>"
    assert_includes response.body, ">style</td>"
    assert_includes response.body, ">size</td>"
    assert_includes response.body, "show_label: true"
    assert_includes response.body, "Theme Tokens"
    assert_includes response.body, "--surface-muted-background-color"
    assert_includes response.body, "--color-success-background-color"
  end

  test "lightbox demo renders one gallery, a single photo, a button, and a carousel" do
    get "/demo/lightbox"

    assert_response :success
    assert_includes response.body, "data-flat-pack--lightbox-group-value=\"wall\""
    assert_includes response.body, "data-flat-pack-lightbox-group=\"wall\""
    assert_includes response.body, "data-flat-pack-lightbox-index=\"2\""
    assert_includes response.body, "Open the harbour"
    assert_includes response.body, "data-flat-pack--lightbox-group-value=\"poster\""
    assert_includes response.body, "fp-masonry"
    assert_includes response.body, "data-flat-pack--carousel-target=\"thumbStrip\""
    assert_includes response.body, "thumbs: true"
    assert_includes response.body, "data-flat-pack--carousel-target=\"lightboxToggle\""
    assert_includes response.body, "FlatPack::Media::Component"
  end

  test "carousel demo renders lightbox control and footer counter copy" do
    get "/demo/carousel"

    assert_response :success
    assert_includes response.body, "data-flat-pack--carousel-target=\"counter\""
    assert_includes response.body, "data-flat-pack--carousel-target=\"lightboxToggle\""
    assert_includes response.body, "The slide count now sits in the bottom-right footer beside the dot navigation."
    assert_includes response.body, "Single Slide Example"
    assert_includes response.body, "With only one slide, the carousel keeps the content and lightbox expand button but skips the chevron controls, dot navigation, and slide count."
  end

  test "search demo variable table includes full option set" do
    get "/demo/search"

    assert_response :success
    assert_includes response.body, ">placeholder</td>"
    assert_includes response.body, ">name</td>"
    assert_includes response.body, ">value</td>"
    assert_includes response.body, ">search_url</td>"
    assert_includes response.body, ">items</td>"
    assert_includes response.body, ">max_width</td>"
    assert_includes response.body, ">min_characters</td>"
    assert_includes response.body, ">debounce</td>"
    assert_includes response.body, ">no_results_text</td>"
    assert_includes response.body, ">round</td>"
    assert_includes response.body, ">modal</td>"
    assert_includes response.body, "**system_arguments"
  end

  test "search demo shows local catalog before remote JSON" do
    get "/demo/search"

    assert_response :success
    assert_includes response.body, "Local catalog"
    assert_includes response.body, "data-flat-pack--search-items-value"
    assert_includes response.body, "Try form, accordion, or chart..."
    assert_includes response.body, "Toolbar"
    assert_includes response.body, "id=\"toolbar-search\""
    assert_includes response.body, "id=\"modal-live-search\""
    assert_includes response.body, "id=\"modal-form-search\""
    assert_includes response.body, "data-fp-grow=\"start\""
    assert_includes response.body, "data-fp-collapsed=\"false\""
    assert_includes response.body, "value=\"lamps\""
    assert_includes response.body, "id=\"round-toolbar-search\""
    assert_includes response.body, "id=\"round-field-search\""
    assert_includes response.body, "fp-search--round"
    assert_includes response.body, "Remote JSON"
    assert_includes response.body, "data-flat-pack--search-url-value=\"/demo/search_results\""
  end

  test "select demo uses overflow-visible card for searchable dropdowns" do
    get "/demo/forms/select"

    assert_response :success
    assert_includes response.body, "flat-pack-select-trigger"
    assert_includes response.body, "overflow-visible"
  end

  test "chat demo inbox renders compact chat group avatar clusters" do
    get "/demo/chat/demo"

    assert_response :success
    assert_includes response.body, 'data-flat-pack-chat-record="true"'
    assert_includes response.body, 'data-flat-pack-chat-record-direction="incoming"'
    assert_includes response.body, "Footer links were re-ordered per legal review."
    assert_includes response.body, "data-chat-group-inbox-avatar=\"true\""
    assert_includes response.body, "data-max-visible-avatars=\"2\""
  end

  test "chat link card demo renders linked and unavailable cards" do
    get "/demo/chat/link_card"

    assert_response :success
    assert_includes response.body, "Help centre"
    assert_includes response.body, "Unavailable"
    assert_includes response.body, "data-flat-pack-chat-link-card"
    assert_includes response.body, "data-flat-pack-chat-group"
  end

  test "chat file message demo exposes real file download links" do
    get "/demo/chat/file_message"

    assert_response :success
    assert_includes response.body, "/demo/chat/files/launch-plan"
    assert_includes response.body, "/demo/chat/files/qa-checklist"
  end

  test "chat file download returns attachment content" do
    get "/demo/chat/files/launch-plan"

    assert_response :success
    assert_equal "application/pdf", response.media_type
    assert_includes response.headers["Content-Disposition"], "attachment"
    assert_includes response.headers["Content-Disposition"], "launch-plan.pdf"
    assert_includes response.body, "Demo launch plan PDF"
  end

  test "legacy chat image demo routes redirect to consolidated images page" do
    get "/demo/chat/image_message"

    assert_redirected_to "/demo/chat/images"

    get "/demo/chat/image_deck"

    assert_redirected_to "/demo/chat/images"
  end

  test "chat images demo renders single-image and carousel examples" do
    get "/demo/chat/images"

    assert_response :success
    assert_includes response.body, "Chat::Images"
    assert_includes response.body, "Single Image Attachment"
    assert_includes response.body, "Gallery Using Carousel"
    assert_includes response.body, "data-controller=\"flat-pack--carousel\""
    assert_includes response.body, "Expand image"
    assert_equal 30, response.body.scan('data-flat-pack--carousel-target="slide"').size
    assert_equal 13, response.body.scan('data-flat-pack--carousel-target="thumb"').size
  end

  test "chat inbox row demo renders reusable row examples" do
    get "/demo/chat/inbox_row"

    assert_response :success
    assert_includes response.body, "Chat::InboxRow"
    assert_includes response.body, "Design Team"
    assert_includes response.body, "data-chat-group-inbox-avatar=\"true\""
    assert_includes response.body, "+2"
  end

  test "carousel page renders rebuilt component demo" do
    get "/demo/carousel"

    assert_response :success
    assert_includes response.body, "Carousel Component"
    assert_includes response.body, "Basic Carousel"
    assert_includes response.body, "Carousel with Thumbnails and Autoplay"
    assert_includes response.body, "Fade Transition"
    assert_includes response.body, "data-controller=\"flat-pack--carousel\""
    assert_includes response.body, "Examples for Basic Carousel"
    assert_includes response.body, ">Variable</th>"
    assert_includes response.body, ">Accepts</th>"
    assert_includes response.body, ">Example</th>"
    assert_includes response.body, "Theme Tokens"
    assert_includes response.body, "--carousel-viewport-background-color"
    assert_includes response.body, 'aria-label="Linked cards"'
    assert_includes response.body, 'data-flat-pack--carousel-items-per-view-desktop-value="4"'
    assert_includes response.body, 'data-flat-pack--carousel-items-per-view-tablet-value="2"'
    assert_includes response.body, 'data-flat-pack--carousel-items-per-view-mobile-value="1"'
    assert_includes response.body, 'href="/demo/buttons"'
  end

  test "sidebar includes carousel demo entry" do
    get "/demo/carousel"

    assert_response :success
    assert_includes response.body, "Carousel"
    assert_includes response.body, "/demo/carousel"
    refute_includes response.body, "/demo/carousel/images"
  end

  test "search results returns empty array for blank query" do
    get "/demo/search_results", params: {q: "   "}

    assert_response :success
    payload = JSON.parse(response.body)
    assert_equal [], payload["results"]
  end

  test "search results rank form pages ahead of tables" do
    get "/demo/search_results", params: {q: "form"}

    assert_response :success
    payload = JSON.parse(response.body)
    titles = payload.fetch("results").map { |entry| entry["title"] }

    assert titles.first.to_s.downcase.include?("form")
    refute_equal "Tables", titles.first
  end

  test "search results returns matching entries" do
    get "/demo/search_results", params: {q: "button"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"].to_s.include?("Button") }
  end

  test "search results include movable cards grid entry" do
    get "/demo/search_results", params: {q: "movable cards"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"].to_s.include?("Grid: Movable Cards") }
  end

  test "search results include sidebar section pages like themes and timeline" do
    get "/demo/search_results", params: {q: "ocean theme"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"] == "Ocean theme" }

    get "/demo/search_results", params: {q: "timeline"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"] == "Timeline" }

    get "/demo/search_results", params: {q: "folder tree"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"] == "Tree" }
  end

  test "search results include accordion and chart composition pages" do
    get "/demo/search_results", params: {q: "accordion"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"] == "Accordion" }

    get "/demo/search_results", params: {q: "composition"}

    assert_response :success
    payload = JSON.parse(response.body)
    assert payload["results"].any? { |entry| entry["title"].to_s.include?("Composition") }
  end

  test "top nav includes live demo search" do
    get "/demo"

    assert_response :success
    assert_includes response.body, "Search demo pages..."
    assert_match(/data-controller="[^"]*flat-pack--search[^"]*"/, response.body)
    assert_includes response.body, "data-flat-pack--search-items-value"
    assert_includes response.body, "Accordion"
    assert_includes response.body, heroicon_inner("magnifying-glass")
    assert_includes response.body, "-translate-y-0.5"
    refute_includes response.body, "data-flat-pack--search-url-value=\"/demo/search_results\""
  end

  test "form demo submission endpoints redirect" do
    post "/demo/forms/create"
    assert_redirected_to demo_forms_path

    patch "/demo/forms/update"
    assert_redirected_to demo_forms_path

    put "/demo/forms/update"
    assert_redirected_to demo_forms_path

    delete "/demo/forms/destroy"
    assert_redirected_to demo_forms_path
  end
end
