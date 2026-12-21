# frozen_string_literal: true

namespace :container do
  desc "Build container image"
  task :build do
    sh "container", "build", "-t", ENV.fetch("IMAGE", "app:latest"), "."
  end

  desc "Run container"
  task :run do
    sh "container", "run", "--name", ENV.fetch("NAME", "app"), ENV.fetch("IMAGE", "app:latest")
  end

  desc "Start container"
  task :start do
    sh "container", "start", ENV.fetch("NAME", "app")
  end

  desc "Stop container"
  task :stop do
    sh "container", "stop", ENV.fetch("NAME", "app")
  end

  desc "Remove container"
  task :rm do
    sh "container", "delete", ENV.fetch("NAME", "app")
  end

  desc "List containers"
  task :ps do
    sh "container", "list", "--all"
  end

  desc "List images"
  task :images do
    sh "container", "image", "list"
  end

  desc "Show container logs"
  task :logs do
    sh "container", "logs", ENV.fetch("NAME", "app")
  end
end
