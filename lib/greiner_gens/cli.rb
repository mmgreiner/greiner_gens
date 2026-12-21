# frozen_string_literal: true

require "thor"

require_relative "tools/docker/docker"
require_relative "tools/container/container"

module GreinerGens
  class CLI < Thor
    desc "docker", "Generate Docker Rake tasks"
    def docker
      Tools::Docker.start([])
    end

    desc "container", "Generate Apple Container Rake tasks"
    def container
      Tools::Container.start([])
    end
  end
end
