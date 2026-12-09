require "minitest/autorun"
require_relative "../lib/spinoff"

class MigrationTest < Minitest::Test
  MIGRATIONS = [
    Spinoff::Migration.new(1) do |schema|
      schema.create_table(:users) do |t|
        t.primary_key :id
        t.string :name, null: false
      end
    end,
    Spinoff::Migration.new(3) { |schema| schema.add_column(:users, :score, :integer, null: false, default: 0) },
    Spinoff::Migration.new(2) { |schema| schema[:users].insert(name: "seed") }
  ].freeze

  def setup
    @db = Spinoff.sqlite(":memory:")
  end

  def test_runs_in_version_order_and_records_the_version
    assert_equal 0, Spinoff::Migrator.current(@db)
    assert_equal 3, Spinoff::Migrator.run(@db, MIGRATIONS)
    assert_equal 3, Spinoff::Migrator.current(@db)
    assert_equal [{"name" => "seed", "score" => 0}], @db[:users].select(:name, :score).all
    assert_equal 3, Spinoff::Migrator.run(@db, MIGRATIONS) # nothing left to run
    assert_equal 1, @db[:users].count
    assert_equal 1, @db[:schema_info].count
  end

  def test_target_stops_early
    assert_equal 2, Spinoff::Migrator.run(@db, MIGRATIONS, target: 2)
    assert_equal 3, Spinoff::Migrator.run(@db, MIGRATIONS)
    assert_raises(Spinoff::MigrationError) { Spinoff::Migrator.run(@db, MIGRATIONS, target: 1) }
  end

  def test_failed_migration_rolls_back_and_keeps_the_version
    broken = MIGRATIONS + [Spinoff::Migration.new(4) do |schema|
      schema.add_column(:users, :temp, :string)
      schema.run("NOT SQL")
    end]
    assert_raises(Spinoff::SQLiteError) { Spinoff::Migrator.run(@db, broken) }
    assert_equal 3, Spinoff::Migrator.current(@db)
    refute_includes @db[:users].first.keys, "temp"
  end

  # A database that Sequel migrated: schema_info exists with Sequel's DDL and version.
  def test_continues_a_sequel_migrated_database
    @db.run("CREATE TABLE `schema_info` (`version` integer DEFAULT (0) NOT NULL)")
    @db.run("INSERT INTO schema_info (version) VALUES (2)")
    @db.run("CREATE TABLE `users` (`id` integer NOT NULL PRIMARY KEY AUTOINCREMENT, `name` varchar(255) NOT NULL)")
    assert_equal 3, Spinoff::Migrator.run(@db, MIGRATIONS)
    assert_equal 0, @db[:users].count # 1 and 2 were Sequel's, so the seed did not run again
    @db[:users].insert(name: "new")
    assert_equal 0, @db[:users].get(:score) # 3 added the column
  end

  def test_refuses_a_database_ahead_of_the_app
    Spinoff::Migrator.run(@db, MIGRATIONS)
    older = MIGRATIONS.first(1)
    assert Spinoff::Migrator.ahead?(@db, older)
    refute Spinoff::Migrator.ahead?(@db, MIGRATIONS)
    error = assert_raises(Spinoff::MigrationError) { Spinoff::Migrator.run(@db, older) }
    assert_equal "database is at migration 3, this app has up to 1", error.message
  end

  def test_rejects_duplicate_versions
    assert_raises(Spinoff::MigrationError) do
      Spinoff::Migrator.run(@db, [Spinoff::Migration.new(1) { |_| nil }, Spinoff::Migration.new(1) { |_| nil }])
    end
  end
end
