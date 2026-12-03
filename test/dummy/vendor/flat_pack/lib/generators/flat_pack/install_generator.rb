# frozen_string_literal: true

require "rails/generators/base"
require "pathname"
require "fileutils"

module FlatPack
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      desc "Install FlatPack into your application"

      def add_stylesheet_import
        layout_path = Rails.root.join("app/views/layouts/application.html.erb")

        if File.exist?(layout_path)
          layout_content = File.read(layout_path)
          stylesheet_tags = [
            '<%= stylesheet_link_tag "flat_pack/variables", "data-turbo-track": "reload" %>',
            '<%= stylesheet_link_tag "flat_pack/application", "data-turbo-track": "reload" %>',
            '<%= stylesheet_link_tag "flat_pack/rich_text", "data-turbo-track": "reload" %>'
          ]

          added = false

          stylesheet_tags.each do |tag|
            asset_name = tag[/flat_pack\/[a-z_]+/]
            next if layout_content.include?(asset_name)

            inject_into_file layout_path, "    #{tag}\n", before: "</head>"
            say "✓ Added #{asset_name} stylesheet link to application layout", :green
            layout_content = File.read(layout_path)
            added = true
          end

          say "⊙ FlatPack stylesheet tags already exist in application layout", :yellow unless added
        else
          say "✗ Could not find app/views/layouts/application.html.erb", :red
          say "  Please manually add to your layout's <head>:", :yellow
          say '    <%= stylesheet_link_tag "flat_pack/variables", "data-turbo-track": "reload" %>', :cyan
          say '    <%= stylesheet_link_tag "flat_pack/application", "data-turbo-track": "reload" %>', :cyan
          say '    <%= stylesheet_link_tag "flat_pack/rich_text", "data-turbo-track": "reload" %>', :cyan
        end
      end

      def configure_importmap
        importmap_path = Rails.root.join("config/importmap.rb")

        if File.exist?(importmap_path)
          content = File.read(importmap_path)

          # Check if already configured
          if content.include?("controllers/flat_pack") && content.include?("flat_pack/controllers")
            say "\n⊙ Importmap already configured for FlatPack controllers", :yellow
            content = configure_local_time_importmap_pin(importmap_path, content)
            content = configure_copy_importmap_pin(importmap_path, content)
            content = configure_clipboard_importmap_pin(importmap_path, content)
            content = configure_focus_trap_importmap_pin(importmap_path, content)
            content = configure_click_outside_importmap_pin(importmap_path, content)
            content = configure_positioning_importmap_pin(importmap_path, content)
            content = configure_remote_query_importmap_pin(importmap_path, content)
            content = configure_reorder_items_importmap_pin(importmap_path, content)
            configure_tiptap_importmap_pins(importmap_path, content)
            return
          end

          # Add the pin configuration for controllers, helpers, and modules
          pin_config = "\n# Pin FlatPack controllers without modulepreload for lazy loading\n" \
            "pin_all_from FlatPack::Engine.root.join(\"app/javascript/flat_pack/controllers\"), " \
            "under: \"controllers/flat_pack\", to: \"flat_pack/controllers\", preload: false\n" \
            "pin_all_from FlatPack::Engine.root.join(\"app/javascript/flat_pack/tiptap\"), " \
            "under: \"flat_pack/tiptap\", to: \"flat_pack/tiptap\", preload: false\n" \
            "pin \"flat_pack/local_time\", to: \"flat_pack/local_time.js\", preload: false\n" \
            "pin \"flat_pack/copy\", to: \"flat_pack/copy.js\", preload: false\n" \
            "pin \"flat_pack/clipboard\", to: \"flat_pack/clipboard.js\", preload: false\n" \
            "pin \"flat_pack/focus_trap\", to: \"flat_pack/focus_trap.js\", preload: false\n" \
            "pin \"flat_pack/click_outside\", to: \"flat_pack/click_outside.js\", preload: false\n" \
            "pin \"flat_pack/positioning\", to: \"flat_pack/positioning.js\", preload: false\n" \
            "pin \"flat_pack/remote_query\", to: \"flat_pack/remote_query.js\", preload: false\n" \
            "pin \"flat_pack/reorder_items\", to: \"flat_pack/reorder_items.js\", preload: false\n"

          updated = content + pin_config
          updated = add_tiptap_cdn_pins(updated)
          File.write(importmap_path, updated)

          say "\n✓ Configured importmap for FlatPack controllers and TipTap", :green
          say "  - Added pin_all_from for controllers/flat_pack with preload: false", :green
          say "  - Added pin_all_from for flat_pack/tiptap helpers", :green
          say "  - Added pin for flat_pack/local_time", :green
          say "  - Added pin for flat_pack/copy", :green
          say "  - Added pin for flat_pack/clipboard", :green
          say "  - Added pin for flat_pack/focus_trap", :green
          say "  - Added pin for flat_pack/click_outside", :green
          say "  - Added pin for flat_pack/positioning", :green
          say "  - Added pin for flat_pack/remote_query", :green
          say "  - Added pin for flat_pack/reorder_items", :green
          say "  - Added TipTap CDN pins for rich text editor support", :green
        else
          say "\n⊙ Importmap configuration file not found", :yellow
          say "  If using importmaps, manually add to config/importmap.rb:", :yellow
          say "  pin_all_from FlatPack::Engine.root.join(\"app/javascript/flat_pack/controllers\"), under: \"controllers/flat_pack\", to: \"flat_pack/controllers\", preload: false", :cyan
          say "  pin_all_from FlatPack::Engine.root.join(\"app/javascript/flat_pack/tiptap\"), under: \"flat_pack/tiptap\", to: \"flat_pack/tiptap\", preload: false", :cyan
          say "  pin \"flat_pack/local_time\", to: \"flat_pack/local_time.js\", preload: false", :cyan
          say "  pin \"flat_pack/copy\", to: \"flat_pack/copy.js\", preload: false", :cyan
          say "  pin \"flat_pack/clipboard\", to: \"flat_pack/clipboard.js\", preload: false", :cyan
          say "  pin \"flat_pack/focus_trap\", to: \"flat_pack/focus_trap.js\", preload: false", :cyan
          say "  pin \"flat_pack/click_outside\", to: \"flat_pack/click_outside.js\", preload: false", :cyan
          say "  pin \"flat_pack/positioning\", to: \"flat_pack/positioning.js\", preload: false", :cyan
          say "  pin \"flat_pack/remote_query\", to: \"flat_pack/remote_query.js\", preload: false", :cyan
          say "  pin \"flat_pack/reorder_items\", to: \"flat_pack/reorder_items.js\", preload: false", :cyan
          say "  # Plus TipTap CDN pins — see docs/installation.md for the full list", :cyan
        end
      end

      def configure_local_time_initializer
        application_path = Rails.root.join("app/javascript/application.js")

        unless File.exist?(application_path)
          say "\n⊙ JavaScript application entrypoint not found", :yellow
          say "  To initialize local times, manually import and call initLocalTimes:", :yellow
          say "  import { initLocalTimes } from \"flat_pack/local_time\"", :cyan
          return
        end

        content = File.read(application_path)
        if content.include?("flat_pack/local_time")
          say "\n⊙ Local time initializer already configured", :yellow
          return
        end

        local_time_initializer = <<~JS

          import { initLocalTimes } from "flat_pack/local_time"

          document.addEventListener("DOMContentLoaded", () => {
            initLocalTimes()
          })

          document.addEventListener("turbo:load", () => {
            initLocalTimes()
          })
        JS

        File.write(application_path, content + local_time_initializer)

        say "\n✓ Configured local time initializer", :green
      end

      def configure_stimulus_controllers
        controllers_index_path = Rails.root.join("app/javascript/controllers/index.js")

        if File.exist?(controllers_index_path)
          content = File.read(controllers_index_path)

          # Check if already configured
          if content.include?("lazyLoadControllersFrom(\"controllers\"")
            say "\n⊙ Stimulus already configured for FlatPack controllers", :yellow
            return
          end

          content = ensure_lazy_stimulus_loader_import(content)

          # Add lazy loading for FlatPack controllers
          flat_pack_config = "\n// Lazy load FlatPack controllers on first use\nlazyLoadControllersFrom(\"controllers\", application)\n"

          File.write(controllers_index_path, content + flat_pack_config)

          say "\n✓ Configured Stimulus for FlatPack controllers", :green
          say "  - Added lazyLoadControllersFrom for controllers/flat_pack", :green
        else
          say "\n⊙ Stimulus controllers index not found", :yellow
          say "  If using Stimulus, manually add to app/javascript/controllers/index.js:", :yellow
          say "  import { lazyLoadControllersFrom } from \"@hotwired/stimulus-loading\"", :cyan
          say "  lazyLoadControllersFrom(\"controllers\", application)", :cyan
        end
      end

      def configure_tailwind_css_4
        # Check for common Tailwind CSS 4 file locations
        tailwind_paths = [
          Rails.root.join("app/assets/stylesheets/application.tailwind.css"),
          Rails.root.join("app/assets/stylesheets/application.css"),
          Rails.root.join("app/assets/tailwind/application.css")
        ]

        tailwind_file = tailwind_paths.find { |path| File.exist?(path) && uses_tailwind_css_4?(path) }

        if tailwind_file
          configure_tailwind_file(tailwind_file)
        else
          show_manual_tailwind_instructions
        end
      end

      private

      def uses_tailwind_css_4?(file_path)
        content = File.read(file_path)
        # Tailwind CSS 4 uses @import "tailwindcss" instead of @tailwind directives
        content.include?('@import "tailwindcss"') || content.include?("@import 'tailwindcss'")
      end

      def configure_tailwind_file(tailwind_file)
        content = File.read(tailwind_file)

        # Check if already configured
        if (content.include?("@source") && content.include?("flat_pack")) || content.include?("flatpack")
          say "\n⊙ Tailwind CSS 4 already configured for FlatPack", :yellow
          return
        end

        # Get the gem path
        gem_path = get_gem_path
        unless gem_path
          say "\n✗ Could not determine FlatPack gem path", :red
          show_manual_tailwind_instructions
          return
        end

        # Calculate relative path from Tailwind file to gem components
        relative_path = calculate_relative_path(tailwind_file, gem_path)

        # Read the template and inject the source path
        template_content = File.read(File.expand_path("templates/tailwind_config.css.tt", __dir__))
        config_content = template_content.gsub("<%= source_path %>", relative_path)

        # Find the position to insert (after @import "tailwindcss")
        if content =~ /(@import\s+["']tailwindcss["'];?\s*\n)/
          insert_position = content.index($1) + $1.length

          # Insert the configuration
          new_content = content[0...insert_position] + "\n" + config_content + "\n" + content[insert_position..]

          File.write(tailwind_file, new_content)

          say "\n✓ Configured Tailwind CSS 4 for FlatPack", :green
          say "  - Added @source directive: #{relative_path}", :green
          say "  - Tokens load from flat_pack/variables (no host-app --color-fp-* fork)", :green
          say "  - Shared names such as --color-primary / --radius-md follow host CSS when it loads last", :green
          say "  - Re-set kit --radius-* on unlayered :root so Tailwind's 0.375rem default does not win", :green
          say "  - Keep a host-only name (e.g. --my-app-primary) if FlatPack must not reuse --color-primary", :green
          say "\n  File updated: #{tailwind_file.relative_path_from(Rails.root)}", :cyan
          write_tailwind_source_helper
        else
          say "\n✗ Could not find @import \"tailwindcss\" in #{tailwind_file.relative_path_from(Rails.root)}", :red
          show_manual_tailwind_instructions
        end
      end

      def get_gem_path
        if defined?(FlatPack::Engine)
          return FlatPack::Engine.root.join("app/components")
        end

        begin
          gem_spec = Gem::Specification.find_by_name("flat_pack")
          return Pathname.new(gem_spec.gem_dir).join("app/components")
        rescue Gem::MissingSpecError
          begin
            require "bundler"
            flat_pack_dirs = Dir.glob(Bundler.bundle_path.join("**/flat_pack-*").to_s)
            return Pathname.new(flat_pack_dirs.first).join("app/components") if flat_pack_dirs.any?
          rescue => e
            say "  Debug: Error finding gem path: #{e.message}", :red if ENV["DEBUG"]
          end
        end

        nil
      end

      # Writes a tiny rake note file hosts can use to refresh @source after gem path changes.
      def write_tailwind_source_helper
        helper_path = Rails.root.join("lib/tasks/flat_pack_tailwind.rake")
        return if helper_path.exist?

        FileUtils.mkdir_p(helper_path.dirname)
        helper_path.write(<<~RUBY)
          # frozen_string_literal: true

          namespace :flat_pack do
            desc "Print the FlatPack components path for Tailwind @source"
            task tailwind_source: :environment do
              puts FlatPack::Engine.root.join("app/components")
            end
          end
        RUBY

        say "✓ Added lib/tasks/flat_pack_tailwind.rake (prints Engine.root components path)", :green
      end

      def calculate_relative_path(from_file, to_path)
        # Get the directory containing the from_file
        from_dir = from_file.dirname

        # Calculate the relative path
        relative = to_path.relative_path_from(from_dir)

        relative.to_s
      end

      def show_manual_tailwind_instructions
        say "\n" + "=" * 70, :cyan
        say "Manual Tailwind CSS 4 Configuration Required", :yellow
        say "=" * 70, :cyan
        say "\nAdd an @source pointing at FlatPack components:"
        say "\n  bin/rails -e 'puts FlatPack::Engine.root.join(\"app/components\")'"
        say "\nThen in your Tailwind CSS entry (application.tailwind.css):\n"
        say '  @source "/absolute/or/relative/path/to/flat_pack/app/components";'
        say "\nDo not redefine FlatPack color tokens in the host Tailwind file."
        say "Load tokens via stylesheet_link_tag \"flat_pack/variables\" and override"
        say "brand primitives in your app CSS:\n"
        say "  :root { --brand-hue: 160; --brand-chroma: 0.18; --brand-lightness: 0.52; }"
        say "\nRe-set kit radii on unlayered :root so Tailwind @layer theme does not"
        say "keep --radius-md at 0.375rem (rich-text chrome follows that token):\n"
        say "  :root { --radius-xs: 0.125rem; --radius-sm: 0.25rem; --radius-md: 0.5rem; --radius-lg: 0.75rem; --radius-xl: 1.25rem; --radius-xxl: 2rem; --radius-xxxl: 2.5rem; --radius-full: 9999px; }"
        say "\nFor complete configuration, see: docs/installation.md", :cyan
        say "=" * 70, :cyan
      end

      def ensure_lazy_stimulus_loader_import(content)
        import_pattern = /import\s*\{\s*([^}]+)\s*\}\s*from\s*["']@hotwired\/stimulus-loading["']/

        match = content.match(import_pattern)
        if match
          imported_symbols = match[1].split(",").map(&:strip)
          return content if imported_symbols.include?("lazyLoadControllersFrom")

          updated_symbols = (imported_symbols + ["lazyLoadControllersFrom"]).uniq.join(", ")
          return content.sub(import_pattern, "import { #{updated_symbols} } from \"@hotwired/stimulus-loading\"")
        end

        "import { lazyLoadControllersFrom } from \"@hotwired/stimulus-loading\"\n" + content
      end

      # ── TipTap importmap helpers ───────────────────────────────────────────

      # CDN pins for all open-source TipTap packages used by FlatPack.
      # All packages are pinned from esm.sh at a consistent version so that
      # shared ProseMirror state is deduplicated via the browser module cache.
      #
      # Framework-specific wrappers (@tiptap-ui/react, @tiptap-ui/vue) are NOT
      # included — FlatPack uses the vanilla JS core extensions directly.
      def tiptap_cdn_pins_config
        v = FlatPack::Tiptap::VERSION
        <<~RUBY

          # ── TipTap Rich Text Editor (built-in FlatPack support) ─────────────────
          # Packages pinned from esm.sh at a consistent version.
          # See docs/components/inputs.md for usage, preset details, and the
          # framework-specific wrapper exclusion policy.
          TIPTAP_VERSION = "#{v}"

          # esm.sh resolves an extension peer range to a newer @tiptap/core than TIPTAP_VERSION.
          # ?deps= builds every extension against this core and @tiptap/pm. The core pin uses the
          # pm half of that query so it re-exports the same core.mjs the extensions import.
          # Do not mark @tiptap/pm external. Flatpack does not pin it, and the package root 404s.
          TIPTAP_EXTENSION_DEPS = "?deps=@tiptap/core@\#{TIPTAP_VERSION},@tiptap/pm@\#{TIPTAP_VERSION}"
          TIPTAP_CORE_DEPS = "?deps=@tiptap/pm@\#{TIPTAP_VERSION}"

          # preload: false keeps these packages off modulepreload until an editor imports them.
          # Core
          pin "@tiptap/core",        to: "https://esm.sh/@tiptap/core@\#{TIPTAP_VERSION}\#{TIPTAP_CORE_DEPS}", preload: false
          pin "@tiptap/starter-kit", to: "https://esm.sh/@tiptap/starter-kit@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false

          # Menus
          pin "@tiptap/extension-bubble-menu",   to: "https://esm.sh/@tiptap/extension-bubble-menu@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-floating-menu", to: "https://esm.sh/@tiptap/extension-floating-menu@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false

          # Minimal preset
          pin "@tiptap/extension-placeholder",     to: "https://esm.sh/@tiptap/extension-placeholder@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-character-count", to: "https://esm.sh/@tiptap/extension-character-count@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-link",            to: "https://esm.sh/@tiptap/extension-link@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-underline",       to: "https://esm.sh/@tiptap/extension-underline@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-text-align",      to: "https://esm.sh/@tiptap/extension-text-align@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false

          # Content preset
          pin "@tiptap/extension-highlight",           to: "https://esm.sh/@tiptap/extension-highlight@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-text-style",          to: "https://esm.sh/@tiptap/extension-text-style@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-color",               to: "https://esm.sh/@tiptap/extension-color@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-typography",          to: "https://esm.sh/@tiptap/extension-typography@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-image",               to: "https://esm.sh/@tiptap/extension-image@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-code-block-lowlight", to: "https://esm.sh/@tiptap/extension-code-block-lowlight@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-task-list",           to: "https://esm.sh/@tiptap/extension-task-list@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-task-item",           to: "https://esm.sh/@tiptap/extension-task-item@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-table",               to: "https://esm.sh/@tiptap/extension-table@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-table-row",           to: "https://esm.sh/@tiptap/extension-table-row@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-table-cell",          to: "https://esm.sh/@tiptap/extension-table-cell@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-table-header",        to: "https://esm.sh/@tiptap/extension-table-header@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false

          # Full preset
          pin "@tiptap/extension-subscript",            to: "https://esm.sh/@tiptap/extension-subscript@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-superscript",          to: "https://esm.sh/@tiptap/extension-superscript@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-font-family",          to: "https://esm.sh/@tiptap/extension-font-family@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-mention",              to: "https://esm.sh/@tiptap/extension-mention@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-youtube",              to: "https://esm.sh/@tiptap/extension-youtube@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-audio",                to: "https://esm.sh/@tiptap/extension-audio@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-details",              to: "https://esm.sh/@tiptap/extension-details@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-details-content",      to: "https://esm.sh/@tiptap/extension-details-content@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-details-summary",      to: "https://esm.sh/@tiptap/extension-details-summary@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-trailing-node",        to: "https://esm.sh/@tiptap/extension-trailing-node@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-unique-id",            to: "https://esm.sh/@tiptap/extension-unique-id@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-focus",                to: "https://esm.sh/@tiptap/extension-focus@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-list-keymap",          to: "https://esm.sh/@tiptap/extension-list-keymap@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-collaboration",        to: "https://esm.sh/@tiptap/extension-collaboration@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-collaboration-cursor", to: "https://esm.sh/@tiptap/extension-collaboration-cursor@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-drag-handle",          to: "https://esm.sh/@tiptap/extension-drag-handle@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          # Optional / may require TipTap Pro — loaded dynamically, gracefully skipped if absent
          pin "@tiptap/extension-mathematics",          to: "https://esm.sh/@tiptap/extension-mathematics@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-emoji",                to: "https://esm.sh/@tiptap/extension-emoji@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-invisible-characters", to: "https://esm.sh/@tiptap/extension-invisible-characters@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
          pin "@tiptap/extension-table-of-contents",    to: "https://esm.sh/@tiptap/extension-table-of-contents@\#{TIPTAP_VERSION}\#{TIPTAP_EXTENSION_DEPS}", preload: false
        RUBY
      end

      def configure_tiptap_importmap_pins(importmap_path, content)
        return if content.include?("@tiptap/core")

        File.write(importmap_path, content + tiptap_cdn_pins_config)
        say "\n✓ Added TipTap CDN pins to importmap (rich text editor support)", :green
      end

      def configure_local_time_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/local_time")

        content += "\npin \"flat_pack/local_time\", to: \"flat_pack/local_time.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added local time module pin to importmap", :green
        content
      end

      def configure_copy_importmap_pin(importmap_path, content)
        return content if content.match?(/pin ["']flat_pack\/copy["']/)

        content += "\npin \"flat_pack/copy\", to: \"flat_pack/copy.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added copy module pin to importmap", :green
        content
      end

      def configure_clipboard_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/clipboard")

        content += "\npin \"flat_pack/clipboard\", to: \"flat_pack/clipboard.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added clipboard module pin to importmap", :green
        content
      end

      def configure_focus_trap_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/focus_trap")

        content += "\npin \"flat_pack/focus_trap\", to: \"flat_pack/focus_trap.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added focus trap module pin to importmap", :green
        content
      end

      def configure_click_outside_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/click_outside")

        content += "\npin \"flat_pack/click_outside\", to: \"flat_pack/click_outside.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added click outside module pin to importmap", :green
        content
      end

      def configure_positioning_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/positioning")

        content += "\npin \"flat_pack/positioning\", to: \"flat_pack/positioning.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added positioning module pin to importmap", :green
        content
      end

      def configure_remote_query_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/remote_query")

        content += "\npin \"flat_pack/remote_query\", to: \"flat_pack/remote_query.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added remote query module pin to importmap", :green
        content
      end

      def configure_reorder_items_importmap_pin(importmap_path, content)
        return content if content.include?("flat_pack/reorder_items")

        content += "\npin \"flat_pack/reorder_items\", to: \"flat_pack/reorder_items.js\", preload: false\n"
        File.write(importmap_path, content)
        say "\n✓ Added reorder items module pin to importmap", :green
        content
      end

      def add_tiptap_cdn_pins(content)
        return content if content.include?("@tiptap/core")

        content + tiptap_cdn_pins_config
      end

      public

      def show_next_steps
        say "\n" + "=" * 70, :cyan
        say "Next Steps", :green
        say "=" * 70, :cyan
        say "\n1. Rebuild Tailwind CSS (required):"
        say "   bin/rails tailwindcss:build"
        say "\n2. Verify the install:"
        say "   bin/rake flat_pack:verify_install"
        say "\n3. Optional — scaffold a brand theme override:"
        say "   bin/rails generate flat_pack:theme BrandName --hue=160 --chroma=0.18 --lightness=0.52"
        say "   Pass --inherits=rounded to stack that brand on rounded."
        say "\n4. Restart your Rails server and render a component:"
        say "   <%= render FlatPack::Button::Component.new("
        say "     text: 'Click me',"
        say "     style: :primary"
        say "   ) %>\n"
        say "\nDocumentation: docs/", :cyan
        say "=" * 70, :cyan
      end
    end
  end
end
