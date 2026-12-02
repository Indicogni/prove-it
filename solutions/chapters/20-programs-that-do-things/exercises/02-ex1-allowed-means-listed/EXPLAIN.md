<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-02-ex1 · model answer

`allowed_mem` is one line, `exact List.mem_of_elem_eq_true h`: `isAllowed allow u` unfolds to `allow.contains u` and then to `List.elem u allow`, which is what the lemma takes. `mem_allowed` unfolds the check and uses the right-to-left half of `List.contains_iff_mem`. Both lemmas ask for `[LawfulBEq UserId]`, and instance search finds `instLawfulBEq` because `UserId` derives `DecidableEq`; with `deriving BEq` the same lines fail with "failed to synthesize". The theorems say that the Bool check and membership agree for every list and every id; they say nothing about how the list is stored, kept up to date, or read by the endpoint.
