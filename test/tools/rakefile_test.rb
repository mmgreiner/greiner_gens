# frozen_string_literal: true

require_relative "tool_test_helper"

class RakefileTest < ToolTest
  def setup
    @original_directory = Dir.pwd
    @temp_directory = Dir.mktmpdir("greiner-gens")
    Dir.chdir(@temp_directory)
  end

  def teardown
    Dir.chdir(@original_directory)
    FileUtils.remove_entry(@temp_directory)
  end

  def test_generates_basic_rakefile
    GreinerGens::CLI.start(["rakefile"])
    content = File.read("Rakefile")
    assert_includes content, 'require "rake"'
    assert_includes content, 'Dir.glob("lib/tasks/**/*.rb")'
    refute_includes content, "standard/rake"
    refute_includes content, "rake/testtask"
  end

  def test_generates_rakefile_with_standard
    GreinerGens::CLI.start(["rakefile", "--standard"])
    content = File.read("Rakefile")
    assert_includes content, "standard/rake"
  end

  def test_generates_rakefile_with_minitest
    GreinerGens::CLI.start(["rakefile", "--minitest"])
    content = File.read("Rakefile")
    assert_includes content, "rake/testtask"
  end

  def test_generates_rakefile_with_standard_and_minitest
    GreinerGens::CLI.start(["rakefile", "--standard", "--minitest"])
    content = File.read("Rakefile")
    puts content
    assert_includes content, "standard/rake"
    assert_includes content, "rake/testtask"
  end
end
