# frozen_string_literal: true

require "thor"

module GreinerGens
  module Tools
    class Rakefile < Thor::Group
      include Thor::Actions

      class_option :standard,
        type: :boolean,
        default: false,
        desc: "Include standard development tasks"

      class_option :minitest,
        type: :boolean,
        default: false,
        desc: "Include test tasks"

      def self.source_root
        File.expand_path("templates", __dir__)
      end

      def create_rakefile
        template "Rakefile.tt", "Rakefile"
      end
    end
  end
end
