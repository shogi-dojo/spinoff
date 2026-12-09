# Spinoff

A database toolkit for Ruby that [Spinel](https://github.com/matz/spinel), matz's
ahead-of-time Ruby compiler, compiles to a native executable. Its API is influenced by
[Sequel](https://sequel.jeremyevans.net): immutable, chainable datasets that build SQL.
It speaks SQLite.

Spinoff is not a fork or port of Sequel and shares no code with it. Sequel builds its
SQL generator, query DSL, adapters and models with metaprogramming (string
`class_eval`, `method_missing`, runtime `extend`, `define_method`) that Spinel refuses
by design. Spinoff keeps the shape of Sequel's dataset API and writes it in plain Ruby,
so the same code runs on CRuby and as a native binary.

The gem is `spin-off` (the name `spinoff` belongs to an unrelated gem); the library is
`require "spinoff"`:

```ruby
# Gemfile: gem "spin-off"
require "spinoff"   # or require_relative "spinoff/lib/spinoff" in a Spinel build

DB = Spinoff.sqlite("app.sqlite3")
DB.run("CREATE TABLE items (id INTEGER PRIMARY KEY, name TEXT, price INTEGER, status TEXT)")
items = DB[:items]

id = items.insert(name: "Pen", price: 120, status: "active")
items.where(id: id).first          # {"id" => 1, "name" => "Pen", "price" => 120, "status" => "active"}

items.where(status: "active")
     .exclude(price: nil)
     .order(:name, Spinoff.desc(:price))
     .limit(10)
     .all

items.where(id: [1, 2, 3]).select(:id, :name).all   # IN
items.where("price > ? AND price < ?", 100, 500).count
items.where(id: 2).get(:name)
items.where(status: "gone").update(status: "archived")   # rows changed
items.where(id: 2).delete
items.where(name: "O'Neil").sql    # SELECT * FROM "items" WHERE ("name" = 'O''Neil')

DB.transaction do                  # COMMIT, or ROLLBACK when the block raises
  items.insert(name: "Pad")
end
```

## Coming from Sequel

| Sequel | Spinoff |
| --- | --- |
| `Sequel.sqlite("app.db")` | `Spinoff.sqlite("app.db")` |
| `DB[:items].where(id: 1)`, `exclude`, `select`, `order`, `limit`, `offset` | Same |
| `Sequel.desc(:price)` | `Spinoff.desc(:price)` |
| `first`, `all`, `each`, `count`, `get`, `empty?`, `insert`, `update`, `delete`, `sql` | Same |
| `where(day: from..to)`, `reverse_order`, `select_map`, `map` | Same |
| `where { price > 100 }` (virtual rows) | `where("price > ?", 100)` |
| `Sequel.lit`, `Sequel.function(:coalesce, …)` as a value | `Spinoff.lit("coalesce(\"category\", ?)", value)` |
| `insert_conflict(target:, update:, update_where:)` | Same; `Spinoff.excluded(:col)` for `Sequel[:excluded][:col]`, and `update_where:` takes `Spinoff.lit` |
| `join(:users, id: :user_id)`, `left_join` | Same |
| `max`, `min`, `sum`, `group`, `group_and_count`, `having { }` | Same, with `having("count(*) > ?", 1)` |
| `Sequel.function(:min, :at)` in a select | `Spinoff.function(:min, :at)` |
| `Sequel[:t][:c]`, `Sequel[:t].*`, `.as(:name)` | `Spinoff.qualify(:t, :c)`, `Spinoff.all_columns(:t)`, `Spinoff.as(col, :name)` |
| `Sequel.migration` files and `Sequel::Migrator` | `Spinoff::Migration.new(n) { \|schema\| … }` in a literal list and `Spinoff::Migrator.run(db, list)`; continues Sequel's `schema_info` |
| `create_table(:t) { String :name, null: false }` | `create_table(:t) { \|t\| t.string :name, null: false }` (same SQL as Sequel) |
| Rows keyed by Symbol | Rows keyed by String (`row["name"]`) |
| `Sequel::Model` and plugins | Not provided; plain classes over datasets |
| Many adapters | SQLite |

## Migrations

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

## How it stays compilable

- No `method_missing`, string `eval`, `define_method`, runtime `extend` or computed
  `send`; requires are literal.
- Values are always bound through `?` placeholders. `sql` writes them in only for reading.
- Statements are prepared once per SQL text and reused.
- Rows are Hashes of Integer, Float, String or nil.
- `Spinoff::SQLite` calls libsqlite3 through Spinel's FFI in native builds (no per-value
  handles for the GC to walk, and no Mutex, so it stays on Spinel's single-threaded
  runtime). On CRuby it wraps the sqlite3 gem.

## Verify

```bash
bundle exec rake test                               # CRuby
SPINEL_ROOT=/path/to/spinel bin/probe               # CRuby and native output must match
```

Verified with Spinel master `b0c011c47` (and `300660eb1`).

Spinoff grew out of [Ruby on Road](https://github.com/shogi-dojo/ruby-on-road), whose
`docs/sequel-on-spinel.md` records why porting Sequel itself is not practical.

## Versioning

Spinoff follows [Semantic Versioning](https://semver.org). `Spinoff::VERSION` is the
current version and [CHANGELOG.md](CHANGELOG.md) records each release. To release, move
the Unreleased entries under a new dated `## [X.Y.Z] - YYYY-MM-DD` heading, set
`Spinoff::VERSION` to match (`rake test` fails when they disagree), and tag the merged
commit `vX.Y.Z`. Apps pin a tag, never a branch.

## License

MIT, as Sequel is. See [LICENSE](LICENSE).
