# frozen_string_literal: true

# Pin npm packages by running ./bin/importmap

pin "application"
pin "tiptap_demo_addons", to: "tiptap_demo_addons.js"
pin "tiptap_lazy_addon", to: "tiptap_lazy_addon.js", preload: false
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "controllers/flat_pack/nested_multiselect_controller", to: "flat_pack/controllers/nested_multiselect_controller.js", preload: false
pin "flat_pack/local_time", to: "flat_pack/local_time.js", preload: false
pin "flat_pack/copy", to: "flat_pack/copy.js", preload: false
pin "flat_pack/clipboard", to: "flat_pack/clipboard.js", preload: false
pin "flat_pack/focus_trap", to: "flat_pack/focus_trap.js", preload: false
pin "flat_pack/click_outside", to: "flat_pack/click_outside.js", preload: false
pin "flat_pack/positioning", to: "flat_pack/positioning.js", preload: false
pin "flat_pack/phone_number", to: "flat_pack/phone_number.js", preload: false
pin "flat_pack/remote_query", to: "flat_pack/remote_query.js", preload: false
pin "flat_pack/reorder_items", to: "flat_pack/reorder_items.js", preload: false

# Third-party libraries. preload: false so a page that never imports them does not modulepreload these files.
pin "apexcharts", to: "https://cdn.jsdelivr.net/npm/apexcharts@3.45.1/dist/apexcharts.esm.js", preload: false

# TipTap rich text editor dependencies.
TIPTAP_VERSION = "2.27.2" unless defined?(TIPTAP_VERSION)

# esm.sh resolves an extension peer range to a newer @tiptap/core than TIPTAP_VERSION.
# ?deps= builds every extension against this core and @tiptap/pm. The core pin uses the
# pm half of that query so it re-exports the same core.mjs the extensions import.
# Do not mark @tiptap/pm external. Flatpack does not pin it, and the package root 404s.
TIPTAP_EXTENSION_DEPS = "?deps=@tiptap/core@#{TIPTAP_VERSION},@tiptap/pm@#{TIPTAP_VERSION}" unless defined?(TIPTAP_EXTENSION_DEPS)
TIPTAP_CORE_DEPS = "?deps=@tiptap/pm@#{TIPTAP_VERSION}" unless defined?(TIPTAP_CORE_DEPS)

pin "@tiptap/core", to: "https://esm.sh/@tiptap/core@#{TIPTAP_VERSION}#{TIPTAP_CORE_DEPS}", preload: false
pin "@tiptap/starter-kit", to: "https://esm.sh/@tiptap/starter-kit@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-bubble-menu", to: "https://esm.sh/@tiptap/extension-bubble-menu@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-floating-menu", to: "https://esm.sh/@tiptap/extension-floating-menu@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-placeholder", to: "https://esm.sh/@tiptap/extension-placeholder@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-character-count", to: "https://esm.sh/@tiptap/extension-character-count@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-link", to: "https://esm.sh/@tiptap/extension-link@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-underline", to: "https://esm.sh/@tiptap/extension-underline@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-text-align", to: "https://esm.sh/@tiptap/extension-text-align@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "lowlight", to: "https://esm.sh/lowlight@3", preload: false
pin "@tiptap/extension-highlight", to: "https://esm.sh/@tiptap/extension-highlight@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-text-style", to: "https://esm.sh/@tiptap/extension-text-style@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-color", to: "https://esm.sh/@tiptap/extension-color@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-typography", to: "https://esm.sh/@tiptap/extension-typography@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-image", to: "https://esm.sh/@tiptap/extension-image@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-code-block-lowlight", to: "https://esm.sh/@tiptap/extension-code-block-lowlight@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-task-list", to: "https://esm.sh/@tiptap/extension-task-list@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-task-item", to: "https://esm.sh/@tiptap/extension-task-item@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-table", to: "https://esm.sh/@tiptap/extension-table@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-table-row", to: "https://esm.sh/@tiptap/extension-table-row@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-table-cell", to: "https://esm.sh/@tiptap/extension-table-cell@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-table-header", to: "https://esm.sh/@tiptap/extension-table-header@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-subscript", to: "https://esm.sh/@tiptap/extension-subscript@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-superscript", to: "https://esm.sh/@tiptap/extension-superscript@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-font-family", to: "https://esm.sh/@tiptap/extension-font-family@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-mention", to: "https://esm.sh/@tiptap/extension-mention@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-youtube", to: "https://esm.sh/@tiptap/extension-youtube@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-details", to: "https://esm.sh/@tiptap/extension-details@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-details-content", to: "https://esm.sh/@tiptap/extension-details-content@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-details-summary", to: "https://esm.sh/@tiptap/extension-details-summary@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-unique-id", to: "https://esm.sh/@tiptap/extension-unique-id@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-focus", to: "https://esm.sh/@tiptap/extension-focus@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-list-keymap", to: "https://esm.sh/@tiptap/extension-list-keymap@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-collaboration", to: "https://esm.sh/@tiptap/extension-collaboration@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-collaboration-cursor", to: "https://esm.sh/@tiptap/extension-collaboration-cursor@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-drag-handle", to: "https://esm.sh/@tiptap/extension-drag-handle@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-mathematics", to: "https://esm.sh/@tiptap/extension-mathematics@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-emoji", to: "https://esm.sh/@tiptap/extension-emoji@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-invisible-characters", to: "https://esm.sh/@tiptap/extension-invisible-characters@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-table-of-contents", to: "https://esm.sh/@tiptap/extension-table-of-contents@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false

# Importmap instance_evals this file inside Importmap::Map, so engine constants
# must be looked up from the top-level namespace.
if defined?(::RecordingStudioAdmin::Engine)
  pin_all_from ::RecordingStudioAdmin::Engine.root.join("app/javascript/recording_studio_admin/controllers"),
    under: "controllers/recording_studio_admin",
    to: "recording_studio_admin/controllers",
    preload: false
end
