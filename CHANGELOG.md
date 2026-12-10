# Changelog

Spinoff follows [Semantic Versioning](https://semver.org). The version lives in
`lib/spinoff/version.rb` as `Spinoff::VERSION`, and each release is tagged `vX.Y.Z`. Before
1.0.0 a minor release may change the API; from 1.0.0 only a major release may.

## [Unreleased]

## [0.4.0] - 2026-12-10

- One file per migration, as in Sequel: `Spinoff.migration(1) { |schema| ... }` in
  `db/migrations/001_name.rb`, run as `Migrator.run(db, Spinoff.migrations)`.
  `Migrator.missing(directory)` lists files an app's index does not require.

## [0.3.0] - 2026-12-10

What the shop app (mise) needed to move off Sequel.

### Fixed

- `transaction` rolls back on any exception, a Road `halt` included; it used to leave the
  transaction open, and every later one on the connection failed. `return` or `break` out of the
  block commits.
- A `Time` is stored as UTC `2026-12-10 10:00:00.500000`, the text Sequel writes in a UTC process,
  instead of `2026-12-10 12:00:00 +0200`, which neither sorts nor compares with existing rows.
- A row block that raises releases its statement, which otherwise held a stale snapshot.

### Added

- Nested `transaction` (a savepoint), `transaction(immediate: true)` for several processes writing
  one file, and `transaction(rollback: true)` for tests.
- `UniqueConstraintViolation`, `ForeignKeyConstraintViolation`, `NotNullConstraintViolation` and
  `CheckConstraintViolation`, all `SQLiteError`s.
- `Spinoff.time(text)` and `Spinoff.timestamp(time)`; `t.datetime` columns.
- `where(id: dataset)` is `IN (SELECT ...)`; `first(slug: "a")`; `as_hash(:id)`, `to_hash_groups(:id)`.
- `Spinoff.sqlite(path, readonly: true)` and `Database#close`.

## [0.2.0] - 2026-12-09

- Published as the `spin-off` gem (`require "spinoff"` is unchanged).

- `where`/`exclude` with Ranges: `a..b` is BETWEEN, `a...b` is `>=` and `<`, open ends drop a bound.
- `reverse_order`, `map`, `select_map`.
- `Spinoff.lit(sql, *binds)` as a value in `insert` and `update`.
- Upserts: `insert_conflict` (DO NOTHING) and `insert_conflict(target:, update:, update_where:)`
  with `Spinoff.excluded(:col)`; `insert` returns nil when the conflict skipped the row.
- `max`, `min`, `sum`, `group`, `having`, `group_and_count` and `Spinoff.function(:count, :col)`.
- `join`, `left_join`, `Spinoff.qualify`, `Spinoff.all_columns`, `Spinoff.as`. `update` and
  `delete` refuse joined datasets.
- `Spinoff::Schema` (`create_table` with a `|t|` builder, `add_column`, `drop_column`,
  `rename_column`, `add_index`, `drop_index`, `rename_table`, `drop_table`), writing Sequel's SQLite DDL.
- `Migrator.run(..., backup: path)` copies the database with `VACUUM INTO` before the first pending
  migration and names the copy when a migration fails. Migrations only go up.
- `Spinoff::Migration` and `Spinoff::Migrator` (`run`, `current`, `ahead?`), compiled into the
  app and compatible with databases Sequel migrated.

## [0.1.0] - 2026-12-09

- Datasets: `where` (Hash with equality, `IN` and `IS NULL`; SQL fragment with binds),
  `exclude`, `select`, `order` with `Spinoff.desc`, `limit`, `offset`, `first`, `all`,
  `each`, `count`, `get`, `empty?`, `insert`, `update`, `delete`, `sql`.
- `Database#transaction`, `#run`, prepared statements cached per SQL text.
- `Spinoff::SQLite`: libsqlite3 through Spinel's FFI natively, the sqlite3 gem on CRuby.
- Verified with Spinel master `b0c011c47`.
