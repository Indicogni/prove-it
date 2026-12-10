---
id: 41-00-ex2
tier: core
minutes: 12
lesson: 41-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hour buckets

The log service from lesson 41-00 now reports per hour. `HourBuckets.lean` supplies the relation `sameHour`, its setoid `hourSetoid`, the type of buckets `Hour`, and `bucket t`, the bucket of the timestamp `t`. You write the function, prove what it does, and state one theorem yourself.

> `hourOf b` is the hour the bucket `b` stands for: `t / 3600` for any timestamp `t` in it.

1. Write the body of `hourOf` as a function on buckets: a function on timestamps, lifted with its obligation. Use `Quotient.lift`, the timestamp arithmetic and the names the file supplies, not `bucket`: the theorems below are stated with `bucket`, so the grader counts it as part of their statements and refuses a definition that uses it.
2. Prove `hourOf_mk` and `hourOf_7199`: what `hourOf` gives on the bucket of a timestamp, and on one bucket in particular. If one will not go through, your definition may say something other than the description: change the definition, not the theorem.
3. In the `helpers` region at the end of the file, state and prove a theorem named `minute_not_respected`: "minute within the hour", `t / 60 % 60`, is not a function of the hour bucket. Write it as the negation of the obligation `Quotient.lift` would need, with no hypotheses. Write the relation out, as `a / 3600 = b / 3600` or `sameHour a b`: the lesson printed the obligation with `≈`, and `≈` needs an instance this file does not declare, since `hourSetoid` is a plain definition. A hidden check reads your statement and accepts it only if it says that.

File: `chapters/41-under-the-hood/exercises/00-ex2-hour-buckets/HourBuckets.lean`

Done when: `./prove check 41-00-ex2` prints "goal met: pass".
