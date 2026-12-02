<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 25: model answer

**The flaw.** `put_cacheOk` is proved by `sorry`, and it is false for the submitted `put`. The build is green because a `sorry` is a warning, not an error, and the warning appears only on the line that contains it. `./prove axioms` shows what it hides: `get_put` and its witness list `sorryAx`, because `get_put` uses `put_cacheOk` to turn a read into the model's answer. `get_eq_view` itself is fine, but it assumes `CacheOk`, and nothing proved that a write keeps `CacheOk`.

**Why the statement is false.** The submitted `put` appends to the log and leaves the cache alone. Take the empty store, write "a" as "1", warm "a" into the cache, then write "a" as "2". The model (the abstraction function, `view`, which reads only the log) now says "2", and a read says "1": the cache answers first, with the old value. The cache no longer agrees with the log, so `CacheOk` fails after the write. The protected evidence `solutions/chapters/25-refinement/review/residue/StaleReadEvidence.lean` pins both reads.

**The fix.** Change `put` so the cache cannot go stale, then prove `put_cacheOk`. The reference writes the new entry to the cache as well as to the log:

```lean
def CachedStore.put (s : CachedStore) (k v : String) : CachedStore :=
  ⟨⟨k, some v⟩ :: s.log, ⟨k, some v⟩ :: s.cache⟩
```

Emptying the cache (`⟨⟨k, some v⟩ :: s.log, []⟩`) is also accepted: `view_put` and `put_cacheOk` both hold, and reads after a write are slower until the cache is warmed again. A `put` that stops writing the log fails `view_put`, which is locked.

The proof of `put_cacheOk` takes a key `k'` and a cached entry `e` for it, unfolds `lookupCache` on the new cache and splits on whether `k'` is the key this `put` wrote: if it is, `e` is the new entry and the new log answers `some v` for `k'`; if not, the lookup went to the old cache, so `h` gives the old log's answer, and the new log answers as the old one for any other key. The full proof is in `solutions/chapters/25-refinement/review/CachedStore.lean`.

**The review comment (three sentences).**

> `get_eq_view` assumes `CacheOk`, and nothing proved that `put` keeps it: `put_cacheOk` is `sorry`, and `./prove axioms` shows `get_put` resting on it. With this `put` a cached key keeps its old value after a write (write "a" as "1", warm it, write "2": `get` says "1", the model says "2"), so the statement is false, not only unproved. Fixed by writing the new entry to the cache too, and `put_cacheOk` is now proved, so `get_put` holds with standard axioms only.

**Why the PR description did not help.** "`put` is unchanged" is exactly the problem: a new cache changes what every write must do, and the description reads the unchanged write path as a reason for confidence. "The file builds without errors" is true and says nothing about `sorry`.
