-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PropIsNotBool
Lesson 10-02 (M3). A function that hands back a proposition where a `Bool` is expected. Does
Lean accept it? The sidecar expects the answer.
-/
namespace PropIsNotBool

def asBool (p : Prop) : Bool := p

end PropIsNotBool
