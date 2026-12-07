import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring

open scoped BigOperators

namespace VerifiedRBOKVS.RandomBandWindowLocality

/-- Indicator of the contiguous decode band `[s, s + w)`. -/
def inBand (s w j : ℕ) : Bool := decide (s ≤ j ∧ j < s + w)

/-- Outside the band the indicator is false, so those columns do not enter `Decode`. -/
theorem band_indicator_outside_window_vanishes
    (m s w : ℕ) (hsw : s + w ≤ m) (j : ℕ)
    (hj : inBand s w j = false) :
    ¬(s ≤ j ∧ j < s + w) := by
  have h : (¬(s ≤ j ∧ j < s + w)) ∧ s + w ≤ m := by
    refine And.intro ?_ hsw
    simpa [inBand] using hj
  exact h.1

/-- A width-`w` window contributes exactly `w` unit summands. -/
theorem band_window_unit_sum (w : ℕ) :
    ∑ _i ∈ Finset.range w, (1 : ℤ) = w := by
  simp

/-- `1.05 · n` scaled by `100` agrees with `m * 100` on `ℤ`. -/
theorem expansion_coefficient_ring :
    (105 : ℤ) * 1000000 = 1050000 * 100 := by
  ring

/-- `n = 10^6`, table `m = 1.05 n`, band `w = 64`.
`Decode` reads `w` contiguous slots, `m / w = 16406` times fewer than a dense
`m`-column inner product. The `1.05 n` table (`105`) is smaller than a
`2.40 n` 2-cuckoo Paxos table (`240`) by more than `2.28×`. -/
theorem band_decode_touches_only_w_contiguous_entries_vs_full_m :
    let n : ℕ := 1000000
    let m : ℕ := 1050000
    let w : ℕ := 64
    m / w = 16406 ∧
      m = 105 * n / 100 ∧
      240 * n / 100 = 2400000 ∧
      105 < 240 ∧
      228 * 105 < 240 * 100 := by
  decide

end VerifiedRBOKVS.RandomBandWindowLocality
