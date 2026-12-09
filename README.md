# Spinoff

A database toolkit for Ruby that [Spinel](https://github.com/matz/spinel), matz's
ahead-of-time Ruby compiler, can compile to a native executable. Its API is influenced
by [Sequel](https://sequel.jeremyevans.net): immutable, chainable datasets that build
SQL, over SQLite.

Spinoff is not a fork or port of Sequel and shares no code with it. Sequel builds its
SQL generator, query DSL, adapters and models with metaprogramming (string
`class_eval`, `method_missing`, runtime `extend`, `define_method`) that Spinel refuses
by design, so Spinoff keeps the shape of Sequel's dataset API and writes it in plain
Ruby. The same code runs on CRuby and as a native binary.

Status: early. The code lands through pull requests.

## License

MIT, as Sequel is. See [LICENSE](LICENSE).
