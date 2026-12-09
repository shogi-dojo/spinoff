# Migrations

A native binary has no migration directory to read, so migrations are objects in a
literal list, and the binary migrates its own database before it serves:

```ruby
MIGRATIONS = [
  Spinoff::Migration.new(1) do |schema|
    schema.create_table(:users) do |t|
      t.primary_key :id
      t.string :name, null: false
      t.index :name
    end
  end,
  Spinoff::Migration.new(2) { |schema| schema.add_column(:users, :avatar, :string) },
].freeze

Spinoff::Migrator.run(DB, MIGRATIONS)       # => 2; each migration in its own transaction
Spinoff::Migrator.ahead?(DB, MIGRATIONS)    # a newer release already migrated this database
```

Migrations only go up. The way back is a backup: give `run` a path and, when at least one
migration is pending, it first writes a consistent copy of the database there (`VACUUM INTO`;
the path must not exist yet). If a migration fails, the `MigrationError` names that copy:

```ruby
Spinoff::Migrator.run(DB, MIGRATIONS, backup: "#{path}.pre-#{Time.now.to_i}")
```

To roll a release back, stop the app, restore the copy and start the previous binary. To roll
back without restoring, change the schema expand/contract: add columns and tables in one
release, start using them in the next, and drop the old ones only once no running release reads
them, so the previous binary still runs on the new schema.

The version is Sequel's `schema_info.version`, and `create_table` writes the SQL Sequel
writes for SQLite. A database Sequel migrated therefore carries on: give each Spinoff
migration its Sequel file's number, and only the newer ones run. Checked against ballet's
nine Sequel migrations: same columns, indexes and foreign keys. Migrations only go up.
