# frozen_string_literal: true

require "thor"

module GreinerGens
  module Tools
    class Docker < Thor::Group
      include Thor::Actions

      def self.source_root
        File.expand_path("templates", __dir__)
      end

      def create_support_tasks
        source = File.expand_path("../support/templates/support.rb", __dir__)
        template source, "lib/tasks/support.rb"
      end

      def create_container_tasks
        template "docker.rb", "lib/tasks/docker.rb"
      end
    end
  end
end
