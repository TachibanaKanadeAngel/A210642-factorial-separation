import Std

/-!
A list model of the first-occurrence test for https://oeis.org/A210642.
It proves the local predicate for any modulus. The C++ array
implementation is checked separately. Bridge.lean proves the packed union rule.
-/
namespace MathForge.A210642

def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => factorial n * (n + 1)

/-- The residue after n multiplications and the history, newest first.
    We start from 0! but do not insert its residue in the history. -/
def scan (m : Nat) : Nat → Nat × List Nat
  | 0 => (1 % m, [])
  | n + 1 =>
    let (r, seen) := scan m n
    let next := r * (n + 1) % m
    (next, next :: seen)

theorem residue_eq (m n : Nat) : (scan m n).1 = factorial n % m := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change (scan m n).1 * (n + 1) % m = factorial n * (n + 1) % m
    rw [ih, Nat.mod_mul_mod]

theorem mem_history (m n x : Nat) :
    x ∈ (scan m n).2 ↔ ∃ k, 0 < k ∧ k ≤ n ∧ x = factorial k % m := by
  induction n with
  | zero =>
    simp [scan]
    intro k hk hzero
    omega
  | succ n ih =>
    change x ∈ ((scan m n).1 * (n + 1) % m :: (scan m n).2) ↔ _
    rw [List.mem_cons, ih, residue_eq, Nat.mod_mul_mod]
    constructor
    · rintro (h | ⟨k, hk, hkn, hx⟩)
      · exact ⟨n + 1, Nat.succ_pos n, Nat.le_refl _, h⟩
      · exact ⟨k, hk, Nat.le_succ_of_le hkn, hx⟩
    · rintro ⟨k, hk, hkn, hx⟩
      by_cases h : k = n + 1
      · subst k
        exact Or.inl hx
      · exact Or.inr ⟨k, hk, by omega, hx⟩

/-- Test before insertion, as in the C++ checker. -/
def fresh (m n : Nat) : Bool :=
  !(scan m (n - 1)).2.contains (scan m n).1

theorem fresh_iff (m n : Nat) :
    fresh m n = true ↔
      ∀ k, 0 < k → k < n → factorial k % m ≠ factorial n % m := by
  rw [fresh, Bool.not_eq_true', ← Bool.not_eq_true, List.contains_iff_mem,
      mem_history, residue_eq]
  constructor
  · intro h k hk hkn heq
    exact h ⟨k, hk, by omega, heq.symm⟩
  · rintro h ⟨k, hk, hkn, heq⟩
    exact h k hk (by omega) heq.symm

example : ∀ k, 0 < k → k < 7 → factorial k % 13 ≠ factorial 7 % 13 :=
  (fresh_iff 13 7).mp (by decide)

-- 3! and 1! coincide modulo 5.
example : fresh 5 3 = false := by decide

#print axioms fresh_iff

end MathForge.A210642
