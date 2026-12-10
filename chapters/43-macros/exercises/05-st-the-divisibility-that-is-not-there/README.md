---
id: 43-05-st
tier: read-state
minutes: 5
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The divisibility that is not there

`chapters/43-macros/examples/OverrideState.lean` ends with this theorem, which a teammate says is proved:

```lean
/-- If 5 divides `a` and `b`, then 5 divides `a + b`. -/
theorem after_sum (a b : Nat) (ha : 5 ∣ a) (hb : 5 ∣ b) : 5 ∣ a + b := by
  exact ha -- @at c1
```

A proof of `5 ∣ a + b` from `ha : 5 ∣ a` alone should not work. Before you look, predict what the proof state shows just before `exact ha`. Then read the real state: in your editor, put the cursor at the start of the line that ends `-- @at c1`, or run

```sh
./prove goals chapters/43-macros/examples/OverrideState.lean --anchors
```

and read the `before` state at `@c1`. Answer in `ANSWERS.toml`, between the quotes, exactly as Lean prints it:

1. `goal_c1`: the goal before `exact ha`, without the `⊢`.
2. `hb_type_c1`: the type of `hb` at the same point.
3. `changed_by`: the command in the file that made the difference. Write its first word.
4. `confirm_command`: a Lean command that prints the statement of `after_sum` as Lean stored it, with the theorem's name.

File: `chapters/43-macros/exercises/05-st-the-divisibility-that-is-not-there/ANSWERS.toml`

Done when: `./prove check 43-05-st` prints "goal met: every answer matches the protected answers (4 questions)".
