import Bridge

/-! Exact values before the uniform small-composite bound applies.
    A witness at m and a failed test at every 2 ≤ d < m prove minimality. -/
namespace MathForge.A210642.Certificate

theorem least_of_checks (n m : Nat) (hm : 1 < m)
    (ok : fresh m n = true)
    (prev : (List.range m).all (fun d => decide (d ≤ 1) || !fresh d n) = true) :
    Least n m := by
  refine ⟨⟨hm, (fresh_iff m n).mp ok⟩, ?_⟩
  intro d hd
  apply Nat.le_of_not_gt
  intro lt
  have fail := List.all_eq_true.mp prev d (List.mem_range.mpr lt)
  have hit := (fresh_iff d n).mpr hd.2
  have hgt := hd.1
  simp [hit, Nat.not_le_of_lt hgt] at fail

theorem small_exact :
    Least 1 2 ∧ Least 2 2 ∧ Least 3 3 ∧ Least 4 4 ∧ Least 5 5 ∧ Least 6 9 := by
  exact ⟨least_of_checks _ _ (by decide) (by decide +kernel) (by decide +kernel),
    least_of_checks _ _ (by decide) (by decide +kernel) (by decide +kernel),
    least_of_checks _ _ (by decide) (by decide +kernel) (by decide +kernel),
    least_of_checks _ _ (by decide) (by decide +kernel) (by decide +kernel),
    least_of_checks _ _ (by decide) (by decide +kernel) (by decide +kernel),
    least_of_checks _ _ (by decide) (by decide +kernel) (by decide +kernel)⟩

#print axioms small_exact

end MathForge.A210642.Certificate
