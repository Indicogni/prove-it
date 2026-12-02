---
id: 20-04-ex1
tier: warm-up
minutes: 5
lesson: 20-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Errors never exceed requests

A dashboard shows the share of requests that ended in a server error: errors divided by requests. A share above one would mean a bug somewhere. Here is one place it cannot come from: the pure core of `logstat`. You prove, for every log, that the core never counts more server errors than requests.

1. Read `summarize` and the worked theorem `requests_eq_length`: induction on the log, then each case unfolds the definitions it meets.
2. In GAP `g1`, prove `errors_le_requests` the same way. In the step, the error count of the new entry is an `if`: one case for a status code of at least 500, one for the rest.
3. Ask, before you start: which fact about the rest of the log does the step need, and where does it come from?

File: `chapters/20-programs-that-do-things/exercises/04-ex1-errors-never-exceed-requests/LogCounts.lean`

Done when: `./prove check 20-04-ex1` prints "goal met: pass".
