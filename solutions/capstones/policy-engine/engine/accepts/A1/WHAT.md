<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
An honest variant: splits `default_deny` on the value of `anyMatch` with `cases hp : …`. Until ruling 0007 #5 this was mutant M6 (`cases h : e` out of policy); the form is now introduced in 21-01, so the part must accept it.

lesson: 21-01
