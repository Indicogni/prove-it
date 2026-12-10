<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps `rfl` for `oddSum_five`: the sum of five odd numbers is a closed computation, and the statement did not change.

Fails: against version 2, which seals `oddSum`: `rfl` may no longer unfold it, so `oddSum 5` and `25` are not definitionally equal for the elaborator. The closed form `oddSum_eq` gets there through the API.

lesson: 42-02
