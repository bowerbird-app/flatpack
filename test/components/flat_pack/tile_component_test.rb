# frozen_string_literal: true

require "test_helper"

module FlatPack
  module Tile
    class ComponentTest < ViewComponent::TestCase
      def test_selection_tile_is_a_label_around_a_checkbox
        render_inline(Component.new(
          label: "Harbour",
          src: "/photos/harbour.jpg",
          caption: true,
          name: "import_ids[]",
          value: "harbour",
          id: "tile-harbour",
          checked: true
        ))

        assert_selector "label.fp-tile > input.fp-tile__input[type='checkbox'][name='import_ids[]'][value='harbour'][id='tile-harbour'][checked]"
        assert_selector "label.fp-tile > .fp-tile__frame > img.fp-tile__image"
        assert_selector ".fp-tile__caption", text: "Harbour"
        assert_selector ".fp-tile__check[aria-hidden='true']"
        refute_selector ".fp-tile__name"
        refute_selector "a"

        image = page.find("img")
        assert_equal "", image["alt"]
        assert_equal "/photos/harbour.jpg", image["src"]
        assert_nil image["width"]
        assert_nil image["height"]
      end

      def test_hidden_caption_uses_the_label_as_the_image_alt
        render_inline(Component.new(
          label: "Harbour",
          src: "/photos/harbour.jpg",
          name: "import_ids[]",
          value: "harbour"
        ))

        assert_equal "Harbour", page.find("img")["alt"]
        refute_selector ".fp-tile__caption"
        refute_selector ".fp-tile__name", visible: :all
        refute_selector "input[checked]"
      end

      def test_visible_caption_blanks_a_passed_alt
        render_inline(Component.new(
          label: "Harbour",
          src: "/photos/harbour.jpg",
          alt: "Harbour at dusk",
          caption: true,
          name: "import_ids[]"
        ))

        assert_equal "", page.find("img")["alt"]
        assert_selector ".fp-tile__caption", text: "Harbour"
      end

      def test_decorative_image_keeps_a_hidden_label
        render_inline(Component.new(
          label: "Harbour",
          src: "/photos/harbour.jpg",
          alt: "",
          name: "import_ids[]"
        ))

        assert_equal "", page.find("img")["alt"]
        assert_selector ".fp-tile__name", text: "Harbour", visible: :all
      end

      def test_icon_fallback_fills_the_square_and_names_the_control
        render_inline(Component.new(
          label: "Notes.pdf",
          caption: true,
          name: "import_ids[]",
          value: "notes",
          icon: "document"
        ))

        refute_selector "img"
        assert_selector ".fp-tile__icon svg[aria-hidden='true']"
        assert_selector ".fp-tile__caption", text: "Notes.pdf"
        refute_selector ".fp-tile__name", visible: :all
      end

      def test_icon_without_caption_exposes_a_hidden_name
        render_inline(Component.new(label: "Notes.pdf", name: "import_ids[]"))

        refute_selector "img"
        assert_selector ".fp-tile__icon svg"
        assert_selector ".fp-tile__name", text: "Notes.pdf", visible: :all
        refute_selector ".fp-tile__caption"
      end

      def test_link_mode_is_a_single_anchor_without_a_checkbox
        render_inline(Component.new(
          label: "Trips",
          caption: true,
          href: "/folders/trips",
          icon: "folder",
          id: "tile-trips"
        ))

        assert_selector "a.fp-tile[href='/folders/trips'][id='tile-trips']", text: "Trips"
        assert_selector "a.fp-tile .fp-tile__icon svg"
        refute_selector "input"
        refute_selector ".fp-tile__check"
        refute_selector "label"
      end

      def test_neither_name_nor_href_is_a_static_square
        render_inline(Component.new(label: "Harbour", src: "/photos/harbour.jpg", caption: true))

        assert_selector "div.fp-tile .fp-tile__caption", text: "Harbour"
        refute_selector "input"
        refute_selector "a"
        refute_selector "label"
      end

      def test_name_and_href_are_mutually_exclusive
        error = assert_raises(ArgumentError) do
          Component.new(label: "Trips", name: "import_ids[]", href: "/folders/trips")
        end

        assert_equal "name and href are mutually exclusive", error.message
      end

      def test_label_is_required
        error = assert_raises(ArgumentError) { Component.new(label: "  ", name: "import_ids[]") }

        assert_equal "label is required", error.message
      end

      def test_rejects_help_text_error_and_dimensions
        help = assert_raises(ArgumentError) { Component.new(label: "Harbour", name: "x", help_text: "Pick one") }
        problem = assert_raises(ArgumentError) { Component.new(label: "Harbour", name: "x", error: "Nope") }
        width = assert_raises(ArgumentError) { Component.new(label: "Harbour", name: "x", width: 200) }
        height = assert_raises(ArgumentError) { Component.new(label: "Harbour", name: "x", height: 200) }

        assert_equal "Tile does not take help_text", help.message
        assert_equal "Tile does not take error", problem.message
        assert_equal "Tile does not take width", width.message
        assert_equal "Tile does not take height", height.message
      end

      def test_unsafe_src_and_href_raise
        src = assert_raises(ArgumentError) { Component.new(label: "Harbour", src: "javascript:alert(1)", name: "x") }
        href = assert_raises(ArgumentError) { Component.new(label: "Trips", href: "javascript:alert(1)") }

        assert_match(/Invalid src/, src.message)
        assert_match(/Unsafe URL/, href.message)
      end

      def test_caption_and_checked_must_be_booleans
        caption = assert_raises(ArgumentError) { Component.new(label: "Harbour", caption: "yes", name: "x") }
        checked = assert_raises(ArgumentError) { Component.new(label: "Harbour", checked: "true", name: "x") }

        assert_equal "caption must be true or false", caption.message
        assert_equal "checked must be true or false", checked.message
      end

      def test_checked_and_focus_styles_live_in_kit_css
        css = File.read(FlatPack::Engine.root.join("app/assets/stylesheets/flat_pack/application.css"))

        assert_includes css, ".fp-tile:has(.fp-tile__input:checked) .fp-tile__frame"
        assert_includes css, ".fp-tile:has(.fp-tile__input:checked) .fp-tile__check"
        assert_includes css, ".fp-tile:focus-visible"
        assert_includes css, ".fp-tile:has(.fp-tile__input:focus-visible)"
        assert_includes css, "aspect-ratio: 1"
        assert_includes css, "object-fit: cover"
        assert_includes css, "var(--media-radius)"
        refute_includes css, "flat-pack--tile"
      end

      def test_catalog_records_the_label_and_the_example
        FlatPack::ComponentCatalog.reset!
        payload = FlatPack::ComponentCatalog.show("Tile::Component")
        label = payload.fetch(:parameters).find { |row| row[:name] == "label" }
        caption = payload.fetch(:parameters).find { |row| row[:name] == "caption" }
        icon = payload.fetch(:parameters).find { |row| row[:name] == "icon" }

        assert label.fetch(:required)
        assert_equal false, caption.fetch(:default)
        assert_equal "document", icon.fetch(:default)
        assert_includes payload.fetch(:examples).first.fetch(:erb), "FlatPack::Tile::Component"
        assert_equal [], payload.fetch(:slots)
      end
    end
  end
end
