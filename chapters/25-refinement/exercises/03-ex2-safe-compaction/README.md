---
id: 25-03-ex2
tier: core
minutes: 8
lesson: 25-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Safe compaction

A teammate will hand you compactions of the write log, and you want one statement that every safe compaction meets and every unsafe one fails. You write that statement, `spec`, prove it for the store's own `LogStore.compact`, and the check tries it on wrong compactions a teammate might write.

1. In GAP `s1`, write `spec compact`. The statement must be about one store and one key at a time, so the check can try it on sample inputs: start it with `∀ p : LogStore × String,` and use `p.1` for the store and `p.2` for the key. A comparison of two whole views, such as `(compact s).view = s.view`, is an equation between functions, and the check cannot try it on an input. Ask what a safe compaction keeps the same, and what it must never do to the log: make it longer. "Never grows" is a safety property, something bad that must never happen, and the check holds your statement to it. A compaction that returns the log unchanged meets such a statement and passes on purpose: it is safe, only useless. "Actually shrinks the log" is a different kind of claim, a liveness-style one (something good happens, rather than something bad never happening), and this item does not ask for it.
2. If your proof needs a lemma of your own, state and prove it in the `helpers` region. The key lemma `replay_compactLog` is supplied, proved. For a clause about length you need `compactLog_length`, the Warm-up's theorem: copy your proof of it from `25-03-ex1` into `helpers`.
3. In GAP `g1`, prove `spec_ref : spec LogStore.compact`.
4. Run `./prove check 25-03-ex2`. A wrong compaction your statement still accepts is named in a teammate's words; strengthen the statement and run the check again.

Your statement may use the names in the item's vocabulary: `LogStore`, its `view` and `log`, `replay`, `Entry`, `List.length`, pairs with `.1` and `.2`, and logic and arithmetic. It may not use `compactLog` or `LogStore.compact`: a statement that copies or names the implementation says nothing about it.

File: `chapters/25-refinement/exercises/03-ex2-safe-compaction/SafeCompaction.lean`

Done when: `./prove check 25-03-ex2` prints "goal met: pass".
