# frozen_string_literal: true

require "ostruct"
require "pagy"
require "pagy/extras/array"

class PagesController < ApplicationController
  include Pagy::Backend

  PAGINATION_INFINITE_LOAD_DELAY_SECONDS = 3
  MODAL_FILTER_LOAD_DELAY_SECONDS = 3
  SORTABLE_TABLE_LOAD_DELAY_SECONDS = 3
  PICKER_RESULTS_PAGE_SIZE = 4
  PICKER_RESULTS_PAGE_DELAY_SECONDS = 0.8

  DEMO_CHAT_FILE_DOWNLOADS = {
    "launch-plan" => {
      filename: "launch-plan.pdf",
      content_type: "application/pdf",
      body: <<~PDF
        %PDF-1.4
        1 0 obj
        << /Type /Catalog >>
        endobj
        Demo launch plan PDF for FlatPack chat file message previews.
      PDF
    },
    "qa-checklist" => {
      filename: "qa-checklist.csv",
      content_type: "text/csv",
      body: <<~CSV
        item,status,owner
        Release smoke test,complete,QA
        Accessibility spot check,in_progress,Design Systems
        Production sign-off,pending,Release Team
      CSV
    }
  }.freeze

  PAGE_LAYOUT_VARIANTS = %w[plain float article login].freeze
  PAGE_LAYOUT_THEMES = {"light" => nil, "dark" => "dark", "rounded" => "rounded"}.freeze
  PUBLISH_STATUSES = {
    "draft" => {label: "Draft", style: :secondary},
    "published" => {label: "Published", style: :success}
  }.freeze
  PLAN_SUMMARY_THEMES = {"default" => nil, "rounded" => "rounded"}.freeze
  TILE_THEMES = {"default" => nil, "rounded" => "rounded"}.freeze
  CARD_MEDIA_THEMES = TILE_THEMES

  DEMO_THEME_TOKEN_MAPPINGS = [
    {action: /\Abuttons(_.*)?\z/, title: "Buttons", patterns: [/\A--button-/]},
    {action: /\Alinks\z/, title: "Links", patterns: [/\A--button-/]},
    {action: /\Aalerts\z/, title: "Alerts", patterns: [/\A--alert-/]},
    {action: /\Anotices\z/, title: "Notice", patterns: [/\A--alert-/]},
    {action: /\Abadges\z/, title: "Badges", patterns: [/\A--badge-/]},
    {action: /\Achips\z/, title: "Chips", patterns: [/\A--chip-/]},
    {action: /\Achip_groups\z/, title: "Chip Groups", patterns: [/\A--chip-/]},
    {action: /\Acolor_swatches\z/, title: "Color Swatches", patterns: [/\A--color-swatch-/]},
    {action: /\Afont_swatches\z/, title: "Font Swatches", patterns: [/\A--font-swatch-/]},
    {action: /\Aoverflow_row\z/, title: "Overflow Row", patterns: [/\A--overflow-row-/]},
    {action: /\Astack\z/, title: "Stack", patterns: [/\A--stack-gap-/]},
    {action: /\Acluster\z/, title: "Cluster", patterns: [/\A--stack-gap-/]},
    {action: /\Aread_more\z/, title: "Read more", patterns: [/\A--read-more-/]},
    {action: /\Acards(_.*)?\z/, title: "Cards", patterns: [/\A--card-/]},
    {action: /\Ahero_title/, title: "Hero Title", patterns: [/\A--hero-title-/, /\A--display-/]},
    {action: /\Aheading\z/, title: "Heading", patterns: [/\A--(font-|text-|surface-content|surface-muted-content|color-primary)/]},
    {action: /\Atext\z/, title: "Text", patterns: [/\A--(font-|text-|surface-content|surface-muted-content|color-primary)/]},
    {action: /\Ahero(_.*)?\z/, title: "Hero", patterns: [/\A--hero-/]},
    {action: /\Atype_scale\z/, title: "Type", patterns: [/\A--(font-|text-|leading-|display-)/]},
    {action: /\Abreadcrumbs\z/, title: "Breadcrumbs", patterns: [/\A--breadcrumb-/]},
    {action: /\Anavbar\z/, title: "Top Nav", patterns: [/\A--top-nav-/]},
    {action: /\Asidebar(_.*)?\z/, title: "Sidebar", patterns: [/\A--sidebar-/]},
    {action: /\Amodals\z/, title: "Modals", patterns: [/\A--modal-/]},
    {action: /\Adrawer\z/, title: "Drawer", patterns: [/\A--drawer-/]},
    {action: /\Aempty_state\z/, title: "Empty state", patterns: [/\A--empty-state-/]},
    {action: /\Acommand_palette\z/, title: "Command palette", patterns: [/\A--modal-/, /\A--kbd-/]},
    {action: /\Akbd\z/, title: "Keyboard", patterns: [/\A--kbd-/]},
    {action: /\Askip_link\z/, title: "Skip link", patterns: [/\A--skip-link-/]},
    {action: /\Astepper\z/, title: "Stepper", patterns: [/\A--stepper-/]},
    {action: /\Aprogress\z/, title: "Progress", patterns: [/\A--progress-/]},
    {action: /\Aspinner\z/, title: "Spinner", patterns: []},
    {action: /\Apopovers\z/, title: "Popovers", patterns: [/\A--popover-/]},
    {action: /\Atooltips\z/, title: "Tooltips", patterns: [/\A--tooltip-/]},
    {action: /\Atabs(_.*)?\z/, title: "Tabs", patterns: [/\A--tabs-/]},
    {action: /\Atoasts\z/, title: "Toasts", patterns: [/\A--toast-/]},
    {action: /\Atext_content\z/, title: "Content", patterns: [/\A--content-/]},
    {action: /\Atext_quote\z/, title: "Quote", patterns: [/\A--quote-/]},
    {action: /\Acode_blocks\z/, title: "Code Blocks", patterns: [/\A--code-block-/]},
    {action: /\Acarousel\z/, title: "Carousel", patterns: [/\A--carousel-/]},
    {action: /\Apicker\z/, title: "Picker", patterns: [/\A--picker-/]},
    {action: /\Aavatars\z/, title: "Avatars", patterns: [/\A--avatar-/]},
    {action: /\Aavatar_groups\z/, title: "Avatar Groups", patterns: [/\A--avatar-/]},
    {action: /\Acomments\z/, title: "Comments", patterns: [/\A--comments-/]},
    {action: /\Achat(_.*)?\z/, title: "Chat", patterns: [/\A--chat-/]},
    {action: /\Atables(_.*)?\z/, title: "Table", patterns: [/\A--table-/]},
    {action: /\Aforms_radio_group\z/, title: "Form Controls & Radio Group", patterns: [/\A--form-control-/, /\A--color-swatch-/]},
    {action: /\Aforms(_.*)?\z/, title: "Form Controls", patterns: [/\A--form-control-/]},
    {action: /\Arange_input\z/, title: "Range Input", patterns: [/\A--range-/]},
    {action: /\Aforms_switch\z/, title: "Form Controls & Switch", patterns: [/\A--form-control-/, /\A--switch-/]},
    {action: /\Aforms_checkbox\z/, title: "Form Controls & Checkbox", patterns: [/\A--form-control-/, /\A--checkbox-/]},
    {action: /\Acollapse\z/, title: "Collapse", patterns: [/\A--collapse-/]},
    {action: /\Aaccordion\z/, title: "Accordion", patterns: [/\A--accordion-/]},
    {action: /\Acharts(_.*)?\z/, title: "Charts", patterns: [/\A--chart-/]},
    {action: /\Askeletons\z/, title: "Skeleton", patterns: [/\A--skeleton-/]},
    {action: /\Atimeline\z/, title: "Timeline", patterns: [/\A--timeline-/]},
    {action: /\Alist\z/, title: "List", patterns: [/\A--list-item-/, /\A--list-marker-/]},
    {action: /\Anotification\z/, title: "Notification", patterns: [/\A--popover-/, /\A--list-item-/]},
    {action: /\Atree\z/, title: "Tree", patterns: []},
    {action: /\Afab\z/, title: "FAB", patterns: [/\A--fab-/]},
    {action: /\Ainline_edit\z/, title: "Inline Edit", patterns: [/\A--inline-edit-/]},
    {action: /\Amotion\z/, title: "Motion", patterns: [/\A--motion-/, /\A--reveal-stagger\z/]}
  ].freeze

  before_action :load_table_demo_data, only: %i[tables_basic tables_sortable tables_draggable]
  before_action :load_demo_theme_tokens

  # Actions with dynamic data that must not be fully cached
  UNCACHED_ACTIONS = %i[
    picker search_results picker_results picker_results_error pagination_infinite charts_composition charts_default_filter
    modal_filter
    comments admin chat_demo chips chip_add_callback chip_remove_callback
    tables_basic tables_sortable local_time
    forms_unsaved_changes
    buttons_trash buttons_trash_destroy
    fab
    flash_demo
  ].freeze

  FLASH_DEMO_PAGES = %w[alerts notices toasts].freeze
  FLASH_DEMO_MODES = %w[alert toast].freeze
  FLASH_DEMO_KEYS = %w[notice alert both].freeze

  before_action :serve_from_page_cache, except: UNCACHED_ACTIONS
  after_action :write_to_page_cache, except: UNCACHED_ACTIONS
  before_action :disable_http_cache, only: %i[chips chip_add_callback chip_remove_callback]
  before_action :disable_http_cache, if: :flash_preview_request?

  def demo
    @component_index = cached_component_index
  end

  def brand_theme
    @body_theme = (params[:tone] == "dark") ? "featured-in-dark" : "featured-in"
  end

  def buttons
  end

  def buttons_archive
    redirect_to demo_buttons_path(anchor: "form-submit"), status: :see_other, notice: "Archived."
  end

  def links
  end

  def buttons_pills
  end

  def buttons_segmented
  end

  def buttons_groups
  end

  def buttons_dropdowns
    @publish_state = (session[:demo_publish_state] == "live") ? "live" : "draft"
  end

  def buttons_dropdowns_publish
    @publish_state = (params[:state].to_s == "live") ? "live" : "draft"
    session[:demo_publish_state] = @publish_state

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to demo_buttons_dropdowns_path(anchor: "publish"), status: :see_other }
    end
  end

  def buttons_dropdowns_sign_out
    redirect_to demo_buttons_dropdowns_path(anchor: "account-menu"), status: :see_other, notice: "Signed out."
  end

  def buttons_dropdown_status
    choice = PUBLISH_STATUSES[params[:status].to_s] || PUBLISH_STATUSES.fetch("draft")
    @publish_status_style = choice[:style]
    @publish_status_label = choice[:label]

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to demo_buttons_dropdowns_path(anchor: "publish-status") }
    end
  end

  def buttons_copy
  end

  def buttons_trash
    @tracks = [
      OpenStruct.new(id: 1, name: "Harbour take", added_on: "9 Oct"),
      OpenStruct.new(id: 2, name: "Piano sketch", added_on: "8 Oct"),
      OpenStruct.new(id: 3, name: "Voice memo", added_on: "7 Oct")
    ]
  end

  def buttons_trash_destroy
    redirect_to demo_buttons_trash_path, status: :see_other, notice: "It's gone."
  end

  def billing
  end

  def billing_plan_summary
    return unless PLAN_SUMMARY_THEMES.key?(params[:theme].to_s)

    @plan_summary_theme = PLAN_SUMMARY_THEMES.fetch(params[:theme].to_s)
    @plan_summary_theme_preview = true
    render layout: "fullpage"
  end

  def billing_plan_picker
  end

  def billing_plan_picker_choose
    names = {"basic" => "Basic", "pro" => "Pro"}
    chosen = names[params[:plan].to_s]
    notice = chosen ? "#{chosen} it is." : "Pick a plan."
    redirect_to demo_billing_plan_picker_path(anchor: "subscribe"), status: :see_other, notice: notice
  end

  def billing_usage_meter
  end

  def billing_payment_method
  end

  def billing_invoice_list
  end

  def billing_status_alert
  end

  def tables_basic
  end

  def tables_empty
  end

  def tables_sortable
    delay_sortable_table_load
  end

  def tables_draggable
  end

  def tables_reorder
    unless demo_table_rows_table_exists?
      render json: {
        ok: false,
        error: "demo_table_rows table is missing. Run `bin/rails db:migrate` in test/dummy.",
        version: "0"
      }, status: :service_unavailable
      return
    end

    payload = reorder_payload
    scope = payload[:scope].presence || {list_key: DemoTableRow::DEFAULT_LIST_KEY}

    rows = DemoTableRow.where(scope)

    result = Ordering::ReorderService.call(
      relation: rows,
      items: payload[:items],
      strategy: payload[:strategy],
      version: payload[:version]
    )

    if result[:ok]
      render json: {
        ok: true,
        resource: payload[:resource],
        strategy: result[:strategy],
        scope: scope,
        version: result[:version],
        items: result[:items]
      }
    else
      render json: {
        ok: false,
        error: result[:error],
        version: demo_table_version(scope)
      }, status: result[:status]
    end
  rescue Ordering::ReorderService::InvalidPayload => e
    render json: {ok: false, error: e.message}, status: :unprocessable_entity
  end

  def list_reorder
    item_id = params[:moving_recording_id].presence || params[:id].presence
    target_position = params[:target_position].presence || params[:position].presence
    stream = request.format.turbo_stream?

    raise KeyError if item_id.blank? || target_position.blank?

    if stream
      saved_at = Time.current.strftime("%H:%M:%S")
      position = target_position.to_i
      render_list_reorder_stream("Saved at #{saved_at}. Now at position #{position}.")
    else
      render json: {
        ok: true,
        item: {id: item_id.to_s, position: target_position.to_i},
        method: request.method
      }
    end
  rescue KeyError
    if stream
      render_list_reorder_stream("Could not save that order.", status: :unprocessable_entity)
    else
      render json: {ok: false, error: "Invalid list reorder payload"}, status: :unprocessable_entity
    end
  end

  def admin
    @admin_stats = [
      {label: "Total Revenue", value: "$84,320", change: "+12.5%", trend: :up, icon: :dashboard},
      {label: "Active Users", value: "3,842", change: "+8.1%", trend: :up, icon: :users},
      {label: "Open Tickets", value: "128", change: "-4.3%", trend: :down, icon: :alert}
    ]

    admin_user_templates = [
      {name: "Alice Johnson", email: "alice@example.com", role: "Admin", status: "Active"},
      {name: "Bob Smith", email: "bob@example.com", role: "Editor", status: "Active"},
      {name: "Carol White", email: "carol@example.com", role: "Viewer", status: "Active"},
      {name: "David Lee", email: "david@example.com", role: "Admin", status: "Active"},
      {name: "Eva Martinez", email: "eva@example.com", role: "Editor", status: "Active"},
      {name: "Frank Brown", email: "frank@example.com", role: "Viewer", status: "Inactive"},
      {name: "Grace Kim", email: "grace@example.com", role: "Admin", status: "Active"},
      {name: "Henry Davis", email: "henry@example.com", role: "Editor", status: "Active"},
      {name: "Iris Chen", email: "iris@example.com", role: "Viewer", status: "Active"},
      {name: "James Wilson", email: "james@example.com", role: "Admin", status: "Pending"},
      {name: "Karen Taylor", email: "karen@example.com", role: "Editor", status: "Active"},
      {name: "Liam Moore", email: "liam@example.com", role: "Viewer", status: "Active"}
    ]

    @admin_users = Array.new(24) do |i|
      template = admin_user_templates[i % admin_user_templates.length]
      email_local, email_domain = template[:email].split("@", 2)

      OpenStruct.new(
        id: i + 1,
        name: template[:name],
        email: "#{email_local}+#{i + 1}@#{email_domain}",
        role: template[:role],
        status: template[:status],
        joined_at: (i * 15 + 5).days.ago.strftime("%b %d, %Y")
      )
    end

    @admin_pagy, @admin_users = pagy_array(@admin_users, items: 10)
  end

  def badges
  end

  def chips
  end

  def chip_groups
  end

  def color_swatches
  end

  def font_swatches
  end

  def overflow_row
  end

  def read_more
  end

  def divider
  end

  def chip_add_callback
    if ActiveModel::Type::Boolean.new.cast(params[:fail])
      render json: {
        ok: false,
        error: "Add denied",
        params: {
          text: params[:text],
          value: params[:value],
          source: params[:source]
        }
      }, status: :unprocessable_entity
      return
    end

    render json: {
      ok: true,
      method: request.method,
      params: {
        text: params[:text],
        value: params[:value],
        source: params[:source]
      }
    }
  end

  def chip_remove_callback
    if ActiveModel::Type::Boolean.new.cast(params[:fail])
      render json: {
        ok: false,
        error: "Removal denied",
        params: {
          tag: params[:tag],
          source: params[:source]
        }
      }, status: :unprocessable_entity
      return
    end

    render json: {
      ok: true,
      method: request.method,
      params: {
        tag: params[:tag],
        source: params[:source]
      }
    }
  end

  def alerts
  end

  def notices
  end

  def flash_demo
    page = params[:return_to].to_s
    page = "alerts" unless FLASH_DEMO_PAGES.include?(page)
    mode = params[:as].to_s
    key = params[:key].to_s

    unless FLASH_DEMO_MODES.include?(mode) && FLASH_DEMO_KEYS.include?(key)
      redirect_to demo_alerts_path
      return
    end

    write_flash_demo(key)
    redirect_to public_send(:"demo_#{page}_path", flash_as: mode)
  end

  def forms
    # Display forms page
  end

  def forms_text_input
  end

  def forms_field_height
  end

  def forms_password_input
  end

  def forms_email_input
  end

  def forms_phone_input
    @html_theme = "" if params[:theme].to_s == "default"
  end

  def forms_phone_input_create
    @phone_submission = {
      number: params[:phone].to_s,
      country: params[:phone_country].to_s
    }
    render :forms_phone_input
  end

  def forms_search_input
  end

  def forms_url_input
  end

  def forms_text_area
  end

  def forms_text_area_submit
    @body = params.dig(:article, :body).to_s
    @body_format = params.dig(:article, :body_format).presence || "html"
    render :forms_text_area
  end

  def forms_number_input
  end

  def forms_date_input
  end

  def forms_date_range_input
  end

  def forms_date_time_input
  end

  def forms_time_input
  end

  def forms_file_input
  end

  def forms_image_input
  end

  def forms_checkbox
  end

  def forms_fieldset
  end

  def forms_radio_group
  end

  def forms_select
  end

  def forms_icon_picker
  end

  def forms_combobox
  end

  def forms_combobox_options
    query = params[:q].to_s.strip.downcase
    if query == "err"
      head :bad_gateway
      return
    end

    options = [
      {label: "Federation Square", value: "fed-square", subtitle: "Melbourne VIC", city: "melbourne"},
      {label: "Sydney Opera House", value: "opera-house", subtitle: "Sydney NSW", city: "sydney"},
      {label: "Story Bridge", value: "story-bridge", subtitle: "Brisbane QLD", city: "brisbane"},
      {label: "Kings Park", value: "kings-park", subtitle: "Perth WA", city: "perth"},
      {label: "Rundle Mall", value: "rundle-mall", subtitle: "Adelaide SA", city: "adelaide"}
    ]

    results = if query.blank?
      []
    else
      options.select { |option|
        "#{option[:label]} #{option[:subtitle]}".downcase.include?(query)
      }.first(10)
    end

    region = params[:region].to_s.presence || "any"
    render json: {
      items: results.map { |option|
        {
          label: option[:label],
          value: option[:value],
          subtitle: option[:subtitle],
          data: {city: option[:city], region: region}
        }
      }
    }
  end

  def forms_select_options
    query = params[:q].to_s.strip.downcase

    options = [
      {label: "Alice Johnson", value: "alice-johnson", icon: "user"},
      {label: "Bob Smith", value: "bob-smith", icon: "user"},
      {label: "Carla Gomez", value: "carla-gomez", icon: "user"},
      {label: "David Nguyen", value: "david-nguyen", icon: "user"},
      {label: "Ethan Brown", value: "ethan-brown", icon: "user"},
      {label: "Fatima Ali", value: "fatima-ali", icon: "user"},
      {label: "Grace Lee", value: "grace-lee", icon: "user"}
    ]

    results = if query.blank?
      []
    else
      options.select { |option| option[:label].downcase.include?(query) }.first(10)
    end

    render json: {
      items: results.map { |option|
        option.merge(icon_svg: select_option_icon_svg(option[:icon]))
      }
    }
  end

  def forms_nested_multiselect
  end

  def forms_switch
  end

  def forms_combined
  end

  def forms_unsaved_changes
  end

  def forms_unsaved_changes_save
    flash[:notice] = "Changes saved."
    redirect_to demo_forms_unsaved_changes_path
  end

  def forms_create
    # Handle POST form submission
    flash[:notice] = "Form submitted successfully with POST method"
    redirect_to demo_forms_path
  end

  def forms_update
    # Handle PATCH/PUT form submission
    flash[:notice] = "Form submitted successfully with #{request.method} method"
    redirect_to demo_forms_path
  end

  def forms_destroy
    # Handle DELETE form submission
    flash[:notice] = "Form submitted successfully with DELETE method"
    redirect_to demo_forms_path
  end

  def navbar
    render template: "pages/header_row", layout: "fullpage" if params[:example] == "header"
  end

  def search
  end

  def picker
    @picker_demo_items = picker_demo_items
    @picker_form_submission = flash[:picker_form_submission].presence
  end

  def picker_submissions
    picker_assignment = params.require(:picker_assignment).permit(:folder_record_id)

    flash[:picker_form_submission] = picker_assignment.to_h
    redirect_to demo_picker_path(anchor: "built-in-form"), notice: "Picker form submitted successfully"
  end

  def search_results
    query = params[:q].to_s.strip.downcase

    if query.blank?
      render json: {results: []}
      return
    end

    results = DemoCatalog.search(query)

    render json: {results: results}
  end

  def picker_results
    query = params[:q].to_s.strip.downcase
    kinds = params[:kinds].to_s.split(",").map(&:strip).presence
    page = params[:page].to_i
    page = 1 if page < 1

    results = picker_results_catalog
    if kinds.present?
      results = results.select { |item| kinds.include?(item[:kind].to_s) }
    end

    if query.present?
      results = results.select do |item|
        [item[:label], item[:name], item[:content_type], item[:kind], item[:description], item[:path], item[:badge], item[:meta]].compact.any? { |value| value.to_s.downcase.include?(query) }
      end
    end

    offset = (page - 1) * PICKER_RESULTS_PAGE_SIZE
    page_items = results.drop(offset).first(PICKER_RESULTS_PAGE_SIZE)
    next_page = ((offset + page_items.length) < results.length) ? page + 1 : nil

    delay_picker_results_page if page > 1

    render json: {
      items: page_items.map { |item| picker_item_payload(item) },
      pagination: {next_page: next_page}
    }
  end

  def picker_results_error
    if params[:q].to_s.strip.casecmp("hero").zero?
      picker_results
      return
    end

    head :internal_server_error
  end

  def sidebar_layout
  end

  def sidebar_basic
  end

  def sidebar_header
  end

  def sidebar_footer
  end

  def sidebar_badges
  end

  def sidebar_grouped
  end

  def sidebar_collapsible
  end

  def sidebar_collapsed
  end

  def sidebar_complete
  end

  def sidebar_section_title
  end

  def email_button
  end

  def email_card
  end

  def email_footer_links
  end

  def email_template_example
  end

  def cards
  end

  def cover
  end

  def cards_styles
  end

  def cards_media
    theme = params[:theme].to_s
    return if theme.blank?
    return unless CARD_MEDIA_THEMES.key?(theme)

    @html_theme = CARD_MEDIA_THEMES.fetch(theme)
  end

  def cards_composed
  end

  def cards_tones
  end

  def breadcrumbs
  end

  def modals
  end

  def drawer
  end

  def command_palette
  end

  def kbd
  end

  def skip_link
  end

  def stepper
  end

  def spinner
  end

  def icons
  end

  def popovers
  end

  def tooltips
  end

  def tabs
  end

  def tabs_pills
  end

  def tabs_stacked_pills
  end

  def toasts
  end

  def page_header
  end

  def page_title_display
    render layout: "fullpage"
  end

  def hero_title
  end

  def type_scale
  end

  def heading
  end

  def text
  end

  def section_title
  end

  def page_nav
  end

  def text_content
  end

  def text_quote
  end

  def empty_state
  end

  def collection
  end

  def stack
  end

  def cluster
  end

  def grid
    @products = Array.new(12) do |i|
      OpenStruct.new(
        id: i + 1,
        name: "Product #{i + 1}",
        price: rand(10..100),
        description: "Description for product #{i + 1}"
      )
    end
  end

  def grid_two_columns
  end

  def grid_movable_cards
    ensure_demo_movable_cards!

    @movable_cards = with_demo_database([]) {
      demo_table_rows_table_exists? ? DemoTableRow.where(list_key: movable_cards_list_key).ordered.to_a : []
    }
    @movable_cards_version = with_demo_database("0") {
      demo_table_rows_table_exists? ? demo_table_version(list_key: movable_cards_list_key) : "0"
    }
  end

  def tile
    theme = params[:theme].to_s
    return unless TILE_THEMES.key?(theme)

    @tile_theme = TILE_THEMES.fetch(theme)
    @tile_theme_preview = true
    render layout: "fullpage"
  end

  def masonry
  end

  def collage
    clip = params[:clip].to_s
    @collage_clip = %w[rise deal drift lift focus].include?(clip) ? clip : nil
    render layout: "fullpage" if @collage_clip
  end

  def animated_character
  end

  def motion
    clip = params[:clip].to_s
    @motion_specimen = %w[fade rise blur scale wipe zoom words lines stream count roll number-fade].include?(clip) ? clip : nil
    @motion_clip = @motion_specimen || (%w[tokens reveal text media stream sequence].include?(clip) ? clip : nil)
    render layout: "fullpage" if @motion_clip
  end

  def backdrop
  end

  def backdrop_full
    render layout: "fullpage"
  end

  def page_layout
    requested = params[:variant].to_s
    @page_layout_variant = PAGE_LAYOUT_VARIANTS.include?(requested) ? requested : "plain"
    @page_layout_theme = PAGE_LAYOUT_THEMES.fetch(params[:theme].to_s, "rounded")
    render layout: "fullpage"
  end

  def page_nav_registry
    render layout: "fullpage" if params[:shell] == "page"
  end

  def overlay
  end

  def video_preview
  end

  def embed
  end

  def fab
    allowed = %w[bottom_right bottom_left top_right top_left]
    @fab_position = allowed.include?(params[:position].to_s) ? params[:position].to_sym : :bottom_right
  end

  def floating_frame
  end

  def floating_frame_page
    self.class.floating_frame_page_hits += 1
    @transparent_page = true
    render layout: "fullpage"
  end

  def self.floating_frame_page_hits
    @floating_frame_page_hits ||= 0
  end

  def self.floating_frame_page_hits=(value)
    @floating_frame_page_hits = value
  end

  def pagination
    records = Array.new(100) do |i|
      OpenStruct.new(
        id: i + 1,
        name: "User #{i + 1}",
        email: "user#{i + 1}@example.com",
        status: %w[active inactive pending].sample,
        category: %w[Technology Business Marketing Design].sample,
        views_count: rand(100..5_000),
        published_at: rand(60).days.ago
      )
    end

    @pagy, @records = pagy_array(records, limit: 10)
  rescue NameError
    # Pagy not initialized, create mock
    @pagy = OpenStruct.new(
      page: 1,
      pages: 10,
      count: 100,
      items: 10,
      from: 1,
      to: 10,
      prev: nil,
      next: 2,
      series: ["1", 2, 3, 4, 5, :gap, 10]
    )
    @records = Array.new(10) { |i| OpenStruct.new(id: i + 1, name: "Item #{i + 1}") }
  end

  def charts
  end

  def charts_types
  end

  def charts_composition
    load_charts_composition_demo!
  end

  def charts_setup
  end

  def charts_default_filter
    load_default_chart_filter_demo
  end

  def modal_filter
    delay_modal_filter_load

    load_table_demo_data
    load_modal_filter_demo_data
  end

  def code_blocks
  end

  def avatars
  end

  def avatar_groups
  end

  def comments
    @reply_target_id = params[:reply_to].presence&.to_i

    case DemoDatabase.availability(DemoComment)
    when :ready
      @comments_table_available = true
      @comments_database_down = false
      ensure_comments_demo_data!

      all_comments = DemoComment.order(:created_at, :id).to_a
      @comments_by_parent_id = all_comments.group_by(&:parent_comment_id)
      @root_comments = @comments_by_parent_id[nil] || []
      @comments_count = all_comments.length
    when :down
      assign_comments_unavailable(database_down: true)
    else
      assign_comments_unavailable(database_down: false)
    end
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    assign_comments_unavailable(database_down: !error.is_a?(ActiveRecord::StatementInvalid))
  end

  def chat_demo
    history_limit = 10
    @chat_attachment_picker_items = chat_attachment_picker_items

    if chat_tables_available?
      ensure_chat_demo_items!
      @chat_group_summaries = build_chat_group_summaries
      @chat_group = selected_chat_group(@chat_group_summaries)
      mark_active_chat_group!(@chat_group_summaries, @chat_group)
      @chat_items = recent_chat_items(@chat_group, limit: history_limit)

      oldest_item_id = @chat_items.first&.id
      @chat_history_has_more = oldest_item_id.present? && @chat_group && @chat_group.chat_items.where("id < ?", oldest_item_id).exists?
      @chat_history_url = @chat_group ? demo_chat_group_messages_path(@chat_group) : nil
    else
      @chat_group = nil
      @chat_group_summaries = []
      @chat_items = []
      @chat_history_has_more = false
      @chat_history_url = nil
    end
    @chat_history_limit = history_limit
    @chat_unavailable = @chat_group.nil?
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    @chat_group = nil
    @chat_group_summaries = []
    @chat_items = []
    @chat_history_has_more = false
    @chat_history_url = nil
    @chat_history_limit = history_limit
    @chat_unavailable = true
  end

  def chat_layout
  end

  def chat_panel
  end

  def chat_message_list
  end

  def chat_message_group
  end

  def chat_sent_message
  end

  def chat_received_message
  end

  def chat_file_message
  end

  def chat_link_card
  end

  def chat_file_download
    file = DEMO_CHAT_FILE_DOWNLOADS[params[:slug].to_s]
    raise ActionController::RoutingError, "Not Found" unless file

    send_data(
      file.fetch(:body),
      filename: file.fetch(:filename),
      type: file.fetch(:content_type),
      disposition: :attachment
    )
  end

  def chat_images
    @chat_images_single_incoming_slides = chat_images_single_incoming_slides
    @chat_images_single_outgoing_slides = chat_images_single_outgoing_slides
    @chat_images_incoming_slides = chat_images_incoming_slides
    @chat_images_outgoing_slides = chat_images_outgoing_slides
  end

  def chat_system_message
  end

  def chat_inbox_row
  end

  def chat_attachment
  end

  def chat_date_divider
  end

  def chat_typing_indicator
  end

  def chat_composer
  end

  def lightbox
  end

  def carousel_first_paint
  end

  def carousel
    @carousel_slides = carousel_demo_slides
    @carousel_single_slide = carousel_demo_single_slide
    @carousel_chart_slides = carousel_demo_chart_slides
    @carousel_logo_slider_slides = carousel_demo_logo_slider_slides
    @carousel_card_slides = carousel_demo_card_slides
    @carousel_notes = [
      "Uses FlatPack::Carousel::Component with image, video, and component-rendered HTML slides.",
      "Demonstrates autoplay, loop, indicators, controls, and thumbnail navigation.",
      "indicators_position: :below draws the dots under the slide. The default :overlay keeps them on the picture.",
      "Image slides open the shared lightbox by default. Video slides open it when lightbox: true. HTML slides do not. Opt out with lightbox: false.",
      "Uses secure defaults for rich content and supports keyboard plus touch interactions.",
      "Includes logo-slider variant with multi-item responsive layout (5 desktop / 3 tablet / 3 mobile).",
      "Includes a side-preview chart carousel demo showing 3.25 slides on desktop and 1.25 slides on mobile/tablet.",
      "HTML cards can pass thumb_src or thumb. Without a usable picture, the thumb shows the slide number."
    ]
  end

  def progress
  end

  def collapse
  end

  def accordion
  end

  def pagination_infinite
    @pagy, @records = paginated_infinite_records
    @has_more = @pagy.next.present?
    @infinite_url = @has_more ? demo_pagination_infinite_path(page: @pagy.next) : "#"

    cards_infinite_url = @has_more ? demo_pagination_infinite_path(page: @pagy.next, view: :cards) : "#"

    return unless request.xhr?

    delay_pagination_infinite_load

    cards_view = params[:view].to_s == "cards"
    render partial: cards_view ? "pages/pagination_infinite_cards_results" : "pages/pagination_infinite_results",
      locals: {
        records: @records,
        pagy: @pagy,
        has_more: @has_more,
        infinite_url: cards_view ? cards_infinite_url : @infinite_url
      }
  end

  def range_input
  end

  def skeletons
  end

  def list
    @active_list_demo_item = params[:active_item].to_s
    valid_items = %w[buttons tables chat_demo search]
    @active_list_demo_item = "buttons" unless valid_items.include?(@active_list_demo_item)
  end

  def tree
  end

  def timeline
  end

  def timestamp
  end

  def notification
  end

  def local_time
    @now = Time.current
    @relative_time_examples = [
      ["Just now", 30.seconds.ago],
      ["Minutes ago", 12.minutes.ago],
      ["Hours ago", 5.hours.ago],
      ["Yesterday", 25.hours.ago],
      ["Days ago", 3.days.ago],
      ["Weeks ago", 15.days.ago],
      ["Months ago", 120.days.ago],
      ["Absolute date", 400.days.ago]
    ]
  end

  def red_dot
  end

  def hero_centered
    render layout: "fullpage"
  end

  def hero_centered_image
    render layout: "fullpage"
  end

  def hero_centered_image_left
    render layout: "fullpage"
  end

  def hero_centered_image_on_light
    render layout: "fullpage"
  end

  def hero_screenshot
    render layout: "fullpage"
  end

  def hero_split_image
    render layout: "fullpage"
  end

  def hero_angled_image
    render layout: "fullpage"
  end

  def hero_image_tiles
    render layout: "fullpage"
  end

  def hero_offset_image
    render layout: "fullpage"
  end

  def hero_display
    render layout: "fullpage"
  end

  private

  def render_list_reorder_stream(message, status: :ok)
    render turbo_stream: turbo_stream.update("list-order-stream-status", message), status: status
  end

  def load_default_chart_filter_demo
    @default_chart_filter_default_start_date = 30.days.ago.to_date.iso8601
    @default_chart_filter_default_end_date = Date.current.iso8601

    @default_chart_filter_start_date = params[:start_date].presence || @default_chart_filter_default_start_date
    @default_chart_filter_end_date = params[:end_date].presence || @default_chart_filter_default_end_date
    @default_chart_filter_status = params[:status].to_s.presence
    @default_chart_filter_status_lists = [
      ["Active", "active"],
      ["Paused", "paused"],
      ["Archived", "archived"]
    ]

    @default_chart_filter_active_count = 0
    @default_chart_filter_active_count += 1 if @default_chart_filter_start_date != @default_chart_filter_default_start_date ||
      @default_chart_filter_end_date != @default_chart_filter_default_end_date
    @default_chart_filter_active_count += 1 if @default_chart_filter_status.present?

    @default_chart_filter_active_count_without_status = 0
    @default_chart_filter_active_count_without_status += 1 if @default_chart_filter_start_date != @default_chart_filter_default_start_date ||
      @default_chart_filter_end_date != @default_chart_filter_default_end_date
  end

  def cached_component_index
    Rails.cache.fetch(component_index_cache_key, expires_in: 10.minutes) do
      build_component_index
    end
  end

  def component_index_cache_key
    ["dummy/component_index", component_index_cache_version]
  end

  def component_index_cache_version
    component_files = Dir.glob(FlatPack::Engine.root.join("app/components/flat_pack/**/*.rb"))
    doc_files = Dir.glob(FlatPack::Engine.root.join("docs/components/*.md"))
    all_files = component_files + doc_files

    latest_mtime = all_files.filter_map do |path|
      File.mtime(path).to_i if File.exist?(path)
    end.max || 0

    "#{latest_mtime}-#{all_files.size}"
  end

  def build_component_index
    component_root = FlatPack::Engine.root.join("app/components/flat_pack")
    files = (
      Dir.glob(component_root.join("**/component.rb")) +
      Dir.glob(component_root.join("**/*_component.rb"))
    ).uniq.sort

    files.reject! { |path| path.end_with?("base_component.rb") }
    files.reject! { |path| path.include?("/shared/") }

    files.filter_map do |file_path|
      build_component_entry(file_path, component_root)
    end
  end

  def paginated_infinite_records
    if dummy_data_available?
      records = DummyDatum.recent
      return pagy(records, items: 10) if records.exists?
    end

    pagy_array(infinite_demo_records, items: 10)
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    pagy_array(infinite_demo_records, items: 10)
  end

  def delay_pagination_infinite_load
    return if Rails.env.test?

    sleep PAGINATION_INFINITE_LOAD_DELAY_SECONDS
  end

  def delay_modal_filter_load
    return if Rails.env.test?

    sleep MODAL_FILTER_LOAD_DELAY_SECONDS
  end

  def delay_sortable_table_load
    return if Rails.env.test?

    sleep SORTABLE_TABLE_LOAD_DELAY_SECONDS
  end

  def dummy_data_available?
    DemoDatabase.table_ready?(DummyDatum)
  end

  def infinite_demo_records
    @infinite_demo_records ||= Array.new(75) do |i|
      OpenStruct.new(
        id: i + 1,
        name: "Demo User #{i + 1}",
        email: "demo.user#{i + 1}@example.com",
        status: %w[active inactive pending archived].sample,
        category: %w[engineering marketing sales product support].sample,
        views_count: rand(120..9_900),
        published_at: rand(90).days.ago
      )
    end
  end

  def build_component_entry(file_path, component_root)
    relative_file_path = Pathname.new(file_path).relative_path_from(component_root).to_s
    component_path = relative_file_path.delete_suffix(".rb")
    class_name = component_class_name(component_path)
    component_class = class_name.safe_constantize

    {
      name: class_name.delete_prefix("FlatPack::"),
      description: component_description(component_path),
      variables: component_class ? initializer_variables(component_class) : ["(unavailable)"],
      methods: component_class ? public_component_methods(component_class) : ["(unavailable)"]
    }
  end

  def component_class_name(component_path)
    "FlatPack::#{component_path.split("/").map(&:camelize).join("::")}"
  end

  DOC_KEY_ALIASES = {
    "chart" => "charts",
    "chip" => "chips",
    "chip_group" => "chips",
    "checkbox" => "inputs",
    "date_input" => "inputs",
    "email_input" => "inputs",
    "number_input" => "inputs",
    "password_input" => "inputs",
    "phone_input" => "inputs",
    "radio_group" => "inputs",
    "search_input" => "inputs",
    "select" => "inputs",
    "switch" => "inputs",
    "text_area" => "inputs",
    "text_input" => "inputs",
    "url_input" => "inputs",
    "comments" => "comments-thread"
  }.freeze

  def component_description(component_path)
    component_key = component_path.split("/").first
    @component_description_cache ||= {}
    return @component_description_cache[component_key] if @component_description_cache.key?(component_key)

    doc_key = DOC_KEY_ALIASES.fetch(component_key, component_key)
    dash_key = doc_key.tr("_", "-")

    doc_path = [
      FlatPack::Engine.root.join("docs/components/#{doc_key}.md"),
      FlatPack::Engine.root.join("docs/components/#{dash_key}.md")
    ].find { |p| File.exist?(p) }

    @component_description_cache[component_key] = if doc_path
      first_paragraph_from_markdown(doc_path)
    else
      "No dedicated documentation available for this component yet."
    end
  end

  def first_paragraph_from_markdown(path)
    lines = File.readlines(path, chomp: true)
    in_code_block = false
    paragraph_lines = []

    lines.each do |line|
      stripped = line.strip

      if stripped.start_with?("```")
        in_code_block = !in_code_block
        next
      end

      next if in_code_block
      next if stripped.start_with?("#")
      next if stripped.start_with?("|")

      if stripped.empty?
        break if paragraph_lines.any?
        next
      end

      paragraph_lines << stripped
    end

    paragraph_lines.join(" ").presence || "No description available."
  end

  def initializer_variables(component_class)
    component_class
      .instance_method(:initialize)
      .parameters
      .filter_map do |type, name|
        case type
        when :keyreq
          "#{name} (required)"
        when :key
          name.to_s
        when :keyrest
          "**#{name}"
        end
      end
      .presence || ["(none)"]
  end

  def public_component_methods(component_class)
    component_class
      .public_instance_methods(false)
      .map(&:to_s)
      .reject { |method_name| method_name.start_with?("_") }
      .sort
      .presence || ["(none)"]
  end

  def sort_users(users, sort_column, direction)
    return users unless sort_column.present?

    valid_columns = %w[id name email status created_at]
    return users unless valid_columns.include?(sort_column)

    direction = (direction == "desc") ? "desc" : "asc"

    sorted = users.sort_by do |user|
      value = user.public_send(sort_column)
      value.nil? ? "" : value
    end

    (direction == "desc") ? sorted.reverse : sorted
  end

  def reorder_payload
    payload = params.require(:reorder).permit(
      :resource,
      :strategy,
      :version,
      scope: {},
      items: %i[id position]
    )

    {
      resource: payload[:resource].presence || "demo_table_rows",
      strategy: payload[:strategy].presence || "dense_integer",
      version: payload[:version],
      scope: payload[:scope] || {},
      items: payload[:items] || []
    }
  end

  def with_demo_database(fallback)
    yield
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    fallback
  end

  def ensure_demo_table_rows!
    return unless demo_table_rows_table_exists?
    return if DemoTableRow.where(list_key: DemoTableRow::DEFAULT_LIST_KEY).exists?

    rows = [
      {name: "Backlog grooming", status: "pending", priority: "low"},
      {name: "Design QA", status: "active", priority: "high"},
      {name: "API integration", status: "active", priority: "medium"},
      {name: "Release checklist", status: "inactive", priority: "medium"},
      {name: "Retrospective prep", status: "pending", priority: "low"}
    ]

    timestamp = Time.current
    rows_to_insert = rows.each_with_index.map do |row, index|
      {
        list_key: DemoTableRow::DEFAULT_LIST_KEY,
        name: row[:name],
        status: row[:status],
        priority: row[:priority],
        position: index + 1,
        created_at: timestamp,
        updated_at: timestamp
      }
    end

    DemoTableRow.insert_all(rows_to_insert, unique_by: :index_demo_table_rows_on_list_key_and_position)
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    nil
  end

  def demo_table_version(scope = {list_key: DemoTableRow::DEFAULT_LIST_KEY})
    DemoTableRow.where(scope).maximum(:updated_at)&.to_f&.to_s || "0"
  end

  def demo_table_rows_table_exists?
    DemoDatabase.table_ready?(DemoTableRow)
  end

  def chat_tables_available?
    DemoDatabase.table_ready?(ChatGroup) && DemoDatabase.table_ready?(ChatItem) && DemoDatabase.table_ready?(ChatItemAttachment)
  end

  def comments_table_available?
    DemoDatabase.table_ready?(DemoComment)
  end

  def assign_comments_unavailable(database_down:)
    @comments_table_available = false
    @comments_database_down = database_down
    @comments_by_parent_id = {}
    @root_comments = []
    @comments_count = 0
  end

  def ensure_comments_demo_data!
    return unless comments_table_available?
    return if DemoComment.exists?

    alice = DemoComment.create!(
      author_name: "Alice Johnson",
      author_meta: "Software Engineer",
      body: "This is a really great feature! I've been waiting for something like this."
    )

    bob = DemoComment.create!(
      author_name: "Bob Smith",
      body: "I agree. This will save us a lot of time."
    )

    DemoComment.create!(
      parent_comment: alice,
      author_name: "Charlie Brown",
      body: "Same here. Can we also add a quick start guide?"
    )

    DemoComment.create!(
      parent_comment: bob,
      author_name: "Diana Prince",
      body: "Good call. I can draft the first pass this week."
    )
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    nil
  end

  def ensure_chat_demo_items!
    normalize_chat_demo_sender_names!

    design_team_timeline = [
      {sender_name: "Mina Cho", body: "I pushed the homepage copy updates. Can someone review?", state: "read"},
      {sender_name: "You", body: "Reviewed. Tone is solid — can you also add a shorter hero variant for mobile?", state: "read"},
      {sender_name: "Sam Lee", body: "I added both hero lengths and updated CTA spacing.", state: "read"},
      {sender_name: "Alex Rivera", body: "Noted. I will sync this with the launch checklist.", state: "read"},
      {sender_name: "You", body: "Can we tighten spacing in the testimonial section too?", state: "read"},
      {sender_name: "Mina Cho", body: "Done. Spacing is now 20px desktop and 16px mobile.", state: "read"},
      {sender_name: "Sam Lee", body: "I updated button hover states to match the latest token values.", state: "read"},
      {sender_name: "You", body: "Great. Please also confirm dark mode contrast for secondary text.", state: "read"},
      {sender_name: "Alex Rivera", body: "Tracking sheet is ready. I will post click-through updates in this chat group.", state: "read"},
      {sender_name: "Mina Cho", body: "Hero fallback headline for mobile has been added.", state: "read"},
      {sender_name: "You", body: "Thanks. Let us freeze copy after one last proofread.", state: "read"},
      {sender_name: "Sam Lee", body: "Proofread complete. Fixed two punctuation issues.", state: "read"},
      {sender_name: "Alex Rivera", body: "Pre-launch analytics events are now validated in staging.", state: "read"},
      {sender_name: "You", body: "Please share a screenshot of the updated hero on small screens.", state: "read"},
      {sender_name: "Mina Cho", body: "Shared in Figma and attached in the release notes.", state: "read"},
      {sender_name: "Sam Lee", body: "Footer links were re-ordered per legal review.", state: "read"},
      {sender_name: "You", body: "Can we reduce the CTA shadow to keep it subtle?", state: "read"},
      {sender_name: "Mina Cho", body: "Yes, reduced. It now uses the lower elevation token.", state: "read"},
      {sender_name: "Alex Rivera", body: "Launch window reminder: 3:00 PM with rollback checkpoint at 3:30.", state: "read"},
      {sender_name: "You", body: "Perfect. I will stay online through post-launch validation.", state: "read"},
      {sender_name: "Sam Lee", body: "I added status badges for experiment variants in the dashboard.", state: "read"},
      {sender_name: "Mina Cho", body: "Final visual QA pass is complete from my side.", state: "read"},
      {sender_name: "Alex Rivera", body: "Monitoring alerts are configured and tested.", state: "read"},
      {
        sender_name: "You",
        body: nil,
        state: "read",
        attachments: [
          {kind: "image", name: "hero-mobile-1.png", content_type: "image/png", byte_size: 182_300},
          {kind: "image", name: "hero-mobile-2.png", content_type: "image/png", byte_size: 194_100},
          {kind: "image", name: "hero-mobile-3.png", content_type: "image/png", byte_size: 189_000}
        ]
      },
      {sender_name: "You", body: "All right, locking this version and moving to ship.", state: "read"}
    ]

    product_updates_timeline = [
      {sender_name: "Priya", body: "Roadmap draft is up with two candidate launch windows.", state: "read"},
      {sender_name: "You", body: "Please tag blockers by priority before tomorrow standup.", state: "read"},
      {sender_name: "Noah", body: "Done. Added risk notes for onboarding copy and billing events.", state: "read"},
      {sender_name: "Priya", body: "Thanks — sharing revised timeline after lunch.", state: "read"}
    ]

    launch_ops_timeline = [
      {sender_name: "Jordan", body: "Status page template is ready for launch-day updates.", state: "read"},
      {sender_name: "You", body: "Great. Keep incident contact list pinned in this chat group.", state: "read"},
      {sender_name: "Riley", body: "On-call schedule confirmed through the weekend.", state: "read"},
      {sender_name: "Jordan", body: "Dry run starts at 2:30 PM. I will post checkpoints here.", state: "read"}
    ]

    seed_chat_group_timeline!(
      ChatGroup.find_or_create_by!(name: "Design Team"),
      design_team_timeline,
      offset_minutes: 0
    )

    seed_chat_group_timeline!(
      ChatGroup.find_or_create_by!(name: "Product Updates"),
      product_updates_timeline,
      offset_minutes: 45
    )

    seed_chat_group_timeline!(
      ChatGroup.find_or_create_by!(name: "Launch Ops"),
      launch_ops_timeline,
      offset_minutes: 90
    )
  end

  def normalize_chat_demo_sender_names!
    {
      "Alex" => "Alex Rivera",
      "Mina" => "Mina Cho",
      "Sam" => "Sam Lee"
    }.each do |legacy_name, canonical_name|
      ChatItem.where(sender_name: legacy_name).update_all(sender_name: canonical_name, updated_at: Time.current)
    end
  end

  def picker_results_catalog
    [nil, "2", "3"].flat_map do |suffix|
      picker_demo_items.map do |item|
        next item if suffix.nil?

        item.merge(
          id: "#{item[:id]}-#{suffix}",
          label: "#{item[:label]} #{suffix}",
          name: "#{item[:name]}-#{suffix}"
        )
      end
    end
  end

  def delay_picker_results_page
    return if Rails.env.test?

    sleep PICKER_RESULTS_PAGE_DELAY_SECONDS
  end

  def picker_demo_items
    [
      {
        id: "asset-homepage-hero",
        kind: "image",
        name: "homepage-hero-v2.png",
        content_type: "image/png",
        byte_size: 312_400,
        label: "Homepage Hero",
        thumbnail_url: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=640&h=360&fit=crop",
        right_text: "Homepage refresh",
        meta: "Homepage refresh",
        payload: {
          signed_id: "blob-signed-id-123"
        }
      },
      {
        id: "asset-checkout-mobile",
        kind: "image",
        name: "checkout-mobile-a.png",
        content_type: "image/png",
        byte_size: 198_250,
        label: "Checkout Mobile",
        thumbnail_url: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=640&h=360&fit=crop",
        right_text: "Flow variant A",
        meta: "Flow variant A",
        payload: {
          signed_id: "blob-signed-id-124"
        }
      },
      {
        id: "asset-pricing-grid",
        kind: "image",
        name: "pricing-grid-rev3.jpg",
        content_type: "image/jpeg",
        byte_size: 421_900,
        label: "Pricing Grid",
        thumbnail_url: "https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=640&h=360&fit=crop",
        right_text: "Desktop layout",
        meta: "Desktop layout",
        payload: {
          signed_id: "blob-signed-id-125"
        }
      },
      {
        id: "asset-funnel-sketch",
        kind: "image",
        name: "onboarding-funnel-sketch.jpg",
        content_type: "image/jpeg",
        byte_size: 287_210,
        label: "Onboarding Funnel",
        thumbnail_url: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=640&h=360&fit=crop",
        right_text: "Journey board",
        meta: "Journey board",
        payload: {
          signed_id: "blob-signed-id-126"
        }
      },
      {
        id: "asset-launch-checklist",
        kind: "file",
        name: "launch-readiness-checklist.pdf",
        icon: "document-text",
        content_type: "application/pdf",
        byte_size: 96_800,
        label: "Launch Checklist",
        right_text: "PDF",
        meta: "PDF",
        payload: {
          signed_id: "blob-signed-id-456"
        }
      },
      {
        id: "asset-experiment-results",
        kind: "file",
        name: "experiment-results-q1.csv",
        icon: "document-text",
        content_type: "text/csv",
        byte_size: 43_200,
        label: "Experiment Results",
        right_text: "CSV",
        meta: "CSV",
        payload: {
          signed_id: "blob-signed-id-457"
        }
      },
      {
        id: "asset-handoff-notes",
        kind: "file",
        name: "handoff-notes.zip",
        icon: "document-text",
        content_type: "application/zip",
        byte_size: 1_204_800,
        label: "Handoff Notes",
        right_text: "ZIP",
        meta: "ZIP",
        payload: {
          signed_id: "blob-signed-id-458"
        }
      },
      {
        id: "asset-quarterly-plan",
        kind: "file",
        name: "quarterly-launch-plan.docx",
        icon: "document-text",
        content_type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        byte_size: 212_640,
        label: "Quarterly Launch Plan",
        right_text: "DOCX",
        meta: "DOCX",
        payload: {
          signed_id: "blob-signed-id-459"
        }
      },
      {
        id: "folder-brand-assets",
        kind: "record",
        name: "Brand Assets",
        label: "Brand Assets",
        icon: "folder",
        description: "Shared folder for approved creative",
        path: "/Marketing/Brand Assets",
        right_text: "12 items",
        badge: "Folder",
        meta: "12 items",
        payload: {
          record_type: "Folder",
          record_id: 42
        }
      },
      {
        id: "folder-q2-planning",
        kind: "record",
        name: "Q2 Planning",
        label: "Q2 Planning",
        icon: "folder",
        description: "Roadmap artifacts and review notes",
        path: "/Planning/Q2 Planning",
        right_text: "8 items",
        badge: "Folder",
        meta: "8 items",
        payload: {
          record_type: "Folder",
          record_id: 77
        }
      }
    ]
  end

  def chat_attachment_picker_items
    picker_demo_items.first(6)
  end

  def seed_chat_group_timeline!(group, timeline, offset_minutes: 0)
    return if group.chat_items.exists?

    now = Time.current
    timeline.each_with_index do |entry, index|
      minutes_ago = (timeline.length - index) + offset_minutes

      item = group.chat_items.build(
        chat_group_id: group.id,
        sender_name: entry[:sender_name],
        body: entry[:body],
        state: entry[:state],
        submitted_at: nil,
        created_at: now - minutes_ago.minutes,
        updated_at: now - minutes_ago.minutes
      )

      Array(entry[:attachments]).each_with_index do |attachment, attachment_index|
        item.chat_item_attachments.build(
          kind: attachment[:kind],
          name: attachment[:name],
          content_type: attachment[:content_type],
          byte_size: attachment[:byte_size],
          position: attachment_index
        )
      end

      item.save!
    end
  end

  def build_chat_group_summaries
    ChatGroup.order(:name).map do |group|
      latest_item = group.chat_items.order(created_at: :desc, id: :desc).first

      {
        chat_group: group,
        initials: chat_group_initials(group),
        avatar_items: chat_group_avatar_items(group),
        latest_sender: latest_item&.sender_name,
        latest_preview: chat_group_preview(latest_item),
        latest_at: latest_item&.created_at || group.updated_at || group.created_at,
        unread_count: demo_chat_group_unread_count(group),
        active: false
      }
    end.sort_by { |summary| summary[:latest_at] || Time.zone.at(0) }.reverse
  end

  def selected_chat_group(summaries)
    requested_group_id = params[:chat_group_id].presence&.to_i

    requested_group = if requested_group_id
      summaries.find { |summary| summary[:chat_group].id == requested_group_id }&.dig(:chat_group)
    end

    requested_group || summaries.first&.dig(:chat_group)
  end

  def mark_active_chat_group!(summaries, active_chat_group)
    active_chat_group_id = active_chat_group&.id

    summaries.each do |summary|
      summary[:active] = summary[:chat_group].id == active_chat_group_id
    end
  end

  def chat_group_initials(group)
    initials = group.name.to_s.split.map { |part| part[0] }.join.upcase
    initials.first(2)
  end

  def chat_group_avatar_items(group)
    participant_names = group.chat_items
      .order(created_at: :desc, id: :desc)
      .pluck(:sender_name)
      .map { |name| name.to_s.strip }
      .reject(&:blank?)
      .uniq

    # Prefer showing other members first when available, but keep "You" when relevant.
    non_self, self_names = participant_names.partition { |name| !name.casecmp?("You") }
    ordered_names = non_self + self_names

    items = ordered_names.map do |name|
      {
        name: name,
        initials: participant_initials(name)
      }
    end

    return items if items.any?

    [{name: group.name, initials: chat_group_initials(group)}]
  end

  def participant_initials(name)
    initials = name.to_s.split.map { |part| part[0] }.join.upcase
    initials.first(2)
  end

  def chat_group_preview(item)
    return "No messages yet" unless item

    return item.body if item.body.present?
    return "Sent #{item.chat_item_attachments.size} attachments" if item.chat_item_attachments.any?

    "Sent an update"
  end

  def demo_chat_group_unread_count(group)
    # In this demo inbox, badge count reflects total messages in the chat group.
    group.chat_items.count
  end

  def recent_chat_items(chat_group, limit: 10)
    return [] unless chat_group

    recent_ids = chat_group.chat_items
      .order(created_at: :desc, id: :desc)
      .limit(limit)
      .select(:id)

    chat_group.chat_items
      .includes(:chat_item_attachments)
      .where(id: recent_ids)
      .chronological
  end

  def movable_cards_list_key
    "grid-movable-cards-demo"
  end

  def ensure_demo_movable_cards!
    return unless demo_table_rows_table_exists?
    return if DemoTableRow.where(list_key: movable_cards_list_key).exists?

    cards = [
      {name: "Weekly roadmap", status: "active", priority: "high"},
      {name: "Design review", status: "pending", priority: "medium"},
      {name: "Customer feedback", status: "active", priority: "high"},
      {name: "Release notes", status: "inactive", priority: "low"},
      {name: "Sprint retrospective", status: "pending", priority: "medium"},
      {name: "Backlog cleanup", status: "active", priority: "low"}
    ]

    timestamp = Time.current
    rows_to_insert = cards.each_with_index.map do |card, index|
      {
        list_key: movable_cards_list_key,
        name: card[:name],
        status: card[:status],
        priority: card[:priority],
        position: index + 1,
        created_at: timestamp,
        updated_at: timestamp
      }
    end

    DemoTableRow.insert_all(rows_to_insert, unique_by: :index_demo_table_rows_on_list_key_and_position)
  rescue ActiveRecord::ActiveRecordError => error
    raise unless DemoDatabase.suppress(error)

    nil
  end

  def load_charts_composition_demo!
    chart_filter_sets = {
      "day" => {
        categories: %w[Mon Tue Wed Thu Fri Sat Sun],
        users_data: [42, 58, 50, 73, 88, 95, 90],
        baseline_data: [36, 49, 44, 64, 79, 87, 84],
        subtitle: "Day view"
      },
      "week" => {
        categories: %w[W1 W2 W3 W4 W5 W6 W7 W8],
        users_data: [210, 245, 278, 301, 330, 360, 390, 420],
        baseline_data: [198, 226, 253, 281, 305, 331, 357, 388],
        subtitle: "Week view"
      },
      "month" => {
        categories: %w[Jan Feb Mar Apr May Jun Jul Aug],
        users_data: [320, 410, 460, 520, 610, 680, 760, 830],
        baseline_data: [305, 380, 433, 491, 567, 634, 711, 780],
        subtitle: "Month view"
      },
      "year" => {
        categories: %w[2019 2020 2021 2022 2023 2024 2025 2026],
        users_data: [1200, 1360, 1490, 1640, 1800, 1970, 2150, 2360],
        baseline_data: [1110, 1265, 1388, 1535, 1674, 1840, 2006, 2192],
        subtitle: "Year view"
      }
    }

    requested_period = params[:period].to_s
    @chart_filter_period = chart_filter_sets.key?(requested_period) ? requested_period : "day"
    @chart_filter_compare = params[:compare] == "1"

    selected_set = chart_filter_sets.fetch(@chart_filter_period)
    @chart_filter_categories = selected_set.fetch(:categories)
    @chart_filter_series = [{name: "Users", data: selected_set.fetch(:users_data)}]
    @chart_filter_subtitle = selected_set.fetch(:subtitle)

    if @chart_filter_compare
      @chart_filter_series << {name: "Baseline", data: selected_set.fetch(:baseline_data)}
      @chart_filter_subtitle = "#{@chart_filter_subtitle} + baseline"
    end

    chart_1_sets = {
      "day" => {
        categories: %w[Mon Tue Wed Thu Fri Sat Sun],
        series: [{name: "Signups", data: [18, 22, 27, 31, 34, 30, 28]}],
        subtitle: "Chart 1 (day)"
      },
      "month" => {
        categories: %w[Jan Feb Mar Apr May Jun Jul Aug],
        series: [{name: "Signups", data: [96, 112, 124, 140, 152, 167, 181, 195]}],
        subtitle: "Chart 1 (month)"
      }
    }

    chart_2_sets = {
      "week" => {
        categories: %w[W1 W2 W3 W4 W5 W6],
        series: [{name: "Revenue", data: [320, 348, 361, 389, 410, 438]}],
        subtitle: "Chart 2 (week)"
      },
      "month" => {
        categories: %w[Jan Feb Mar Apr May Jun Jul Aug],
        series: [{name: "Revenue", data: [1180, 1260, 1355, 1472, 1568, 1641, 1733, 1820]}],
        subtitle: "Chart 2 (month)"
      },
      "year" => {
        categories: %w[2019 2020 2021 2022 2023 2024],
        series: [{name: "Revenue", data: [12_400, 13_050, 13_980, 15_110, 16_420, 17_360]}],
        subtitle: "Chart 2 (year)"
      }
    }

    requested_chart_1_period = params[:chart_1_period].to_s
    requested_chart_2_period = params[:chart_2_period].to_s

    @chart_multi_chart_1_period = chart_1_sets.key?(requested_chart_1_period) ? requested_chart_1_period : "day"
    @chart_multi_chart_2_period = chart_2_sets.key?(requested_chart_2_period) ? requested_chart_2_period : "week"

    selected_chart_1_set = chart_1_sets.fetch(@chart_multi_chart_1_period)
    selected_chart_2_set = chart_2_sets.fetch(@chart_multi_chart_2_period)

    @chart_multi_chart_1_categories = selected_chart_1_set.fetch(:categories)
    @chart_multi_chart_1_series = selected_chart_1_set.fetch(:series)
    @chart_multi_chart_1_subtitle = selected_chart_1_set.fetch(:subtitle)

    @chart_multi_chart_2_categories = selected_chart_2_set.fetch(:categories)
    @chart_multi_chart_2_series = selected_chart_2_set.fetch(:series)
    @chart_multi_chart_2_subtitle = selected_chart_2_set.fetch(:subtitle)

    @chart_multi_chart_3_categories = %w[Q1 Q2 Q3 Q4]
    @chart_multi_chart_3_series = [{name: "NPS", data: [41, 45, 47, 50]}]

    @sales_data = [
      {name: "Jan", value: 30},
      {name: "Feb", value: 40},
      {name: "Mar", value: 45},
      {name: "Apr", value: 50},
      {name: "May", value: 49},
      {name: "Jun", value: 60}
    ]

    @chart_repo_activity_rows = [
      {
        name: "flat-pack",
        description: "Design-system engine",
        language: "Ruby",
        commits_7d: 34,
        prs_open: 5,
        trend_label: "+14%",
        trend_up: true,
        activity: [2, 3, 1, 4, 6, 5, 7, 4, 6, 8, 9, 7, 10, 11],
        review_load: [3, 5, 4, 7, 6, 8, 5, 6, 9, 7, 8, 10, 9, 11],
        queue_mix: [8, 5, 3, 6]
      },
      {
        name: "theme-tokens",
        description: "Theme token playground",
        language: "TypeScript",
        commits_7d: 18,
        prs_open: 2,
        trend_label: "+6%",
        trend_up: true,
        activity: [1, 2, 2, 3, 4, 3, 5, 4, 5, 6, 5, 7, 6, 8],
        review_load: [2, 3, 2, 4, 5, 4, 6, 5, 4, 7, 5, 6, 5, 7],
        queue_mix: [5, 4, 2, 3]
      },
      {
        name: "docs-site",
        description: "Component docs and examples",
        language: "Markdown",
        commits_7d: 11,
        prs_open: 1,
        trend_label: "-4%",
        trend_up: false,
        activity: [4, 5, 4, 4, 3, 4, 3, 2, 3, 3, 2, 2, 2, 1],
        review_load: [6, 5, 7, 6, 5, 4, 6, 5, 4, 3, 4, 3, 2, 3],
        queue_mix: [3, 6, 4, 2]
      }
    ]
  end

  def searchable_items
    DemoCatalog.searchable_items
  end

  def in_memory_table_demo_users
    Array.new(20) do |i|
      OpenStruct.new(
        id: i + 1,
        name: "User #{i + 1}",
        email: "user#{i + 1}@example.com",
        status: %w[active inactive pending].sample,
        created_at: rand(30).days.ago,
        category: %w[Technology Business Marketing Design].sample,
        views_count: rand(100..5_000),
        published_at: rand(60).days.ago
      )
    end
  end

  def table_demo_category_for(row)
    keys = table_category_values.keys - ["all"]
    keys[(row.position.to_i - 1) % keys.length]
  end

  def table_demo_user_from_row(row)
    OpenStruct.new(
      id: row.id,
      name: row.name,
      email: "row#{row.id}@example.com",
      status: row.status,
      created_at: row.updated_at,
      category: table_demo_category_for(row),
      views_count: row.position,
      published_at: row.updated_at
    )
  end

  def load_table_demo_data
    ensure_demo_table_rows!

    @demo_table_rows = with_demo_database([]) {
      demo_table_rows_table_exists? ? DemoTableRow.where(list_key: DemoTableRow::DEFAULT_LIST_KEY).ordered.to_a : []
    }
    @users = if @demo_table_rows.any?
      @demo_table_rows.map { |row| table_demo_user_from_row(row) }
    else
      in_memory_table_demo_users
    end

    @sorted_users = sort_users(@users.dup, params[:sort], params[:direction])
    load_table_generic_filter_demo_data
    load_table_multi_controls_demo_data
    @demo_table_version = with_demo_database("0") {
      demo_table_rows_table_exists? ? demo_table_version : "0"
    }
  end

  def load_table_generic_filter_demo_data
    @table_filter_default_category = "all"
    @table_filter_default_status = "all"
    @table_filter_default_value = "all"
    @table_filter_default_search_query = ""

    @table_filter_definitions = table_filter_definitions
    requested_category = params[:category].to_s
    requested_status = params[:status].to_s
    @table_filter_category = table_category_values.key?(requested_category) ? requested_category : @table_filter_default_category
    @table_filter_status = table_status_values.key?(requested_status) ? requested_status : @table_filter_default_status
    @table_search_query = params[:q].to_s.strip

    @table_filter_active_count = 0
    @table_filter_active_count += 1 if @table_filter_category != @table_filter_default_category
    @table_filter_active_count += 1 if @table_filter_status != @table_filter_default_status
    @table_filter_active_count += 1 if @table_search_query != @table_filter_default_search_query

    filtered_users = apply_table_filter_and_search(
      @users,
      filter_field: "category",
      filter_value: @table_filter_category,
      query: ""
    )

    filtered_users = apply_table_filter_and_search(
      filtered_users,
      filter_field: "status",
      filter_value: @table_filter_status,
      query: ""
    )

    @table_filtered_users = apply_table_filter_and_search(
      filtered_users,
      filter_field: "category",
      filter_value: "all",
      query: @table_search_query
    )
  end

  def load_modal_filter_demo_data
    @modal_filter_default_category = "all"
    @modal_filter_default_status = "all"
    @modal_filter_default_search_query = ""

    requested_category = params[:modal_category].to_s
    requested_status = params[:modal_status].to_s
    @modal_filter_category = table_category_values.key?(requested_category) ? requested_category : @modal_filter_default_category
    @modal_filter_status = table_status_values.key?(requested_status) ? requested_status : @modal_filter_default_status
    @modal_filter_search_query = params[:modal_q].to_s.strip

    @modal_filter_active_count = 0
    @modal_filter_active_count += 1 if @modal_filter_category != @modal_filter_default_category
    @modal_filter_active_count += 1 if @modal_filter_status != @modal_filter_default_status
    @modal_filter_active_count += 1 if @modal_filter_search_query != @modal_filter_default_search_query

    filtered_users = apply_table_filter_and_search(
      @users,
      filter_field: "category",
      filter_value: @modal_filter_category,
      query: ""
    )

    filtered_users = apply_table_filter_and_search(
      filtered_users,
      filter_field: "status",
      filter_value: @modal_filter_status,
      query: ""
    )

    @modal_filter_filtered_users = apply_table_filter_and_search(
      filtered_users,
      filter_field: "category",
      filter_value: "all",
      query: @modal_filter_search_query
    )

    @modal_inline_filter_default_category = "all"
    @modal_inline_filter_default_status = "all"

    requested_inline_category = params[:inline_category].to_s
    requested_inline_status = params[:inline_status].to_s
    @modal_inline_filter_category = table_category_values.key?(requested_inline_category) ? requested_inline_category : @modal_inline_filter_default_category
    @modal_inline_filter_status = table_status_values.key?(requested_inline_status) ? requested_inline_status : @modal_inline_filter_default_status

    @modal_inline_filter_active_count = 0
    @modal_inline_filter_active_count += 1 if @modal_inline_filter_category != @modal_inline_filter_default_category
    @modal_inline_filter_active_count += 1 if @modal_inline_filter_status != @modal_inline_filter_default_status

    inline_filtered_users = apply_table_filter_and_search(
      @users,
      filter_field: "category",
      filter_value: @modal_inline_filter_category,
      query: ""
    )

    inline_filtered_users = apply_table_filter_and_search(
      inline_filtered_users,
      filter_field: "status",
      filter_value: @modal_inline_filter_status,
      query: ""
    )

    @modal_inline_filter_filtered_users = apply_table_filter_and_search(
      inline_filtered_users,
      filter_field: "category",
      filter_value: "all",
      query: ""
    )
  end

  def load_table_multi_controls_demo_data
    @table_multi_category_value = table_category_values.key?(params[:table_1_category].to_s) ? params[:table_1_category].to_s : "all"
    @table_multi_status_value = table_status_values.key?(params[:table_2_status].to_s) ? params[:table_2_status].to_s : "all"
    @table_multi_search_query = params[:table_multi_q].to_s.strip

    @table_multi_table_1_users = apply_table_filter_and_search(
      @users,
      filter_field: "category",
      filter_value: @table_multi_category_value,
      query: @table_multi_search_query
    )

    @table_multi_table_2_users = apply_table_filter_and_search(
      @users,
      filter_field: "status",
      filter_value: @table_multi_status_value,
      query: @table_multi_search_query
    )
  end

  def table_filter_definitions
    {
      "category" => {
        label: "Category",
        values: table_category_values
      },
      "status" => {
        label: "Status",
        values: table_status_values
      }
    }
  end

  def table_category_values
    {
      "all" => "All",
      "technology" => "Technology",
      "business" => "Business",
      "marketing" => "Marketing",
      "design" => "Design"
    }
  end

  def table_status_values
    {
      "all" => "All",
      "active" => "Active",
      "inactive" => "Inactive",
      "pending" => "Pending"
    }
  end

  def apply_table_filter_and_search(users, filter_field:, filter_value:, query:)
    filtered_users = users

    if filter_value != "all"
      filtered_users = filtered_users.select { |user| table_filter_match?(user, field: filter_field, value: filter_value) }
    end

    return filtered_users if query.blank?

    normalized_query = query.downcase
    filtered_users.select do |user|
      [
        user.id.to_s,
        user.name.to_s,
        user.email.to_s,
        user.category.to_s,
        user.status.to_s
      ].any? { |candidate| candidate.downcase.include?(normalized_query) }
    end
  end

  def table_filter_match?(user, field:, value:)
    case field
    when "category"
      user.category.to_s.downcase == value
    when "status"
      user.status.to_s.downcase == value
    else
      true
    end
  end

  def select_option_icon_svg(name)
    return if name.blank?

    view_context.render(
      FlatPack::Shared::IconComponent.new(name: name, size: :sm, class: "pointer-events-none")
    )
  end

  def picker_icon_svg(name)
    return if name.blank?

    view_context.render(
      FlatPack::Shared::IconComponent.new(name: name, size: :md, class: "block shrink-0")
    )
  end

  def picker_item_payload(item)
    {
      id: item[:id],
      kind: item[:kind],
      label: item[:label],
      title: item[:title],
      name: item[:name],
      contentType: item[:content_type],
      byteSize: item[:byte_size],
      thumbnail_url: item[:thumbnail_url],
      icon: item[:icon],
      icon_svg: picker_icon_svg(item[:icon]),
      description: item[:description],
      right_text: item[:right_text],
      path: item[:path],
      badge: item[:badge],
      meta: item[:meta],
      payload: item[:payload] || {}
    }.compact
  end

  def carousel_demo_slides
    [
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=1600&h=900&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=320&h=180&fit=crop",
        alt: "Product analytics dashboard",
        caption: "Analytics dashboard concept",
        lightbox: true
      },
      {
        type: :video,
        src: "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4",
        poster: "https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=1600&h=900&fit=crop",
        caption: "Product teaser clip"
      },
      {
        type: :html,
        caption: "Email capture form",
        html: ApplicationController.render(
          renderable: FlatPack::TextInput::Component.new(
            name: "lead[email]",
            label: "Work email",
            placeholder: "you@company.com",
            required: true,
            class: "w-full"
          ),
          layout: false
        )
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1600&h=900&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=320&h=180&fit=crop",
        alt: "Planning workshop board",
        caption: "Planning workshop board",
        lightbox: false
      }
    ]
  end

  def carousel_demo_single_slide
    [
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=1600&h=900&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=320&h=180&fit=crop",
        alt: "Single slide gallery preview",
        caption: "Single slide example with lightbox enabled",
        lightbox: true
      }
    ]
  end

  def carousel_demo_chart_slides
    categories = %w[Jan Feb Mar Apr May Jun]

    [
      {
        type: :html,
        caption: "Signups trend",
        html: render_carousel_chart_card(
          FlatPack::Chart::Component.new(
            type: :line,
            title: "Signups",
            subtitle: "Last 6 months",
            height: 220,
            card: false,
            series: [{name: "Signups", data: [22, 28, 31, 36, 41, 48]}],
            options: {xaxis: {categories: categories}}
          )
        )
      },
      {
        type: :html,
        caption: "Revenue",
        html: render_carousel_chart_card(
          FlatPack::Chart::Component.new(
            type: :column,
            title: "Revenue",
            subtitle: "USD (k)",
            height: 220,
            card: false,
            series: [{name: "Revenue", data: [64, 72, 76, 83, 90, 96]}],
            options: {xaxis: {categories: categories}}
          )
        )
      },
      {
        type: :html,
        caption: "Activation rate",
        html: render_carousel_chart_card(
          FlatPack::Chart::Component.new(
            type: :area,
            title: "Activation",
            subtitle: "Percent",
            height: 220,
            card: false,
            series: [{name: "Activation", data: [41, 44, 47, 51, 55, 58]}],
            options: {xaxis: {categories: categories}}
          )
        )
      },
      {
        type: :html,
        caption: "Churn",
        html: render_carousel_chart_card(
          FlatPack::Chart::Component.new(
            type: :bar,
            title: "Churn",
            subtitle: "Accounts",
            height: 220,
            card: false,
            series: [{name: "Churn", data: [19, 16, 15, 12, 11, 9]}],
            options: {xaxis: {categories: categories}}
          )
        )
      },
      {
        type: :html,
        caption: "Channel mix",
        html: render_carousel_chart_card(
          FlatPack::Chart::Component.new(
            type: :donut,
            title: "Acquisition",
            subtitle: "Current month",
            height: 220,
            card: false,
            series: [35, 25, 20, 12, 8],
            options: {labels: ["Organic", "Paid", "Partner", "Referral", "Other"]}
          )
        )
      }
    ]
  end

  def render_carousel_chart_card(chart_component)
    ApplicationController.render(
      inline: <<~ERB,
        <%= render FlatPack::Card::Component.new(shadow: :md) do |card| %>
          <% card.body do %>
            <%= render chart_component %>
          <% end %>
        <% end %>
      ERB
      locals: {chart_component: chart_component},
      layout: false
    )
  end

  def carousel_demo_card_slides
    [
      carousel_card_slide(
        title: "Quiet desk",
        body: "A calm spot for the next pass.",
        thumb_src: "https://images.unsplash.com/photo-1497366216548-37526070297c?w=320&h=320&fit=crop"
      ),
      carousel_card_slide(
        title: "Workshop",
        body: "Notes from the planning table.",
        thumb: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=320&h=320&fit=crop"
      ),
      carousel_card_slide(
        title: "Night shift",
        body: "The late window, still lit.",
        thumb_src: "https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=320&h=320&fit=crop"
      ),
      carousel_card_slide(
        title: "No picture",
        body: "This thumb shows its number."
      )
    ]
  end

  def carousel_card_slide(title:, body:, thumb_src: nil, thumb: nil)
    {
      type: :html,
      caption: title,
      thumb_src: thumb_src,
      thumb: thumb,
      html: ApplicationController.render(
        inline: <<~ERB,
          <%= render FlatPack::Card::Component.new(shadow: :md) do |card| %>
            <% card.body do %>
              <h3 class="text-base font-semibold text-(--surface-content-color)"><%= title %></h3>
              <p class="mt-2 text-sm text-(--surface-muted-content-color)"><%= body %></p>
            <% end %>
          <% end %>
        ERB
        locals: {title: title, body: body},
        layout: false
      )
    }.compact
  end

  def carousel_demo_logo_slider_slides
    [
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/github.svg", alt: "GitHub", url: "https://github.com"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/gitlab.svg", alt: "GitLab"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/figma.svg", alt: "Figma", url: "https://figma.com"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/notion.svg", alt: "Notion", url: "https://notion.so"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/linear.svg", alt: "Linear"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/vercel.svg", alt: "Vercel", url: "https://vercel.com"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/netlify.svg", alt: "Netlify"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/stripe.svg", alt: "Stripe", url: "https://stripe.com"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/postgresql.svg", alt: "PostgreSQL"},
      {type: :image, src: "https://raw.githubusercontent.com/simple-icons/simple-icons/develop/icons/docker.svg", alt: "Docker", url: "https://docker.com"}
    ]
  end

  def chat_images_incoming_slides
    [
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1497366412874-3415097a27e7?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1497366412874-3415097a27e7?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1497366216548-37526070297c?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1497366216548-37526070297c?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1497366811353-6870744d04b2?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1497366811353-6870744d04b2?w=320&h=240&fit=crop",
        lightbox: true
      }
    ]
  end

  def chat_images_outgoing_slides
    [
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=320&h=240&fit=crop",
        lightbox: true
      },
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?w=320&h=240&fit=crop",
        lightbox: true
      }
    ]
  end

  def chat_images_single_incoming_slides
    [
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=320&h=240&fit=crop",
        lightbox: true
      }
    ]
  end

  def chat_images_single_outgoing_slides
    [
      {
        type: :image,
        src: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=1600&h=1200&fit=crop",
        thumb_src: "https://images.unsplash.com/photo-1518773553398-650c184e0bb3?w=320&h=240&fit=crop",
        lightbox: true
      }
    ]
  end

  def load_demo_theme_tokens
    return unless request.get?
    return unless request.format.html?

    mapping = DEMO_THEME_TOKEN_MAPPINGS.find { |entry| action_name.match?(entry.fetch(:action)) }
    return unless mapping

    rows = extract_theme_tokens.select do |token|
      mapping.fetch(:patterns).any? { |pattern| token.fetch(:variable).match?(pattern) }
    end
    return if rows.empty?

    @demo_theme_token_title = mapping.fetch(:title)
    @demo_theme_token_rows = rows
  end

  def extract_theme_tokens
    css = cached_theme_variables_css
    bodies = css.scan(/^:root(?:,\s*\[data-theme\])?\s*\{(?<body>.*?)^\}/m).flatten
    return [] if bodies.empty?

    bodies.join("\n").lines.filter_map do |line|
      stripped = line.strip
      next if stripped.empty? || stripped.start_with?("/*")

      match = stripped.match(/\A(--[a-z0-9-]+)\s*:\s*(.+);\z/)
      next unless match

      {
        variable: match[1],
        default_value: match[2]
      }
    end
  end

  def cached_theme_variables_css
    path = FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/variables.css")
    mtime = File.mtime(path).to_i

    cache = self.class.instance_variable_get(:@theme_variables_css_cache)
    if cache&.fetch(:mtime, nil) == mtime
      return cache.fetch(:css)
    end

    css = File.read(path)
    self.class.instance_variable_set(:@theme_variables_css_cache, {mtime: mtime, css: css})
    css
  end

  def page_cache_key
    "dummy/full-page/#{request.fullpath}:#{I18n.locale}:#{page_cache_version}"
  end

  def page_cache_version
    Digest::SHA256.hexdigest([
      flatpack_version_cache_version,
      page_template_cache_version,
      component_cache_version,
      layout_stylesheet_cache_version,
      importmap_cache_version
    ].join("|")).first(12)
  end

  def flatpack_version_cache_version
    FlatPack::VERSION
  end

  def page_template_cache_version
    template_files = Dir[Rails.root.join("app/views/layouts/**/*")]
      .concat(Dir[Rails.root.join("app/views/pages/**/*")])
      .concat(Dir[Rails.root.join("app/views/shared/**/*")])
      .sort
    template_versions = template_files.filter_map do |path|
      next unless File.file?(path)

      "#{path}:#{File.mtime(path).to_f}"
    end

    Digest::SHA256.hexdigest(template_versions.join("|"))[0, 12]
  end

  def component_cache_version
    component_roots = [
      Rails.root.join("app/components"),
      FlatPack::Engine.root.join("app/components")
    ].uniq

    component_files = component_roots.flat_map do |root|
      Dir[root.join("**/*.rb")]
    end.uniq.sort

    component_versions = component_files.filter_map do |path|
      next unless File.file?(path)

      "#{path}:#{File.mtime(path).to_f}"
    end

    Digest::SHA256.hexdigest(component_versions.join("|"))[0, 12]
  end

  def layout_stylesheet_cache_version
    stylesheet_versions = %w[
      application.css
      flat_pack/variables.css
      flat_pack/application.css
      flat_pack/rich_text.css
      flat_pack/content_editor.css
      flat_pack/inline_edit.css
    ].map do |logical_path|
      asset = Rails.application.assets.load_path.find(logical_path)
      "#{logical_path}:#{asset&.digested_path || "missing"}"
    end

    Digest::SHA256.hexdigest(stylesheet_versions.join("|"))[0, 12]
  end

  def importmap_cache_version
    importmap_versions = [
      Rails.root.join("config/importmap.rb"),
      FlatPack::Engine.root.join("config/importmap.rb")
    ].filter_map do |path|
      next unless File.file?(path)

      "#{path}:#{File.mtime(path).to_f}"
    end

    Digest::SHA256.hexdigest(importmap_versions.join("|"))[0, 12]
  end

  def serve_from_page_cache
    return if flash_preview_request?
    return unless request.format.html? && request.get?

    cached = Rails.cache.read(page_cache_key)
    return unless cached

    render html: cached.html_safe, layout: false and return
  end

  def write_to_page_cache
    return if flash_preview_request?
    return unless request.format.html? && request.get? && response.successful?

    Rails.cache.write(page_cache_key, response.body, expires_in: 1.hour)
  end

  def write_flash_demo(key)
    case key
    when "notice"
      flash[:notice] = "Saved."
    when "alert"
      flash[:alert] = "Nope. Try again."
    when "both"
      flash[:notice] = "Saved."
      flash[:alert] = "Nope. Try again."
    end
  end

  def flash_preview_request?
    params[:flash_as].present?
  end

  def disable_http_cache
    response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, max-age=0"
    response.headers["Pragma"] = "no-cache"
    response.headers["Expires"] = "0"
  end
end
