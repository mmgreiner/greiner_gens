require_relative "tool_test_helper"
require "open3"
require "sqlite3"

class ActiveRecordTest < ToolTest
  def setup
    @original_directory = Dir.pwd
    @temp_directory = Dir.mktmpdir("greiner-gens")
    Dir.chdir(@temp_directory)
  end

  def teardown
    Dir.chdir(@original_directory)
    FileUtils.remove_entry(@temp_directory)
  end

  def test_rake_T_active_record
    GreinerGens::CLI.start(["rakefile"])
    assert File.exist?("Rakefile")

    GreinerGens::CLI.start(["active_record"])
    assert File.exist?("lib/tasks/active_record.rb")

    stdout, stderr, status = Open3.capture3("rake", "-T")
    assert status.success?, stderr
    assert_includes stdout, "db:migrate"
    assert_includes stdout, "db:setup"
  end

  def test_active_record
    GreinerGens::CLI.start(["active_record"])
    content = File.read "lib/tasks/active_record.rb"

    assert_includes content, "task seed"
    assert_includes content, "task setup"
    assert_includes content, "task migrate"
  end

  def test_generate_migration
    GreinerGens::CLI.start(["active_record"])
    assert File.exist?("lib/tasks/active_record.rb")
    GreinerGens::CLI.start(["rakefile"])
    assert File.exist?("Rakefile")

    stdout, stderr, status = Open3.capture3("rake", "db:migration[users]")
    assert status.success?, stderr
    migration_files = Dir.glob("db/migrate/*.rb").to_a
    puts migration_files
    refute_empty migration_files
  end
end
