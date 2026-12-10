-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TypeInType
Lesson 41-01's error (misconception M12). If `Type` were a type like any other, it could be a
value of type `Type`. Lean is asked to accept exactly that. What does it answer?
-/
namespace TypeInType

def allTypes : Type := Type

end TypeInType
