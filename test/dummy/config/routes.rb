# frozen_string_literal: true

Rails.application.routes.draw do
  if defined?(RecordingStudioUser)
    # OmniAuth callbacks only when credentials configure providers (Users adds
    # :omniauthable in that case). Password auth works without OmniAuth.
    devise_for :users,
      skip: %i[sessions registrations passwords],
      controllers: {
        confirmations: "recording_studio_user/auth/confirmations"
      }

    recording_studio_user_auth_for :users

    # RecordingStudio engine is data/API-focused and has no browser root route.
    get "/recording_studio", to: redirect("/"), as: nil
    mount RecordingStudio::Engine, at: "/recording_studio"
    mount RecordingStudioAccessible::Engine, at: "/recording_studio_accessible"
    mount RecordingStudioAccessible::Engine, at: "/admin/access", as: :recording_studio_admin_access
    mount RecordingStudioApi::Engine, at: "/recording_studio_api"
    mount RecordingStudioOauth::Engine, at: "/recording_studio_oauth"
    RecordingStudioOauth::Engine.routes.draw do
      namespace :admin do
        resources :oauth_clients, only: %i[edit update]
      end
    end
    mount RecordingStudioMcp::Engine, at: "/recording_studio_mcp"
    mount RecordingStudioAttachable::Engine, at: "/recording_studio_attachable"
    mount RecordingStudioSiteSettings::Engine, at: "/recording_studio_site_settings"
    mount RecordingStudioRootSwitchable::Engine, at: "/recording_studio_root_switchable"
    mount RecordingStudioUser::Engine => RecordingStudioUser.config.mount_path, :as => :recording_studio_users

    get "/.well-known/oauth-authorization-server",
      to: "recording_studio_oauth/oauth_discoveries#authorization_server",
      defaults: {api_key: "public"}
    RecordingStudioOauth::ProtectedResourceRegistry.draw_origin_well_known(self)

    # Cursor MCP OAuth sometimes hits /authorize, /token, and /revoke on the tunnel origin.
    get "/authorize", to: redirect(status: 302) { |_path_params, request|
      target = "/recording_studio_oauth/oauth/authorize"
      query = request.query_string
      query.empty? ? target : "#{target}?#{query}"
    }
    # 307 keeps POST method and body; 302 would not.
    post "/token", to: redirect(status: 307) { |_path_params, request|
      target = "/recording_studio_api/oauth/token"
      query = request.query_string
      query.empty? ? target : "#{target}?#{query}"
    }
    post "/revoke", to: redirect(status: 307) { |_path_params, request|
      target = "/recording_studio_api/oauth/revoke"
      query = request.query_string
      query.empty? ? target : "#{target}?#{query}"
    }

    recording_studio_admin_for :admin, at: "/admin", root_section: :root

    if defined?(RecordingStudioInternationalization)
      mount RecordingStudioInternationalization::Engine, at: "/recording_studio_internationalization"
    end

    get "studio", to: "studio#index", as: :studio
    get "studio/recording_tree", to: "recording_trees#index", as: :studio_recording_tree
  else
    # Root gem suite boots dummy without the Recording Studio host gems.
    devise_for :users
  end

  # Mount the FlatPack engine
  mount FlatPack::Engine => "/flat_pack"

  # Demo pages
  get "pages/hero"
  get "pages/hero/centered", to: "pages#hero_centered"
  get "pages/hero/centered_image", to: "pages#hero_centered_image"
  get "pages/hero/centered_image_left", to: "pages#hero_centered_image_left"
  get "pages/hero/centered_image_on_light", to: "pages#hero_centered_image_on_light"
  get "pages/hero/screenshot", to: "pages#hero_screenshot"
  get "pages/hero/split_image", to: "pages#hero_split_image"
  get "pages/hero/angled_image", to: "pages#hero_angled_image"
  get "pages/hero/image_tiles", to: "pages#hero_image_tiles"
  get "pages/hero/offset_image", to: "pages#hero_offset_image"
  get "pages/hero/display", to: "pages#hero_display"
  get "demo", to: "pages#demo"
  get "themes", to: "themes#index"
  get "themes/demos/:theme", to: "themes#demo", as: :theme_demo,
    constraints: {theme: /system|light|dark|ocean|rounded/}
  get "demo/brand_theme", to: "pages#brand_theme"
  get "demo/brand_theme/:tone", to: "pages#brand_theme", constraints: {tone: /dark/}, as: :brand_theme_dark
  get "demo/buttons", to: "pages#buttons"
  match "demo/buttons/archive", to: "pages#buttons_archive", via: [:post, :patch], as: :demo_buttons_archive
  get "demo/links", to: "pages#links"
  get "demo/buttons/pills", to: "pages#buttons_pills"
  get "demo/buttons/segmented", to: "pages#buttons_segmented"
  get "demo/buttons/groups", to: "pages#buttons_groups"
  get "demo/buttons/dropdowns", to: "pages#buttons_dropdowns"
  match "demo/buttons/dropdowns/publish", to: "pages#buttons_dropdowns_publish", via: [:post, :patch], as: :demo_buttons_dropdowns_publish
  post "demo/buttons/dropdowns/status", to: "pages#buttons_dropdown_status", as: :demo_buttons_dropdown_status
  match "demo/buttons/dropdowns/sign-out", to: "pages#buttons_dropdowns_sign_out", via: [:post, :delete], as: :demo_buttons_dropdowns_sign_out
  get "demo/buttons/trash", to: "pages#buttons_trash"
  get "demo/buttons/copy", to: "pages#buttons_copy"
  match "demo/buttons/trash/:id", to: "pages#buttons_trash_destroy", via: [:post, :delete], as: :demo_buttons_trash_item
  get "demo/billing", to: "pages#billing"
  get "demo/billing/plan_summary", to: "pages#billing_plan_summary"
  get "demo/billing/plan_picker", to: "pages#billing_plan_picker"
  match "demo/billing/plan_picker/choose", to: "pages#billing_plan_picker_choose", via: [:post, :patch], as: :demo_billing_plan_picker_choose
  get "demo/billing/usage_meter", to: "pages#billing_usage_meter"
  get "demo/billing/payment_method", to: "pages#billing_payment_method"
  get "demo/billing/invoice_list", to: "pages#billing_invoice_list"
  get "demo/billing/status_alert", to: "pages#billing_status_alert"
  get "demo/forms", to: "pages#forms"
  get "demo/forms/text_input", to: "pages#forms_text_input"
  get "demo/forms/field_height", to: "pages#forms_field_height"
  get "demo/forms/password_input", to: "pages#forms_password_input"
  get "demo/forms/email_input", to: "pages#forms_email_input"
  get "demo/forms/phone_input", to: "pages#forms_phone_input"
  post "demo/forms/phone_input", to: "pages#forms_phone_input_create"
  get "demo/forms/search_input", to: "pages#forms_search_input"
  get "demo/forms/url_input", to: "pages#forms_url_input"
  get "demo/forms/text_area", to: "pages#forms_text_area"
  post "demo/forms/text_area", to: "pages#forms_text_area_submit"
  get "demo/forms/number_input", to: "pages#forms_number_input"
  get "demo/forms/date_input", to: "pages#forms_date_input"
  get "demo/forms/date_range_input", to: "pages#forms_date_range_input"
  get "demo/forms/date_time_input", to: "pages#forms_date_time_input"
  get "demo/forms/time_input", to: "pages#forms_time_input"
  get "demo/forms/file_input", to: "pages#forms_file_input"
  get "demo/forms/image_input", to: "pages#forms_image_input"
  get "demo/forms/checkbox", to: "pages#forms_checkbox"
  get "demo/forms/fieldset", to: "pages#forms_fieldset"
  get "demo/forms/radio_group", to: "pages#forms_radio_group"
  get "demo/forms/select", to: "pages#forms_select"
  get "demo/forms/icon_picker", to: "pages#forms_icon_picker"
  get "demo/forms/select/options", to: "pages#forms_select_options"
  get "demo/forms/combobox", to: "pages#forms_combobox"
  get "demo/forms/combobox/options", to: "pages#forms_combobox_options"
  get "demo/forms/nested_multiselect", to: "pages#forms_nested_multiselect"
  get "demo/forms/switch", to: "pages#forms_switch"
  get "demo/forms/combined", to: "pages#forms_combined"
  get "demo/forms/unsaved_changes", to: "pages#forms_unsaved_changes"
  post "demo/forms/unsaved_changes", to: "pages#forms_unsaved_changes_save"
  get "demo/tables/basic", to: "pages#tables_basic"
  get "demo/tables/empty", to: "pages#tables_empty"
  get "demo/tables/sortable", to: "pages#tables_sortable"
  get "demo/tables/draggable", to: "pages#tables_draggable"
  patch "demo/tables/reorder", to: "pages#tables_reorder"
  match "demo/list/reorder", to: "pages#list_reorder", via: [:patch, :put]
  get "demo/inputs", to: redirect("/demo/forms")
  get "demo/badges", to: "pages#badges"
  get "demo/chips", to: "pages#chips"
  get "demo/color_swatches", to: "pages#color_swatches"
  get "demo/font_swatches", to: "pages#font_swatches"
  get "demo/overflow_row", to: "pages#overflow_row"
  get "demo/read_more", to: "pages#read_more"
  get "demo/divider", to: "pages#divider"
  get "demo/chip_groups", to: "pages#chip_groups"
  match "demo/chips/add_callback", to: "pages#chip_add_callback", via: [:get, :post]
  match "demo/chips/remove_callback", to: "pages#chip_remove_callback", via: [:get, :post]
  get "demo/alerts", to: "pages#alerts"
  get "demo/notices", to: "pages#notices"
  get "demo/flash", to: "pages#flash_demo"
  get "demo/cards", to: "pages#cards"
  get "demo/cover", to: "pages#cover"
  get "demo/cards/styles", to: "pages#cards_styles"
  get "demo/cards/media", to: "pages#cards_media"
  get "demo/cards/composed", to: "pages#cards_composed"
  get "demo/cards/tones", to: "pages#cards_tones"
  get "demo/breadcrumbs", to: "pages#breadcrumbs"
  get "demo/navbar", to: "pages#navbar"
  get "demo/search", to: "pages#search"
  get "demo/search_results", to: "pages#search_results"
  get "demo/picker", to: "pages#picker"
  get "demo/picker_results", to: "pages#picker_results"
  get "demo/picker_results_error", to: "pages#picker_results_error"
  post "demo/picker_submissions", to: "pages#picker_submissions", as: :demo_picker_submissions
  get "demo/sidebar_layout", to: "pages#sidebar_layout"
  get "demo/sidebar/basic", to: "pages#sidebar_basic"
  get "demo/sidebar/header", to: "pages#sidebar_header"
  get "demo/sidebar/footer", to: "pages#sidebar_footer"
  get "demo/sidebar/badges", to: "pages#sidebar_badges"
  get "demo/sidebar/grouped", to: "pages#sidebar_grouped"
  get "demo/sidebar/collapsible", to: "pages#sidebar_collapsible"
  get "demo/sidebar/collapsed", to: "pages#sidebar_collapsed"
  get "demo/sidebar/complete", to: "pages#sidebar_complete"
  get "demo/sidebar/section_title", to: "pages#sidebar_section_title"
  get "demo/email/button", to: "pages#email_button"
  get "demo/email/card", to: "pages#email_card"
  get "demo/email/footer_links", to: "pages#email_footer_links"
  get "demo/email/template_example", to: "pages#email_template_example"

  # New component demos
  get "demo/modals", to: "pages#modals"
  get "demo/modals/note", to: "modal_notes#show", as: :demo_modal_note
  get "demo/modals/note/edit", to: "modal_notes#edit", as: :demo_modal_note_edit
  get "demo/modals/note/detail", to: "modal_notes#detail", as: :demo_modal_note_detail
  patch "demo/modals/note", to: "modal_notes#update"
  get "demo/modals/note/broken", to: "modal_notes#broken", as: :demo_modal_note_broken
  get "demo/modals/page_nav", to: "page_nav_modal#show", as: :demo_page_nav_modal
  get "demo/modals/header_nav", to: "page_nav_modal#header", as: :demo_modal_header_nav
  get "demo/modals/page_nav/list", to: "page_nav_modal#list", as: :demo_page_nav_modal_list
  get "demo/modals/page_nav/kit", to: "page_nav_modal#kit", as: :demo_page_nav_modal_kit
  get "demo/modals/page_nav/packed", to: "page_nav_modal#packed", as: :demo_page_nav_modal_packed
  get "demo/modals/page_nav/solid", to: "page_nav_modal#solid", as: :demo_page_nav_modal_solid
  get "demo/modals/gallery_editor", to: "gallery_editor#gallery", as: :demo_gallery_editor
  get "demo/modals/gallery_editor/missing", to: "gallery_editor#missing", as: :demo_gallery_editor_missing
  get "demo/modals/gallery_editor/:id/photographer", to: "gallery_editor#photographer", as: :demo_gallery_editor_photographer
  get "demo/modals/gallery_editor/:id", to: "gallery_editor#edit", as: :demo_gallery_editor_image
  get "demo/drawer", to: "pages#drawer"
  get "demo/command_palette", to: "pages#command_palette"
  get "demo/kbd", to: "pages#kbd"
  get "demo/skip_link", to: "pages#skip_link"
  get "demo/stepper", to: "pages#stepper"
  get "demo/spinner", to: "pages#spinner"
  get "demo/icons", to: "pages#icons"
  get "demo/popovers", to: "pages#popovers"
  get "demo/tooltips", to: "pages#tooltips"
  get "demo/tabs", to: "pages#tabs"
  get "demo/tabs/pills", to: "pages#tabs_pills"
  get "demo/tabs/stacked_pills", to: "pages#tabs_stacked_pills"
  get "demo/toasts", to: "pages#toasts"
  get "demo/page_header", to: "pages#page_header"
  get "demo/page_title/display", to: "pages#page_title_display"
  get "demo/hero_title", to: "pages#hero_title"
  get "demo/type_scale", to: "pages#type_scale"
  get "demo/heading", to: "pages#heading"
  get "demo/text", to: "pages#text"
  get "demo/section_title", to: "pages#section_title"
  get "demo/page_nav", to: "pages#page_nav"
  get "demo/page_nav/carry", to: "page_nav_flow#show", as: :demo_page_nav_carry
  get "demo/page_nav/carry/next", to: "page_nav_flow#next_screen", as: :demo_page_nav_carry_next
  get "demo/page_nav/carry/done", to: "page_nav_flow#done", as: :demo_page_nav_carry_done
  post "demo/page_nav/carry/save", to: "page_nav_flow#create", as: :demo_page_nav_carry_save
  post "demo/page_nav/carry/close", to: "page_nav_flow#close", as: :demo_page_nav_carry_close
  post "demo/page_nav/carry/code", to: "page_nav_flow#code", as: :demo_page_nav_carry_code
  post "demo/page_nav/carry/code_check", to: "page_nav_flow#code_check", as: :demo_page_nav_carry_code_check
  post "demo/return_to/plain", to: "return_to_policy#plain", as: :demo_return_to_plain
  post "demo/return_to/stripped", to: "return_to_policy#stripped", as: :demo_return_to_stripped
  post "demo/return_to/rewritten", to: "return_to_policy#rewritten", as: :demo_return_to_rewritten
  get "demo/text/content", to: "pages#text_content"
  get "demo/text/quote", to: "pages#text_quote"
  get "demo/empty_state", to: "pages#empty_state"
  get "demo/collection", to: "pages#collection"
  get "demo/stack", to: "pages#stack"
  get "demo/cluster", to: "pages#cluster"
  get "demo/grid", to: "pages#grid"
  get "demo/grid/two_columns", to: "pages#grid_two_columns"
  get "demo/grid/movable_cards", to: "pages#grid_movable_cards"
  get "demo/tile", to: "pages#tile"
  get "demo/masonry", to: "pages#masonry"
  get "demo/collage", to: "pages#collage"
  get "demo/animated_character", to: "pages#animated_character"
  get "demo/motion", to: "pages#motion"
  get "demo/backdrop", to: "pages#backdrop"
  get "demo/backdrop/full", to: "pages#backdrop_full"
  get "demo/page_layout", to: "pages#page_layout"
  get "demo/page_transition", to: "demo/page_transitions#show", as: :demo_page_transition
  get "demo/page_nav_registry", to: "pages#page_nav_registry"
  get "demo/overlay", to: "pages#overlay"
  get "demo/video_preview", to: "pages#video_preview"
  get "demo/embed", to: "pages#embed"
  get "demo/fab", to: "pages#fab"
  get "demo/floating_frame/page", to: "pages#floating_frame_page"
  get "demo/floating_frame", to: "pages#floating_frame"
  get "demo/pagination", to: "pages#pagination"
  get "demo/charts", to: "pages#charts"
  get "demo/charts/types", to: "pages#charts_types"
  get "demo/charts/composition", to: "pages#charts_composition"
  get "demo/charts/setup", to: "pages#charts_setup"
  get "demo/charts/default_filter", to: "pages#charts_default_filter"
  get "demo/modal_filter", to: "pages#modal_filter"
  get "demo/code_blocks", to: "pages#code_blocks"
  get "demo/avatars", to: "pages#avatars"
  get "demo/avatar_groups", to: "pages#avatar_groups"
  get "demo/comments", to: "pages#comments"

  get "demo/chat/demo", to: "pages#chat_demo"
  get "demo/chat/layout", to: "pages#chat_layout"
  get "demo/chat/panel", to: "pages#chat_panel"
  get "demo/chat/message_list", to: "pages#chat_message_list"
  get "demo/chat/message_group", to: "pages#chat_message_group"
  get "demo/chat/sent_message", to: "pages#chat_sent_message"
  get "demo/chat/received_message", to: "pages#chat_received_message"
  get "demo/chat/file_message", to: "pages#chat_file_message"
  get "demo/chat/link_card", to: "pages#chat_link_card"
  get "demo/chat/files/:slug", to: "pages#chat_file_download", as: :demo_chat_file_download,
    constraints: {slug: /[a-z0-9-]+/}
  get "demo/chat/images", to: "pages#chat_images"
  get "demo/chat/image_message", to: redirect("/demo/chat/images")
  get "demo/chat/image_deck", to: redirect("/demo/chat/images")
  get "demo/chat/system_message", to: "pages#chat_system_message"
  get "demo/chat/inbox_row", to: "pages#chat_inbox_row"
  get "demo/chat/attachment", to: "pages#chat_attachment"
  get "demo/chat/date_divider", to: "pages#chat_date_divider"
  get "demo/chat/typing_indicator", to: "pages#chat_typing_indicator"
  get "demo/chat/composer", to: "pages#chat_composer"

  get "demo/carousel", to: "pages#carousel"
  get "demo/carousel/first-paint", to: "pages#carousel_first_paint"
  get "demo/lightbox", to: "pages#lightbox"

  namespace :demo do
    get "inline_edit", to: "inline_edits#show", as: :inline_edit
    get "inline_edit/bench", to: "inline_edits#bench", as: :inline_edit_bench
    get "inline_edit/frame", to: "inline_edits#frame", as: :inline_edit_frame
    patch "inline_edit", to: "inline_edits#update"
    patch "inline_edit/fail", to: "inline_edits#fail", as: :inline_edit_fail

    get "collection_editor", to: "collection_editors#show", as: :collection_editor
    get "collection_editor/people", to: "collection_editors#search_people", as: :collection_editor_people
    post "collection_editor/people", to: "collection_editors#create_person"
    get "collection_editor/people/:id/edit", to: "collection_editors#edit_person", as: :edit_collection_editor_person
    get "collection_editor/people/:id", to: "collection_editors#show_person"
    patch "collection_editor/people/:id", to: "collection_editors#update_person", as: :collection_editor_person
    get "collection_editor/images", to: "collection_editors#search_images", as: :collection_editor_images
    post "collection_editor/images", to: "collection_editors#create_image"
    get "collection_editor/images/:id", to: "collection_editors#show_image"
    patch "collection_editor/images/:id", to: "collection_editors#update_image", as: :collection_editor_image
    patch "collection_editor/:id/reorder", to: "collection_editors#reorder", as: :reorder_collection_editor
    patch "collection_editor/:id/reorder_gallery", to: "collection_editors#reorder_gallery", as: :reorder_collection_editor_gallery
    patch "collection_editor/:id/gallery", to: "collection_editors#update_gallery", as: :collection_editor_gallery
    patch "collection_editor/:id", to: "collection_editors#update", as: :collection_editor_project

    resources :comments, only: [:create] do
      post :replies, on: :member
    end

    resources :chat_groups, only: [] do
      resources :messages, only: [:index, :create], controller: "chat_messages" do
        collection do
          post :preview
        end
      end
    end
  end

  get "demo/admin", to: "pages#admin"

  # New components
  get "demo/progress", to: "pages#progress"
  get "demo/collapse", to: "pages#collapse"
  get "demo/accordion", to: "pages#accordion"
  get "demo/pagination_infinite", to: "pages#pagination_infinite"
  get "demo/range_input", to: "pages#range_input"
  get "demo/skeletons", to: "pages#skeletons"
  get "demo/list", to: "pages#list"
  get "demo/tree", to: "pages#tree"
  get "demo/timeline", to: "pages#timeline"
  get "demo/timestamp", to: "pages#timestamp"
  get "demo/local_time", to: "pages#local_time"
  get "demo/red_dot", to: "pages#red_dot"
  get "demo/notification", to: "pages#notification"

  # Form submission endpoints for demonstration
  post "demo/forms/create", to: "pages#forms_create"
  patch "demo/forms/update", to: "pages#forms_update"
  put "demo/forms/update", to: "pages#forms_update"
  delete "demo/forms/destroy", to: "pages#forms_destroy"

  # Mobile demos
  get "mobile", to: "mobile#index"
  get "mobile/bottom_nav", to: "mobile#bottom_nav"
  get "mobile/fab", to: "mobile#fab"

  resources :articles, path: "demo/articles", except: [:destroy]
  post "demo/articles/upload_image", to: "article_images#create", as: :article_upload_image

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", :as => :rails_health_check

  # Defines the root path route ("/")
  root "pages#demo"
end
