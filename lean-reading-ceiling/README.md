# The reading ceiling, epistatic memory, and four-point certificate (`lean-reading-ceiling/`)

Nine Lean 4 modules (**238 theorems and lemmas**) behind Theorem 5.11, Proposition 5.12 and Proposition 5.13 of Paper I (v3), the epistatic-clock and fixed-preference logarithmic-depth results of Paper II (v6, §§2.1, 2.4 & Appendix A Table 3), and the distribution-free four-point family certificate ([`LEDGER.md`](../LEDGER.md) `F23` & [`registrations/drafts/DRAFT_PREREG34_r232_lead_and_certificate.md`](../registrations/drafts/DRAFT_PREREG34_r232_lead_and_certificate.md)).

All nine modules compile under the pinned toolchain (`leanprover/lean4:v4.34.0-rc1`) and Mathlib revision (`51c80a99cdb5`), contain zero `sorry` outside `Challenges/`, and depend strictly on `{propext, Classical.choice, Quot.sound}` (`axcheck/AxiomCheck.lean`). Together with `lean-modules/` (11 modules, 179 theorems) and `lean-closed-loop/` (5 modules, 196 theorems), the repository comprises **25 proved Lean 4 modules and 613 theorems and lemmas**.

| Module | Theorems & Lemmas | Content | Headline declarations |
| --- | ---: | --- | --- |
| `ReadingCeiling.lean` | 36 | Signal-to-coincidence shape; `r <= tau/(2t)` at every rate; Gaussian, 2-letter, and symmetric `q`-letter bounds | `shape`, `tie_le`, `ou_reading_ceiling`, `q_reading_ceiling` |
| `RoomReadingBranching.lean` | 41 | Finite-space testing inequality; independent sites; 2-letter skewed preference; Gaussian broadcast recursion & threshold | `every_reader_independent`, `noise_bounded`, `noise_unbounded`, `two_letter_every_reader` |
| `NoisyReader.lean` | 10 | Gaussian coordinate read through observation noise: interior optimum in `(exp(-1/2), 1)`, comparative statics, ceiling | `best_retention`, `balanced_mono`, `gap_le`, `noisy_ceiling` |
| `CladeWeld.lean` | 5 | Reading and branching joined: a clade of unlimited age reads no better than one tip `h/(b-1)` below its root | `tieClade_eq_noisy`, `clade_reads_as_one_tip`, `binary_clade_reads_as_one_tip` |
| `EqualInput.lean` | 47 | Felsenstein equal-input model, arbitrary finite alphabet and letter frequencies, through to the error of every reader | `harmonic_ceiling`, `alphabet_ceiling`, `every_reader_any_alphabet` |
| `QLetter.lean` | 38 | Symmetric `q`-letter Markov chain on a quartet summed over `q^4` leaf patterns in closed form | `klq_closed`, `klq_eq_qInfo`, `q_letter_chain_ceiling` |
| `Memory.lean` | 33 | Fixed-preference Kimura meeting rate `K(d)+K(-d) >= 2`, time-varying forgetting, epistatic pair slow clock & reversal laws | `two_le_K_add`, `letters_forget_schedule`, `pair_clock`, `pair_clock_slow`, `fixed_reversal`, `fixed_plateau`, `moving_reversal_lt_half` |
| `MemoryDepth.lean` | 11 | Every-reader `O(log L)` depth ceiling across `L` independent fixed-preference sites | `fixed_preferences_every_reader`, `fixed_preferences_depth` |
| `Certificate.lean` | 17 | Distribution-free self-normalized group vote certificate, linkage invariance, and 2nd-order 4-point rate-bias cancellation | `certificate`, `reader_error`, `reader_error_delta`, `linked_sites_count_once`, `twoWay_bias`, `fourPoint_bias` |

## Verification

```bash
./lean-reading-ceiling/ci.sh
```

`ci.sh` builds all nine proved modules, verifies via `axcheck/AxiomCheck.lean` (`axcheck/ReadingCeiling_axioms.log`) that every declaration uses only `{propext, Classical.choice, Quot.sound}`, checks `check_sorry.py`, and verifies `238 = 238 = 238` statement parity against `Challenges/`.

## Scope

`EqualInput.lean` covers equal-input (Felsenstein 1981) substitution on a four-leaf tree with equal pendant edges and an internal branch no longer than them. Whether the all-pairs harmonic-mean ceiling extends to every reversible Markov chain is stated as Open Problem 4 of Paper I (where the sharper "bundle of independent Gaussian relaxation coordinates" conjecture is refuted by 0.5% on a 3-state `5:1:5` line chain).
