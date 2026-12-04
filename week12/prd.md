Use the /ponytail skill when coding. Consult /advisor when you hit a problem, when the task is done, and before each next step. Keep it simple, no over-engineering.

GOAL
Study Lean mathematical proofs using lean-minilib, then write a README.md explaining what Lean proves and why that counts as a complete proof.

REFERENCES (read these first)
- https://github.com/ccc-lean/lean-minilib/
- https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html
- https://cccbook.github.io/cccbook2026/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8AI%E6%95%B8%E5%AD%B8%E8%AD%89%E6%98%8E/
- https://cccbook.github.io/cccbook2026/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8%E6%95%B8%E5%AD%B8/
- Install: https://lean-lang.org/install/ and https://lean-lang.org/install/manual/

STEPS
1. Install Lean 4 via elan (follow the official install page; check the script before running it). Verify with `lean --version` and `lake --version`.
2. Clone lean-minilib into a new empty folder. Build it with `lake build`. Fix any build problem.
3. Read the Logic chapter and the two cccbook pages. Work through the minilib examples (logic: ∧ ∨ → ¬ ↔ ∀ ∃, and any proofs by induction/arithmetic it has).
4. Write a few small proofs of my own in a separate `my_proofs/` folder (not inside the cloned repo), e.g. And.comm, Or.comm, modus ponens, a simple ∀/∃ statement, and one induction proof (e.g. 0 + n = n). Each one must compile with no `sorry`.
5. For each proof, run `#print axioms <theorem>` and record the output.
6. Write README.md (in my_proofs/ root), in plain English, with:
   - What Lean is, in a few lines (proof assistant + programming language).
   - What a theorem is in Lean: a statement is a type, a proof is a term of that type (Curry-Howard: proposition = type, proof = program).
   - What each of my proofs actually proves, in plain words, with the Lean code next to it.
   - Why it counts as a COMPLETE proof: the small trusted kernel type-checks every proof term; no `sorry` allowed; `#print axioms` shows only the standard axioms (propext, Classical.choice, Quot.sound) or none; every step is checked mechanically, so nothing is skipped or "obvious".
   - How tactics (intro, apply, exact, cases, induction, simp...) just build the proof term, and the kernel re-checks the result.
   - What Lean does NOT guarantee (the statement itself must be what you meant; a wrong definition gives a correct proof of the wrong thing).
   - How to install and run it (commands).
   Be honest: only claim things you actually ran and saw compile.

RULES
- Put findings, questions and problems in .md files. Text replies to me: 1-2 lines saying which .md to read.
- Use /code-review-skill to review the Lean files and README before finishing.
- Use /security-audit to check the install and setup steps are safe, and fix anything that needs fixing.
- Git: if you commit, author as me (VinsOrl), no Claude co-author or attribution lines.
