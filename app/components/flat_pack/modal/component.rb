# frozen_string_literal: true

module FlatPack
  module Modal
    class Component < FlatPack::BaseComponent
      renders_one :header
      renders_one :body
      renders_one :footer
      renders_one :aside

      undef_method :with_header, :with_header_content
      undef_method :with_body, :with_body_content
      undef_method :with_footer, :with_footer_content
      undef_method :with_aside, :with_aside_content

      def header(*args, **kwargs, &block)
        return get_slot(:header) if args.empty? && kwargs.empty? && !block_given?

        set_slot(:header, nil, *args, **kwargs, &block)
      end

      def body(*args, **kwargs, &block)
        return get_slot(:body) if args.empty? && kwargs.empty? && !block_given?

        set_slot(:body, nil, *args, **kwargs, &block)
      end

      def footer(*args, **kwargs, &block)
        return get_slot(:footer) if args.empty? && kwargs.empty? && !block_given?

        set_slot(:footer, nil, *args, **kwargs, &block)
      end

      def aside(*args, **kwargs, &block)
        return get_slot(:aside) if args.empty? && kwargs.empty? && !block_given?

        set_slot(:aside, nil, *args, **kwargs, &block)
      end

      # Tailwind CSS scanning requires these classes to be present as string literals.
      # DO NOT REMOVE - These duplicates ensure CSS generation:
      # "max-w-sm" "max-w-xl" "max-w-2xl" "max-w-4xl" "max-w-6xl"
      # "sm:my-auto"
      # "-me-[var(--space-1)]" "-ms-[var(--space-1)]"
      # "-mt-[calc((var(--hit-target-min)-calc(var(--text-lg)*var(--leading-normal)))/2)]"
      # "leading-[calc(var(--text-lg)*var(--leading-normal))]"
      SIZES = {
        sm: "max-w-sm",
        md: "max-w-xl",
        lg: "max-w-2xl",
        xl: "max-w-4xl",
        "2xl": "max-w-6xl"
      }.freeze

      BODY_HEIGHT_MODES = %i[auto fixed min].freeze
      SCROLL_MODES = %i[body page].freeze
      ORIGINS = %i[center trigger].freeze
      ALIGNS = %i[center start].freeze
      PADDINGS = %i[default none].freeze
      ASIDE_POSITIONS = %i[left right].freeze
      ASIDE_WIDTHS = %i[narrow third half].freeze
      EDGE_INSET_CLASSES = [
        "p-[var(--modal-padding)]",
        "sm:p-[var(--modal-padding-wide)]"
      ].freeze
      CLOSE_EDGE_CLASS = "-me-[var(--space-1)]"
      BACK_EDGE_CLASS = "-ms-[var(--space-1)]"
      TITLE_LINE_OFFSET_CLASS = "-mt-[calc((var(--hit-target-min)-calc(var(--text-lg)*var(--leading-normal)))/2)]"

      def self.screen_frame_id(modal_id)
        "#{modal_id}-screen"
      end

      def initialize(
        id:,
        title: nil,
        size: :md,
        scroll: :body,
        sticky_footer: false,
        body_height_mode: :auto,
        body_height: nil,
        close_on_backdrop: true,
        close_on_escape: true,
        scrollbar: :hidden,
        navigable: false,
        src: nil,
        origin: :center,
        align: :center,
        body_class: nil,
        padding: :default,
        aside_position: :left,
        aside_width: :third,
        page_nav: false,
        page_nav_from: PageNavRegistry::DEFAULT_BUCKET,
        styles: nil,
        style: nil,
        variant: nil,
        **system_arguments
      )
        super(**system_arguments)
        @modal_id = id
        @title = title
        @size = size.to_sym
        @scroll = scroll.to_sym
        @sticky_footer = sticky_footer
        @body_height_mode = body_height_mode.to_sym
        @body_height = body_height
        @close_on_backdrop = close_on_backdrop
        @close_on_escape = close_on_escape
        @scrollbar = FlatPack::PaneScroll.normalize!(scrollbar)
        @navigable = navigable
        @src = src
        @origin = (origin || :center).to_sym
        @align = (align || :center).to_sym
        @body_class = body_class
        @padding = padding.respond_to?(:to_sym) ? padding.to_sym : padding
        @aside_position = aside_position.respond_to?(:to_sym) ? aside_position.to_sym : aside_position
        @aside_width = aside_width.respond_to?(:to_sym) ? aside_width.to_sym : aside_width
        @page_nav = page_nav
        @page_nav_from = page_nav_from
        @styles = styles
        @style = style
        @variant = variant

        validate_id!
        validate_size!
        validate_scroll!
        validate_sticky_footer!
        validate_body_height_mode!
        validate_body_height!
        validate_navigable!
        validate_src!
        validate_origin!
        validate_align!
        validate_padding!
        validate_aside_position!
        validate_aside_width!
        validate_edge_title!
        validate_page_nav!
      end

      def call
        validate_navigable_slots! if navigable?
        validate_aside_slots! if aside?

        content_tag(:div, **backdrop_attributes) do
          safe_join([render_frost, render_dialog])
        end
      end

      private

      def page_scroll?
        @scroll == :page
      end

      def navigable?
        @navigable == true
      end

      def trigger_origin?
        @origin == :trigger
      end

      def align_start?
        @align == :start
      end

      def edge_to_edge?
        @padding == :none
      end

      def overlay_close?
        edge_to_edge? && !header_section?
      end

      def edge_title_only?
        edge_to_edge? && @title.present? && !header_section?
      end

      def sticky_footer?
        page_scroll? && @sticky_footer && (footer? || navigable?)
      end

      def backdrop_attributes
        merge_attributes(
          id: @modal_id,
          class: backdrop_classes,
          data: backdrop_data_attributes,
          aria: {
            hidden: "true"
          }
        )
      end

      def backdrop_data_attributes
        data = {
          controller: controller_attribute,
          "flat-pack--modal-close-on-backdrop-value": @close_on_backdrop,
          "flat-pack--modal-close-on-escape-value": @close_on_escape,
          fp_modal_scroll: @scroll,
          action: action_attributes
        }
        data["flat-pack--navigable-src-value"] = @src if navigable?
        data["flat-pack--modal-origin-value"] = "trigger" if trigger_origin?
        data
      end

      def controller_attribute
        return "flat-pack--modal flat-pack--navigable" if navigable?

        "flat-pack--modal"
      end

      def action_attributes
        actions = ["keydown.tab->flat-pack--modal#handleKeydown"]
        actions << "keydown.esc->flat-pack--modal#close" if @close_on_escape
        actions.concat(navigable_actions) if navigable?
        actions.join(" ")
      end

      def navigable_actions
        [
          "click->flat-pack--navigable#onClick",
          "submit->flat-pack--navigable#onSubmit",
          "turbo:before-fetch-request@document->flat-pack--navigable#onBeforeFetchRequest",
          "turbo:before-fetch-response@document->flat-pack--navigable#onBeforeFetchResponse",
          "turbo:frame-load@document->flat-pack--navigable#onFrameLoad",
          "turbo:frame-missing@document->flat-pack--navigable#onFrameMissing",
          "turbo:fetch-request-error@document->flat-pack--navigable#onFetchError"
        ]
      end

      def backdrop_classes
        classes(
          "fixed",
          "inset-0",
          "z-[var(--z-modal)]",
          "hidden",
          "overflow-y-auto"
        )
      end

      def render_frost
        # The blur is a sibling of the dialog, not an ancestor. backdrop-filter
        # would otherwise be the containing block for position: fixed menus.
        # Opacity lives on this layer, not the wrapper. An ancestor with opacity
        # below 1 is a backdrop root, so the blur would snap in after the fade.
        content_tag(
          :div,
          nil,
          class: frost_classes,
          aria: {hidden: "true"},
          data: {"flat-pack--modal-target": "frost"}
        )
      end

      def frost_classes
        classes(
          "fixed",
          "inset-0",
          "z-[var(--z-scrim)]",
          "pointer-events-none",
          "bg-[var(--modal-backdrop-color)]",
          "backdrop-blur-[var(--modal-backdrop-blur)]",
          "opacity-0",
          "transition-opacity",
          "duration-[var(--duration-slow)]",
          "ease-[var(--easing-enter)]"
        )
      end

      def render_click_backdrop
        # Sits inside the growing wrapper so margin clicks still close after the overlay scrolls.
        content_tag(:div,
          nil,
          class: "absolute inset-0 pointer-events-auto",
          data: {action: "click->flat-pack--modal#clickBackdrop"})
      end

      def render_dialog
        content_tag(:div, class: dialog_wrapper_classes) do
          safe_join([
            render_click_backdrop,
            content_tag(:div, **dialog_attributes) do
              safe_join([
                render_live_region,
                render_edge_title,
                render_header_section || render_close_button_row,
                render_aside_content,
                render_body_content,
                render_footer_content
              ].compact)
            end
          ])
        end
      end

      def dialog_wrapper_classes
        classes(
          "relative z-[var(--z-modal)] flex w-full fp-modal-overlay-min justify-center fp-overlay-pad pointer-events-none",
          (page_scroll? || align_start?) ? "items-start" : "items-start sm:items-center"
        )
      end

      def dialog_attributes
        attributes = {
          role: "dialog",
          aria: {
            modal: "true"
          },
          class: dialog_classes,
          data: dialog_data_attributes,
          tabindex: -1
        }

        attributes[:aria][:labelledby] = header_id if header_section? || edge_title_only?
        attributes
      end

      def dialog_data_attributes
        data = {"flat-pack--modal-target": "dialog"}
        if aside?
          data[:aside_position] = @aside_position
          data[:aside_width] = @aside_width
        end
        data
      end

      def dialog_classes
        classes(
          "pointer-events-auto",
          "relative",
          aside? ? "fp-modal--split" : "flex",
          aside? ? nil : "flex-col",
          page_scroll? ? nil : "min-h-0",
          page_scroll? ? nil : "fp-modal-dialog-cap",
          "w-full",
          (page_scroll? && !edge_to_edge?) ? nil : "overflow-hidden",
          sticky_footer? ? "fp-modal-page-sticky" : nil,
          (page_scroll? && !align_start?) ? "sm:my-auto" : nil,
          size_classes,
          *((edge_to_edge? || aside?) ? nil : EDGE_INSET_CLASSES),
          "bg-[var(--modal-surface-color)]",
          "rounded-[var(--modal-radius)]",
          "shadow-lg",
          "border",
          "border-[var(--modal-border-color)]",
          "transition-[opacity,scale]",
          "duration-[var(--duration-slow)]",
          "ease-[var(--easing-enter)]",
          "scale-95",
          "motion-reduce:scale-100",
          "opacity-0"
        )
      end

      def size_classes
        SIZES.fetch(@size)
      end

      def render_close_button
        content_tag(:span, class: close_host_classes) do
          render FlatPack::Button::Component.new(
            text: fp_t("modal.close"),
            icon: "x-mark",
            icon_only: true,
            style: :ghost,
            size: :md,
            type: "button",
            class: close_button_classes,
            aria: {label: fp_t("modal.close")},
            data: {action: "flat-pack--modal#close"}
          )
        end
      end

      def close_host_classes
        classes("fp-modal__close", ("fp-modal__close--overlay" if overlay_close?))
      end

      def close_button_classes
        if overlay_close?
          return "shrink-0 rounded-[var(--radius-full)]"
        end

        classes(
          "shrink-0 rounded-[var(--radius-sm)]",
          CLOSE_EDGE_CLASS,
          (header_section? ? TITLE_LINE_OFFSET_CLASS : nil)
        )
      end

      def back_button_classes
        classes(
          "shrink-0 rounded-[var(--radius-sm)]",
          BACK_EDGE_CLASS,
          TITLE_LINE_OFFSET_CLASS
        )
      end

      def render_header_section
        return nil unless header_section?

        content_tag(:div, class: header_wrapper_classes) do
          if navigable?
            safe_join([
              render_back_button,
              render_header_content,
              render_header_actions,
              render_close_button
            ])
          elsif page_nav_group
            safe_join([
              render_header_content,
              render_header_actions,
              render_close_button
            ])
          else
            safe_join([
              render_header_content,
              render_close_button
            ])
          end
        end
      end

      def render_back_button
        content_tag(:span, class: "fp-modal__close fp-modal__back") do
          render FlatPack::Button::Component.new(
            text: fp_t("modal.back"),
            icon: "arrow-left",
            icon_only: true,
            style: :ghost,
            size: :md,
            type: "button",
            hidden: true,
            disabled: true,
            class: back_button_classes,
            aria: {label: fp_t("modal.back"), hidden: true},
            data: {
              "flat-pack--navigable-target": "backButton",
              fp_nav: "back"
            }
          )
        end
      end

      def render_header_actions
        if navigable?
          content_tag(:div, nil, class: header_actions_classes, data: {"flat-pack--navigable-target": "headerActions"})
        else
          content_tag(:div, page_nav_group, class: header_actions_classes)
        end
      end

      def header_actions_classes
        "fp-modal__header-actions shrink-0 flex items-center gap-2"
      end

      def page_nav_group
        return unless @page_nav
        return if navigable?

        @page_nav_group ||= PageNav.button_group(
          helpers,
          from: @page_nav_from,
          styles: @styles,
          style: @style,
          variant: @variant
        )
      end

      def render_live_region
        return unless navigable?

        content_tag(:div, "", class: "sr-only", aria: {live: "polite", atomic: true}, data: {"flat-pack--navigable-target": "liveRegion"})
      end

      def render_edge_title
        return unless edge_title_only?

        content_tag(:h2, @title, id: header_id, class: "sr-only")
      end

      def render_close_button_row
        return render_close_button if overlay_close?

        content_tag(:div, class: close_button_row_classes) { render_close_button }
      end

      def render_header_content
        return nil unless @title || header? || navigable?

        content_tag(:div, id: header_id, class: header_classes) do
          if header? && !navigable?
            # SECURITY: Slot content is marked html_safe because it's expected to contain
            # Rails-generated HTML from other components. Never pass unsanitized user input
            # directly to this slot.
            header.to_s.html_safe
          else
            content_tag(:h2, @title, **title_heading_attributes)
          end
        end
      end

      def title_heading_attributes
        attributes = {
          class: "text-lg font-semibold leading-[calc(var(--text-lg)*var(--leading-normal))] text-[var(--modal-title-color)] fp-text-balance"
        }
        return attributes unless navigable?

        attributes[:tabindex] = -1
        attributes[:data] = {"flat-pack--navigable-target": "title"}
        attributes
      end

      def render_aside_content
        return nil unless aside?

        content_tag(:div, aside.to_s.html_safe, class: aside_classes)
      end

      def aside_classes
        classes(
          "flat-pack-modal__aside",
          "min-h-0",
          "text-sm",
          "text-[var(--modal-body-color)]"
        )
      end

      def render_body_content
        if navigable?
          content_tag(:div, **body_attributes) do
            safe_join([
              render_navigable_frame,
              render_navigable_loading,
              render_navigable_error
            ])
          end
        else
          return nil unless body?

          # SECURITY: Slot content is marked html_safe because it's expected to contain
          # Rails-generated HTML from other components. Never pass unsanitized user input
          # directly to this slot.
          content_tag(:div, body.to_s.html_safe, **body_attributes)
        end
      end

      def body_attributes
        attributes = if body_scrolls?
          FlatPack::PaneScroll.attributes(
            body_classes,
            label: fp_t("pane_scroll.modal"),
            region: true,
            scrollbar: @scrollbar
          )
        else
          {class: body_classes}
        end

        attributes[:class] = merge_body_class(attributes[:class])
        height_style = body_style
        attributes[:style] = height_style if height_style.present?
        attributes
      end

      def merge_body_class(class_name)
        extra = @body_class
        return class_name if extra.blank?

        FlatPack::ClassMerger.merge("#{class_name} #{extra}")
      end

      def body_scrolls?
        body_overflow_class.present?
      end

      def render_footer_content
        if navigable?
          content_tag(:div, footer? ? footer.to_s.html_safe : nil, class: footer_classes, hidden: !footer?, data: {"flat-pack--navigable-target": "footer"})
        else
          return nil unless footer?

          # SECURITY: Slot content is marked html_safe because it's expected to contain
          # Rails-generated HTML from other components. Never pass unsanitized user input
          # directly to this slot.
          content_tag(:div, footer.to_s.html_safe, class: footer_classes)
        end
      end

      def render_navigable_frame
        content_tag(:"turbo-frame", **navigable_frame_attributes) do
          render_navigable_frame_placeholder
        end
      end

      def navigable_frame_attributes
        {
          id: self.class.screen_frame_id(@modal_id),
          src: @src,
          loading: "lazy",
          class: "block min-h-48",
          data: {"flat-pack--navigable-target": "frame"}
        }
      end

      def render_navigable_frame_placeholder
        content_tag(:div, class: "flex flex-col items-center justify-center gap-3 py-12") do
          safe_join([
            render(FlatPack::Skeleton::Component.new(variant: :title, class: "max-w-xs")),
            render(FlatPack::Skeleton::Component.new(variant: :text, class: "max-w-sm"))
          ])
        end
      end

      def render_navigable_loading
        content_tag(:div,
          class: "absolute inset-0 z-10 flex flex-col items-center justify-center gap-3 bg-[var(--modal-surface-color)]",
          hidden: true,
          data: {"flat-pack--navigable-target": "loading"}) do
          safe_join([
            render(FlatPack::Skeleton::Component.new(variant: :title, class: "max-w-xs")),
            render(FlatPack::Skeleton::Component.new(variant: :text, class: "max-w-sm"))
          ])
        end
      end

      def render_navigable_error
        content_tag(:div,
          class: "absolute inset-0 z-10 flex items-center justify-center bg-[var(--modal-surface-color)] p-[var(--modal-padding)]",
          hidden: true,
          data: {"flat-pack--navigable-target": "error"}) do
          render FlatPack::EmptyState::Component.new(
            title: fp_t("modal.load_error"),
            description: fp_t("modal.load_error_hint"),
            icon: :exclamation_circle,
            size: :sm
          ) do |empty|
            empty.item do
              render FlatPack::Button::Component.new(
                text: fp_t("modal.retry"),
                style: :primary,
                data: {fp_nav: "retry"}
              )
            end
          end
        end
      end

      def header_section?
        return true if navigable?
        return true if header?
        return false if edge_to_edge?

        @title.present?
      end

      def header_wrapper_classes
        classes(
          "flat-pack-modal__header shrink-0 flex items-start justify-between gap-3",
          sticky_footer? ? "fp-modal-sticky-header" : nil,
          *(edge_to_edge? ? EDGE_INSET_CLASSES : nil)
        )
      end

      def close_button_row_classes
        classes(
          "flat-pack-modal__close",
          "shrink-0",
          "flex",
          "justify-end",
          (header_section? ? nil : "pb-2")
        )
      end

      def header_classes
        "min-w-0 flex-1"
      end

      def body_classes
        classes(
          "flat-pack-modal__body",
          "min-h-0",
          ("relative" if navigable?),
          (edge_to_edge? ? "flex flex-col" : nil),
          body_layout_class,
          body_overflow_class,
          (edge_to_edge? ? nil : "pt-[var(--modal-padding)]"),
          "text-sm",
          "text-[var(--modal-body-color)]"
        )
      end

      def body_layout_class
        (@body_height_mode == :auto) ? "flex-1" : "shrink-0"
      end

      def body_overflow_class
        return "overflow-y-auto" unless page_scroll?
        return "overflow-y-auto" if @body_height_mode == :fixed

        nil
      end

      def body_style
        return nil unless @body_height_mode != :auto

        case @body_height_mode
        when :fixed
          "--flatpack-modal-body-height: #{@body_height}; height: var(--flatpack-modal-body-height);"
        when :min
          "--flatpack-modal-body-height: #{@body_height}; min-height: var(--flatpack-modal-body-height);"
        end
      end

      def footer_classes
        classes(
          "flat-pack-modal__footer shrink-0",
          (edge_to_edge? ? nil : "pt-[var(--modal-padding)]"),
          "flex justify-end gap-3",
          *(edge_to_edge? ? EDGE_INSET_CLASSES : nil),
          sticky_footer? ? "fp-modal-sticky-footer" : nil
        )
      end

      def header_id
        "#{@modal_id}-title"
      end

      def validate_id!
        return if @modal_id.present?
        raise ArgumentError, "id is required"
      end

      def validate_size!
        return if SIZES.key?(@size)
        raise ArgumentError, "Invalid size: #{@size}. Must be one of: #{SIZES.keys.join(", ")}"
      end

      def validate_scroll!
        return if SCROLL_MODES.include?(@scroll)

        raise ArgumentError, "Invalid scroll: #{@scroll}. Must be one of: #{SCROLL_MODES.join(", ")}"
      end

      def validate_sticky_footer!
        unless [true, false].include?(@sticky_footer)
          raise ArgumentError, "sticky_footer must be true or false"
        end

        return unless @sticky_footer
        return if page_scroll?

        raise ArgumentError, "sticky_footer requires scroll: :page"
      end

      def validate_body_height_mode!
        return if BODY_HEIGHT_MODES.include?(@body_height_mode)

        raise ArgumentError, "Invalid body_height_mode: #{@body_height_mode}. Must be one of: #{BODY_HEIGHT_MODES.join(", ")}"
      end

      def validate_body_height!
        return if @body_height_mode == :auto
        return if @body_height.present? && @body_height.match?(/\A[0-9a-zA-Z\s\-+*%.,()\[\]_]+\z/)

        raise ArgumentError, "body_height is required for non-auto body_height_mode and may only contain CSS length/expression characters"
      end

      def validate_origin!
        return if ORIGINS.include?(@origin)

        raise ArgumentError, "Invalid origin: #{@origin}. Must be one of: #{ORIGINS.join(", ")}"
      end

      def validate_align!
        return if ALIGNS.include?(@align)

        raise ArgumentError, "Invalid align: #{@align}. Must be one of: #{ALIGNS.join(", ")}"
      end

      def validate_padding!
        return if PADDINGS.include?(@padding)

        raise ArgumentError, "Invalid padding: #{@padding.inspect}. Must be one of: #{PADDINGS.join(", ")}"
      end

      def validate_aside_position!
        return if ASIDE_POSITIONS.include?(@aside_position)

        raise ArgumentError, "Invalid aside_position: #{@aside_position.inspect}. Must be one of: #{ASIDE_POSITIONS.join(", ")}"
      end

      def validate_aside_width!
        return if ASIDE_WIDTHS.include?(@aside_width)

        raise ArgumentError, "Invalid aside_width: #{@aside_width.inspect}. Must be one of: #{ASIDE_WIDTHS.join(", ")}"
      end

      def validate_edge_title!
        return unless edge_to_edge?
        return if @title.present?

        raise ArgumentError, "title is required when padding: :none"
      end

      def validate_navigable!
        unless [true, false].include?(@navigable)
          raise ArgumentError, "navigable must be true or false"
        end
      end

      def validate_page_nav!
        unless [true, false].include?(@page_nav)
          raise ArgumentError, "page_nav must be true or false"
        end

        return unless @page_nav && navigable?

        raise ArgumentError, "page_nav is only valid when navigable: false; screens supply page_nav"
      end

      def validate_src!
        if navigable?
          if @src.blank?
            raise ArgumentError, "src is required when navigable: true"
          end

          sanitized = FlatPack::AttributeSanitizer.sanitize_url(@src)
          if sanitized.blank?
            raise ArgumentError, "Unsafe src. Only http, https, and relative URLs are allowed."
          end

          @src = sanitized
          return
        end

        return if @src.nil?

        raise ArgumentError, "src is only valid when navigable: true"
      end

      def validate_navigable_slots!
        if body?
          raise ArgumentError, "body slot is not used when navigable: true; put screen content in src"
        end
        return unless header?

        raise ArgumentError, "header slot is not used when navigable: true; screens supply the title"
      end

      def validate_aside_slots!
        if navigable?
          raise ArgumentError, "aside slot cannot be used with navigable: true"
        end
        return unless edge_to_edge?

        raise ArgumentError, "aside slot cannot be used with padding: :none"
      end
    end
  end
end
