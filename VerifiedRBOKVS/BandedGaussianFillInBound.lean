import Mathlib.Tactic.Linarith

namespace VerifiedRBOKVS.BandedGaussianFillInBound

/-- Sorted-start banded elimination: row `i` lives in `[si, si + w)` and a later
row `j` (`si ≤ sj`) shares pivot column `p` inside both bands. Their combined
support therefore stays inside `[si, si + 2w)`. The shared pivot pins `sj`
inside `[si, si + w)`, so the later window cannot run off to column `n`. -/
theorem sorted_band_row_elimination_confines_support_within_2w
    (si sj p c w : ℕ)
    (hw : 0 < w)
    (hs : si ≤ sj)
    (hpi : si ≤ p ∧ p < si + w)
    (hpj : sj ≤ p ∧ p < sj + w)
    (hc : (si ≤ c ∧ c < si + w) ∨ (sj ≤ c ∧ c < sj + w)) :
    si ≤ c ∧ c < si + 2 * w := by
  have hpos : 1 ≤ w := hw
  omega

/-- From the shared pivot `p`, every surviving column of either band is strictly
fewer than `2w` steps ahead: `c - p < 2w` (equivalently the active frontier
has length at most `2w - 1`). -/
theorem active_elimination_span_from_pivot_p_bounded_by_2w_minus_1
    (si sj p c w : ℕ)
    (hs : si ≤ sj)
    (hpj : sj ≤ p)
    (hpi : p < si + w)
    (hc : p ≤ c)
    (hband : c < si + w ∨ c < sj + w) :
    c - p < 2 * w := by
  omega

/-- The strict span `c - p < 2w` is the closed active-frontier length
`c - p ≤ 2w - 1` once the band width is positive. -/
theorem active_frontier_length_at_most_2w_minus_one
    (si sj p c w : ℕ)
    (hw : 0 < w)
    (hs : si ≤ sj)
    (hpi : si ≤ p ∧ p < si + w)
    (hpj : sj ≤ p ∧ p < sj + w)
    (hc : p ≤ c)
    (hband : (si ≤ c ∧ c < si + w) ∨ (sj ≤ c ∧ c < sj + w)) :
    c - p ≤ 2 * w - 1 := by
  have hspan : c - p < 2 * w :=
    active_elimination_span_from_pivot_p_bounded_by_2w_minus_1 si sj p c w hs hpj.1 hpi.2 hc
      (Or.elim hband (fun h => Or.inl h.2) (fun h => Or.inr h.2))
  have hpos : 1 ≤ w := hw
  omega

end VerifiedRBOKVS.BandedGaussianFillInBound
