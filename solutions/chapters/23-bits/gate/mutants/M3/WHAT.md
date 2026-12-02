<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Guards the amount first, then compares the fee and the reserve together against what is left: one subtraction fewer, and nothing can wrap once `amount ≤ bal`.

lesson: 23-04
