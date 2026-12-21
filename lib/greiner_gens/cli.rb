# frozen_string_literal: true

require "thor"

require_relative "tools/docker/docker"
require_relative "tools/container/container"
require_relative "tools/rakefile/rakefile"
require_relative "tools/active_record/active_record"
require_relative "version"

module GreinerGens
  class CLI < Thor
    package_name "greiner_gens"
    def self.exit_on_failure?
      true
    end

    long_desc <<~DESC
      Generates various rake tasks.

      Available commands:

        docker     Generate Docker Rake tasks
        container  Generate Apple Container Rake tasks
        rakefile   Generate a standalone Rakefile
        active_record Generate active record tasks if rails is not used

      Creates rake files in lib/tasks. Docker and Container provide common tasks 
      including build, run, stop, logs and cleanup.

      Either also generate a rakefile, or in your Rakefile, be sure to include lib/tasks with: 
        Dir.glob("lib/tasks/**/*.rb").sort.each do |task_file|
          import task_file
        end 
    DESC

    desc "version", "Show version"
    def version
      puts GreinerGens::VERSION
    end

    desc "docker", "Generate Docker Rake tasks"
    def docker
      Tools::Docker.start([])
    end

    desc "container", "Generate Apple Container Rake tasks"
    def container
      Tools::Container.start([])
    end

    desc "rakefile", "Generate a standalone Rakefile. Options: --standard, --minitest"
    def rakefile(*args)
      Tools::Rakefile.start(args)
    end

    desc "active_record", "Generate active_record tasks"
    def active_record(*args)
      Tools::ActiveRecord.start(args)
    end
  end
end
