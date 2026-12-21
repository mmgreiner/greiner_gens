# frozen_string_literal: true

require_relative "tool_test_helper"

class ContainerTest < ToolTest
  %w[container docker].each do |virt|
    define_method("test_generates_#{virt}_tasks") do
      in_temporary_project do
        GreinerGens::CLI.start([virt])

        assert File.exist?("lib/tasks/support.rb"), "support.rb not found"
        assert File.exist?("lib/tasks/#{virt}.rb")

        content = File.read("lib/tasks/#{virt}.rb")

        assert_includes content, "namespace :#{virt}"
        assert_includes content, "task :build"
        assert_includes content, "task :run"
        assert_includes content, "task :start"
        assert_includes content, "task :stop"
        assert_includes content, "task :rm"
        assert_includes content, "task :ps"
        assert_includes content, "task :images"
        assert_includes content, "task :logs"
      end
    end
  end
end
