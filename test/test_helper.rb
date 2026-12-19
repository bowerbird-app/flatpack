# frozen_string_literal: true

begin
  require "simplecov"
  SimpleCov.start "rails"
rescue LoadError
  # Allow dummy app test runs that use a Gemfile without simplecov.
end

# Configure Rails Environment
ENV["RAILS_ENV"] = "test"

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [File.expand_path("../test/dummy/db/migrate", __dir__)]
require "rails/test_help"

# Filter out Minitest backtrace while allowing backtrace from other libraries
# to be shown.
Minitest.backtrace_filter = Minitest::BacktraceFilter.new

# Load fixtures from the engine
if ActiveSupport::TestCase.respond_to?(:fixture_paths=)
  ActiveSupport::TestCase.fixture_paths = [File.expand_path("fixtures", __dir__)]
  ActionDispatch::IntegrationTest.fixture_paths = ActiveSupport::TestCase.fixture_paths
  ActiveSupport::TestCase.file_fixture_path = File.expand_path("fixtures/files", __dir__)
end

# Capybara configuration for system tests
require "capybara/rails"
Capybara.default_driver = :selenium_chrome_headless if defined?(Capybara)

# Load test support files
Dir[File.expand_path("support/**/*.rb", __dir__)].each { |f| require f }

class ActiveSupport::TestCase
  # Run tests in parallel with specified workers
  parallelize(workers: :number_of_processors)

  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all if respond_to?(:fixtures)
end

# ViewComponent test configuration
require "view_component/test_helpers"

class ViewComponent::TestCase < ActiveSupport::TestCase
  include ViewComponent::TestHelpers

  setup do
    vc_test_controller.view_context.instance_variable_set(:@flat_pack_inline_edit_toolbar_scopes, nil)
  end
end
