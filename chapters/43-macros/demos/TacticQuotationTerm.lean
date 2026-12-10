-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TacticQuotationTerm
Lesson 43-03: a tactic macro whose quotation holds a term, `1 + 1`, instead of a tactic. The
macro is never used. Does Lean object, and where?
-/
namespace TacticQuotationTerm

macro "two" : tactic => `(tactic| 1 + 1)

end TacticQuotationTerm
