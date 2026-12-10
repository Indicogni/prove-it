-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoNumeralInFinZero
Lessons 40-00 and 40-02. `Fin 5` has the values 0 to 4. Which values does `Fin 0` have, and what
does Lean say when you ask for the numeral `3` in it?
-/
namespace NoNumeralInFinZero

def noValue : Fin 0 := 3

end NoNumeralInFinZero
