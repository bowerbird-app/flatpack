# frozen_string_literal: true

require "test_helper"

class ProductionSolidCacheConfigTest < ActiveSupport::TestCase
  DUMMY_ROOT = Rails.root

  test "production uses Solid Cache on the SQLite cache database" do
    production_env = DUMMY_ROOT.join("config/environments/production.rb").read
    assert_match(/config\.cache_store = :solid_cache_store/, production_env)

    database_config = YAML.safe_load(
      ERB.new(DUMMY_ROOT.join("config/database.yml").read).result,
      aliases: true
    )
    cache_db = database_config.fetch("production").fetch("cache")
    assert_equal "sqlite3", cache_db.fetch("adapter")
    assert_equal "storage/production_cache.sqlite3", cache_db.fetch("database")
    assert_equal "db/cache_migrate", cache_db.fetch("migrations_paths")

    cache_config = YAML.safe_load(
      ERB.new(DUMMY_ROOT.join("config/cache.yml").read).result,
      aliases: true
    )
    assert_equal "cache", cache_config.fetch("production").fetch("database")

    schema = DUMMY_ROOT.join("db/cache_schema.rb").read
    assert_match(/solid_cache_entries/, schema)
  end
end
