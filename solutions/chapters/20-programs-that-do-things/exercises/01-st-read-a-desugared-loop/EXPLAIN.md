<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-01-st · model answer

**The answers.** In the `#print` of `firstClientError`, the body's `then` branch, which runs for a code from 400 to 499, is `pure (ForInStep.done (some (some c), ()))`: the constructor is `done`, and the loop stops there. The starting state is the second argument of `forIn`, `(none, ())`: no `return` has happened yet, paired with the unit value. On `#[200, 404, 503, 429]` the body yields at 200, stops at 404 with `some (some 404)` in the state, and the `match` after the loop returns `some 404`; 503 and 429 are never visited.

**The fix.** The last client error needs every code, so the loop has no early exit. Its state is `last`, the last client error seen so far, starting as `none`; each pass with a code from 400 to 499 names a new `last := some c`, and `return last` hands out the final state. Written with `return some c` inside the loop, as in `firstClientError`, it would give the first client error, which the hidden checks refuse.
