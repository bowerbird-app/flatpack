# frozen_string_literal: true

module FlatPack
  module Modal
    # Shared header-actions group for Modal::Component and Modal::Screen.
    # Defaults match a ghost outlined menu. Callers pass styles, style, or
    # variant when a screen or dialog should use another look.
    module PageNav
      DEFAULT_PAGE_NAV_STYLES = {
        primary: {style: :ghost, size: :md}.freeze,
        secondary: {style: :ghost, size: :md}.freeze,
        destructive: {style: :danger, size: :md}.freeze
      }.freeze

      def self.button_group(helpers, from:, styles: nil, style: nil, variant: nil)
        helpers.page_nav_button_group(
          styles: styles || DEFAULT_PAGE_NAV_STYLES,
          from: from,
          variant: variant || :outlined,
          style: style || :default,
          collapse: :menu
        )
      end
    end
  end
end
