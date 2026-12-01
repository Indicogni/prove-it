-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IfOnProp
Lesson 10-02 (M48). A program may branch only on a question it can answer. `if p then … else …`
for an arbitrary proposition `p` asks Lean for a `Decidable p` instance, and there is none.
The sidecar expects the failed search.
-/
namespace IfOnProp

def branchOn (p : Prop) : Bool := if p then true else false

end IfOnProp
