<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 42: answer

## The flaw

`@[simp]` on `charge_def` changes the simp normal form of every term that mentions `charge`. `simp` rewrites the parts of a term before the whole (lesson 42-02), so in `(q.charge n).remaining` it reaches `q.charge n` first, and `charge_def` turns it into the structure `⟨q.used + n, q.limit⟩`. By the time `simp` looks at the whole term, there is no `charge` left for `remaining_charge` to match, so that lemma never fires, and nothing in the simp set rewrites `remaining` of a structure. `simp` stops with that structure in the goal: the residue the report shows for `remaining_after_two_charges` and `reset_then_charge_add`. Asking `simp?` on the first client's goal lists `charge_def` and not `remaining_charge`.

The PR's two claims are each half true. `charge_def` is true, so tagging it cannot make a statement false; but it can make a proof fail, and a broken proof of a true statement still blocks the build. And a simp lemma does not "only give `simp` more to work with": a lemma that rewrites a term away also takes that term away from every lemma written for it. `limit_after_two_charges` still passes because projections of a structure literal reduce on their own; that client happened not to need the push lemmas.

## The fix

Remove the attribute and keep the lemma:

```lean
theorem charge_def (n : Nat) (q : Quota) : q.charge n = ⟨q.used + n, q.limit⟩ :=
  rfl
```

`charge_def` stays an unfolding lemma that a proof can name when it needs to look inside `charge` (`simp only [charge_def]`, `rw [charge_def]`). The library's normal form keeps `charge` folded, and the push lemmas `used_charge`, `limit_charge` and `remaining_charge` say what every observation of a charged quota is. That is what makes goals about `used` and `limit` close with `simp`, which the PR wanted, without breaking goals about `remaining`.

## A model review comment

"Tagging `charge_def` makes `simp` unfold every `charge` before `remaining_charge` can see it, so `remaining_charge` never fires and `remaining_after_two_charges` and `reset_then_charge_add` now stop with `remaining` of a structure literal. The lemma is true, but it is an unfolding lemma, and the simp set is part of our API: the library's normal form keeps `charge` folded and pushes observations through it. Please drop the attribute and keep the lemma for proofs that name it; if a goal about `used` or `limit` does not close with `simp`, the fix is a push lemma for that observation, not unfolding `charge` everywhere."
