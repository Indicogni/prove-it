<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 24-05-st · Model answer

`send` calls `encodeAcc`, so that is the code the service runs, and a theorem about `encodeAll` alone would not cover it. `encodeAcc_eq` closes that gap. After `induction ps generalizing acc`, the hypothesis `ih` reads `∀ (acc : List UInt8), encodeAcc ps acc = acc ++ encodeAll ps`: a fact about the shorter list for every buffer. At `e3`, opening `encodeAcc` turns the goal's call into `encodeAcc ps (acc ++ encodeFrame p)`, with a longer buffer than the one the case started with. At `e4`, `rw [ih]` uses the hypothesis at exactly that buffer, which is only possible because `ih` covers every buffer; without `generalizing acc` it would hold for `acc` alone, and the rewrite would find nothing to rewrite.
