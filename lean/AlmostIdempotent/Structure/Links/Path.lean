/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links.Polarization
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Tactic.Module

/-!
# Products along a four-vertex path

## Implementation notes

At the union of the first two vertices the first edge has eigenvalue one and the last
edge has eigenvalue zero. Commuting this multiplier past the two inputs bounds their
product. Fully polarizing the Jordan identity then bounds their multiplier commutator.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

include d in
/-- Full polarization of the cubic at two contractions and a partial sum. -/
private theorem fullPolar (p a c : A) (hp : ‖p‖ ≤ 1.25) (ha : ‖a‖ ≤ 1) (hc : ‖c‖ ≤ 1) :
    let C := commutator m
    ‖C p (m a c) + C a (m p c) + C c (m p a)‖ ≤ 100 * h := by
  let C := commutator m
  let J := fun x ↦ C x (m x x)
  have hid : C p (m a c) + C a (m p c) + C c (m p a) = (1 / 2 : ℝ) •
      (J (p + a + c) - J (p + a) - J (a + c) - J (p + c) + J p + J a + J c) := by
    simp only [J, map_add, LinearMap.add_apply, d.algebra.comm a p, d.algebra.comm c p,
      d.algebra.comm c a]
    module
  have H (x : A) (hx : ‖x‖ ≤ 3.25) : ‖J x‖ ≤ 35 * h := by
    have H' := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) hx 3) d.nonneg
    linarith [jordanBound d x, d.nonneg]
  have H' (x : A) (hx : ‖x‖ ≤ 1.25) : ‖J x‖ ≤ 2 * h := by
    have H' := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) hx 3) d.nonneg
    linarith [jordanBound d x, d.nonneg]
  have hpa := norm_add_le p a
  change ‖C p _ + C a _ + C c _‖ ≤ _
  rw [hid, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  have Hb : ‖J (p + a + c) - J (p + a) - J (a + c) - J (p + c) + J p + J a + J c‖ ≤
      (((((35 * h + 35 * h) + 35 * h) + 35 * h) + 2 * h) + 2 * h) + 2 * h := by
    refine (norm_add_le ..).trans (add_le_add ?_ (H' _ (by linarith)))
    refine (norm_add_le ..).trans (add_le_add ?_ (H' _ (by linarith)))
    refine (norm_add_le ..).trans (add_le_add ?_ (H' _ hp))
    refine (norm_sub_le ..).trans (add_le_add ?_ (H _ (by linarith [norm_add_le p c])))
    refine (norm_sub_le ..).trans (add_le_add ?_ (H _ (by linarith [norm_add_le a c])))
    exact (norm_sub_le ..).trans (add_le_add (H _ (by linarith [norm_add_le (p + a) c]))
      (H _ (by linarith)))
  linarith [d.nonneg]

/-- At complementary eigenvalues, the two endpoint multipliers almost commute. -/
private theorem oppositeComm (S : Finset (Fin r)) (a c : A) (ha : ‖a‖ = 1) (hc : ‖c‖ = 1)
    (hpa : ‖m (d.p S) a - a‖ ≤ 2 * grid h) (hpc : ‖m (d.p S) c‖ ≤ grid h) :
    ‖commutator m c a‖ ≤ 3000 * grid h := by
  let C := commutator m
  let p := d.p S
  have hp : ‖p‖ ≤ 1.25 := by linarith [d.p_norm_le S, d.distortion_le]
  have hs := d.nonneg.trans (gridBounds d).1
  have h₁ := endpointComm d S a ha 1 (Or.inr rfl)
  have h₂ := endpointComm d S c hc 0 (Or.inl rfl)
  rw [one_smul] at h₁
  rw [zero_smul, sub_zero] at h₂
  have H₁ := (C p a).le_opNorm c
  have H₂ := (C p c).le_opNorm a
  rw [hc, mul_one] at H₁
  rw [ha, mul_one] at H₂
  have hac : ‖m a c‖ ≤ 80 * grid h := by
    have hid : m a c = (C p a c - C p c a) + m a (m p c) - m c (m p a - a) := by
      change _ = (m p (m a c) - m a (m p c) - (m p (m c a) - m c (m p a))) + _ - _
      rw [map_sub, d.algebra.comm c a]
      abel
    have Ha := mulBound d a (m p c)
    have Hc := mulBound d c (m p a - a)
    rw [ha] at Ha
    rw [hc] at Hc
    rw [hid]
    linarith [norm_sub_le (C p a c) (C p c a), norm_add_le (C p a c - C p c a) (m a (m p c)),
      norm_sub_le (C p a c - C p c a + m a (m p c)) (m c (m p a - a))]
  have hid : C c a = (C p (m a c) + C a (m p c) + C c (m p a)) -
      (C p (m a c) + C a (m p c)) - C c (m p a - a) := by rw [map_sub]; abel
  have H₃ : ‖C p (m a c)‖ ≤ 3 * 1.25 * (80 * grid h) := (commBound d ..).trans (by gcongr)
  have H₄ := commBound d a (m p c)
  have H₅ := commBound d c (m p a - a)
  rw [ha] at H₄
  rw [hc] at H₅
  change ‖C c a‖ ≤ _
  rw [hid]
  linarith [norm_sub_le (C p (m a c) + C a (m p c) + C c (m p a) -
    (C p (m a c) + C a (m p c))) (C c (m p a - a)), norm_add_le (C p (m a c)) (C a (m p c)),
    norm_sub_le (C p (m a c) + C a (m p c) + C c (m p a)) (C p (m a c) + C a (m p c)),
    fullPolar d p a c hp ha.le hc.le, (gridBounds d).1]

/-- The nonincident edge multiplier commutator, homogeneous in both edge vectors. -/
theorem pathComm {i j k l : Fin r} (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l)
    (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l) (a : d.E {i} {j}) (c : d.E {k} {l}) :
    ‖commutator m (c : A) a‖ ≤ 3000 * grid h * ‖a‖ * ‖c‖ := by
  by_cases ha : a = 0
  · simp [ha]
  by_cases hc : c = 0
  · simp [hc]
  let x := NormedSpace.normalize a
  let z := NormedSpace.normalize c
  have hx : ‖x‖ = 1 := NormedSpace.norm_normalize ha
  have hz : ‖z‖ = 1 := NormedSpace.norm_normalize hc
  obtain ⟨hp, hq, _⟩ := mixedAction d {i} {j} ∅ (by simpa using hij) (by simp) (by simp) x
  rw [hx, mul_one] at hp hq
  have hpx : ‖m (d.p {i, j}) x - (x : A)‖ ≤ 2 * grid h := by
    have hid : m (d.p {i, j}) x - (x : A) = (m (d.p {i}) x - (1 / 2 : ℝ) • (x : A)) +
        (m (d.p {j}) x - (1 / 2 : ℝ) • (x : A)) := by
      simp only [pairSum d hij, map_add, LinearMap.add_apply]
      module
    rw [hid]
    exact (norm_add_le ..).trans (by linarith)
  have hpz := (mixedAction d {k} {l} {i, j} (by simpa using hkl)
    (by simp [Ne.symm hik, Ne.symm hjk]) (by simp [Ne.symm hil, Ne.symm hjl]) z).2.2
  rw [hz, mul_one] at hpz
  have H := oppositeComm d {i, j} x z hx hz hpx hpz
  have heq : commutator m (c : A) a = (‖a‖ * ‖c‖) • commutator m (z : A) x := by
    have ha' : (a : A) = ‖a‖ • (x : A) :=
      congrArg Subtype.val (NormedSpace.norm_smul_normalize a).symm
    have hc' : (c : A) = ‖c‖ • (z : A) :=
      congrArg Subtype.val (NormedSpace.norm_smul_normalize c).symm
    conv_lhs => rw [hc', ha']
    simp [smul_smul]
  rw [heq, norm_smul, Real.norm_of_nonneg (mul_nonneg (norm_nonneg _) (norm_nonneg _))]
  linarith [mul_le_mul_of_nonneg_left H (mul_nonneg (norm_nonneg a) (norm_nonneg c))]

end AlmostIdempotent.N2.Links
