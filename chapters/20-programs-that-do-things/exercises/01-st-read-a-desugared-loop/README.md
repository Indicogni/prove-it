---
id: 20-01-st
tier: read-state
minutes: 8
lesson: 20-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read a desugared loop

A **status code** is the number, from 100 to 599, that a web service sends back with each response; its first digit gives its class: 2xx means success, 3xx a redirection, 4xx a client error (the request was wrong, as with 404 for a page that does not exist) and 5xx a server error. `firstClientError codes` returns the first code from 400 to 499 in a log, with an early `return` inside the loop. The file prints what Lean made of it.

1. Open `chapters/20-programs-that-do-things/exercises/01-st-read-a-desugared-loop/ClientErrors.lean` in the editor, put the cursor at the end of the line `#print firstClientError`, and read the Infoview. Lesson 20-01 read the same shape for `firstOver`.
2. In `ANSWERS.toml` beside it, answer three questions. Under `constructor`: for a code from 400 to 499, which constructor of `ForInStep` does the loop body return? Write its short name, without `ForInStep.`. Under `start_state`: the starting state that `forIn` receives, as printed. Under `result`: what `firstClientError #[200, 404, 503, 429]` returns, as `#eval` would print it.
3. Write `lastClientError`: the **last** client error in the log, or `none`. The loop must see every code, so it cannot stop early. Keep the last client error seen so far in a `let mut`, which starts as `none`, and return it after the loop.
4. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks run `lastClientError` on six logs, including one with no client error and the codes 399, 400, 499 and 500 at the edges of the range.

Done when: `./prove check 20-01-st` prints "goal met: pass".
