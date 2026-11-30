# frozen_string_literal: true

# setup-chrome installs a pinned browser under the tool cache. Selenium
# otherwise launches the image's newer Chrome, which is not that pin.
pinned_chrome = Dir["/opt/hostedtoolcache/setup-chrome/chromium/*/x64/chrome"]
  .select { |path| File.executable?(path) }
  .max
if pinned_chrome
  Selenium::WebDriver::Chrome.path = pinned_chrome
end

# Capybara 3.40 ends ChromeDriver#reset! with
# Storage.clearDataForOrigin origin "*". Chrome 158 rejects that wildcard
# ("* is not a valid URL") after the rest of the reset has already run.
# Clear cookies the way current Chrome still accepts, and let the example finish.
module FlatPack
  module ChromeResetWithoutWildcardOrigin
    def reset!
      super
    rescue Selenium::WebDriver::Error::InvalidArgumentError => error
      raise unless error.message.include?("is not a valid URL")

      execute_cdp("Network.clearBrowserCookies")
      nil
    end
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(FlatPack::ChromeResetWithoutWildcardOrigin)
