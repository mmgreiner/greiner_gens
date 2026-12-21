require_relative "tool_test_helper"
require "open3"

class RakeTest < ToolTest
  def setup
    @original_directory = Dir.pwd
    @temp_directory = Dir.mktmpdir("greiner-gens")
    Dir.chdir(@temp_directory)
  end

  def teardown
    Dir.chdir(@original_directory)
    FileUtils.remove_entry(@temp_directory)
  end

  def test_rake_T
    GreinerGens::CLI.start(["rakefile"])
    assert File.exist?("Rakefile")

    GreinerGens::CLI.start(["docker"])
    assert File.exist?("lib/tasks/docker.rb")
    assert File.exist?("lib/tasks/support.rb")

    stdout, stderr, status = Open3.capture3("rake", "-T")
    assert status.success?, stderr
    assert_includes stdout, "docker:build"
    assert_includes stdout, "docker:run"
  end

  def test_rake_T_minitest
    GreinerGens::CLI.start(["rakefile", "--minitest", "--standard"])
    assert File.exist? "Rakefile"

    stdout, stderr, status = Open3.capture3("rake", "-T")
    assert status.success?, stderr
    assert_includes stdout, "rake test"
    assert_includes stdout, "rake standard"
    assert_includes stdout, "rake standard:fix"
  end
end
