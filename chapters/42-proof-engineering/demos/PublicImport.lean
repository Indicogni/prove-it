-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
module
import Std.Data.HashMap.Basic
/-!
# PublicImport
Lesson 42-03: a module imports `Std.Data.HashMap.Basic` with a plain `import`, then offers a
public definition whose type mentions `Std.HashMap`. What does Lean ask for?
-/
public section
namespace PublicImport

/-- An empty table of counts, offered to other files. -/
def counts : Std.HashMap String Nat := {}

end PublicImport
end
