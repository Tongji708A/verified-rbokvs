import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Basic
import Mathlib.Tactic.Ring

namespace VerifiedRBOKVS.LinearOKVSHomomorphism

/-- Dot product of a width-`w` band row with a value slice. -/
def bandDecode {R : Type*} [CommRing R] {w : ℕ} (band : Fin w → R) (slice : Fin w → R) : R :=
  Finset.univ.sum (fun j => band j * slice j)

/-- `Decode` is `R`-linear in the encoded slice for every key band. -/
theorem bandDecode_linear_combination
    {R : Type*} [CommRing R] {w : ℕ}
    (band P Q : Fin w → R) (a b : R) :
    bandDecode band (fun j => a * P j + b * Q j) =
      a * bandDecode band P + b * bandDecode band Q := by
  unfold bandDecode
  simp only [mul_add, Finset.sum_add_distrib, Finset.mul_sum]
  congr 1 <;> refine Finset.sum_congr rfl (fun j _ => by ring)

/-- `Decode` preserves differences of slices. -/
theorem bandDecode_sub
    {R : Type*} [CommRing R] {w : ℕ}
    (band P Q : Fin w → R) :
    bandDecode band (fun j => P j - Q j) =
      bandDecode band P - bandDecode band Q := by
  unfold bandDecode
  rw [← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl (fun j _ => by ring)

/-- `Decode` preserves sums of slices. -/
theorem bandDecode_add
    {R : Type*} [CommRing R] {w : ℕ}
    (band P Q : Fin w → R) :
    bandDecode band (fun j => P j + Q j) =
      bandDecode band P + bandDecode band Q := by
  have h := bandDecode_linear_combination band P Q (1 : R) (1 : R)
  simpa using h

end VerifiedRBOKVS.LinearOKVSHomomorphism
