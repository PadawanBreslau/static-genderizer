# frozen_string_literal: true

require "bundler/setup"
require "rspec"

# Load the library from the local lib/ path
$LOAD_PATH.unshift File.expand_path("../..", __FILE__)
require "static_genderizer"

RSpec.configure do |config|
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
