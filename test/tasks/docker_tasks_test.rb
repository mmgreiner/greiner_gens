# test/tasks/docker_tasks_test.rb
require "test_helper"
require "rake"

class DockerTasksTest < Minitest::Test
  TASKS_DIR = File.expand_path("../../lib/tasks", __dir__)   # adjust to where your .rake files live

  def setup
    @tmpdir = Dir.mktmpdir
    File.write(File.join(@tmpdir, "Dockerfile"), <<~DOCKERFILE)
      FROM busybox
      CMD ["true"]
    DOCKERFILE
    @original_dir = Dir.pwd
    Dir.chdir(@tmpdir)
    ENV["IMAGE"] = "demo"
    ENV["BUILD_CONTEXT"] = @tmpdir
    Rake.application = Rake::Application.new
    Rake::FileUtilsExt.verbose_flag = true
    Rake::FileUtilsExt.nowrite_flag = true
    Dir[File.join(TASKS_DIR, "**/*.rake")].sort.each { |f| load f }
  end

  def teardown
    Dir.chdir(@original_dir)
    FileUtils.remove_entry(@tmpdir)
    ENV.delete("IMAGE_NAME")
    ENV.delete("BUILD_CONTEXT")
    Rake::FileUtilsExt.nowrite_flag = false
  end

  def test_docker_build_command
    puts "pwd = #{Dir.pwd}"
    puts "tmpdir = #{@tmpdir}"
    puts Dir.children(Dir.pwd).inspect
    Rake::FileUtilsExt.verbose_flag = true
    out, _err = capture_io { Rake::Task["docker:build"].invoke }
    assert_match(/docker build -t demo:latest/, out)
  end

  def test_docker_scan_command
    Rake::FileUtilsExt.verbose_flag = true
    out, _err = capture_io { Rake::Task["trivy:scan"].invoke }
    assert_match(/trivy/, out)
  end

  def test_container_build_command
    Rake::FileUtilsExt.verbose_flag = true
    out, _err = capture_io { Rake::Task["container:build"].invoke }
    assert_match(/container/, out)
  end
end
