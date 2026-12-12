# Developing Spinoff

## How it stays compilable

- No `method_missing`, string `eval`, `define_method`, runtime `extend` or computed
  `send`; requires are literal.
- Values are always bound through `?` placeholders. `sql` writes them in only for reading.
- Statements are prepared once per SQL text and reused.
- Rows are Hashes of Integer, Float, String or nil.
- `Spinoff::SQLite` defaults to the FFI adapter on Spinel. It avoids retaining Ruby C API
  handles per row. With `-D SPINOFF_BUNDLED_SQLITE`, it uses the compiler's bundled sqlite3
  package and the same adapter as CRuby. The flag selects the adapter at build time.

## Verify

```bash
bundle exec rake test                               # CRuby
SPINEL_ROOT=/path/to/spinel bin/probe
SPINEL_ROOT=/path/to/spinel bin/probe --bundled-sqlite
```

The probes compare each native adapter with CRuby. For the bundled adapter, use a compiler
checkout with its sqlite3 C extension built. Both adapters were checked against
[Road's Spinel pin](https://github.com/shogi-dojo/spinel/commit/2cee0d0120746651d799d2841bee69864037b041).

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
