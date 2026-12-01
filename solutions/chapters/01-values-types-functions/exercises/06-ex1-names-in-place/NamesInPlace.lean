-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamesInPlace
Two functions are called `fee`: the clinic's, in the namespace `Clinic.Billing`, and the vet's, in
a namespace `Vet` that has its own `Clinic.Billing`. You name the clinic's fee from three places:
inside `namespace Clinic`, after `open Clinic.Billing in`, and inside `namespace Vet`. Each
definition below is the clinic's fee function itself, so each answer is a name and nothing else:
write the shortest name that Lean resolves to the clinic's `fee` in that place.
-/
namespace NamesInPlace

namespace Clinic
namespace Billing

/-- The clinic's fee for a number of visits: 40 per visit. Its full name is
`NamesInPlace.Clinic.Billing.fee`. -/
def fee (visits : Nat) : Nat := 40 * visits

end Billing
end Clinic

namespace Vet
namespace Clinic
namespace Billing

/-- The vet's fee, a different function: 25 per visit. Its full name is
`NamesInPlace.Vet.Clinic.Billing.fee`. -/
def fee (visits : Nat) : Nat := 25 * visits

end Billing
end Clinic
end Vet

namespace Clinic

/-- The clinic's fee function, named from inside `namespace Clinic`. -/
def billInside : Nat → Nat :=
  -- >>> GAP g1 (warm-up): the clinic's fee, by the shortest name that works inside Clinic
  Billing.fee
  -- <<< GAP g1

end Clinic

open Clinic.Billing in
/-- The clinic's fee function, named right after the line above, which opens `Clinic.Billing` for
this definition only. -/
def billOpened : Nat → Nat :=
  -- >>> GAP g2 (warm-up): the clinic's fee, by the shortest name that works after the open
  fee
  -- <<< GAP g2

namespace Vet

/-- The clinic's fee function, not the vet's, named from inside `namespace Vet`. -/
def billFromVet : Nat → Nat :=
  -- >>> GAP g3 (warm-up): the clinic's fee, by the shortest name that reaches it inside Vet
  NamesInPlace.Clinic.Billing.fee
  -- <<< GAP g3

end Vet

end NamesInPlace
