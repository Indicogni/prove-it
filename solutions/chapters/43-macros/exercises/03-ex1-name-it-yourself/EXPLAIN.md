<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43-03-ex1 · Model answer

`macro "intro_as " h:ident : tactic => `(tactic| intro $h:ident)` declares a tactic whose argument is a name, and the antiquotation `$h` puts that name into the expansion. Because the name comes from the text of the proof that uses the tactic, hygiene leaves it alone, and the next line can refer to it: `intro_as hp` then `exact And.intro hp hq`. Writing `intro h` in the quotation instead would make `h` the macro's own name, shown as `h✝`, and `exact` with any name would report an unknown identifier. The theorems themselves are plain logic; what the item checks is that the tactic introduces exactly one hypothesis under the chosen name, which the hidden checks test with names the file never uses.
