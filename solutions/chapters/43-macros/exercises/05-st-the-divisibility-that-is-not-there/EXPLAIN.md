<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43-05-st · Model answer

Before `exact ha`, the state of `after_sum` has `a b : Nat`, `ha hb : True` and the goal `True`, although the theorem's text says that 5 divides `a`, `b` and `a + b`. The `macro_rules` line above `after` rewrites every `$_ ∣ $_` after it to `True`, before the statement is elaborated, so Lean stored `∀ (a b : Nat), True → True → True`, and `exact ha` proves it with a proof of `True`. `#check after_sum` prints that stored statement. The build's warnings are a second clue: Lean says `a` and `b` are never referenced, because nothing in the stored statement mentions them.
