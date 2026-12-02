---
id: 26-01-ex2
tier: core
minutes: 25
lesson: 26-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Define a run

A trace is a list of events. A run says that the events of a trace can happen in turn. In the lesson, `Run` in `examples/LeaseRules.lean` is an `inductive`, a set of rules. Here you write it as a definition by recursion on the list instead, from this description:

> `Run s acts t`: starting in `s`, the events of `acts` happen one after another, each allowed by `Step`, and the last one ends in `t`. The empty list ends where it started.

1. Write the body of `Run`. Match on `acts`. For the empty list, say that the run ends where it started. For `a :: rest`, say that there is a state `u` that event `a` leads to from `s`, and that `rest` is a run from `u` to `t`. `∃ u, …` is read "there is a `u` such that", `∧` is read "and" (typed `\ex` and `\and`).
2. Prove the locked theorems. `holds_two` and `holds_cycle` say your `Run` accepts real runs: a grant then a delivery, and `n` full rounds of the handoff for every `n`. `kills_stay`, `kills_wrong_event`, `kills_bad_second` and `kills_wrong_end` say it refuses wrong ones: an empty run that moves the lease; whatever state it claims to end in, a run whose one event is a delivery from `start`, and a run of a grant then a release; and a run of one grant that claims to end back at `start`.

Lesson 26-01 shows the form of such a definition with `AllPos`. `unfold Run` shows one layer of your definition. A proof of `∃ u, p u ∧ q u` can be the anonymous constructor `⟨u, hp, hq⟩` ({{lesson 06-04}}), and `obtain ⟨u, hu, hr⟩ := h` takes one apart. If a theorem will not go through, your definition may say something other than the description: change the definition, not the theorem.

You may only use `Step`, `Lease`, `Act`, equality, `∃`, `∧` and list patterns in the body: the check refuses `Reachable`, so a definition cannot skip the steps.

File: `chapters/26-state-machines/exercises/01-ex2-define-a-run/RunDef.lean`

Done when: `./prove check 26-01-ex2` prints "goal met: pass".
