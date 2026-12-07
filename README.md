# Verified RB-OKVS Random-Band Oblivious Key-Value Store for Blazing Fast PSI in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-rbokvs/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-rbokvs/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Blazing Fast PSI from Improved OKVS and Subfield VOLE* (RB-OKVS) by Gayathri Garimella, Mike Rosulek, and Jaspal Singh (30th ACM SIGSAC Conference on Computer and Communications Security — CCS 2023, pp. 2953–2967), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **RB-OKVS** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `O(w)` Contiguous Decode Locality (`RandomBandWindowLocality.lean`)**: Proves `Decode` evaluates strictly on the `w`-element slice `[s(k), s(k) + w)` independent of table size `m`.
- **Zero Global Fill-In Banded Elimination Bound (`BandedGaussianFillInBound.lean`)**: Proves `s_i ≤ s_j ≤ p < s_i + w` confines row-operation support width strictly below `2 * w` (`no `O(m)` spread!`).
- **Universal `R`-Module Decode Linearity (`LinearOKVSHomomorphism.lean`)**: Proves `decode (a • P + b • Q) = a * decode P + b * decode Q` on both member and non-member keys.
- **`w = 1` Same-Slot Linear Inconsistency & Unrandomized Free-Variable Leakage Counterexamples (`RBOKVSSoundnessExtractor.lean`)**: Machine-checks conflicting equations `P[s] = v1 ≠ v2` and `1.05 n` vs `2.40 n` size compaction.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| RB-OKVS's CCS'23 structural breakthrough (`replacing Paxos `2.4 n` graph-peeling OKVS and `O(n^3)` dense solvers with `(1 + ε) n = 1.05 n` narrow random bands!`!): mapping each key `k` via hash `(s(k), band(k))` to a row of length `m` whose non-zero entries lie **strictly inside `[s(k), s(k) + w)`** (`e.g. `w = 64` or `128` bits packed in `1–2` machine words!`), so `Decode(P, k)` touches **only `w` contiguous entries** instead of `m`! | `band_indicator_outside_window_vanishes`, `band_window_unit_sum`, `expansion_coefficient_ring`, `band_decode_touches_only_w_contiguous_entries_vs_full_m` | [`RandomBandWindowLocality.lean`](VerifiedRBOKVS/RandomBandWindowLocality.lean) |
| RB-OKVS's `O(n w^2)` / `O(n w / 64)` bit-packed encoding speed theorem: once the `n` rows are bucket-sorted by starting column `s(k₁) ≤ s(k₂) ≤ ... ≤ s(k_n)`, eliminating pivot column `p ≥ s(k_i)` between two rows that both contain `p` (`so `s(k_j) ≤ p < s(k_i) + w``) produces a row whose support lies inside `[s(k_i), max(s(k_i)+w, s(k_j)+w)) ⊆ [p, p + 2w)` — **bounding active elimination bandwidth strictly by `≤ 2w` (`zero `O(n^2)` dense fill-in!**)**! | `sorted_band_row_elimination_confines_support_within_2w`, `active_elimination_span_from_pivot_p_bounded_by_2w_minus_1`, `active_frontier_length_at_most_2w_minus_one` | [`BandedGaussianFillInBound.lean`](VerifiedRBOKVS/BandedGaussianFillInBound.lean) |
| Proving RB-OKVS's exact linearity property (`the sine qua non for VOLE-PSI!`!): `Decode(α • P + β • Q, k) = α * Decode(P, k) + β * Decode(Q, k)` across every key `k` (`whether `k` was in the encoded dictionary `Y` or NOT!`), and zero-leakage uniform output `P` whenever uncommitted free columns are padded with uniform field elements! | `bandDecode_linear_combination`, `bandDecode_sub`, `bandDecode_add` | [`LinearOKVSHomomorphism.lean`](VerifiedRBOKVS/LinearOKVSHomomorphism.lean) |
| TWO CCS'23 counterexamples: (1) **Width-`1` Single-Column Band Collision Rank Failure (`When `w = 1`, Any Two Keys Hashing to the Same Start `s(k_1) = s(k_2)` With `v_1 ≠ v_2` Yield `P[s] = v_1` and `P[s] = v_2` — an Inconsistent Linear System With Birthday Failure Probability `≈ 1` at `m = 1.05 n`!`)**, and (2) **Deterministic Zero-Padding of Free Non-Pivot Columns Leaks Key-Set Band Footprint (`Leaving Free Variables `P[free] = 0` Reveals Empty Band Gaps in `P`!)**. | `uniform_128_bit_zero_is_rare`, `width_one_band_collision_makes_linear_system_unsolvable`, `zero_free_column_distinguishes_untouched_gap_from_uniform` | [`RBOKVSSoundnessExtractor.lean`](VerifiedRBOKVS/RBOKVSSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Sorting Rows by Band Start `s(k)` Prevents Gaussian Elimination From Turning Sparse Rows Dense! ([`BandedGaussianFillInBound.lean`](VerifiedRBOKVS/BandedGaussianFillInBound.lean))**:
   - **Open Problem During Verification**: In general sparse matrices, Gaussian elimination suffers catastrophic `O(n^2)` *fill-in*! Why doesn't RB-OKVS suffer fill-in?
   - **Our Solution**: Every row is already contiguous inside `[s_i, s_i + w)`. When rows are sorted by `s_i`, any lower row `j > i` sharing pivot `p ∈ [s_i, s_i + w)` must start at `s_j ≤ p < s_i + w`, so its rightmost non-zero index is `< s_j + w ≤ p + w < s_i + 2w`! The active frontier NEVER exceeds `2w` columns!
