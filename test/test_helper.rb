ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Keep the SQLite suite single-process so connections are never shared
    # between test threads on Windows.

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end

module SignInHelper
  def sign_in_as(user, password: "password123")
    post login_path, params: { email: user.email, password: password }
  end
end

module QueryCounting
  def count_queries
    ActiveRecord::Base.connection.clear_query_cache
    count = 0
    callback = lambda do |_name, _start, _finish, _id, payload|
      next if %w[SCHEMA TRANSACTION].include?(payload[:name])

      count += 1
    end

    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { yield }
    count
  end
end

class ActionDispatch::IntegrationTest
  include SignInHelper
  include QueryCounting
end
