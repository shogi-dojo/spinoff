# Changelog

Spinoff follows [Semantic Versioning](https://semver.org). The version lives in
`lib/spinoff/version.rb` as `Spinoff::VERSION`, and each release is tagged `vX.Y.Z`. Before
1.0.0 a minor release may change the API; from 1.0.0 only a major release may.

## [Unreleased]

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
