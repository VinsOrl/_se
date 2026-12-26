# Week 13: Lean proofs, where the compiler checks the math

"A proof" usually means a page of careful words that a teacher reads and (hopefully) agrees with. Lean flips that around. You write the proof in a programming language, and a very small, very strict program called the **kernel** checks every single step. Nobody has to trust me. Either `lake build` passes or it doesn't.

I use Lean 4 and the class library [lean-minilib](https://github.com/ccc-lean/lean-minilib). Week 12 gave 25 small proofs in this `my_proofs/` folder (copied here unchanged). **New in week 13:** 4 more induction proofs (`Proofs/Week13.lean`, topic 6 below). I ran `#print axioms` on all 29 to see what each really depends on.

> **The whole idea in one line:** a statement is a type, a proof is a value of that type, and the kernel type-checks it.

Everything below was re-run in week13 on this machine (the code was first written in week12, hence the `Week12` namespace): Lean 4.36.0, Lake 5.0.0, minilib at commit `39d265d`. When I say "compiles" or "no axioms", I saw that output myself. The raw `#print axioms` output is saved in [axioms_output.txt](axioms_output.txt).

---

## What's in this folder

| File | What it holds |
|------|---------------|
| `Proofs/Implication.lean` | propositions and `→` (5 proofs) |
| `Proofs/AndOr.lean` | `∧ ∨ ¬ ↔` (5 proofs) |
| `Proofs/Classical.lean` | `False`, contradiction, classical logic (7 proofs) |
| `Proofs/Quantifiers.lean` | `∀` and `∃` (7 proofs) |
| `Proofs/Induction.lean` | one induction proof: `0 + n = n` (1 proof) |
| `Proofs/Week13.lean` | new in week 13: `n+m=m+n`, associativity, `List` length, Gauss sum (4 proofs) |
| `Axioms.lean` | one `#print axioms` line per theorem |
| `lakefile.toml`, `lean-toolchain` | the Lake project; it finds minilib at `../minilib_clone/lean-minilib` |

The minilib clone lives next to this folder, not inside it, so my own proofs stay separate from the library.

---

## What Lean is

Lean 4 is two things at once: a **programming language** (you can write ordinary functions in it) and a **proof assistant** (you can state a theorem and have the machine check your proof). The surprising part is that these are the same activity. Proving a theorem *is* writing a program.

## What a theorem is in Lean

This is the idea that made the rest click for me. It's called the **Curry-Howard correspondence**: a proposition is a type, and a proof is a program of that type.

| Logic says | Lean sees it as |
|------------|-----------------|
| `p → q` (if p then q) | a function that takes a proof of `p` and returns a proof of `q` |
| `p ∧ q` (p and q) | a pair: a proof of `p` together with a proof of `q` |
| `p ∨ q` (p or q) | either a proof of `p` or a proof of `q`, tagged with which one |
| `¬ p` (not p) | a function `p → False` |
| `p ↔ q` | a pair of functions, one for each direction |
| `∀ x, P x` | a function: give it any `x`, get back a proof of `P x` |
| `∃ x, P x` | a pair: a witness `x` and a proof of `P x` |

So `theorem foo : T := t` just means "the value `t` has type `T`". If Lean accepts it, the theorem is proved. The real output of `#print Week12.modus_ponens` shows this nicely, because the proof is literally a function application:

```
theorem Week12.modus_ponens : ∀ (p q : Prop), (p → q) → p → q :=
fun p q h hp => h hp
```

"Give me `h : p → q` and `hp : p`, and I'll hand you `h hp : q`." That's the whole proof.

---

## My proofs, topic by topic

Each section has the Lean code, then what it says in plain words. Topics 1-5 are inside `namespace Week12`, topic 6 in `namespace Week13`, and the "Axioms" line is the real `#print axioms` result.

### 1. Propositions and implication

```lean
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
```

- **`imp_self'`**: anything implies itself. `intro hp` says "suppose I have a proof of `p`", and `exact hp` hands it back. It's the identity function.
- **`modus_ponens`**: the classic rule. If `p → q` and `p`, then `q`. `apply h` changes the goal from `q` to "prove `p`", which we already have.
- **`chain`**: if `p → q` and `q → r`, then `p → r`. I work backwards: to get `r` I need `q`, and to get `q` I need `p`.
- **`swap_args`**: a function that takes `p` then `q` can be fed in the other order.
- **`chain_minilib`**: the same fact as `chain`, but reusing minilib's own `imp_trans` instead of reproving it.

Axioms: none, for all five.

### 2. And, Or, Not, Iff

```lean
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
```

- **`and_swap`** and **`or_swap`**: this is `And.comm` and `Or.comm` from the assignment. For `∧`, `rcases` opens the pair into its two halves and `constructor` builds a new pair in the other order. For `∨`, `cases` splits into the two possible situations, and `left` / `right` picks which side to prove.
- **`and_comm_iff`**: the same fact written as `↔`. `constructor` makes one goal per direction, and both are `and_swap`.
- **`and_or_distrib`**: `p ∧ (q ∨ r)` is the same as `(p ∧ q) ∨ (p ∧ r)`, like distributing multiplication over addition. minilib proves a version with excluded middle, but plain case analysis is enough, so mine needs no axiom.
- **`not_or_iff`**: De Morgan's law. "Not (p or q)" means "not p and not q". A goal `¬ p` is secretly `p → False`, so `intro` works on it.

Axioms: none, for all five.

### 3. False, contradiction, and classical logic

```lean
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
```

- **`from_false`**: from a proof of `False`, anything follows. `exfalso` swaps whatever the goal was for `False`.
- **`both_ways`**: if I hold both `p` and `¬ p`, I can prove anything. `contradiction` finds the clash by itself.
- **`contra`**: the contrapositive. If `p → q`, then `¬ q → ¬ p`.
- **`dne'`** and **`dne_core`**: double negation elimination, `¬¬p → p`. This one is *not* provable from the plain rules. Lean has to be given a bit of classical logic. `dne'` borrows minilib's `Minilib.by_contra`, and `dne_core` uses core Lean's `by_cases`.
- **`not_and_to_or`**: the other De Morgan law, `¬(p ∧ q) → ¬p ∨ ¬q`. It splits on whether `p` holds, which is excluded middle.
- **`peirce`**: Peirce's law, `((p → q) → p) → p`. Another statement that's true in classical logic but can't be proved without excluded middle.

Axioms (this is where it gets interesting):

| Theorem | Axioms |
|---------|--------|
| `from_false`, `both_ways`, `contra` | none |
| `dne'`, `not_and_to_or`, `peirce` | `Minilib.em` |
| `dne_core` | `propext`, `Classical.choice`, `Quot.sound` |

I also learned that core Lean has no `by_contra` tactic (it comes from Mathlib), so I use `apply Minilib.by_contra` instead.

### 4. Quantifiers: ∀ and ∃

```lean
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
```

- **`add_zero_all`**: for every `n`, `n + 0 = n`. `intro n` picks an arbitrary `n`, and then Lean can see by computing that both sides are the same, so `rfl` works.
- **`exists_square_four`**: some number squares to 4. To prove an `∃`, you hand over a witness (here 2) and then prove the fact about it with `decide`.
- **`exists_weaken`**: if every `P` is a `Q`, and some `P` exists, then some `Q` exists. `obtain` opens the `∃` hypothesis to get the witness.
- **`forall_exists_bigger`**: every number has a bigger one (witness `n + 1`).
- **`not_exists_biggest`**: but there's no single number bigger than all numbers. The order of `∀` and `∃` changes the meaning completely, and this pair of theorems shows it. (If `m` were bigger than every `n`, take `n := m`.)
- **`not_exists_iff`**: "there is no `x` with `P x`" means "for every `x`, not `P x`".
- **`counterexample`**: if not everything has property `P`, then some `x` fails it. This direction is the classical one, because Lean can't build the failing `x` out of thin air. I reused minilib's `not_forall`.

Axioms: none, except `counterexample`, which uses `Minilib.em`.

### 5. Induction

```lean
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]
```

For every natural number `n`, `0 + n = n`. This looks obvious, but it isn't automatic. I tried `example (n : Nat) : 0 + n = n := rfl` and Lean said `Type mismatch`. The reason is that `+` is defined by recursion on its *second* argument, so `n + 0 = n` is true by definition and `0 + n = n` is not.

So I do induction on `n`, which gives two goals:
- **zero**: `0 + 0 = 0`, true by `rfl`.
- **succ**: assume `ih : 0 + k = k` and show `0 + (k + 1) = k + 1`. Rewriting with `Nat.add_succ` turns the left side into `(0 + k) + 1`, then `ih` turns that into `k + 1`.

`#print Week12.zero_add'` shows the proof is built from `Nat.recAux`, Lean's recursion principle for numbers. Induction is just recursion, in proof form. Axioms: none.

### 6. More induction (new in week 13)

```lean
theorem add_comm' (n m : Nat) : n + m = m + n := by
  induction m with
  | zero => simp
  | succ k ih => rw [Nat.add_succ, ih, Nat.succ_add]

theorem add_assoc' (a b c : Nat) : a + b + c = a + (b + c) := by
  induction c with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, Nat.add_succ, Nat.add_succ, ih]

theorem length_append' (a b : List α) : (a ++ b).length = a.length + b.length := by
  induction a with
  | nil => simp
  | cons x xs ih => simp [ih, Nat.add_right_comm]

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
```

In words: addition is commutative and associative for every natural number; the length of two lists glued together is the sum of their lengths; and `0+1+...+n` is `n(n+1)/2` (stated as `2 * sum = n(n+1)` to avoid division). Each one has the same shape as topic 5: prove the `zero` case, then prove the `succ` case *assuming* the statement for the smaller number (`ih`). Because every natural number is either `0` or `k+1`, those two cases cover all of them.

Axioms (from `axioms_output.txt`): `add_assoc'` none; `add_comm'` and `length_append'` use `propext`; `gauss` uses `propext` and `Quot.sound`. All are among the three standard axioms. They are introduced by the `simp`/`omega` tactics, not by anything I assumed. Note `gauss` defines `sumTo`, so its statement is only as meaningful as that definition; see the "does NOT guarantee" section.

---

## Why this counts as a COMPLETE proof

Four things together:

1. **The kernel checks the final term.** Lean has a small trusted core. Whatever I typed, however clever the tactics, what finally gets checked is the proof term, step by step, against the rules of type theory.
2. **No `sorry`.** `sorry` is a placeholder that makes Lean accept a hole in a proof. I searched the files with `grep` and found none. `lake build` printed no warning, error or `sorry` line (I checked with `grep`). A proof that used `sorry` would also show `sorryAx` in `#print axioms`, and none of mine do.
3. **`#print axioms` says what it all rests on.** Here is the summary for all 29 theorems: The table is just below the list.

   I want to be careful about the last row. `Minilib.em` is **not** one of the three standard axioms. It's an assumption the library declares on purpose (`axiom em (p : Prop) : p ∨ ¬ p`), so those four are really "proofs, assuming excluded middle". That's honest and expected for classical statements, but it isn't the same as needing nothing. minilib also declares axioms for the real numbers in `Minilib/Real.lean`; none of my proofs touch them.
4. **Nothing is skipped.** There's no "clearly" or "it's obvious" in Lean. Every step, even `0 + 0 = 0`, is a term the kernel accepts or rejects.

**Axiom summary for all 29 theorems:**

| Result | Theorems |
|--------|----------|
| no axioms at all | 21 of them (all the intuitionistic ones, all the quantifier proofs except `counterexample`, `zero_add'`, and `add_assoc'`) |
| `propext`, `Classical.choice`, `Quot.sound` (the three standard Lean axioms) | `dne_core` |
| `propext` only, or `propext` + `Quot.sound` (both standard; introduced by `simp`/`omega`) | `add_comm'`, `length_append'` (propext); `gauss` (propext, Quot.sound) |
| `Minilib.em` (minilib's own excluded-middle axiom) | `dne'`, `not_and_to_or`, `peirce`, `counterexample` |

## Tactics just build the term

`intro`, `apply`, `exact`, `cases`, `rcases`, `induction`, `rw`, `constructor`, `left`, `right`, `exfalso` and friends are not extra logic. They're a helper program that *writes the proof term for me*. For example `intro hp; exact hp` builds `fun hp => hp`. When the tactic block finishes, the kernel re-checks the whole term from scratch. So a buggy tactic can only fail to produce a proof. It can never sneak a false theorem through. `#print <theorem>` shows the term a tactic proof ended up as, which I used above for `modus_ponens` and `zero_add'`.

## What Lean does NOT guarantee

- **The statement has to be what I meant.** Lean checks the proof of exactly what I wrote. If I define something wrongly or state a weaker theorem than I intended, I get a perfectly valid proof of the wrong thing. The `0 + n` example above is a small version of this: it's easy to think two statements are the same when they aren't.
- **Axioms are trusted, not proved.** If an axiom were inconsistent, everything would become provable. That's why it matters to look at `#print axioms` and know what `Minilib.em` is.
- **The kernel and toolchain are software.** The kernel is small and carefully reviewed, but I'm trusting it.
- **I only proved small things.** 29 short facts. I built minilib and used some of its theorems, but I didn't verify minilib itself beyond that.

---

## How I installed and ran it

Lean and elan were already on this machine (the project pins Lean 4.36.0; elan also has 4.37.1 installed, unused here), so I did not re-install. For a fresh machine, the official one-liner on the [install manual](https://lean-lang.org/install/manual/) is `curl https://elan.lean-lang.org/elan-init.sh -sSf | sh`. I prefer to read the script first. It downloads the elan release from GitHub, needs no `sudo`, installs into `~/.elan` and adds a line to `~/.profile`:

```bash
curl -sSfL https://elan.lean-lang.org/elan-init.sh -o elan-init.sh
less elan-init.sh
sh elan-init.sh
source $HOME/.elan/env
lean --version
lake --version
```

Clone minilib next to this folder, pin it to the commit I tested, and build it:

```bash
cd ..
git clone https://github.com/ccc-lean/lean-minilib minilib_clone/lean-minilib
git -C minilib_clone/lean-minilib checkout 39d265d
cd minilib_clone/lean-minilib && lake build
```

Then build my proofs and print the axioms:

```bash
cd ../../my_proofs
lake build
lake env lean Axioms.lean
```

`lean-toolchain` pins Lean v4.36.0, and elan downloads it automatically.

## References

- [minilib Logic chapter](https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html). When I fetched it this session it returned a 404, so I learned the logic from minilib's source, `Minilib/Logic.lean`, and its `Examples/` folder instead.
- [用 Lean 學數學](https://cccbook.github.io/cccbook2026/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8%E6%95%B8%E5%AD%B8/) and [用 Lean 學 AI 數學證明](https://cccbook.github.io/cccbook2026/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8AI%E6%95%B8%E5%AD%B8%E8%AD%89%E6%98%8E/). I only got the landing pages with the table of contents (not the chapter text). Nothing there contradicts what I wrote above.

## How I used AI

I did this with Claude Code. Topics 1 to 5 are week 12's work (itself partly from an earlier run in my algorithms repo); in week 13 I copied the project, rebuilt it with `lake build`, added topic 6, and regenerated `axioms_output.txt`. The compiler and `#print axioms` were my judge: anything that compiled I trust, and the AI's claims about axioms I checked with Lean.
