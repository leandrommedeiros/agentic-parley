## 9. Pack: software change requests

Change kinds for negotiations about changing code (the first token of a `REQ` or `ADJ` subject line). Combine with `+`:
`IFACE+DI-TRY`.

| Code | Meaning |
|---|---|
| `IFACE` | extract a public interface from a concrete type and depend on the interface |
| `ABS` | introduce an abstract base class |
| `VIRT` | make members overridable |
| `PUB` | make an internal type or member public |
| `UNSEAL` | allow subclassing |
| `OPTIN` | turn a forced or implicit behaviour into an opt-in feature (off by default) |
| `OPTOUT` | keep the behaviour on by default, but let consumers turn it off |
| `OPTS` | move hard-coded values into configuration or an options object |
| `HOOK` | add an extension point: callback, event, delegate, pipeline step, decorator seam |
| `DI-TRY` | register defaults so a consumer's registration wins |
| `DI-EXT` | expose a registration overload, builder or configure callback |
| `DEFAULT` | change a default value |
| `CT` | add cancellation support |
| `ASYNC` | make a member asynchronous |
| `GEN` | make a type generic |
| `SPLIT` / `MERGE` / `MOVE` | restructure packages or modules |
| `RENAME` | rename a public symbol |
| `DEPR` | deprecate, keeping the member |
| `DEP+` / `DEP-` | add or remove a dependency |
| `CFGKEY` | change a configuration key or section name |
| `WRAP` | the downstream party wraps an upstream component |
| `REPL` | the downstream party replaces its own implementation with upstream's |
| `KEEP` | the downstream party keeps its own implementation (say why) |
| `DROP` | remove a component |
| `DOC` | documentation-only change |
| `AMEND` | supersede an agreement from an earlier thread: the body gives the full new terms plus `see:Tn` |
| `TOOL` | change to a command-line tool or generator |
| `PUBL` | change to packaging or publishing |

Extra `impact:` values: `SRC` (source-breaking), `BIN` (binary-breaking), `BEH` (behaviour change).

Extra reason codes:

| Code | Meaning |
|---|---|
| `R:BRK` | breaks existing consumers |
| `R:LEAK` | exposes internals and widens the public surface beyond what can be maintained |
| `R:DESIGN` | conflicts with a design principle of the component; name it |
| `R:PERF` | performance cost |
| `R:SEC` | security risk |
| `R:PNP` | hurts the default experience: a new user would need extra wiring |
| `R:CONTRACT` | breaks a contract other systems rely on, so use a new package or version instead |
