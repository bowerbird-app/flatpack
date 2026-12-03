# frozen_string_literal: true

# Rails applies screen_size only when the Selenium driver is created.
# Later examples reuse that browser, so a phone-sized example leaves the
# next example at 375px. Each example starts at the size its class declared.
module FlatPack
  module SystemTestScreenSize
    def setup
      super
      size = self.class.driver.instance_variable_get(:@screen_size)
      return if size.nil? || size.empty?

      page.current_window.resize_to(size[0], size[1])
    end
  end
end

ActionDispatch::SystemTestCase.prepend(FlatPack::SystemTestScreenSize)
