# frozen_string_literal: true

module FlatPack
  module Layout
    # Shared loader markup for PageLayout and SidebarLayout.
    # The host opts in. The Stimulus controller shows it after a short wait.
    module PageTransition
      def page_transition_loader(**args, &block)
        return page_transition_loader_slot unless block

        with_page_transition_loader_slot(**args, &block)
      end

      def page_transition_loader?
        page_transition_loader_slot?
      end

      private

      def page_transition_loader_enabled?
        @page_transition_loader || page_transition_loader_slot?
      end

      def validate_page_transition_loader!
        return if @page_transition_loader == true || @page_transition_loader == false

        raise ArgumentError, "page_transition_loader must be true or false"
      end

      def validate_page_transition_loader_usage!
        return unless page_transition_loader_enabled?
        return if @page_transition == :clear

        raise ArgumentError, "page_transition_loader needs page_transition: :clear"
      end

      def render_page_transition_loader
        validate_page_transition_loader_usage!
        return unless page_transition_loader_enabled?

        content_tag(:div, page_transition_loader_body, **page_transition_loader_attributes)
      end

      def page_transition_loader_body
        if page_transition_loader_slot?
          safe_join([
            content_tag(:span, fp_t("page_transition.loading"), class: "sr-only"),
            page_transition_loader_slot.to_s
          ])
        else
          safe_join([
            render(FlatPack::Spinner::Component.new(size: :lg, label: nil)),
            content_tag(:span, fp_t("page_transition.loading"), class: "fp-page-transition-loader-label")
          ])
        end
      end

      def page_transition_loader_attributes
        {
          class: "fp-page-transition-loader",
          hidden: true,
          role: "status"
        }
      end
    end
  end
end
