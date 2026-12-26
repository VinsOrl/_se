/-
Topic 5: induction. `0 + n = n` is NOT true by `rfl` (Nat.add recurses on its
second argument), so we need induction on n.
-/
import Minilib.Logic

namespace Week12

theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

end Week12
