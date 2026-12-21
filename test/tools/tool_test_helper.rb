# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "fileutils"
require "greiner_gens/cli"

class ToolTest < Minitest::Test
  def in_temporary_project
    Dir.mktmpdir("greiner-gens") do |directory|
      Dir.chdir(directory) do
        yield directory
      end
    end
  end
end
