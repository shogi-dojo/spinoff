# Changelog

Spinoff follows [Semantic Versioning](https://semver.org).

## [Unreleased]

## [0.1.0]

- Datasets: `where` (Hash with equality, `IN` and `IS NULL`; SQL fragment with binds),
  `exclude`, `select`, `order` with `Spinoff.desc`, `limit`, `offset`, `first`, `all`,
  `each`, `count`, `get`, `empty?`, `insert`, `update`, `delete`, `sql`.
- `Database#transaction`, `#run`, prepared statements cached per SQL text.
- `Spinoff::SQLite`: libsqlite3 through Spinel's FFI natively, the sqlite3 gem on CRuby.
- Verified with Spinel `300660eb1` and master `b0c011c47`.
