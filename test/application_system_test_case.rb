# frozen_string_literal: true

require_relative "test_helper"

Capybara.configure do |config|
  config.server = :falcon_http
end

# spec/rails_helper.rb
if Gem.loaded_specs.fetch("capybara").version == Gem::Version.new("3.40.0")
  Capybara::Selenium::Driver::ChromeDriver.prepend(Module.new do
    def reset! # rubocop:disable Style/DocumentationMethod
      return unless @browser
      return super if chromedriver_version < 158

      standard_reset = Capybara::Selenium::Driver.instance_method(:reset!)
      switch_to_window(window_handles.first)
      window_handles.drop(1).each do |handle|
        within_given_window(handle) { standard_reset.bind_call(self) }
        close_window(handle)
      end
      standard_reset.bind_call(self)
    end
  end)
end

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase # rubocop:disable Style/Documentation
  include Devise::Test::IntegrationHelpers

  headless = ENV.fetch("HEADLESS", true) != "false"

  options = {}

  driven_by(:selenium, using: :chrome, screen_size: [1400, 1400], options:) do |driver|
    driver.add_argument("--headless") if headless
    driver.add_argument("--no-sandbox")
    driver.add_argument("--disable-dev-shm-usage")
    driver.add_argument("--disable-gpu")
  end
end
