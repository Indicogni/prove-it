<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 3, Software, review: model answer

**The flaw.** With a page size of 0, the teammate's loop never stops. A pass adds `page` to `done`, so with `page = 0` it leaves the state as it was, the condition `done < total` stays true, and the loop runs the same pass forever for any export with at least one record. The client chooses the page size, so `page_size=0` in a request is enough. `export_complete` is still true, and its proof is correct, but a triple speaks only about runs that finish (lesson 22-03, "A loop that never stops"). For `page = 0` no run finishes, so the triple holds for those exports without saying anything about them. "Every finished export wrote every record" is what was proved; "every export finishes" was not, and is false.

**Why the budget explanation is wrong.** `exec` returns `none` when its budget runs out (lesson 22-01), and for `page = 0` it returns `none` for every budget, because no number of passes ends the loop. Raising the budget from 10 to 1000 gives `none` again for an export of 1 record with page size 0; the exports of up to 3 records in the acceptance check need at most 4 units of budget when they finish at all. `decide` names the claim false, not slow: the counterexample is a page size of 0, not a large export.

**Why the proof went through.** The loop rule never asks the body to make progress. Its three obligations, start, step and finish, are about the invariant, and `done ≤ total + page` is kept by a pass that changes nothing. Partial correctness is the right promise for many proofs, but not for a claim that something always happens.

**How to see it with tools.** Run the acceptance check's runs one at a time, `#eval exec 10 exportAll { done := 0, total := 1, page := 0 }` gives `none`, and so does any larger budget. Or read `decide`'s failure as "some input breaks this", look for the input, and ask what each pass does to it.

**The fix.** Make every pass move. The model answer counts a page size of 0 as 1:

```lean
def exportAll : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total)
    (Cmd.assign fun s => { s with done := s.done + (if s.page = 0 then 1 else s.page) })
```

Why 1 and not a larger default, such as 100? The locked postcondition reads the page size from the state: an export ends with `done ≤ total + page`, at most one page past the end. With `page = 0` that is `done ≤ total`, so a pass may not overshoot, and a step of 1 is the only one that never does; with a step of 100 and `page = 0`, an export of 3 records ends at `done = 100`, and `export_complete` is false. (A service would usually pick its own default page size and store it in `page` before the loop, or reject the request at the API layer; both change what the locked statements are about, so this review does not take them.) The hidden runs check that every page size the old loop handled keeps its behaviour (1, 2, 3 and a page larger than the export), and that a page size of 0 finishes above the ticket's bound too. `export_finishes` then closes by `decide`. The teammate's proof of `export_complete` needs one change: after `simp only [wp]`, the step's goal holds an `if`, which `omega` does not open, so `split` first, then `omega` in each branch. The invariant `done ≤ total + page` still works: with `page = 0`, a pass adds 1 and stays at most `total` because `done < total` held.

Two fixes that look right and fail: adding `0 < page` to the loop condition stops the loop at once with nothing written, so `export_complete` is false for it: `loop_rule` still applies, and its finish obligation, which must turn "the condition failed" into `total ≤ done`, is false for a page size of 0, where `omega` reports the state with nothing written; jumping `done` to `total` in one pass changes what the loop does for every page size, and the hidden runs catch it.

**What still is not proved.** The fixed loop stops for every start state, but the triple still does not say so. The paper item of this checkpoint proves it, with a measure that every pass makes smaller, `total - done` (lesson 22-03, "deeper"): that, with the triple, is total correctness.

**The review comment (three sentences).**

> With `page = 0`, a request any client can send, `exportAll` never stops: each pass adds 0, so `done < total` stays true, and the failed `decide` on `export_finishes` names that input, not a short budget (`exec` returns `none` for every budget there). `export_complete` still builds because a triple covers only runs that finish, and the loop rule never asks a pass to make progress, so the proof says nothing about the exports that hang. Before opening the PR, read a failed acceptance check as a counterexample and find the input, or try the smallest unusual input by hand (one record, page size 0), and treat "it always finishes" as a separate claim that needs its own proof.

**Why the description did not help.** It reads the triple as a guarantee that the export finishes, and it explains away the one check that tested finishing. When a proof's statement is weaker than the claim in the description, the failing test is the evidence, not the noise.
