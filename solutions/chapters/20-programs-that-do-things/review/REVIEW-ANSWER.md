<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 20: model answer

**The flaw.** `dedupe_complete` takes `[LawfulBEq Job]` as an instance argument: a promise that
`==` on `Job` agrees with `=`. No such instance can exist. The `BEq` instance compares ids only,
so `⟨7, 0⟩ == ⟨7, 3⟩` is `true` while the two jobs are different values, and
`demos/JobById.lean` proves `job_not_lawful : ¬ LawfulBEq Job` (lesson 20-02, misconception M92).
A theorem whose hypothesis can never hold is vacuous: it builds, and it says nothing about any
queue (lesson 12-02). The teammate needed the instance because
`List.mem_of_elem_eq_true`, the library's lemma from `contains` to membership, asks for it; Lean
accepted the theorem with the promise as an argument and never checked that anyone could keep
it.

Two tools show it before any reading. The course check under the region uses the theorem at the
queue `[⟨7, 0⟩, ⟨7, 3⟩]` and fails with "failed to synthesize instance of type class
LawfulBEq Job". `#check @dedupe_complete` prints the statement with `∀ [LawfulBEq Job]` in front.
And the claim itself is false for this `dedupe`: `#eval dedupe [⟨7, 0⟩, ⟨7, 3⟩]` returns only
`⟨7, 3⟩`, so the job `⟨7, 0⟩` is not in the result. `dedupe` keeps the last job of each id, which
is what the pull request wants, and that is exactly why "every job is still there" cannot be
proved.

**The fix.** State what is true of `dedupe`: every job in the queue has a job with the same
id in the result. No instance argument is needed, because the proof uses the `BEq` instance as
written.

```lean
theorem dedupe_complete (js : List Job) (j : Job) (h : j ∈ js) :
    ∃ k ∈ dedupe js, k.id = j.id := by
  induction js generalizing j with
  | nil => cases h
  | cons k ks ih =>
    unfold dedupe
    rcases List.mem_cons.mp h with rfl | hk
    · split
      · rename_i hc
        obtain ⟨k', hk', hb⟩ := List.contains_iff_exists_mem_beq.mp hc
        obtain ⟨m, hm, hid⟩ := ih k' hk'
        have : (j.id == k'.id) = true := hb
        simp at this
        exact ⟨m, hm, by omega⟩
      · exact ⟨j, List.mem_cons_self, rfl⟩
    · split
      · exact ih j hk
      · obtain ⟨m, hm, hid⟩ := ih j hk
        exact ⟨m, List.mem_cons_of_mem _ hm, hid⟩
```

The induction keeps `j` general, because in the branch where `j` is dropped the hypothesis is
used at the later job `k'` with the same id. `List.contains_iff_exists_mem_beq` turns
`ks.contains j = true` into "some `k'` in `ks` with `(j == k') = true`" without any promise about
`==`; the `have` line unfolds that `==` to the `BEq` instance's `j.id == k'.id`, and `simp` turns
it into `j.id = k'.id`.

**The review comment (three sentences).**

> `dedupe_complete` assumes `[LawfulBEq Job]`, and no such instance can exist, because `==` on
> `Job` compares ids only (`demos/JobById.lean` proves `¬ LawfulBEq Job`), so the theorem builds
> and says nothing: try to use it on any queue and Lean fails to synthesize the instance. Its
> conclusion is false anyway, since `dedupe [⟨7, 0⟩, ⟨7, 3⟩]` keeps only `⟨7, 3⟩`. Please merge
> the statement that `dedupe` does meet, "every job has a job with its id in the result", proved
> with `List.contains_iff_exists_mem_beq`, which needs no promise about `==`.

**Why the PR description did not help.** "No `sorry`, no new axioms, and it builds" is true. An
instance argument is a hypothesis like any other, and an impossible one makes the theorem
vacuous; neither the build nor the axiom list shows that. Only using the theorem does.
