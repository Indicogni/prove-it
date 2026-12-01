-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AsciiBar
Lesson 03-04. The statement "3 divides 12", typed with the vertical bar key of a keyboard instead
of the divides symbol. Check the file: what does Lean think the bar starts?
-/
namespace AsciiBar

theorem three_bar_twelve : 3 | 12 := by
  decide

end AsciiBar
