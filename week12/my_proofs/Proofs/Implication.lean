/-
Topic 1: propositions and implication.
A proof of `p → q` is a function: give it a proof of `p`, get back a proof of `q`.
Tactics used: intro, exact, apply.
-/
import Minilib.Logic

namespace Week12

-- 1. Anything implies itself. `intro` names the input, `exact` hands it back.
theorem imp_self' (p : Prop) : p → p := by
  intro hp
  exact hp

-- 2. Modus ponens: if p → q and p, then q. `apply h` turns goal `q` into goal `p`.
theorem modus_ponens (p q : Prop) (h : p → q) (hp : p) : q := by
  apply h
  exact hp

-- 3. Chaining: p → q and q → r give p → r. Same as `Minilib.imp_trans`.
theorem chain (p q r : Prop) (h1 : p → q) (h2 : q → r) : p → r := by
  intro hp
  apply h2
  apply h1
  exact hp

-- 4. Swap the order of two arguments. `intro` can take several names at once.
theorem swap_args (p q r : Prop) (h : p → q → r) : q → p → r := by
  intro hq hp
  exact h hp hq

-- 5. Reuse minilib's own theorem instead of proving it again.
theorem chain_minilib (p q r : Prop) (h1 : p → q) (h2 : q → r) : p → r :=
  Minilib.imp_trans h1 h2

end Week12
