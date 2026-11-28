require "open3"

require_relative "image_config"

namespace :docker do
  desc "Build the app's Docker image (IMAGE=#{ImageConfig.tag})"
  task :build do
    abort "docker not found" unless system("docker", "version", out: File::NULL, err: File::NULL)

    context = ENV.fetch("BUILD_CONTEXT", Rails.root.to_s)

    cmd = %w[docker build -t]
    cmd << ImageConfig.tag
    cmd << context
    puts cmd.join(" ")
    system(*cmd) || abort("docker build failed #{$?.exitstatus}")
  end

  port = ENV.fetch("PORT", "3000:80")
  desc "run (IMAGE=#{ImageConfig.tag}, PORT=#{port})"
  task :run do
    cmd = %w[docker --rm -p]
    cmd << port
    key = File.read("config/master.key")
    cmd << "RAILS_MASTER_KEY=#{key}"
    cmd << "--name"
    cmd << ImageConfig.container
    cmd << ImageConfig.name
    puts cmd.join(" ")
    system(*cmd) || abort("failed with #{$?.exitstatus}")
  end
end

namespace :trivy do
  severity_default = "CRITICAL"

  desc "Scan the Docker image with Trivy (IMAGE=#{ImageConfig.tag},SEVERITY=#{severity_default})"
  task :scan do
    severity = ENV.fetch("SEVERITY", severity_default)
    abort "trivy not found " unless system("which trivy", out: File::NULL, err: File::NULL)
    cmd = ["trivy", "image", "--exit-code", "1", "--severity", severity, ImageConfig.tag]
    puts cmd.join " "
    system(*cmd) || abort("Trivy found issues or failed with #{$?.exitstatus}")
  end

  desc "docker build and then trivy to scan for vulnerabilities"
  task build_scan: ["docker:build", :scan]
end
