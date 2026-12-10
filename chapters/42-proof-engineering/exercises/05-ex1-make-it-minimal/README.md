---
id: 42-05-ex1
tier: warm-up
minutes: 5
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Make it minimal

A teammate's file, `chapters/42-proof-engineering/demos/WithinAfterCharge.lean`, has a quota, an event log, several lemmas, and near its end this proof, which fails:

```lean
/-- A charge that fits in what remains keeps the quota within its limit. -/
theorem charge_within (q : Quota) (n : Nat) (h : n ≤ remaining q) (hq : q.used ≤ q.limit) :
    (replay [Event.charge n] q).used ≤ q.limit := by
  simp only [replay, apply]
  omega
```

See the failure first:

```sh
./prove check chapters/42-proof-engineering/demos/WithinAfterCharge.lean
```

Your task: a minimal working example of that failure, a file that a stranger could run and that fails the same way.

1. Put the cursor after the `simp only` line of `charge_within` in your editor and read the goal `omega` receives, with its hypotheses.
2. `MakeItMinimal.lean` already holds `Quota`, copied for you, and the first line of `charge`. In its GAP, finish `charge` as the teammate's file defines it, copy any other definition the goal or its hypotheses mention, and add one `example` whose hypotheses and goal are the ones you read, proved by `omega`. Keep the names `q`, `n`, `h` and `hq`.
3. Leave out everything the failing step does not need. The file imports nothing, and must not.

The check passes when your file fails with `omega`'s message and the message still names the charged quota's `used` as one of its unknowns. A file that `omega` proves, or that fails with another error, does not reproduce the failure. Whether your file is minimal is yours to judge: hint 2 has a rubric.

File: `chapters/42-proof-engineering/exercises/05-ex1-make-it-minimal/MakeItMinimal.lean`

Here the goal is a failure, so the line to look for names it.

Done when: `./prove check 42-05-ex1` prints "goal met: error omega-failed".
