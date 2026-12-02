-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoNumerals
Lesson 24-04: Lean's own decimal reader, `String.toNat?`, against `toString`, which writes a
number in decimal. Reading back what `toString` wrote gives the number again. Which other strings
read as the same number?
-/
namespace TwoNumerals

#eval (toString 7).toNat? -- @at readSeven

#eval "007".toNat? -- @at readLeadingZeros

#eval "7_000".toNat? -- @at readUnderscore

#eval toString 7000 -- @at writeSevenThousand

#eval (toString 7000).toNat? -- @at readSevenThousand

end TwoNumerals
