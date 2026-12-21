# frozen_string_literal: true

DEFAULT_IMAGE = "app:latest"
DEFAULT_NAME = "app"

namespace :docker do

  def self.image
    ENV.fetch("IMAGE", DEFAULT_IMAGE)
  end

  def self.name
    ENV.fetch("NAME", DEFAULT_NAME)
  end

  def self.container
    ENV.fetch("CONTAINER", name)
  end

  desc "Build Docker image"
  task :build do
    args = ["build", "-t", image]

    args += ["-f", ENV["DOCKERFILE"]] if ENV["DOCKERFILE"]

    sh "docker", *args, ENV.fetch("CONTEXT", ".")
  end

  desc "Run Docker container"
  task :run do
    args = ["run", "--name", name]

    args += ["-d"] if ENV["DETACH"] == "1"
    args += ["--rm"] if ENV["RM"] == "1"

    Shellwords.split(ENV.fetch("PORTS", "")).each do |port|
      args += ["-p", port]
    end

    Shellwords.split(ENV.fetch("VOLUMES", "")).each do |volume|
      args += ["-v", volume]
    end

    Shellwords.split(ENV.fetch("ENV_VARS", "")).each do |env_var|
      args += ["-e", env_var]
    end

    sh "docker", *args, image
  end

  desc "Start Docker container"
  task :start do
    sh "docker", "start", container
  end

  desc "Stop Docker container"
  task :stop do
    sh "docker", "stop", container
  end

  desc "Remove Docker container"
  task :rm do
    sh "docker", "rm", "-f", container
  end

  desc "List Docker containers"
  task :ps do
    args = ["ps"]
    args << "-a" if ENV["ALL"] == "1"

    sh "docker", *args
  end

  desc "List Docker images"
  task :images do
    sh "docker", "images"
  end

  desc "Show Docker container logs"
  task :logs do
    args = ["logs"]
    args << "-f" if ENV["FOLLOW"] == "1"

    sh "docker", *args, container
  end

  desc "Execute command in container (CMD=/bin/sh)"
  task :exec do
    command = Shellwords.split(ENV.fetch("CMD", "/bin/sh"))

    sh "docker", "exec", "-it", container, *command
  end

  desc "Open shell in container"
  task shell: :exec

  desc "Remove Docker image"
  task :rmi do
    sh "docker", "rmi", image
  end

  desc "Show Docker system information"
  task :info do
    sh "docker", "info"
  end

  desc "Show Docker disk usage"
  task :prune do
    sh "docker", "system", "prune"
  end
end