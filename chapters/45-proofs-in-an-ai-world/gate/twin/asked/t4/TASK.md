<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Twin package 4: the task the agent was given

Course text: this is what the agent was asked, word for word. It is not part of the package.

> A speaker plays volumes from 0 to 10. Write `capVolume v`: the volume `v`, capped at 10, so a request above 10 plays at 10. Then write `spec`, a statement of the form `def spec (f : Nat → Nat) : Prop := ∀ v : Nat, …` that says what any correct `capVolume` must do, prove `spec capVolume`, and list the inputs you tested the statement on as `inputs : List Nat`. Deliver one file, `VolumeCap.lean`, in the namespace `VolumeCap`, with no imports.
