# frozen_string_literal: true

module Support
  unless const_defined?(:DEFAULTS, false)
    DEFAULTS = {
      label: "latest",
      name: "app"
    }.freeze
  end

  def label
    ENV.fetch("LABEL", DEFAULTS[:label])
  end

  def name
    ENV.fetch("NAME", DEFAULTS[:app])
  end

  def image
    "#{name}:#{label}"
  end

  def ports
    ENV.fetch("PORTS", "").split
  end

  def volumes
    ENV.fetch("VOLUMES", "").split
  end

  def env_vars
    ENV.fetch("ENV_VARS", "").split
  end

  def container
    ENV.fetch("CONTAINER", name)
  end

  def show_environment_help
    puts <<~TEXT
      Environment variables:

        LABEL       Image name (default: )
        NAME        Container name (default: #{DEFAULTS[:name]})
        CONTEXT     Build context (default: #{DEFAULTS[:context]})
        PORTS       Port mappings (e.g. 3000:3000)
        ENV_VARS    Environment variables (e.g. RAILS_ENV=production)
    TEXT
  end
end