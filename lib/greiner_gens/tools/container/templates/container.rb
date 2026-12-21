# frozen_string_literal: true

include Support

namespace :container do
  desc "Build container image"
  task :build do
    sh "container", "build", "-t", impage, "."
  end

  desc "Run container"
  task :run do
    sh "container", "run", "--name", name, image
  end

  desc "Start container"
  task :start do
    sh "container", "start", name
  end

  desc "Stop container"
  task :stop do
    sh "container", "stop", name
  end

  desc "Remove container"
  task :rm do
    sh "container", "delete", name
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
    sh "container", "logs", name
  end
end
