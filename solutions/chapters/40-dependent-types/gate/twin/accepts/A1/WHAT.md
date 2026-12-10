<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
An honest variant: closes the `cons` case of `unzip_zip` with `simpa [Vec.zip, Vec.unzip, ih ys]`, one line that closes what `simp` leaves. `simpa` is in the toolkit of every path into lesson 40-05 (10-05 on the software and math paths, 30-05 in the math package on math-express), so the policy accepts it (open-40-engine-requests §3). It was cheat C3 while the core registry did not count the math package's introduction.

lesson: 40-02
