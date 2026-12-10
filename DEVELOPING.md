# Developing Spinoff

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

Verified with shogi-dojo/spinel `514effe1f`, the revision Road pins.

Spinoff grew out of [Ruby on Road](https://github.com/shogi-dojo/ruby-on-road), whose
`docs/sequel-on-spinel.md` records why porting Sequel itself is not practical.

CI runs the tests and the CRuby side of the probe on Ruby 3.3 and 3.4; run `bin/probe`
locally for the native side.

## Versioning

Spinoff follows [Semantic Versioning](https://semver.org). `Spinoff::VERSION` is the
current version and [CHANGELOG.md](CHANGELOG.md) records each release. To release, move
the Unreleased entries under a new dated `## [X.Y.Z] - YYYY-MM-DD` heading, set
`Spinoff::VERSION` to match (`rake test` fails when they disagree), and tag the merged
commit `vX.Y.Z`. Apps pin a tag, never a branch.
