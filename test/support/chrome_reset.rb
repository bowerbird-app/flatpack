# frozen_string_literal: true

# setup-chrome installs a pinned browser under the tool cache. The runner
# image also has a newer Chrome, and Selenium Manager pairs that with a
# matching driver. Point the options binary at the pin before Rails preloads
# the driver, or the session is the image Chrome with the wrong driver.
module FlatPack
  PINNED_CHROME = Dir["/opt/hostedtoolcache/setup-chrome/chromium/*/x64/chrome"]
    .select { |path| File.executable?(path) }
    .max

  module PinnedChromeOptions
    def default_chrome_options
      options = super
      options.binary = PINNED_CHROME if PINNED_CHROME
      options
    end
  end
end

if FlatPack::PINNED_CHROME
  Selenium::WebDriver::Chrome.path = FlatPack::PINNED_CHROME

  pinned_driver = Dir["/opt/hostedtoolcache/setup-chrome/chromedriver/*/x64/chromedriver"]
    .select { |path| File.executable?(path) }
    .max
  if pinned_driver
    # Rails preloads Selenium Manager's driver before the session starts.
    # A driver already set here is kept, so it stays matched to the pin.
    Selenium::WebDriver::Chrome::Service.driver_path = pinned_driver
  end

  require "action_dispatch/system_testing/browser"
  ActionDispatch::SystemTesting::Browser.prepend(FlatPack::PinnedChromeOptions)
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
