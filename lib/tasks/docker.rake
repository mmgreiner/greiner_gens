require "open3"

IMAGE = ENV.fetch("IMAGE", "#{Rails.application.class.module_parent_name.downcase}:latest")

namespace :docker do
  desc "Build the app's Docker image (IMAGE=#{IMAGE})"
  task :build do
    abort "docker not found" unless system("docker", "version", out: File::NULL, err: File::NULL)
    system("docker", "build", "-t", IMAGE, Rails.root.to_s) || abort("docker build failed")
  end

end

namespace :trivy do
  severity_default = "CRITICAL"

  desc "Scan the Docker image with Trivy (IMAGE=#{IMAGE},SEVERITY=#{severity_default})"
  task :scan do
    severity = ENV.fetch("SEVERITY", severity_default)
    abort "trivy not found " unless system("which trivy", out: File::NULL, err: File::NULL)
    cmd = ["trivy", "image", "--exit-code", "1", "--severity", severity, IMAGE]
    system(*cmd) || abort("Trivy found issues or failed")
  end

  desc "docker build and then trivy to scan for vulnerabilities"
  task build_scan: ["docker:build", :scan]
end

namespace :container do
end
