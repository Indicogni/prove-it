-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoleSplit
The code half of lesson 05-03's two-handed pair, "the role split". A user of the share policy is
an owner, an editor or a viewer; this one is not an editor; so they are an owner or a viewer.
Splitting the hypothesis gives one goal per role. The editor case is impossible: `exfalso` turns
its goal into `False`, and `hNotEditor hEditor` is a proof of `False`. The atoms are bare
propositions; a real policy would make them predicates on a request (chapter 06).
-/
namespace RoleSplit

/-- Three roles, one ruled out: the user is an owner or a viewer. -/
theorem owner_or_viewer (owner editor viewer : Prop) (h : owner ∨ editor ∨ viewer)
    (hNotEditor : ¬editor) : owner ∨ viewer := by
  rcases h with hOwner | hEditor | hViewer -- @at s1 -- @safe
  · left -- @at s2 -- @choice
    exact hOwner -- @at s3 -- @safe
  · exfalso -- @at s4 -- @choice
    exact hNotEditor hEditor -- @at s5 -- @safe
  · right -- @at s6 -- @choice
    exact hViewer -- @at s7 -- @safe

end RoleSplit
