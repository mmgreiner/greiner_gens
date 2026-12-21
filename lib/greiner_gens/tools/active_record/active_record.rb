# frozen_string_literal: true

require "thor"

module GreinerGens
  module Tools
    class ActiveRecord < Thor::Group
      include Thor::Actions

      def self.source_root
        File.expand_path("templates", __dir__)
      end

      def create_config_files
        template "database.rb", "config/database.rb"
        template "database.yml", "config/database.yml"
      end

      def create_database_tasks
        template "active_record.rb", "lib/tasks/active_record.rb"
      end
    end
  end
end
