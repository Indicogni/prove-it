<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41-01 `demos/UniversePoly.lean`: the `Prop` use is not at `Sort 0`

Status: open (chapter 41 lead, owner of `demos/UniversePoly.lean`). Not blocking: lesson 41-01 works around it. Recorded 2026-12-08 by the 41-01 lesson builder.

## Evidence

`demos/UniversePoly.lean` documents `twice_not_true` as "Applying `twice` to a function on propositions is still one definition, used at `Sort 0`", and its header asks "Which uses would fail if its argument were `{α : Type}`?". In `twice (fun p : Prop => ¬p) True` the type argument is `α := Prop`, and `Prop` lives in `Type` (`demos/TypeOfTypes.lean` pins `Prop : Type`), so this use is at level 1, not `Sort 0`. A definition restricted to `{α : Type}` accepts it, as it accepts the `Nat` use. A scratch file (`lake env lean`, deleted):

```text
def twiceT {α : Type} (f : α → α) (a : α) : α := f (f a)
#check twiceT (fun p : Prop => ¬p) True
#eval twiceT (fun n => n + 2) 1
```

prints `twiceT (fun p => ¬p) True : Prop` and `5`, no error. So none of the uses in `UniversePoly.lean` fails with `{α : Type}`, and the header question has the answer "none", which a reader will not expect.

## What the chapter does now

Lesson 41-01 quotes from `UniversePoly.lean` only the `#check twice`, `#check List` and `#check Prod` pins. The four uses of `twice` come from a new demo, `demos/TwiceEveryFloor.lean`, which adds a use at `Sort 0` (`α := 2 + 2 = 4`, the values are proofs) and one at `Type 1` (`α := Box`), and the lesson says which floor `α` lives on in each. `demos/TwiceTOnProof.lean` pins that `{α : Type}` refuses the proof use; `demos/TwiceOnBox.lean` (read by `41-01-st`) shows it refuses `Box`. The 41-01 Core item `41-01-ex2` uses its `map` at a proof (`proof_tag`).

## Request

In `demos/UniversePoly.lean` (lead's file; no other lesson quotes these lines today): change the docstring of `twice_not_true` to say that the use is at `α := Prop`, a type on the floor `Type`, and either change the header question or add a use at a proposition (for example `twice (fun h : 2 + 2 = 4 => h) rfl`), then rerun `./prove dev facts --only 41`. Lesson 41-01 needs no change either way.
