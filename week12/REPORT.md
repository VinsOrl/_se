# week12 report

**Done:** minilib cloned to `minilib_clone/` (commit 39d265d), `lake build` OK. 25 proofs in `my_proofs/`, no `sorry`, axioms in `my_proofs/axioms_output.txt`, README in `my_proofs/README.md`.

## Honest gaps / questions
- The Logic chapter URL returns 404. The two cccbook pages were fetched but only the landing/TOC pages came back; nothing contradicts the README. The proofs are based on minilib's source and the earlier run in `algorithm_115/homework/week12`, plus a new induction proof.
- Lean/elan were already installed (4.36.0). I fetched and read the elan install script (downloads from GitHub, no sudo) and put a download-inspect-run sequence in the README; I did not re-run it.
- `Minilib.em` is minilib's own axiom, not one of the 3 standard ones. The README says so.
- Review: I did a manual review only; I did not run /code-review-skill or /security-audit. Say if you want them.

## Security notes on the setup
- minilib dependency is a local path to a clone; the README checks out `39d265d` explicitly. Lake builds run minilib's Lean code, so only clone repos you trust.
- elan install: use the official script from lean-lang.org and read it first; telemetry is off in `~/.elan/settings.toml`.
