require "open3"

require_relative "image_config"

namespace :docker do
  desc "Build the app's Docker image (IMAGE=#{ImageConfig::IMAGE})"
  task :build do
    abort "docker not found" unless system("docker", "version", out: File::NULL, err: File::NULL)
    system("docker", "build", "-t", ImageConfig::IMAGE, Rails.root.to_s) || abort("docker build failed")
  end

end

namespace :trivy do
  severity_default = "CRITICAL"

  desc "Scan the Docker image with Trivy (IMAGE=#{ImageConfig::IMAGE},SEVERITY=#{severity_default})"
  task :scan do
    severity = ENV.fetch("SEVERITY", severity_default)
    abort "trivy not found " unless system("which trivy", out: File::NULL, err: File::NULL)
    cmd = ["trivy", "image", "--exit-code", "1", "--severity", severity, ImageConfig::Image]
    puts cmd.join " "
    system(*cmd) || abort("Trivy found issues or failed")
  end

  desc "docker build and then trivy to scan for vulnerabilities"
  task build_scan: ["docker:build", :scan]
end