/-
Topic 4: quantifiers, ∀ and ∃ (minilib Logic §10, cccbook "用 Lean 學數學" 02.2).
A proof of `∀ x, P x` is a function: give it any x, get a proof of P x.
A proof of `∃ x, P x` is a pair: a witness x and a proof of P x.
Tactics used: intro, exact, refine, obtain, rfl, decide.
Mathlib's `use` tactic is not available here, so witnesses go in `⟨x, proof⟩`.
-/
import Minilib.Logic

namespace Week12

-- 18. ∀ goal: `intro n` picks an arbitrary n. `n + 0` reduces to `n`, so `rfl`.
theorem add_zero_all : ∀ n : Nat, n + 0 = n := by
  intro n
  rfl

-- 19. ∃ goal: give the witness 2, then prove `2 * 2 = 4` by computation.
theorem exists_square_four : ∃ n : Nat, n * n = 4 := by
  refine ⟨2, ?_⟩
  decide

-- 20. ∃ hypothesis: `obtain` unpacks it into a witness and a proof.
theorem exists_weaken (α : Type) (P Q : α → Prop)
    (hpq : ∀ x, P x → Q x) (h : ∃ x, P x) : ∃ x, Q x := by
  obtain ⟨x, hx⟩ := h
  exact ⟨x, hpq x hx⟩

-- 21. Order matters: "for every n there is a bigger m" is true ...
theorem forall_exists_bigger : ∀ n : Nat, ∃ m, m > n := by
  intro n
  exact ⟨n + 1, Nat.lt_succ_self n⟩

-- 22. ... but "some m is bigger than every n" is false (try n := m).
theorem not_exists_biggest : ¬ ∃ m : Nat, ∀ n, m > n := by
  intro h
  obtain ⟨m, hm⟩ := h
  exact Nat.lt_irrefl m (hm m)

-- 23. ¬∃ ↔ ∀¬. Both directions are constructive, no axiom needed.
theorem not_exists_iff (α : Type) (P : α → Prop) :
    (¬ ∃ x, P x) ↔ ∀ x, ¬ P x := by
  constructor
  · intro h x hx
    exact h ⟨x, hx⟩
  · intro h hex
    obtain ⟨x, hx⟩ := hex
    exact h x hx

-- 24. ¬∀ → ∃¬ is the classical one: we cannot build the witness without `em`.
--     minilib already proves it, so we just use `Minilib.not_forall.mp`.
theorem counterexample (α : Type) (P : α → Prop) (h : ¬ ∀ x, P x) :
    ∃ x, ¬ P x :=
  Minilib.not_forall.mp h

end Week12
