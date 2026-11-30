<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-ai2 · Answer

**Verdict: flawed** (`vacuous-hypotheses`, revealed by a witness hunt).

**Evidence.**

- The file builds with one warning from Lean's unused-variable linter, on the assistant's theorem: "Variable name `writeRule` is not explicitly referenced" (`generated/out/05-connectives/ai/2-vacuous/SuspendedNeverWrites.txt`). The proof of a theorem about writing never uses the only rule about writing; that deserves a closer look. Once `g1` is filled, the solved file shows a second such warning, on `session_hyps_clash`: the clash needs `activeRule`, `hActive` and `hSuspended`, and never `writeRule` either, which is more evidence that the assistant's proof was the clash all along. (The item turns the grader's own unused-hypothesis advice off, so the linter warnings are the evidence here.)
- No witness exists. `hActive` and `hSuspended` force `active := True` and `suspended := True`, and then `activeRule` becomes `True → ¬True`, which is false. Every application of the theorem to values, in the shape of `demos/WitnessFails.lean`, has a `decide` that fails on that hypothesis.
- `session_hyps_clash` proves `False` from the assistant's hypotheses: `activeRule hActive hSuspended`. So `suspended_never_writes` could have concluded `canWrite` equally well; it says nothing about suspended sessions, because it describes a session that cannot exist (active and suspended at once).

**The fix.** Drop `hActive`. `suspended_never_writes_fixed` is proved from writing: assume the session can write, so it is active (`writeRule`), so it is not suspended (`activeRule`), which contradicts `hSuspended`. `fixed_witness` applies it to one concrete session and proves every hypothesis there (`active := False`, `suspended := True`, `canWrite := False`), so the corrected theorem is not vacuous.

**What the fix still does not establish.** The two rules are hypotheses: the theorem holds for any service whose sessions obey them, and says nothing about whether the real service does. One witness shows the hypotheses are consistent; it does not show they are the rules anyone wanted.
