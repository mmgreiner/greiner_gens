require "active_record"
require "active_record/tasks/database_tasks"
require "yaml"
require "erb"

ROOT = File.join(__dir__, "..", "..")
APP_ENV = ENV.fetch("RAKE_ENV", "development")

# Read database configuration
database_config = YAML.safe_load(
  ERB.new(File.read(File.join(ROOT, "config/database.yml"))).result,
  aliases: true
)

database_tasks = ActiveRecord::Tasks::DatabaseTasks

database_tasks.env = APP_ENV
database_tasks.root = ROOT
database_tasks.db_dir = File.join(ROOT, "db")
database_tasks.migrations_paths = [
  File.join(ROOT, "db/migrate")
]
database_tasks.fixtures_path = File.join(ROOT, "test/fixtures")
database_tasks.database_configuration = database_config

# Seed loader
class SeedLoader
  def load_seed
    seed_file = File.join(ROOT, "db/seeds.rb")
    load seed_file if File.exist?(seed_file)
  end
end

database_tasks.seed_loader = SeedLoader.new

# Database tasks
namespace :db do
  # Environment task
  task :environment do
    ActiveRecord::Base.configurations = database_config
    ActiveRecord::Base.establish_connection(APP_ENV.to_sym)
  end

  desc "Create the database"
  task create: :environment do
    database_tasks.create_current(APP_ENV)
  end

  desc "Drop the database"
  task drop: :environment do
    database_tasks.drop_current(APP_ENV)
  end

  desc "Run database migrations"
  task migrate: :environment do
    database_tasks.migrate
  end

  desc "Show migration status"
  task status: :environment do
    database_tasks.migrate_status
  end

  desc "Generate an ActiveRecord migration[create_users]"
  task :migration, [:name] => :environment do |_t, args|
    name = args[:name]
    timestamp = Time.now.utc.strftime("%Y%m%d%H%M%S")
    filename = "#{timestamp}_#{name.underscore}.rb"
    path = File.join("db", "migrate", filename)

    FileUtils.mkdir_p("db/migrate")

    File.write(path, <<~RUBY)
      # frozen_string_literal: true

      class #{name.camelize} < ActiveRecord::Migration[8.1]
        def change
          create_table #{name} do |t|
            t.string :hallo
            t.timestamps
          end
        end
      end
    RUBY
    puts "Created #{path}"
  end

  desc "Load seed data"
  task seed: :environment do
    database_tasks.load_seed
  end

  desc "Create database, run migrations and load seeds"
  task setup: %i[create migrate seed]

  desc "Open a database console"
  task console: :environment do
    config = database_config.fetch(APP_ENV)
    database = File.expand_path(config.fetch("database"), ROOT)

    sh "sqlite3", database
  end
end
