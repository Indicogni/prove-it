<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 42-04-st · model answer

Against version 3 the first line, `rw [charge_charge]`, fails: the name is unknown, so the goal is unchanged and nothing after it runs. Against version 2 the same line works and warns, and the warning names the replacement, `charge_add`; after the rewrite the goal shows one charge of `a + b`. The fix is the rename the warning asked for, with the rest of the proof unchanged: `rw [charge_add]`, then the two rewrites that finish it. The statement was true in all three versions; only a name the proof used went away.
