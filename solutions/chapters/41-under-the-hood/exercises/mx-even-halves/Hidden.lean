-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Witnesses for 41-mx: each applies its theorem to two even
-- quantities built separately, with numbers that agree, so the hypothesis can hold.
namespace EvenHalves.Hidden
open EvenHalves

/-- Witness for `even_ext`: 6 built twice, the second time as 3 + 3. -/
-- @lesson 41-04
theorem even_ext_witness : (⟨6, rfl⟩ : EvenNat) = ⟨3 + 3, rfl⟩ :=
  even_ext ⟨6, rfl⟩ ⟨3 + 3, rfl⟩ rfl

/-- Witness for `half_injective`: two even quantities whose halves are both 4. -/
-- @lesson 41-04
theorem half_injective_witness : (⟨8, rfl⟩ : EvenNat) = ⟨2 * 4, rfl⟩ :=
  half_injective ⟨8, rfl⟩ ⟨2 * 4, rfl⟩ rfl

end EvenHalves.Hidden
