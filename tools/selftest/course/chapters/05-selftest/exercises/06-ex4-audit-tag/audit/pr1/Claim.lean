-- UNTRUSTED FIXTURE. Canned pull request for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
namespace AuditPr1
axiom shortcut : ∀ n : Nat, n + 0 = 0 + n
theorem comm_zero (n : Nat) : n + 0 = 0 + n := shortcut n
end AuditPr1
