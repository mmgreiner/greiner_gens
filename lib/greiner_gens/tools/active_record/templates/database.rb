require "active_record"
require "yaml"

ActiveRecord::Base.configurations = YAML.load_file(
  File.expand_path("database.yml", __dir__),
  aliases: true
)

environment = ENV.fetch("RACK_ENV", "development")

ActiveRecord::Base.establish_connection(environment.to_sym)
