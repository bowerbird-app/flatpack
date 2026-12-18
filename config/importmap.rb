# frozen_string_literal: true

# Configure importmap for FlatPack components
pin_all_from File.expand_path("../app/javascript/flat_pack/controllers", __dir__), under: "controllers/flat_pack", to: "flat_pack/controllers", preload: false
pin "controllers/flat_pack/nested_multiselect_controller", to: "flat_pack/controllers/nested_multiselect_controller.js", preload: false
pin_all_from File.expand_path("../app/javascript/flat_pack/tiptap", __dir__), under: "flat_pack/tiptap", to: "flat_pack/tiptap", preload: false
pin "flat_pack/local_time", to: "flat_pack/local_time.js", preload: false
pin "flat_pack/copy", to: "flat_pack/copy.js", preload: false
pin "flat_pack/clipboard", to: "flat_pack/clipboard.js", preload: false
pin "flat_pack/focus_trap", to: "flat_pack/focus_trap.js", preload: false
pin "flat_pack/click_outside", to: "flat_pack/click_outside.js", preload: false
pin "flat_pack/positioning", to: "flat_pack/positioning.js", preload: false
pin "flat_pack/phone_number", to: "flat_pack/phone_number.js", preload: false
pin "flat_pack/icon_picker", to: "flat_pack/icon_picker.js", preload: false
pin "flat_pack/remote_query", to: "flat_pack/remote_query.js", preload: false
pin "flat_pack/reorder_items", to: "flat_pack/reorder_items.js", preload: false
pin "flat_pack/svg_markup", to: "flat_pack/svg_markup.js", preload: false

# Third-party libraries. preload: false so a page that never imports them does not modulepreload these files.
pin "apexcharts", to: "https://cdn.jsdelivr.net/npm/apexcharts@3.45.1/dist/apexcharts.esm.js", preload: false

# ── TipTap Rich Text Editor ───────────────────────────────────────────────────
# All packages are pinned from esm.sh. Using consistent versions ensures that
# shared ProseMirror state (prosemirror-state, prosemirror-view, etc.) is
# deduplicated via the browser module cache.
#
# Minimal preset: @tiptap/core, starter-kit, bubble-menu, placeholder,
#   character-count, link, underline, text-align
# Content preset: + highlight, text-style, color, typography, image,
#   code-block-lowlight, task-list, task-item, table extensions
# Full preset:    + subscript, superscript, font-family, mention, youtube,
#   audio, details, trailing-node, unique-id, focus, list-keymap,
#   collaboration, collaboration-cursor, drag-handle
#   (some may require TipTap Pro — see docs/components/inputs.md)
#
# ── Framework-specific TipTap wrappers ───────────────────────────────────────
# @tiptap-ui/react and @tiptap-ui/vue (Drag Handle React / Vue etc.) are NOT
# pinned. FlatPack uses the vanilla @tiptap/extension-drag-handle directly.
# React/Vue wrappers are not applicable to a Rails + Stimulus integration.

# Version must match what esm.sh resolves for internal ^range imports.
# Single source: FlatPack::Tiptap::VERSION
TIPTAP_VERSION = FlatPack::Tiptap::VERSION unless defined?(TIPTAP_VERSION)

# esm.sh resolves an extension peer range to a newer @tiptap/core than TIPTAP_VERSION.
# ?deps= builds every extension against this core and @tiptap/pm. The core pin uses the
# pm half of that query so it re-exports the same core.mjs the extensions import.
# Do not mark @tiptap/pm external. Flatpack does not pin it, and the package root 404s.
TIPTAP_EXTENSION_DEPS = "?deps=@tiptap/core@#{TIPTAP_VERSION},@tiptap/pm@#{TIPTAP_VERSION}" unless defined?(TIPTAP_EXTENSION_DEPS)
TIPTAP_CORE_DEPS = "?deps=@tiptap/pm@#{TIPTAP_VERSION}" unless defined?(TIPTAP_CORE_DEPS)

# Core
pin "@tiptap/core", to: "https://esm.sh/@tiptap/core@#{TIPTAP_VERSION}#{TIPTAP_CORE_DEPS}", preload: false
pin "@tiptap/starter-kit", to: "https://esm.sh/@tiptap/starter-kit@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false

# Menus (vanilla JS positioning via TipTap's extension system)
pin "@tiptap/extension-bubble-menu", to: "https://esm.sh/@tiptap/extension-bubble-menu@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-floating-menu", to: "https://esm.sh/@tiptap/extension-floating-menu@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false

# Minimal preset extensions
pin "@tiptap/extension-placeholder", to: "https://esm.sh/@tiptap/extension-placeholder@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-character-count", to: "https://esm.sh/@tiptap/extension-character-count@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-link", to: "https://esm.sh/@tiptap/extension-link@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-underline", to: "https://esm.sh/@tiptap/extension-underline@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-text-align", to: "https://esm.sh/@tiptap/extension-text-align@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false

# lowlight — syntax highlighting for CodeBlockLowlight (content/full presets)
pin "lowlight", to: "https://esm.sh/lowlight@3", preload: false

# Content preset extensions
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

# Full preset extensions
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
# Optional / Pro packages (loaded dynamically; gracefully skipped if unavailable)
pin "@tiptap/extension-mathematics", to: "https://esm.sh/@tiptap/extension-mathematics@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-emoji", to: "https://esm.sh/@tiptap/extension-emoji@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-invisible-characters", to: "https://esm.sh/@tiptap/extension-invisible-characters@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
pin "@tiptap/extension-table-of-contents", to: "https://esm.sh/@tiptap/extension-table-of-contents@#{TIPTAP_VERSION}#{TIPTAP_EXTENSION_DEPS}", preload: false
# Twitch embeds (may not be published as a standalone @tiptap package;
# implement via custom extension if needed — see docs/components/inputs.md)
# pin "@tiptap/extension-twitch", to: ...
