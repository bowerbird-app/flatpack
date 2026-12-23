# frozen_string_literal: true

module FlatPack
  module Modal
    # Wraps a Turbo Frame response for a navigable modal (or, later, drawer).
    # Title, header actions, and footer are read by `flat-pack--navigable`.
    class Screen < FlatPack::BaseComponent
      renders_one :header_actions
      renders_one :footer

      undef_method :with_header_actions, :with_header_actions_content
      undef_method :with_footer, :with_footer_content

      def header_actions(*args, **kwargs, &block)
        return get_slot(:header_actions) if args.empty? && kwargs.empty? && !block_given?

        set_slot(:header_actions, nil, *args, **kwargs, &block)
      end

      def footer(*args, **kwargs, &block)
        return get_slot(:footer) if args.empty? && kwargs.empty? && !block_given?

        set_slot(:footer, nil, *args, **kwargs, &block)
      end

      def self.catalog_description
        "Screen wrapper for a navigable modal: matching turbo-frame, title, and optional header/footer slots."
      end

      def initialize(
        modal_id:,
        title:,
        page_nav: false,
        page_nav_from: PageNavRegistry::DEFAULT_BUCKET,
        styles: nil,
        style: nil,
        variant: nil,
        **system_arguments
      )
        super(**system_arguments)
        @modal_id = modal_id
        @title = title
        @page_nav = page_nav
        @page_nav_from = page_nav_from
        @styles = styles
        @style = style
        @variant = variant

        validate_modal_id!
        validate_title!
        validate_page_nav!
      end

      def call
        content_tag(:"turbo-frame", id: frame_id) do
          content_tag(:div, **screen_attributes) do
            safe_join([
              render_header_actions,
              content,
              render_footer
            ].compact)
          end
        end
      end

      private

      DEFAULT_PAGE_NAV_STYLES = {
        primary: {style: :ghost, size: :md}.freeze,
        secondary: {style: :ghost, size: :md}.freeze,
        destructive: {style: :danger, size: :md}.freeze
      }.freeze

      def frame_id
        FlatPack::Modal::Component.screen_frame_id(@modal_id)
      end

      def screen_attributes
        merge_attributes(
          data: {
            fp_screen: true,
            title: @title
          }
        )
      end

      def render_header_actions
        group = page_nav_group
        return legacy_header_actions unless group

        content_tag(:div, safe_join([slot_markup, group].compact), data: {"fp-screen-header-actions": true})
      end

      def legacy_header_actions
        return unless header_actions?

        content_tag(:div, header_actions.to_s.html_safe, data: {"fp-screen-header-actions": true})
      end

      def slot_markup
        return unless header_actions?

        header_actions.to_s.html_safe
      end

      def page_nav_group
        return unless @page_nav

        helpers.page_nav_button_group(
          styles: @styles || DEFAULT_PAGE_NAV_STYLES,
          from: @page_nav_from,
          variant: @variant || :outlined,
          style: @style || :default,
          collapse: :menu
        )
      end

      def render_footer
        return unless footer?

        content_tag(:div, footer.to_s.html_safe, data: {"fp-screen-footer": true})
      end

      def validate_modal_id!
        return if @modal_id.present?

        raise ArgumentError, "modal_id is required"
      end

      def validate_title!
        return if @title.present?

        raise ArgumentError, "title is required"
      end

      def validate_page_nav!
        return if @page_nav == true || @page_nav == false

        raise ArgumentError, "page_nav must be true or false"
      end
    end
  end
end
