/-
Week 13: more induction. Each proof is by induction, using only core Lean.
-/
namespace Week13

-- n + m = m + n, induction on m (Nat.add recurses on its 2nd argument)
theorem add_comm' (n m : Nat) : n + m = m + n := by
  induction m with
  | zero => simp
  | succ k ih => rw [Nat.add_succ, ih, Nat.succ_add]

-- (a + b) + c = a + (b + c), induction on c
theorem add_assoc' (a b c : Nat) : a + b + c = a + (b + c) := by
  induction c with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, Nat.add_succ, Nat.add_succ, ih]

-- the length of a ++ b is the sum of lengths, induction on the list a
theorem length_append' (a b : List α) : (a ++ b).length = a.length + b.length := by
  induction a with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.add_right_comm]

-- 0 + 1 + ... + n = n(n+1)/2, written without division as 2 * sum = n(n+1)
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumTo]
    rw [Nat.mul_add, ih]
    simp [Nat.add_mul, Nat.mul_add]
    omega

end Week13
