# frozen_string_literal: true

require "test_helper"

module FlatPack
  class ComponentCatalogTest < ActiveSupport::TestCase
    setup do
      FlatPack::ComponentCatalog.reset!
    end

    teardown do
      FlatPack::ComponentCatalog.reset!
    end

    test "list includes public components and nested item classes" do
      names = listed_names

      assert_includes names, "Button::Component"
      assert_includes names, "Fieldset::Component"
      assert_includes names, "TrashButton::Component"
      assert_includes names, "Content::Component"
      assert_includes names, "Heading::Component"
      assert_includes names, "Text::Component"
      assert_includes names, "List::Item"
      assert_includes names, "Timeline::Item"
      assert_includes names, "ChartButtons::ButtonComponent"
      assert_includes names, "Modal::Screen"
      assert_includes names, "Fab::Component"
      assert_includes names, "Fab::Action"
    end

    test "list excludes internals, shared helpers, and non-components" do
      names = listed_names

      refute_includes names, "BaseComponent"
      refute_includes names, "Shared::IconComponent"
      refute_includes names, "FormField::Component"
      refute_includes names, "Tree::Builder"
      refute_includes names, "TextArea::RichTextOptions"
    end

    test "list rows are skinny and meta.count matches records" do
      payload = FlatPack::ComponentCatalog.list
      records = payload.fetch(:records)
      meta = payload.fetch(:meta)

      assert_equal records.size, meta.fetch(:count)
      assert_equal FlatPack::VERSION, meta.fetch(:gem_version)
      assert_equal "public", meta.fetch(:publicity).fetch(:scope)
      excludes = meta.fetch(:publicity).fetch(:excludes)
      assert_includes excludes, "FlatPack::BaseComponent"
      assert_includes excludes, "FlatPack::Shared::*"
      assert_includes excludes, "FlatPack::FormField::Component"
      assert_includes excludes, "non-classes"
      assert_includes excludes, "classes that do not inherit FlatPack::BaseComponent"
      records.each do |row|
        assert_equal %i[name class description category], row.keys
        refute row.key?(:parameters)
        refute row.key?(:examples)
      end
    end

    test "show Button binds SCHEMES to style and SIZES to size" do
      payload = FlatPack::ComponentCatalog.show("Button::Component")

      assert_equal "Button::Component", payload.fetch(:name)
      assert_equal "FlatPack::Button::Component", payload.fetch(:class)
      assert_equal "Button", payload.fetch(:category)

      style = parameter_named(payload, "style")
      size = parameter_named(payload, "size")

      assert_equal FlatPack::Button::Component::SCHEMES.keys.map(&:to_s), style.fetch(:enum)
      refute_includes style.fetch(:enum), "spec_partner"
      refute_includes style.fetch(:enum), "partner"
      assert_equal "string", style.fetch(:type)
      assert_equal false, style.fetch(:required)
      assert_equal FlatPack::Button::Component::PUBLIC_SIZES.map(&:to_s), size.fetch(:enum)
      assert_equal %w[sm md lg xs], size.fetch(:enum)
      refute_includes FlatPack::Button::Component::SIZES.keys.map(&:to_s), "xs"
      refute(payload.fetch(:parameters).any? { |parameter| parameter.fetch(:name) =~ /icon_only_size/i })
    end

    test "show Button includes JSON-safe initialize literal defaults" do
      payload = FlatPack::ComponentCatalog.show("Button::Component")
      style = parameter_named(payload, "style")
      size = parameter_named(payload, "size")
      icon_only = parameter_named(payload, "icon_only")
      text = parameter_named(payload, "text")
      system_arguments = parameter_named(payload, "system_arguments")

      assert_equal "default", style.fetch(:default)
      assert_equal "md", size.fetch(:default)
      assert_equal false, icon_only.fetch(:default)
      assert_nil text.fetch(:default)
      icon_variant = parameter_named(payload, "icon_variant")
      icon_style = parameter_named(payload, "icon_style")
      assert_equal %w[outline solid mini micro], icon_variant.fetch(:enum)
      assert_nil icon_variant.fetch(:default)
      assert_equal %w[primary success warning danger], icon_style.fetch(:enum)
      assert_nil icon_style.fetch(:default)
      assert text.key?(:default)
      refute system_arguments.key?(:default)
    end

    test "show EmailCard omits constant-backed defaults and keeps literal align" do
      payload = FlatPack::ComponentCatalog.show("EmailCard::Component")
      max_width = parameter_named(payload, "max_width")
      padding = parameter_named(payload, "padding")
      align = parameter_named(payload, "align")

      refute max_width.key?(:default)
      refute padding.key?(:default)
      assert_equal "center", align.fetch(:default)
    end

    test "show TrashButton binds EXPANDS to expand and METHODS to method" do
      payload = FlatPack::ComponentCatalog.show("TrashButton::Component")
      expand = parameter_named(payload, "expand")
      method = parameter_named(payload, "method")
      size = parameter_named(payload, "size")

      assert_equal %w[right left], expand.fetch(:enum)
      assert_equal "right", expand.fetch(:default)
      assert_equal %w[delete post put patch get], method.fetch(:enum)
      assert_equal "delete", method.fetch(:default)
      assert_equal %w[sm md lg], size.fetch(:enum)
      assert_equal "md", size.fetch(:default)
      examples = payload.fetch(:examples)
      assert_operator examples.size, :>=, 1
      assert_includes examples.first.fetch(:erb), "FlatPack::TrashButton::Component"
    end

    test "show List binds LAYOUTS and STACK_BELOWS" do
      payload = FlatPack::ComponentCatalog.show("List::Component")
      layout = parameter_named(payload, "layout")
      key_width = parameter_named(payload, "key_width")
      stack_below = parameter_named(payload, "stack_below")

      assert_equal %w[items key_value], layout.fetch(:enum)
      assert_equal "items", layout.fetch(:default)
      assert_equal "fit", key_width.fetch(:default)
      refute key_width.key?(:enum)
      assert_equal %w[sm md lg], stack_below.fetch(:enum)
      assert_nil stack_below.fetch(:default)

      orderable_response = parameter_named(payload, "orderable_response")
      assert_equal %w[json turbo_stream], orderable_response.fetch(:enum)
      assert_equal "json", orderable_response.fetch(:default)

      item = FlatPack::ComponentCatalog.show("List::Item")
      key = parameter_named(item, "key")

      assert_nil key.fetch(:default)
      assert_includes payload.fetch(:examples).first.fetch(:erb), "FlatPack::List::Component"
    end

    test "show Fab binds SIZES POSITIONS LAYOUTS and Action STYLES" do
      payload = FlatPack::ComponentCatalog.show("Fab::Component")
      size = parameter_named(payload, "size")
      position = parameter_named(payload, "position")
      layout = parameter_named(payload, "layout")

      assert_equal %w[sm md lg], size.fetch(:enum)
      assert_equal "md", size.fetch(:default)
      assert_equal %w[bottom_right bottom_left top_right top_left], position.fetch(:enum)
      assert_equal "bottom_right", position.fetch(:default)
      assert_equal %w[stack], layout.fetch(:enum)
      assert_equal "stack", layout.fetch(:default)

      action = FlatPack::ComponentCatalog.show("Fab::Action")
      style = parameter_named(action, "style")

      assert_equal %w[default danger], style.fetch(:enum)
      assert_equal "default", style.fetch(:default)
    end

    test "show Overlay item binds PLACEMENTS to placement and INSETS to inset" do
      payload = FlatPack::ComponentCatalog.show("Overlay::Component")
      slots = payload.fetch(:slots).map { |slot| slot[:name] }

      assert_includes slots, "media"
      assert_includes slots, "items"
      assert_includes payload.fetch(:examples).first.fetch(:erb), "FlatPack::Overlay::Component"

      item = FlatPack::ComponentCatalog.show("Overlay::Item")
      placement = parameter_named(item, "placement")
      inset = parameter_named(item, "inset")

      assert_equal %w[top_left top_center top_right middle_left center middle_right bottom_left bottom_center bottom_right], placement.fetch(:enum)
      assert_equal "top_left", placement.fetch(:default)
      assert_equal %w[sm md lg], inset.fetch(:enum)
      assert_equal "md", inset.fetch(:default)
    end

    test "show Media requires the image and lists overlay items" do
      payload = FlatPack::ComponentCatalog.show("Media::Component")
      src = parameter_named(payload, "src")
      alt = parameter_named(payload, "alt")

      assert src.fetch(:required)
      assert alt.fetch(:required)
      assert parameter_named(payload, "width").fetch(:required)
      assert parameter_named(payload, "height").fetch(:required)
      priority = parameter_named(payload, "priority")
      srcset = parameter_named(payload, "srcset")
      sizes = parameter_named(payload, "sizes")
      refute priority.fetch(:required)
      refute srcset.fetch(:required)
      refute sizes.fetch(:required)
      assert_equal false, priority.fetch(:default)
      assert_nil srcset.fetch(:default)
      assert_nil sizes.fetch(:default)
      assert_includes payload.fetch(:slots), {name: "items", collection: true}
      assert_includes payload.fetch(:examples).first.fetch(:erb), "FlatPack::Media::Component"
      refute FlatPack::ComponentCatalog.show("Masonry::Image")
    end

    test "show Grid binds shared GAPS to gap and ALIGNS to align" do
      payload = FlatPack::ComponentCatalog.show("Grid::Component")
      gap = parameter_named(payload, "gap")
      align = parameter_named(payload, "align")

      assert_equal FlatPack::Shared::Flex::GAPS.keys.map(&:to_s), gap.fetch(:enum)
      assert_equal "md", gap.fetch(:default)
      assert_equal FlatPack::Shared::Flex::ALIGNS.keys.map(&:to_s), align.fetch(:enum)
      assert_equal "stretch", align.fetch(:default)
    end

    test "show Stack binds GAPS to gap and ALIGNS to align" do
      payload = FlatPack::ComponentCatalog.show("Stack::Component")
      gap = parameter_named(payload, "gap")
      align = parameter_named(payload, "align")

      assert_equal %w[sm md lg], gap.fetch(:enum)
      assert_equal "md", gap.fetch(:default)
      assert_equal %w[start center stretch], align.fetch(:enum)
      assert_equal "stretch", align.fetch(:default)
      assert_includes payload.fetch(:examples).first.fetch(:erb), "FlatPack::Stack::Component"
    end

    test "show Cluster binds GAPS, ALIGNS, and JUSTIFIES" do
      payload = FlatPack::ComponentCatalog.show("Cluster::Component")
      gap = parameter_named(payload, "gap")
      align = parameter_named(payload, "align")
      justify = parameter_named(payload, "justify")

      assert_equal %w[sm md lg], gap.fetch(:enum)
      assert_equal "md", gap.fetch(:default)
      assert_equal %w[start center stretch], align.fetch(:enum)
      assert_equal "center", align.fetch(:default)
      assert_equal %w[start center end between], justify.fetch(:enum)
      assert_equal "start", justify.fetch(:default)
      assert_includes payload.fetch(:examples).first.fetch(:erb), "FlatPack::Cluster::Component"
    end

    test "show Masonry binds ORDERS to order and GAPS to gap" do
      payload = FlatPack::ComponentCatalog.show("Masonry::Component")
      order = parameter_named(payload, "order")
      gap = parameter_named(payload, "gap")

      assert_equal %w[columns rows], order.fetch(:enum)
      assert_equal "columns", order.fetch(:default)
      assert_equal %w[sm md lg], gap.fetch(:enum)
      assert_equal "md", gap.fetch(:default)
      examples = payload.fetch(:examples)
      assert_operator examples.size, :>=, 1
      assert_includes examples.first.fetch(:erb), "FlatPack::Masonry::Component"
    end

    test "show Hero binds ALIGNS to align with a center default" do
      payload = FlatPack::ComponentCatalog.show("Hero::Component")
      align = parameter_named(payload, "align")

      assert_equal FlatPack::Hero::Component::ALIGNS.keys.map(&:to_s), align.fetch(:enum)
      assert_equal "center", align.fetch(:default)
    end

    test "show HeroTitle binds SIZES to size with an xl default" do
      payload = FlatPack::ComponentCatalog.show("HeroTitle::Component")
      size = parameter_named(payload, "size")
      level = parameter_named(payload, "level")

      assert_equal %w[md lg xl xxl], size.fetch(:enum)
      assert_equal "xl", size.fetch(:default)
      assert_equal %w[h1 h2 h3 h4 h5 h6], level.fetch(:enum)
      assert_equal "h1", level.fetch(:default)
    end

    test "show Hero binds TITLE_SIZES to title_size" do
      payload = FlatPack::ComponentCatalog.show("Hero::Component")
      title_size = parameter_named(payload, "title_size")

      assert_equal %w[md lg xl xxl], title_size.fetch(:enum)
    end

    test "show Hero binds ONS to on with a dark default" do
      payload = FlatPack::ComponentCatalog.show("Hero::Component")
      on = parameter_named(payload, "on")

      assert_equal FlatPack::Hero::Component::ONS.keys.map(&:to_s), on.fetch(:enum)
      assert_equal "dark", on.fetch(:default)
    end

    test "show does not invent defaults for required kwargs" do
      payload = FlatPack::ComponentCatalog.show("Button::Pill::Component")
      items = parameter_named(payload, "items")
      system_arguments = parameter_named(payload, "system_arguments")

      assert items.fetch(:required)
      refute items.key?(:default)
      refute system_arguments.key?(:default)
    end

    test "show Alert binds VARIANTS to style" do
      payload = FlatPack::ComponentCatalog.show("Alert::Component")
      style = parameter_named(payload, "style")

      assert_equal FlatPack::Alert::Component::VARIANTS.keys.map(&:to_s), style.fetch(:enum)
      refute payload.fetch(:parameters).any? { |parameter| parameter.fetch(:name) == "variant" }
    end

    test "show Tabs binds VARIANTS to variant" do
      initialize_names = FlatPack::Tabs::Component.instance_method(:initialize).parameters.map(&:last)

      assert_includes initialize_names, :variant

      payload = FlatPack::ComponentCatalog.show("Tabs::Component")
      variant = parameter_named(payload, "variant")

      assert_equal FlatPack::Tabs::Component::VARIANTS.keys.map(&:to_s), variant.fetch(:enum)

      style = parameter_named(payload, "style")
      assert_equal %w[default primary secondary ghost success warning danger], style.fetch(:enum)
    end

    test "show Avatar binds SHAPES to shape" do
      payload = FlatPack::ComponentCatalog.show("Avatar::Component")
      shape = parameter_named(payload, "shape")

      assert_equal FlatPack::Avatar::Component::SHAPES.keys.map(&:to_s), shape.fetch(:enum)
    end

    test "show Avatar binds BACKGROUNDS to background" do
      payload = FlatPack::ComponentCatalog.show("Avatar::Component")
      background = parameter_named(payload, "background")

      assert_equal FlatPack::Avatar::Component::BACKGROUNDS.keys.map(&:to_s), background.fetch(:enum)
      assert_equal "muted", background.fetch(:default)
    end

    test "show Tooltip binds PLACEMENTS to placement" do
      payload = FlatPack::ComponentCatalog.show("Tooltip::Component")
      placement = parameter_named(payload, "placement")

      assert_equal FlatPack::Tooltip::Component::PLACEMENTS.keys.map(&:to_s), placement.fetch(:enum)
    end

    test "show Stepper binds ORIENTATIONS to orientation" do
      payload = FlatPack::ComponentCatalog.show("Stepper::Component")
      orientation = parameter_named(payload, "orientation")

      assert_equal FlatPack::Stepper::Component::ORIENTATIONS.map(&:to_s), orientation.fetch(:enum)
    end

    test "show Pagination binds MODES to mode" do
      payload = FlatPack::ComponentCatalog.show("Pagination::Component")
      mode = parameter_named(payload, "mode")

      assert_equal FlatPack::Pagination::Component::MODES.keys.map(&:to_s), mode.fetch(:enum)
    end

    test "show Card maps registered *_slot names to public ERB methods" do
      payload = FlatPack::ComponentCatalog.show("Card::Component")
      slots = payload.fetch(:slots)

      assert_equal(
        [
          {name: "badge", collection: false},
          {name: "body", collection: false},
          {name: "cover", collection: false},
          {name: "footer", collection: false},
          {name: "header", collection: false},
          {name: "media", collection: false},
          {name: "title", collection: false}
        ],
        slots
      )
      refute(slots.any? { |slot| slot.fetch(:name).end_with?("_slot") })
    end

    test "show Card binds VARIANTS to variant" do
      payload = FlatPack::ComponentCatalog.show("Card::Component")
      variant = parameter_named(payload, "variant")

      assert_equal %w[default featured horizontal overlay], variant.fetch(:enum)
      assert_equal "default", variant.fetch(:default)
    end

    test "show Card binds SCRIMS to scrim" do
      payload = FlatPack::ComponentCatalog.show("Card::Component")
      scrim = parameter_named(payload, "scrim")

      assert_equal %w[none edges top bottom], scrim.fetch(:enum)
      assert_nil scrim.fetch(:default)
    end

    test "show Card binds BODY_ALIGNS to body_align" do
      payload = FlatPack::ComponentCatalog.show("Card::Component")
      body_align = parameter_named(payload, "body_align")

      assert_equal %w[start center end], body_align.fetch(:enum)
      assert_equal "start", body_align.fetch(:default)
    end

    test "show Card binds INSETS to inset and leaves the default unset" do
      payload = FlatPack::ComponentCatalog.show("Card::Component")
      inset = parameter_named(payload, "inset")

      assert_equal %w[sm md lg], inset.fetch(:enum)
      assert_nil inset.fetch(:default)
    end

    test "show Button Dropdown advertises icon-only xs" do
      payload = FlatPack::ComponentCatalog.show("Button::Dropdown::Component")
      size = parameter_named(payload, "size")

      assert_equal %w[sm md lg xs], size.fetch(:enum)
    end

    test "show Button advertises the trailing slot and Avatar has none" do
      button = FlatPack::ComponentCatalog.show("Button::Component")
      avatar = FlatPack::ComponentCatalog.show("Avatar::Component")

      assert_equal [
        {name: "leading", collection: false},
        {name: "trailing", collection: false}
      ], button.fetch(:slots)
      assert_equal [], avatar.fetch(:slots)
    end

    test "show Button includes erb examples from the first Example section" do
      examples = FlatPack::ComponentCatalog.show("Button::Component").fetch(:examples)

      assert_operator examples.size, :>=, 1
      examples.each do |example|
        assert_equal %i[erb], example.keys
        assert_includes example.fetch(:erb), "FlatPack::Button::Component"
      end
      assert(
        examples.any? { |example| example.fetch(:erb).include?("Delete") || example.fetch(:erb).include?("magnifying-glass") }
      )
    end

    test "show Button Pill has no examples because its snippet sits outside Example" do
      payload = FlatPack::ComponentCatalog.show("Button::Pill::Component")

      assert_equal [], payload.fetch(:examples)
    end

    test "show Alert includes at least one example that names the class" do
      examples = FlatPack::ComponentCatalog.show("Alert::Component").fetch(:examples)

      assert_operator examples.size, :>=, 1
      assert_equal %i[erb], examples.first.keys
      assert_includes examples.first.fetch(:erb), "FlatPack::Alert::Component"
    end

    test "show Content includes a block wrapper example" do
      examples = FlatPack::ComponentCatalog.show("Content::Component").fetch(:examples)

      assert_operator examples.size, :>=, 1
      assert_includes examples.first.fetch(:erb), "FlatPack::Content::Component"
      assert_includes examples.first.fetch(:erb), "do |content|"
    end

    test "show Checkbox has no examples when it shares inputs.md without a named fence" do
      payload = FlatPack::ComponentCatalog.show("Checkbox::Component")

      assert_equal [], payload.fetch(:examples)
    end

    test "reset! clears the doc examples cache" do
      Dir.mktmpdir do |dir|
        path = File.join(dir, "snippet.md")
        File.write(path, <<~MD)
          ## Example
          ```erb
          <%= render FlatPack::Button::Component.new(text: "Cached") %>
          ```
        MD

        examples = FlatPack::ComponentCatalog.const_get(:DocExamples)
        first = examples.for(FlatPack::Button::Component, path)
        File.write(path, <<~MD)
          ## Example
          ```erb
          <%= render FlatPack::Button::Component.new(text: "Fresh") %>
          ```
        MD
        cached = examples.for(FlatPack::Button::Component, path)

        assert_includes first.first.fetch(:erb), "Cached"
        assert_includes cached.first.fetch(:erb), "Cached"

        FlatPack::ComponentCatalog.reset!
        fresh = examples.for(FlatPack::Button::Component, path)

        assert_includes fresh.first.fetch(:erb), "Fresh"
      end
    end

    test "show Reveal binds REVEALS to reveal and documents the component" do
      payload = FlatPack::ComponentCatalog.show("Reveal::Component")

      assert_equal "Reveal::Component", payload.fetch(:name)
      reveal = parameter_named(payload, "reveal")
      assert_equal FlatPack::Reveal::Component::REVEALS.map(&:to_s), reveal.fetch(:enum)
      assert_equal %w[sm md lg], parameter_named(payload, "delay").fetch(:enum)
      assert_equal %w[fast base slow slower], parameter_named(payload, "duration").fetch(:enum)
      assert_equal %w[fast base slow], parameter_named(FlatPack::ComponentCatalog.show("Number::Component"), "duration").fetch(:enum)
      refute_includes payload.fetch(:description), "No dedicated documentation"
    end

    test "show Number documents the finished value" do
      payload = FlatPack::ComponentCatalog.show("Number::Component")

      assert_equal "Number::Component", payload.fetch(:name)
      assert_includes payload.fetch(:description), "finished value"
      assert_equal %w[number currency percent compact], parameter_named(payload, "format").fetch(:enum)
      assert_equal %w[count roll fade none], parameter_named(payload, "animate").fetch(:enum)
      refute_includes payload.fetch(:description), "No dedicated documentation"
    end

    test "show Plan Picker documents cols padding and plan_footer" do
      payload = FlatPack::ComponentCatalog.show("Billing::PlanPicker::Component")
      cols = parameter_named(payload, "cols")
      padding = parameter_named(payload, "padding")
      slots = payload.fetch(:slots)
      plan_footer = slots.find { |slot| slot.fetch(:name) == "plan_footer" }

      assert_equal %w[1 2 3 4 6 12 auto], cols.fetch(:enum)
      assert_equal 3, cols.fetch(:default)
      assert_equal %w[none sm md lg], padding.fetch(:enum)
      assert_equal "md", padding.fetch(:default)
      assert_equal true, plan_footer.fetch(:collection)
      assert_includes slots.map { |slot| slot.fetch(:name) }, "footer"
    end

    test "show Text Stream documents the typed line" do
      payload = FlatPack::ComponentCatalog.show("Text::Stream::Component")

      assert_equal "Text::Stream::Component", payload.fetch(:name)
      assert_includes payload.fetch(:description), "caret"
      refute_includes payload.fetch(:description), "No dedicated documentation"
    end

    test "nested family components keep the family docs they resolve to on main" do
      button = FlatPack::ComponentCatalog.show("Button::Component")
      dropdown = FlatPack::ComponentCatalog.show("Button::Dropdown::Component")
      thread = FlatPack::ComponentCatalog.show("Comments::Thread::Component")
      sidebar = FlatPack::ComponentCatalog.show("Sidebar::Component")
      billing_plan = FlatPack::ComponentCatalog.show("Billing::PlanSummary::Component")

      assert_equal button.fetch(:description), dropdown.fetch(:description)
      assert_includes dropdown.fetch(:description), "Render a button or link"
      refute_includes dropdown.fetch(:description), "button-triggered action menu"

      %w[
        Billing::InvoiceList::Component
        Billing::PaymentMethod::Component
        Billing::PlanPicker::Component
        Billing::StatusAlert::Component
        Billing::UsageMeter::Component
      ].each do |name|
        payload = FlatPack::ComponentCatalog.show(name)

        assert_equal billing_plan.fetch(:description), payload.fetch(:description), name
      end
      assert_includes billing_plan.fetch(:description), "presentational FlatPack billing"

      %w[
        Comments::Composer::Component
        Comments::InlineInput::Component
        Comments::Item::Component
        Comments::Replies::Component
      ].each do |name|
        payload = FlatPack::ComponentCatalog.show(name)

        assert_equal thread.fetch(:description), payload.fetch(:description), name
      end
      assert_includes thread.fetch(:description), "Compose full comment experiences"

      assert_equal sidebar.fetch(:description), FlatPack::ComponentCatalog.show("Sidebar::Group::Component").fetch(:description)
      assert_equal sidebar.fetch(:description), FlatPack::ComponentCatalog.show("Sidebar::SectionTitle::Component").fetch(:description)
      assert_includes sidebar.fetch(:description), "composable sidebar container"
      refute_includes FlatPack::ComponentCatalog.show("Sidebar::Group::Component").fetch(:description), "collapsible group of sidebar items"

      collapse = FlatPack::ComponentCatalog.show("Menu::Collapse::Component")

      assert_equal "No dedicated documentation available for this component yet.", collapse.fetch(:description)
      refute_includes collapse.fetch(:description), "labelled menu row"
    end

    test "show Text documents body copy without stealing Stream docs" do
      payload = FlatPack::ComponentCatalog.show("Text::Component")
      size = parameter_named(payload, "size")
      style = parameter_named(payload, "style")
      weight = parameter_named(payload, "weight")
      as = parameter_named(payload, "as")

      assert_equal "Text::Component", payload.fetch(:name)
      assert_includes payload.fetch(:description), "body copy"
      refute_includes payload.fetch(:description), "caret"
      assert_equal %w[xs sm base lg xl 2xl], size.fetch(:enum)
      assert_equal "base", size.fetch(:default)
      assert_equal %w[default muted primary], style.fetch(:enum)
      assert_equal %w[normal medium semibold bold], weight.fetch(:enum)
      assert_equal "normal", weight.fetch(:default)
      assert_equal %w[p span div], as.fetch(:enum)
      assert_equal "p", as.fetch(:default)
    end

    test "show Heading binds independent level and size" do
      payload = FlatPack::ComponentCatalog.show("Heading::Component")
      size = parameter_named(payload, "size")
      level = parameter_named(payload, "level")
      style = parameter_named(payload, "style")
      weight = parameter_named(payload, "weight")

      assert_equal "Heading::Component", payload.fetch(:name)
      assert_includes payload.fetch(:description), "heading tag"
      assert_equal %w[xs sm base lg xl 2xl 3xl 4xl 5xl], size.fetch(:enum)
      assert_equal "2xl", size.fetch(:default)
      assert_equal %w[h1 h2 h3 h4 h5 h6], level.fetch(:enum)
      assert_equal "h2", level.fetch(:default)
      assert_equal %w[default muted primary], style.fetch(:enum)
      assert_equal "semibold", weight.fetch(:default)
    end

    test "show returns nil for unknown names and accepts URL aliases" do
      assert_nil FlatPack::ComponentCatalog.show("nope")

      dashed = FlatPack::ComponentCatalog.show("Button--Component")
      prefixed = FlatPack::ComponentCatalog.show("FlatPack::Button::Component")

      assert_equal "Button::Component", dashed.fetch(:name)
      assert_equal dashed, prefixed
    end

    test "reset! rebuilds the catalog" do
      first = FlatPack::ComponentCatalog.list
      first_entries = FlatPack::ComponentCatalog.entries

      FlatPack::ComponentCatalog.reset!
      second = FlatPack::ComponentCatalog.list

      assert_equal first, second
      refute_same first_entries, FlatPack::ComponentCatalog.entries
      assert_includes listed_names, "Button::Component"
    end

    private

    def listed_names
      FlatPack::ComponentCatalog.list.fetch(:records).map { |row| row.fetch(:name) }
    end

    def parameter_named(payload, name)
      payload.fetch(:parameters).find { |parameter| parameter.fetch(:name) == name } ||
        flunk("missing parameter #{name}")
    end
  end
end
