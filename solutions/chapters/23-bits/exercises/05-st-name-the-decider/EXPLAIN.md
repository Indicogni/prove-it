<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-05-st model answer

`check_r` ran the SAT solver: its list ends with an axiom whose name contains `bv_decide`, made for that one proof, recording that the compiled certificate checker returned `true`. `check_p` trusts compiled code for its whole decision procedure: its extra axiom's name contains `native_decide`. `check_q` and `check_s` both show `propext` and `Quot.sound`, which come from the `BitVec` library lemmas the instances use, not from the decider. Those two lists are equal, so the list cannot say which proof used `decide` and which `decide +kernel`: the flag changes who evaluates the instance, the elaborator first or the kernel alone, and not what the proof trusts.
