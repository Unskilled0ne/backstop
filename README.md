# backstop

**Regexes that can't be turned into a denial of service — proven both ways in CI.**

A pattern with nested or overlapping quantifiers (`^(a+)+$`) plus a crafted
input makes a backtracking engine explore exponentially many paths and hang on a
tiny string — "ReDoS". The fix is a linear-time engine (RE2). `backstop` shows
the blow-up **actually happening**, then shows RE2 matching the same pattern in
microseconds — on every push.

```
stdlib re  ^(a+)+$  on "aaaa…a!"  ─► does not finish in 3s   → ReDoS (the risk)
RE2        ^(a+)+$  on "aaaa…a!"  ─► ~0.000s, correct result  → LINEAR-TIME
RE2        ^(a+)+$  on 5000×"a"   ─► ~0.000s, correct result  → LINEAR-TIME
guarded re (timeout)              ─► TimedOut, not a hang      → MITIGATED
```

## How it works

[`backstop.py`](backstop.py):

- **`search_linear`** — matches with **RE2** (`google-re2`), which uses automata
  rather than backtracking, so match time is linear in the input regardless of
  the pattern. This is the real fix for untrusted patterns or untrusted input.
- **`search_guarded`** — stdlib `re` under a wall-clock timeout, raising
  `TimedOut` instead of hanging. A pragmatic mitigation when you are stuck with a
  backtracking engine and can't switch.
- **`search_unsafe`** — stdlib `re` with no guard, included only to demonstrate
  the blow-up in the tests.

## Run it

Requires Docker.

```bash
bash tests/run_redos.sh
```

Expected tail:

```
 backstop redos: 7 passed, 0 failed
```

## Layout

```
backstop.py            search_linear (RE2) + search_guarded (timeout) + search_unsafe (the demo)
tests/test_backstop.py the two-way proof (blow-up demonstrated, then linear; agreement on safe patterns)
tests/run_redos.sh     runs it in a pinned Python image
.github/workflows/     CI: the ReDoS proof + shellcheck
```

## Limits (what this does and does not prove)

- **RE2 trades features for safety.** It drops backreferences and lookaround —
  precisely the constructs that make catastrophic backtracking possible. If a
  pattern needs those, it is a candidate for ReDoS; rewrite it, or bound the
  input and use `search_guarded`.
- **The timeout guard is a seatbelt, not the fix.** `search_guarded` uses
  `SIGALRM`, so it only works on the main thread on Unix, and it still burns CPU
  until it fires. Prefer a linear-time engine; use the guard where you cannot.
- **Also bound the input.** Even linear matching over unbounded input is a
  resource question — cap the length of user-supplied strings you run regexes
  against.
- **`search_unsafe` is a teaching device.** It exists to make the blow-up
  visible in CI; do not point it at untrusted input or patterns.

## License

MIT — see [LICENSE](LICENSE).
