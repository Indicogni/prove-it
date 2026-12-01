-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace NamesInPlace.Hidden

-- Named from inside Clinic, the function is the clinic's fee: it agrees with the full name at 3
-- visits.
-- @lesson 01-06
#guard NamesInPlace.Clinic.billInside 3 == NamesInPlace.Clinic.Billing.fee 3

-- And at 0 visits.
-- @lesson 01-06
#guard NamesInPlace.Clinic.billInside 0 == NamesInPlace.Clinic.Billing.fee 0

-- Named after the open, the same function, at 1 and at 5 visits.
-- @lesson 01-06
#guard NamesInPlace.billOpened 1 == NamesInPlace.Clinic.Billing.fee 1

-- @lesson 01-06
#guard NamesInPlace.billOpened 5 == NamesInPlace.Clinic.Billing.fee 5

-- Named from inside Vet, still the clinic's fee and not the vet's: at 3 visits the two differ.
-- @lesson 01-06
#guard NamesInPlace.Vet.billFromVet 3 == NamesInPlace.Clinic.Billing.fee 3

-- @lesson 01-06
#guard NamesInPlace.Vet.billFromVet 7 == NamesInPlace.Clinic.Billing.fee 7

end NamesInPlace.Hidden
