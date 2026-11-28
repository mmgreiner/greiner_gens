require_relative "image_config"

def container_web_default
  ImageConfig::IMAGE.gsub(":latest", "-web")
end

namespace :container do
  desc "Build the Apple Container image (DOCKERFILE=Dockerfile IMAGE=#{ImageConfig::IMAGE} NO_CACHE=1 PULL=0)"
  task :build do
    dockerfile = ENV.fetch("DOCKERFILE", "Dockerfile")

    cmd = %w[container build]
    cmd << "--pull" unless ENV["PULL"] == "0"   # always fetch the newest base image
    cmd << "--no-cache" if ENV["NO_CACHE"]
    cmd += ["-f", dockerfile, "-t", image, "."]

    puts cmd.join(" ")
    system(*cmd) or abort "container build failed (exit code #{$?.exitstatus})"
  end

  port_default = 8000

  desc "run (PORT=#{port_default}, CONTAINER=#{container_web_default})"
  task :up do
    port = ENV.fetch("PORT", port_default)
    container = ENV.fetch("CONTAINER", container_web_default)
    cmd = %w[container run --detach --env-file .env] # --env HTTP_PORT=8000 --publish 8000:8080 --name]
    cmd << "--env"
    cmd << "HTTP_PORT=#{port}"
    cmd << "--publish"
    cmd << "8000:#{port}"
    cmd << "--name"
    cmd << container
    cmd << image
    puts cmd.join(" ")
    system(*cmd) or abort "failed run #{$?.exitstatus}"
  end

  desc "check with a curl"
  task :curl do
    cmd = %w[curl -i]
    cmd << "http://127.0.0.1:#{port}"
    puts cmd.join(" ")
    system(*cmd) or abort "curl failed #{$?.exitstatus}"
  end

  task :ps do
    cmd = %w[container list]
    puts cmd.join " "
    system(*cmd)
  end

  # container run \
  #   --detach \
  #   --name ki-tools-web \
  #   --publish 8000:80 \
  #   --env-file .env \
  #   ki_tools:latest

  desc "Shut down (CONTAINER=#{container_web_default})"
  task :down do
    container = ENV.fetch("CONTAINER", container_web_default)
    cmd = %w[container stop]
    cmd << container
    puts cmd.join(" ")
    system(*cmd) or abort "down failed #{$?.exitstatus}"
  end

  desc "shut down and delete (CONTAINER=#{container_web_default})"
  task delete: :down do
    container = ENV.fetch("CONTAINER", container_web_default)
    cmd = %w[container delete]
    cmd << container
    puts cmd.join(" ")
    system(*cmd) or abort "delete failed #{$?.exitstatus}"
  end

  desc "shell"
  task :shell do
    cmd = %w[container exec --interactive --tty ki-tools-web /bin/bash]
    puts cmd.join(" ")
    system(*cmd) or abort "container shell failed (exit code #{$?.exitstatus})"
  end
end