2. **Why Free Non-Pivot Columns of `P` MUST Be Sampled Uniformly at Random ([`RBOKVSSoundnessExtractor.lean`](VerifiedRBOKVS/RBOKVSSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Since `m = 1.05 n > n`, there are `m - n = 0.05 n` free columns in `M · P = v`. Can the encoder simply set free variables to `0` for speed?
   - **Our Solution**: **Only if `P` is immediately masked by VOLE `D = P - A`!** For standalone *obliviousness* of `P` itself (the `'O'` in OKVS!), setting free columns to `0` leaks which columns had no pivot (`revealing empty hash intervals of `Y``); filling free columns uniformly makes `P` statistically uniform whenever `M` has full row rank `n`!

## Scope

This repository mechanizes RB-OKVS's `w`-contiguous band decode locality, `< 2w` sorted-band Gaussian elimination fill-in bound, universal `R`-linear `Decode` homomorphism, and `w = 1` collision inconsistency / zero-free-column non-obliviousness counterexamples.

## Axiom Audit

[`VerifiedRBOKVS/Audit/Axioms.lean`](VerifiedRBOKVS/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedRBOKVS/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_rbokvs,
  author       = {Xu, Hao},
  title        = {{Verified RB-OKVS}: A {Lean~4} Formalization of Narrow Width-`w` Random-Band Row Structure (`row(k)` Non-Zero Exclusively Inside Contiguous Window `[start(k), start(k) + w)` Over `m = (1 + ε) n` Columns), `O(n w)` Sorted-Start Banded Gaussian Elimination Avoiding `O(n^2)` Fill-In, Exact Linear Inner-Product `Decode(P, k) = v_k` Homomorphism Required by VOLE-PSI, and Under-Sized Band `w = 1` Birthday Row-Collision Singular System Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-rbokvs}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Blazing Fast PSI from Improved OKVS and Subfield VOLE* (RB-OKVS) by Gayathri Garimella, Mike Rosulek, and Jaspal Singh (30th ACM SIGSAC Conference on Computer and Communications Security — CCS 2023, pp. 2953–2967). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
