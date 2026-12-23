# frozen_string_literal: true

# Single source of truth for dummy-app demo navigation and top-nav search.
# Sidebar and searchable_items both read from here so they stay aligned.
class DemoCatalog
  # Each section has a title and entries.
  # Entry shapes:
  #   item:  { type: :item, title:, path:, description:, icon: }
  #   group: { type: :group, title:, icon:, children: [item hashes without type] }
  SECTIONS = [
    {
      title: "Getting Started",
      entries: [
        {type: :item, title: "Overview", path: "/demo", description: "FlatPack component library home", icon: :home},
        {
          type: :group,
          title: "Themes",
          icon: :cog,
          children: [
            {title: "Theme Variables", path: "/themes", description: "Theme token values and CSS variable reference", icon: :type},
            {title: "System theme", path: "/themes/demos/system", description: "System color scheme demo", icon: :monitor},
            {title: "Light theme", path: "/themes/demos/light", description: "Light color scheme demo", icon: :monitor},
            {title: "Dark theme", path: "/themes/demos/dark", description: "Dark color scheme demo", icon: :monitor},
            {title: "Ocean theme", path: "/themes/demos/ocean", description: "Ocean color scheme demo", icon: :monitor},
            {title: "Rounded theme", path: "/themes/demos/rounded", description: "Rounded theme demo", icon: :monitor},
            {title: "Brand on body", path: "/demo/brand_theme/dark", description: "Semantic-only brand dark theme on body", icon: :monitor}
          ]
        }
      ]
    },
    {
      title: "Interactive",
      entries: [
        {
          type: :group,
          title: "Buttons",
          icon: :square,
          children: [
            {title: "Buttons", path: "/demo/buttons", description: "Button styles, sizes, and states", icon: :square},
            {title: "Links", path: "/demo/links", description: "Link component examples", icon: :link},
            {title: "Pill Buttons", path: "/demo/buttons/pills", description: "Pill-style button and filter links", icon: :square},
            {title: "Segmented", path: "/demo/buttons/segmented", description: "Segmented button selected-state patterns", icon: :square},
            {title: "Button Groups", path: "/demo/buttons/groups", description: "Grouped buttons wrapped together", icon: :square},
            {title: "Dropdowns", path: "/demo/buttons/dropdowns", description: "Button dropdown menus and positions", icon: :chevron_down},
            {title: "Trash Button", path: "/demo/buttons/trash", description: "Two-step delete with a confirm swap", icon: :square},
            {title: "Copy Button", path: "/demo/buttons/copy", description: "Copy a string or another element", icon: :square}
          ]
        },
        {
          type: :group,
          title: "Billing",
          icon: :credit_card,
          children: [
            {title: "Billing", path: "/demo/billing", description: "Billing component family overview", icon: :credit_card},
            {title: "Plan Summary", path: "/demo/billing/plan_summary", description: "Current plan card with status and actions", icon: :box},
            {title: "Plan Picker", path: "/demo/billing/plan_picker", description: "Compare and select plans", icon: :square},
            {title: "Usage Meter", path: "/demo/billing/usage_meter", description: "Usage against plan limits", icon: :dashboard},
            {title: "Payment Method", path: "/demo/billing/payment_method", description: "Saved card display and empty state", icon: :credit_card},
            {title: "Invoice List", path: "/demo/billing/invoice_list", description: "Invoice history table with status badges", icon: :table},
            {title: "Status Alert", path: "/demo/billing/status_alert", description: "Past-due and billing status alerts", icon: :alert}
          ]
        },
        {type: :item, title: "Modals", path: "/demo/modals", description: "Dialog overlays with focus trap", icon: :box},
        {type: :item, title: "FAB", path: "/demo/fab", description: "Corner button, or a stack of actions", icon: :plus},
        {type: :item, title: "Floating frame", path: "/demo/floating_frame", description: "A corner button that opens a page", icon: :square},
        {type: :item, title: "Inline edit", path: "/demo/inline_edit", description: "Click a title. Type. It stays a title.", icon: :pencil},
        {type: :item, title: "Drawers", path: "/demo/drawer", description: "Edge panels for filters and details", icon: :menu},
        {type: :item, title: "Command palette", path: "/demo/command_palette", description: "Searchable command overlay, also Cmd+K", icon: :search},
        {type: :item, title: "Popovers", path: "/demo/popovers", description: "Click-triggered floating content", icon: :question},
        {type: :item, title: "Tooltips", path: "/demo/tooltips", description: "Hover/focus tooltips", icon: :question},
        {
          type: :group,
          title: "Tabs",
          icon: :folder,
          children: [
            {title: "Underline Tabs", path: "/demo/tabs", description: "Underlined tabs with keyboard navigation", icon: :folder},
            {title: "Pills tabs", path: "/demo/tabs/pills", description: "Pill-style tabs with shared accessibility behavior", icon: :folder},
            {title: "Stacked pills", path: "/demo/tabs/stacked_pills", description: "Vertical pill-style tabs with two-column layout on larger screens", icon: :folder}
          ]
        },
        {type: :item, title: "Toasts", path: "/demo/toasts", description: "Auto-dismissing notifications", icon: :bell},
        {type: :item, title: "Collapse", path: "/demo/collapse", description: "Expandable and collapsible content sections", icon: :chevron_down},
        {type: :item, title: "Accordion", path: "/demo/accordion", description: "Accordion with single or multiple open panels", icon: :chevron_down}
      ]
    },
    {
      title: "Forms",
      entries: [
        {
          type: :group,
          title: "Forms",
          icon: :edit_3,
          children: [
            {title: "Submit Buttons", search_title: "Forms", path: "/demo/forms", description: "Form submit patterns with HTTP methods", icon: :square},
            {title: "Text Input", path: "/demo/forms/text_input", description: "Single-line text input examples", icon: :type},
            {title: "Same height", path: "/demo/forms/field_height", description: "Single-line fields beside a button of the same size", icon: :type},
            {title: "Password Input", path: "/demo/forms/password_input", description: "Masked text input with visibility toggle", icon: :settings},
            {title: "Email Input", path: "/demo/forms/email_input", description: "Email-specific input examples", icon: :type},
            {title: "Phone Input", path: "/demo/forms/phone_input", description: "Telephone input examples", icon: :type},
            {title: "Search Input", path: "/demo/forms/search_input", description: "Search field with helper affordances", icon: :search},
            {title: "URL Input", path: "/demo/forms/url_input", description: "URL input examples", icon: :type},
            {title: "Text Area", path: "/demo/forms/text_area", description: "Multiline text input examples", icon: :align_left},
            {title: "Number Input", path: "/demo/forms/number_input", description: "Numeric input with constraints", icon: :type},
            {title: "Date Input", path: "/demo/forms/date_input", description: "Date picker input examples", icon: :calendar},
            {title: "Date Range Input", path: "/demo/forms/date_range_input", description: "Date range input examples", icon: :calendar},
            {title: "Date Time Input", path: "/demo/forms/date_time_input", description: "Datetime-local input examples", icon: :calendar},
            {title: "Time Input", path: "/demo/forms/time_input", description: "Native time input examples", icon: :calendar},
            {title: "File Input", path: "/demo/forms/file_input", description: "Dropzone and button file fields", icon: :box},
            {title: "Image Input", path: "/demo/forms/image_input", description: "One picture, with a preview and a remove button", icon: :image},
            {title: "Checkbox", path: "/demo/forms/checkbox", description: "Checkbox input examples", icon: :square},
            {title: "Fieldset", path: "/demo/forms/fieldset", description: "Name a group of related fields", icon: :square},
            {title: "Radio Group", path: "/demo/forms/radio_group", description: "Single-choice radios, pills, cards, or colour dots", icon: :square},
            {title: "Select", path: "/demo/forms/select", description: "Dropdown select input examples", icon: :chevron_down},
            {title: "Icon picker", path: "/demo/forms/icon_picker", description: "Choose a Heroicon from a grid", icon: :sparkles},
            {title: "Combobox", path: "/demo/forms/combobox", description: "Searchable single-choice field with a typed filter", icon: :search},
            {title: "Collection Editor", path: "/demo/collection_editor", description: "Ordered related records with a person picker, a library image join, and join fields", icon: :users},
            {title: "Nested Multiselect", path: "/demo/forms/nested_multiselect", description: "Parent and child checkbox multiselect examples", icon: :square},
            {title: "Picker", path: "/demo/picker", description: "Reusable file and image picker for any workflow", icon: :image},
            {title: "Switch", path: "/demo/forms/switch", description: "Toggle switch input examples", icon: :settings},
            {title: "Range Input", path: "/demo/range_input", description: "Slider input with live value", icon: :settings},
            {title: "Combined Form", path: "/demo/forms/combined", description: "Full form with multiple input types", icon: :edit_3},
            {title: "Unsaved changes", path: "/demo/forms/unsaved_changes", description: "Save button turns primary when a form has unsaved changes", icon: :edit_3}
          ]
        }
      ]
    },
    {
      title: "Email",
      entries: [
        {
          type: :group,
          title: "Email Components",
          icon: :envelope,
          children: [
            {title: "Button", search_title: "Email Button", path: "/demo/email/button", description: "Email-safe CTA button component", icon: :square},
            {title: "Card", search_title: "Email Card", path: "/demo/email/card", description: "Email-safe table-based content wrapper", icon: :box},
            {title: "Footer Links", search_title: "Email Footer Links", path: "/demo/email/footer_links", description: "Email-safe footer links list component", icon: :link},
            {title: "Template Example", search_title: "Email Template Example", path: "/demo/email/template_example", description: "Composed transactional email example built from FlatPack email components", icon: :envelope}
          ]
        }
      ]
    },
    {
      title: "Data Display",
      entries: [
        {type: :item, title: "Modal Filter", path: "/demo/modal_filter", description: "Modal-only filter content with dedicated Filter trigger flow", icon: :funnel},
        {
          type: :group,
          title: "Tables",
          icon: :table,
          children: [
            {title: "Basic", search_title: "Tables: Basic", path: "/demo/tables/basic", description: "Basic table examples with formatting and actions", icon: :table},
            {title: "Empty", search_title: "Tables: Empty", path: "/demo/tables/empty", description: "Empty state table rendering with no rows", icon: :inbox},
            {title: "Sortable", search_title: "Tables: Sortable", path: "/demo/tables/sortable", description: "Sortable columns with Turbo frame updates", icon: :chevron_down},
            {title: "Draggable", search_title: "Tables: Draggable", path: "/demo/tables/draggable", description: "Drag-and-drop row reordering with persistence", icon: :dashboard}
          ]
        },
        {type: :item, title: "Pagination", path: "/demo/pagination", description: "Page navigation with Pagy", icon: :chevron_right},
        {type: :item, title: "Infinite Scroll", path: "/demo/pagination_infinite", description: "Infinite scrolling pagination patterns", icon: :chevron_down},
        {
          type: :group,
          title: "Charts",
          icon: :dashboard,
          children: [
            {title: "Overview", search_title: "Charts", path: "/demo/charts", description: "Data visualization with ApexCharts", icon: :dashboard},
            {title: "Types", search_title: "Charts: Types", path: "/demo/charts/types", description: "Line, column, bar, area, donut, gauge, and geo charts", icon: :dashboard},
            {title: "Composition", search_title: "Charts: Composition", path: "/demo/charts/composition", description: "Slots, filters, grids, and card-free chart layouts", icon: :dashboard},
            {title: "Setup", search_title: "Charts: Setup", path: "/demo/charts/setup", description: "Setup instructions and ApexCharts options", icon: :dashboard},
            {title: "Default Filter", search_title: "Charts: Default Filter", path: "/demo/charts/default_filter", description: "Date range and optional status filter for chart controls", icon: :dashboard}
          ]
        },
        {
          type: :group,
          title: "Grid",
          icon: :dashboard,
          children: [
            {title: "Layouts", search_title: "Grid", path: "/demo/grid", description: "Responsive grid layouts", icon: :dashboard},
            {title: "Two Columns", search_title: "Grid: Two Columns", path: "/demo/grid/two_columns", description: "Two-column layout with one card in each column", icon: :dashboard},
            {title: "Movable Cards", search_title: "Grid: Movable Cards", path: "/demo/grid/movable_cards", description: "Draggable card grid with persisted ordering", icon: :chevron_down}
          ]
        },
        {
          type: :group,
          title: "Stack & Cluster",
          icon: :dashboard,
          children: [
            {title: "Stack", search_title: "Stack", path: "/demo/stack", description: "Vertical flex with the Grid gap scale", icon: :align_left},
            {title: "Cluster", search_title: "Cluster", path: "/demo/cluster", description: "Wrapping horizontal flex with gap and justify", icon: :dashboard}
          ]
        },
        {type: :item, title: "Masonry", path: "/demo/masonry", description: "A photo wall. Each tile is a link, a badge, and a filename", icon: :image},
        {type: :item, title: "Tile", path: "/demo/tile", description: "A square thumbnail you can tick, or a folder you can open", icon: :photo},
        {type: :item, title: "Collage", path: "/demo/collage", description: "Tilted cards in a grid. They stack straight on a small screen", icon: :photo},
        {type: :item, title: "Animated characters", path: "/demo/animated_character", description: "A tiny bot with moods, and icons that wiggle, pop, draw, spin, or nudge", icon: :sparkles},
        {type: :item, title: "Motion", path: "/demo/motion", description: "A labelled gallery of fade, rise, blur, scale, wipe, zoom, words, lines, and numbers", icon: :sparkles},
        {type: :item, title: "Backdrop", path: "/demo/backdrop", description: "A blurred photo behind a hero, a card, or the whole window", icon: :image},
        {type: :item, title: "Page layout", path: "/demo/page_layout", description: "A public page. One column, a bar, and a footer", icon: :document},
        {type: :item, title: "Overlay", path: "/demo/overlay", description: "Place a badge, icon, or button on a photo", icon: :image},
        {type: :item, title: "Video preview", path: "/demo/video_preview", description: "Play a clip when you ask. The player stays unloaded until then", icon: :play},
        {type: :item, title: "Embed", path: "/demo/embed", description: "A map or a clip in a framed iframe. Give it a title", icon: :link},
        {type: :item, title: "Code Blocks", path: "/demo/code_blocks", description: "Reusable snippets for demo pages", icon: :type},
        {type: :item, title: "Avatars", path: "/demo/avatars", description: "Avatar examples with images, initials, and status", icon: :user},
        {type: :item, title: "Avatar Groups", path: "/demo/avatar_groups", description: "Stacked avatar groups with overflow and overlap", icon: :users},
        {type: :item, title: "Carousel", path: "/demo/carousel?anchor=component-method-variables-carousel-0", description: "FlatPack carousel demo with mixed media and navigation controls", icon: :image},
        {type: :item, title: "Lightbox", path: "/demo/lightbox", description: "One overlay for a masonry wall, a single photo, a button, and a carousel", icon: :image},
        {type: :item, title: "Progress", path: "/demo/progress", description: "Progress indicators and loading states", icon: :dashboard},
        {type: :item, title: "Skeletons", path: "/demo/skeletons", description: "Skeleton loading placeholders", icon: :square},
        {type: :item, title: "List", path: "/demo/list", description: "List component demos and selectable rows", icon: :align_left},
        {type: :item, title: "Tree", path: "/demo/tree", description: "Folder tree views for folder structures and hierarchical lists", icon: :folder},
        {type: :item, title: "Timeline", path: "/demo/timeline", description: "Chronological timeline layouts", icon: :calendar},
        {type: :item, title: "Timestamp", path: "/demo/timestamp", description: "Relative timestamps with hover tooltip absolute time", icon: :calendar},
        {type: :item, title: "Notification", path: "/demo/notification", description: "Notification popover and list patterns", icon: :bell}
      ]
    },
    {
      title: "Helpers",
      entries: [
        {type: :item, title: "Local Time", path: "/demo/local_time", description: "Local time helper formatting", icon: :clock},
        {type: :item, title: "Red Dot", path: "/demo/red_dot", description: "Unread and attention indicator dots", icon: :bell},
        {type: :item, title: "Icons", path: "/demo/icons", description: "Heroicons and brand marks drawn on the server", icon: :sparkles}
      ]
    },
    {
      title: "Layout",
      entries: [
        {type: :item, title: "Hero", path: "/pages/hero", description: "Landing-page heroes on the page surface, not a gradient wash", icon: :rectangle_group},
        {type: :item, title: "Cover", path: "/demo/cover", description: "A full-width banner, on a page or on a card", icon: :image},
        {
          type: :group,
          title: "Cards",
          icon: :box,
          children: [
            {title: "Overview", search_title: "Cards", path: "/demo/cards", description: "Composed card layouts", icon: :box},
            {title: "Styles", search_title: "Cards: Styles", path: "/demo/cards/styles", description: "Card styles, padding, slots, and clickable cards", icon: :box},
            {title: "Colour", search_title: "Cards: Colour", path: "/demo/cards/tones", description: "Card backgrounds plus shadow, border, and hover", icon: :box},
            {title: "Media", search_title: "Cards: Media", path: "/demo/cards/media", description: "Media gallery cards and aspect ratios", icon: :image},
            {title: "Composed", search_title: "Cards: Composed", path: "/demo/cards/composed", description: "Product, stat, profile, pricing, and list cards", icon: :box},
            {title: "Cover", search_title: "Cards: Cover", path: "/demo/cover", description: "Banner on the top of a card, with an emblem on the edge", icon: :image}
          ]
        },
        {
          type: :group,
          title: "Text",
          icon: :align_left,
          children: [
            {title: "Page Title", path: "/demo/page_header", description: "Page title with optional subtitle", icon: :type},
            {title: "Hero Title", path: "/demo/hero_title", description: "Cover headlines in four fluid sizes", icon: :type},
            {title: "Heading", path: "/demo/heading", description: "Bare headings. Level and size are independent", icon: :type},
            {title: "Text", path: "/demo/text", description: "Body copy with size, ink, and weight", icon: :type},
            {title: "Type scale", path: "/demo/type_scale", description: "Kit type rungs from xs through 8xl, plus display", icon: :type},
            {title: "Section Title", path: "/demo/section_title", description: "In-page headings with size, spacing, and a trailing slot", icon: :type},
            {title: "Content", path: "/demo/text/content", description: "Article type for CMS HTML", icon: :align_left},
            {title: "Read more", path: "/demo/read_more", description: "Clamp a block, then show the rest", icon: :align_left},
            {title: "Quote", path: "/demo/text/quote", description: "Blockquote and citation text examples", icon: :message_circle}
          ]
        },
        {type: :item, title: "Empty State", path: "/demo/empty_state", description: "Empty screens that invite the next action", icon: :folder},
        {type: :item, title: "Overflow Row", path: "/demo/overflow_row", description: "One-row layout that scrolls sideways when items do not fit", icon: :chevron_right},
        {type: :item, title: "Collection", path: "/demo/collection", description: "Grid, wrap, or stack of buttons, badges, and chips", icon: :dashboard},
        {type: :item, title: "Stepper", path: "/demo/stepper", description: "Horizontal and vertical progress through named steps", icon: :chevron_right},
        {type: :item, title: "Divider", path: "/demo/divider", description: "Horizontal rule with optional centered label for stacked auth actions", icon: :minus}
      ]
    },
    {
      title: "Feedback",
      entries: [
        {type: :item, title: "Alerts", path: "/demo/alerts", description: "Status and feedback messages", icon: :alert},
        {type: :item, title: "Notice", path: "/demo/notices", description: "Polite info and success messages", icon: :alert},
        {type: :item, title: "Spinner", path: "/demo/spinner", description: "Loading spinner for buttons and inline waits", icon: :dashboard},
        {type: :item, title: "Keyboard", path: "/demo/kbd", description: "Keyboard shortcut keycaps", icon: :type},
        {type: :item, title: "Badges", path: "/demo/badges", description: "Label and status indicators", icon: :dashboard},
        {type: :item, title: "Chips", path: "/demo/chips", description: "Compact filter and tag components", icon: :dashboard},
        {type: :item, title: "Chip Groups", path: "/demo/chip_groups", description: "Wrapping and non-wrapping chip collections", icon: :dashboard},
        {type: :item, title: "Color Swatches", path: "/demo/color_swatches", description: "Named colour circles that open the native colour picker", icon: :dashboard},
        {type: :item, title: "Font Swatches", path: "/demo/font_swatches", description: "Circular font sample that opens a FlatPack Popover menu", icon: :type}
      ]
    },
    {
      title: "Navigation",
      entries: [
        {type: :item, title: "Breadcrumbs", path: "/demo/breadcrumbs", description: "Hierarchical navigation trails", icon: :chevron_right},
        {type: :item, title: "Skip link", path: "/demo/skip_link", description: "Keyboard skip to the main content", icon: :chevron_right},
        {type: :item, title: "Page Nav", path: "/demo/page_nav", description: "Back, close, and page action navigation bar", icon: :chevron_left},
        {type: :item, title: "Top Nav", path: "/demo/navbar", description: "Header layout with left, center, and right slots", icon: :monitor},
        {type: :item, title: "Search", path: "/demo/search", description: "Reusable search component with live results", icon: :search},
        {
          type: :group,
          title: "Sidebar",
          icon: :laptop,
          children: [
            {title: "Layout", search_title: "Sidebar Layout", path: "/demo/sidebar_layout", description: "Sidebar layout shell with left/right positioning", icon: :monitor},
            {title: "Basic", search_title: "Sidebar Basic", path: "/demo/sidebar/basic", description: "Basic sidebar with header, items, and footer", icon: :home},
            {title: "Header", search_title: "Sidebar Header", path: "/demo/sidebar/header", description: "Header configurations for sidebar branding and actions", icon: :type},
            {title: "Footer", search_title: "Sidebar Footer", path: "/demo/sidebar/footer", description: "Footer patterns for status, metadata, and account actions", icon: :align_left},
            {title: "Badges", search_title: "Sidebar with Badges", path: "/demo/sidebar/badges", description: "Sidebar navigation items with badges", icon: :dashboard},
            {title: "Grouped", search_title: "Sidebar Grouped", path: "/demo/sidebar/grouped", description: "Sidebar navigation with grouped items", icon: :folder},
            {title: "Collapsible", search_title: "Sidebar Collapsible", path: "/demo/sidebar/collapsible", description: "Sidebar groups that expand and collapse", icon: :chevron_down},
            {title: "Collapsed", search_title: "Sidebar Collapsed", path: "/demo/sidebar/collapsed", description: "Icon-only collapsed sidebar pattern", icon: :menu},
            {title: "Complete", search_title: "Sidebar Complete", path: "/demo/sidebar/complete", description: "Full-featured sidebar composition", icon: :box},
            {title: "Section Title", search_title: "Sidebar Section Title", path: "/demo/sidebar/section_title", description: "Category labels that group sidebar navigation items", icon: :type}
          ]
        },
        {type: :item, title: "Bottom Nav", path: "/mobile/bottom_nav", description: "Mobile bottom navigation demo", icon: :menu},
        {type: :item, title: "Mobile", path: "/mobile", description: "Mobile demo index", icon: :menu, search_only: true}
      ]
    },
    {
      title: "Demo",
      entries: [
        {type: :item, title: "Admin Page", path: "/demo/admin", description: "Admin page composition demo", icon: :monitor},
        {type: :item, title: "Comments", path: "/demo/comments", description: "Comments threads and reply composer patterns", icon: :users},
        {
          type: :group,
          title: "Chat",
          icon: :message_circle,
          children: [
            {title: "Chat Demo", path: "/demo/chat/demo", description: "End-to-end chat demo experience", icon: :message_circle},
            {title: "Layout", search_title: "Chat Layout", path: "/demo/chat/layout", description: "Two-panel chat layout examples", icon: :dashboard},
            {title: "Panel", search_title: "Chat Panel", path: "/demo/chat/panel", description: "Chat panel container patterns", icon: :box},
            {title: "Message List", search_title: "Chat Message List", path: "/demo/chat/message_list", description: "Chat message list patterns", icon: :align_left},
            {title: "Message Group", search_title: "Chat Message Group", path: "/demo/chat/message_group", description: "Grouped chat message patterns", icon: :users},
            {title: "Sent Message", search_title: "Chat Sent Message", path: "/demo/chat/sent_message", description: "Outgoing message examples", icon: :message_circle},
            {title: "Received Message", search_title: "Chat Received Message", path: "/demo/chat/received_message", description: "Incoming message examples", icon: :message_circle},
            {title: "File Message", search_title: "Chat File Message", path: "/demo/chat/file_message", description: "File attachment message examples", icon: :file},
            {title: "Link Card", search_title: "Chat Link Card", path: "/demo/chat/link_card", description: "Page link cards in a chat thread", icon: :link},
            {title: "Images", search_title: "Chat Images", path: "/demo/chat/images", description: "Single and multi-image chat message examples with carousel lightbox", icon: :image},
            {title: "System Message", search_title: "Chat System Message", path: "/demo/chat/system_message", description: "System message examples", icon: :info},
            {title: "Inbox Row", search_title: "Chat Inbox Row", path: "/demo/chat/inbox_row", description: "Inbox row component examples", icon: :align_left},
            {title: "Attachment", search_title: "Chat Attachment", path: "/demo/chat/attachment", description: "Attachment component examples", icon: :file},
            {title: "Date Divider", search_title: "Chat Date Divider", path: "/demo/chat/date_divider", description: "Date divider component examples", icon: :calendar},
            {title: "Typing Indicator", search_title: "Chat Typing Indicator", path: "/demo/chat/typing_indicator", description: "Typing indicator component examples", icon: :edit_3},
            {title: "Composer", search_title: "Chat Composer", path: "/demo/chat/composer", description: "Composer input and action patterns", icon: :edit_3}
          ]
        },
        {type: :item, title: "Articles", path: "/demo/articles", description: "Articles CRUD demo with rich text", icon: :edit_3}
      ]
    }
  ].freeze

  def self.sections
    SECTIONS
  end

  def self.searchable_items
    items = []

    SECTIONS.each do |section|
      section.fetch(:entries).each do |entry|
        case entry[:type]
        when :item
          next if entry[:sidebar_only]

          items << search_entry(entry)
        when :group
          entry.fetch(:children).each do |child|
            next if child[:sidebar_only]

            items << search_entry(child)
          end
        end
      end
    end

    basic = items.find { |item| item[:title] == "Tables: Basic" }
    if basic
      items.insert(
        items.index(basic),
        {title: "Tables", description: basic[:description], url: basic[:url]}
      )
    end

    items.compact
  end

  def self.search(query, limit: 10)
    needle = query.to_s.strip.downcase
    return [] if needle.blank?

    searchable_items
      .map { |item| [search_score(item, needle), item] }
      .select { |score, _item| score.positive? }
      .sort_by { |score, item| [-score, item[:title].to_s] }
      .first(limit)
      .map(&:last)
  end

  def self.search_score(item, query)
    title = item[:title].to_s.downcase
    description = item[:description].to_s.downcase
    title_words = search_words(title)
    description_words = search_words(description)

    return 100 if title == query
    return 90 if title.start_with?(query)
    return 80 if title.include?(query)
    return 70 if title_words.any? { |word| word.start_with?(query) }
    return 40 if description == query || description.start_with?(query)
    return 30 if query.include?(" ") && description.include?(query)
    return 20 if description_words.any? { |word| word == query || word == "#{query}s" }

    0
  end
  private_class_method :search_score

  def self.search_words(text)
    text.split(/[^a-z0-9]+/).reject(&:empty?)
  end
  private_class_method :search_words

  def self.search_entry(entry)
    {
      title: entry[:search_title] || entry.fetch(:title),
      description: entry.fetch(:description),
      url: resolve_path(entry.fetch(:path))
    }
  end
  private_class_method :search_entry

  def self.resolve_path(path)
    path
  end
  private_class_method :resolve_path
end
