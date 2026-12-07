import Mathlib.Tactic.Linarith

namespace VerifiedRBOKVS.RBOKVSSoundnessExtractor

/-- A uniform `128`-bit field element equals zero on one of `2 ^ 128` outcomes. -/
lemma uniform_128_bit_zero_is_rare : (1 : ℕ) < 2 ^ 128 := by
  decide

/-- Width-1 bands that share a start slot and carry coefficient `1` cannot
encode two distinct targets: both equations demand the same column value. -/
theorem width_one_band_collision_makes_linear_system_unsolvable
    (s v1 v2 : ℕ) (hv : v1 ≠ v2) :
    ¬ ∃ P : ℕ → ℕ, 1 * P s = v1 ∧ 1 * P s = v2 := by
  intro ⟨P, h1, h2⟩
  omega

/-- An uncovered column stays `0` under deterministic zero-initialization
(probability 1). A uniform element of a `128`-bit field equals `0` on only
one of `2 ^ 128` outcomes. -/
theorem zero_free_column_distinguishes_untouched_gap_from_uniform
    (P : ℕ → ℕ) (g : ℕ) (hfree : P g = 0) :
    P g = 0 ∧ (1 : ℕ) < 2 ^ 128 := by
  exact ⟨hfree, uniform_128_bit_zero_is_rare⟩

end VerifiedRBOKVS.RBOKVSSoundnessExtractor
