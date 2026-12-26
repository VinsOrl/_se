/-
Topic 3: False, contradiction, proof by contradiction, classical logic.
Core Lean has no `by_contra` tactic (that comes from Mathlib), so these proofs
use minilib's theorems `Minilib.by_contra` and `Minilib.em` (excluded middle,
minilib's only logic axiom).
Tactics used: exfalso, contradiction, apply, intro, cases, left, right, by_cases.
-/
import Minilib.Logic

namespace Week12

-- 11. From False, anything follows. `exfalso` swaps any goal for `False`.
theorem from_false (p : Prop) (h : False) : p := by
  exfalso
  exact h

-- 12. If we hold both p and ¬p, `contradiction` closes any goal.
theorem both_ways (p q : Prop) (hp : p) (hnp : ¬ p) : q := by
  contradiction

-- 13. Contrapositive: p → q gives ¬q → ¬p. Still no classical logic.
theorem contra (p q : Prop) (h : p → q) : ¬ q → ¬ p := by
  intro hnq hp
  exact hnq (h hp)

-- 14. Double negation elimination, via minilib's `by_contra` theorem.
--     `apply Minilib.by_contra` turns goal `p` into goal `¬ p → False`.
theorem dne' (p : Prop) (h : ¬ ¬ p) : p := by
  apply Minilib.by_contra
  intro hnp
  exact h hnp

-- 15. De Morgan, And version: ¬(p ∧ q) → ¬p ∨ ¬q. This direction needs
--     excluded middle: we split on `em p` first.
theorem not_and_to_or (p q : Prop) (h : ¬ (p ∧ q)) : ¬ p ∨ ¬ q := by
  cases Minilib.em p with
  | inl hp =>
    right
    intro hq
    exact h ⟨hp, hq⟩
  | inr hnp =>
    left
    exact hnp

-- 16. Peirce's law: ((p → q) → p) → p. True classically, not provable
--     without excluded middle.
theorem peirce (p q : Prop) : ((p → q) → p) → p := by
  intro h
  cases Minilib.em p with
  | inl hp => exact hp
  | inr hnp =>
    apply h
    intro hp
    exact absurd hp hnp

-- 17. Same as `dne'`, but with core Lean's `by_cases` tactic instead of
--     minilib. It works, but pulls in Lean's own classical axioms.
theorem dne_core (p : Prop) (h : ¬ ¬ p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

end Week12
