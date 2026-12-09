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

```ruby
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
| `where { price > 100 }` (virtual rows) | `where("price > ?", 100)` |
| Rows keyed by Symbol | Rows keyed by String (`row["name"]`) |
| `Sequel::Model` and plugins | Not provided; plain classes over datasets |
| Many adapters | SQLite |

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

Verified with Spinel `300660eb1` and master `b0c011c47`. On `300660eb1`, a `when X`
miscompiles when another namespace also defines a constant `X`, so Spinoff's column
constants are prefixed (`Spinoff::COLUMN_INTEGER`). That is fixed on Spinel master.

Spinoff grew out of [Ruby on Road](https://github.com/shogi-dojo/ruby-on-road), whose
`docs/sequel-on-spinel.md` records why porting Sequel itself is not practical.

## License

MIT, as Sequel is. See [LICENSE](LICENSE).
