# frozen_string_literal: true

require "bundler/setup"
require "minitest/autorun"
require "rails/generators"
require "rails/generators/test_case"

# Require your generator
require_relative "../lib/generators/greiner/simplecss/simplecss_generator"
require_relative "../lib/generators/greiner/slim/slim_generator"
require_relative "../lib/generators/greiner/entraid/entraid_generator"

$VERBOSE = nil

# Test all:
#   bundle exec rake test
#
# Or a single file, or a single test by name:
#   bundle exec ruby -Itest test/generators/docker_generator_test.rb
#   bundle exec ruby -Itest test/generators/docker_generator_test.rb -n test_creates_the_rake_files_and_config_module

# Set up a fake Rails root for testing
module Rails
  def self.root
    Pathname.new(File.expand_path("../tmp", __dir__))
  end
end
