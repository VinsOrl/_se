/-
Topic 2: And, Or, Not, Iff.
`p ∧ q` is a pair, `p ∨ q` is "one of two cases", `¬ p` is `p → False`,
and `p ↔ q` is a pair of implications.
Tactics used: constructor, cases, rcases, left, right.
-/
import Minilib.Logic

namespace Week12

-- 6. Swap an And. `rcases` unpacks the pair, `constructor` builds a new one.
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  rcases h with ⟨hp, hq⟩
  constructor
  · exact hq
  · exact hp

-- 7. Swap an Or. `cases` splits into two goals; `left`/`right` pick a side.
theorem or_swap (p q : Prop) (h : p ∨ q) : q ∨ p := by
  cases h with
  | inl hp => right; exact hp
  | inr hq => left; exact hq

-- 8. An Iff is proved by `constructor`: one goal per direction.
theorem and_comm_iff (p q : Prop) : p ∧ q ↔ q ∧ p := by
  constructor
  · exact and_swap p q
  · exact and_swap q p

-- 9. Distribute ∧ over ∨. minilib proves this with `em`; here plain case
--    analysis is enough, so this version needs no axiom at all.
theorem and_or_distrib (p q r : Prop) : p ∧ (q ∨ r) ↔ (p ∧ q) ∨ (p ∧ r) := by
  constructor
  · intro h
    rcases h with ⟨hp, hq | hr⟩
    · left; exact ⟨hp, hq⟩
    · right; exact ⟨hp, hr⟩
  · intro h
    rcases h with ⟨hp, hq⟩ | ⟨hp, hr⟩
    · exact ⟨hp, Or.inl hq⟩
    · exact ⟨hp, Or.inr hr⟩

-- 10. De Morgan, Or version: ¬(p ∨ q) ↔ ¬p ∧ ¬q. No classical logic needed.
--     A goal `¬ p` is really `p → False`, so `intro hp` works on it.
theorem not_or_iff (p q : Prop) : ¬ (p ∨ q) ↔ ¬ p ∧ ¬ q := by
  constructor
  · intro h
    constructor
    · intro hp
      exact h (Or.inl hp)
    · intro hq
      exact h (Or.inr hq)
  · intro h hpq
    rcases h with ⟨hnp, hnq⟩
    cases hpq with
    | inl hp => exact hnp hp
    | inr hq => exact hnq hq

end Week12
