import A210642

/- Kernel-checked bridge from a packed certificate to the least modulus.
   All arithmetic is on naturals. We use the divisors definition of prime
   so the file needs only the original module and the Lean standard library. -/
namespace MathForge.A210642.Certificate

def Prime (p : Nat) : Prop :=
  1 < p ∧ ∀ d, d ∣ p → d = 1 ∨ d = p

def Separates (n m : Nat) : Prop :=
  1 < m ∧ ∀ k, 0 < k → k < n → factorial k % m ≠ factorial n % m

def Least (n m : Nat) : Prop :=
  Separates n m ∧ ∀ d, Separates n d → m ≤ d

theorem factor_dvd {a k : Nat} (ha : 0 < a) (hk : a ≤ k) : a ∣ factorial k := by
  induction k with
  | zero => omega
  | succ k ih =>
    rw [factorial]
    by_cases h : a = k + 1
    · rw [h]
      exact Nat.dvd_mul_left _ _
    · exact Nat.dvd_mul_right_of_dvd (ih (by omega)) _

theorem two_dvd {a b k : Nat} (ha : 0 < a) (hab : a < b) (hk : b ≤ k) :
    a * b ∣ factorial k := by
  induction k with
  | zero => omega
  | succ k ih =>
    rw [factorial]
    by_cases h : b = k + 1
    · rw [h]
      exact Nat.mul_dvd_mul (factor_dvd ha (by omega)) (Nat.dvd_refl _)
    · exact Nat.dvd_mul_right_of_dvd (ih (by omega)) _

theorem composite_dvd {a b n : Nat} (hn : 7 ≤ n) (ha : 1 < a) (hb : 1 < b)
    (h : a * b < 2 * n) : a * b ∣ factorial (n - 1) := by
  have ha' : a < n := by
    have := Nat.mul_le_mul_left a hb
    omega
  have hb' : b < n := by
    have := Nat.mul_le_mul_right b ha
    omega
  by_cases eq : a = b
  · subst b
    have h2 : 2 * a < n := by
      by_cases h4 : 4 ≤ a
      · have := Nat.mul_le_mul_right a h4
        omega
      · omega
    exact Nat.dvd_trans (Nat.mul_dvd_mul (Nat.dvd_refl a) (Nat.dvd_mul_left a 2))
      (two_dvd (by omega) (by omega) (by omega))
  · by_cases hab : a < b
    · exact two_dvd (by omega) hab (by omega)
    · rw [Nat.mul_comm]
      exact two_dvd (by omega) (by omega) (by omega)

/-- Every separating modulus below 2n is prime. -/
theorem small_prime {n m : Nat} (hn : 7 ≤ n) (hm : Separates n m)
    (h : m < 2 * n) : Prime m := by
  have one := hm.1
  refine ⟨one, ?_⟩
  rintro d ⟨b, rfl⟩
  by_cases h1 : d = 1
  · exact Or.inl h1
  by_cases h2 : b = 1
  · exact Or.inr (by simp [h2])
  have hd : 1 < d := by
    by_cases z : d = 0
    · simp [z] at one
    · omega
  have hb : 1 < b := by
    by_cases z : b = 0
    · simp [z] at one
    · omega
  have hdvd := composite_dvd hn hd hb h
  have hnext : d*b ∣ factorial n := by
    have id : factorial n = factorial (n-1) * n := by
      cases n with
      | zero => omega
      | succ k => rfl
    rw [id]
    exact Nat.dvd_mul_right_of_dvd hdvd n
  exact False.elim (hm.2 (n-1) (by omega) (by omega)
    ((Nat.mod_eq_zero_of_dvd hdvd).trans (Nat.mod_eq_zero_of_dvd hnext).symm))

theorem least_exists {n m : Nat} (h : Separates n m) : ∃ d, Least n d := by
  induction m using Nat.strongRecOn with
  | ind m ih =>
    by_cases h' : ∃ a, a < m ∧ Separates n a
    · obtain ⟨a, ha, hs⟩ := h'
      exact ih a ha hs
    · exact ⟨m, h, fun a hs => Nat.le_of_not_gt (fun ha => h' ⟨a, ha, hs⟩)⟩

theorem reduce {n : Nat} (hn : 7 ≤ n) (h : ∃ m, Separates n m ∧ m < 2*n) :
    ∃ d, Least n d ∧ Prime d ∧ d < 2*n := by
  obtain ⟨m, hs, hb⟩ := h
  obtain ⟨d, hd⟩ := least_exists hs
  have bound := Nat.lt_of_le_of_lt (hd.2 m hs) hb
  exact ⟨d, hd, small_prime hn hd.1 bound, bound⟩

/-- Triple of current residue, seen residues, covered indices. -/
def packed (m : Nat) : Nat → Nat × Nat × Nat
  | 0 => (1 % m, 0, 0)
  | n+1 =>
    let s := packed m n
    let x := s.1 * (n+1) % m
    (x, s.2.1 ||| 2^x, if 1 < m ∧ m < 2*(n+1) ∧ s.2.1.testBit x = false
                       then s.2.2 ||| 2^(n+1) else s.2.2)

theorem packed_residue (m n : Nat) : (packed m n).1 = factorial n % m := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change (packed m n).1 * (n+1) % m = factorial n * (n+1) % m
    rw [ih, Nat.mod_mul_mod]

theorem packed_seen (m n x : Nat) :
    (packed m n).2.1.testBit x = true ↔ x ∈ (scan m n).2 := by
  induction n with
  | zero => simp [packed, scan]
  | succ n ih =>
    change ((packed m n).2.1 ||| 2^((packed m n).1*(n+1)%m)).testBit x = true ↔
      x ∈ ((scan m n).1*(n+1)%m :: (scan m n).2)
    rw [Nat.testBit_or, Nat.testBit_two_pow, Bool.or_eq_true, decide_eq_true_eq,
        List.mem_cons, ih, packed_residue, residue_eq, or_comm, eq_comm (a := x)]

theorem marked {m n : Nat} (stop : Nat) (h : (packed m stop).2.2.testBit n = true) :
    Separates n m ∧ m < 2*n := by
  induction stop with
  | zero => simp [packed] at h
  | succ j ih =>
    simp only [packed] at h
    split at h
    · rename_i hi
      rw [Nat.testBit_or, Nat.testBit_two_pow, Bool.or_eq_true, decide_eq_true_eq] at h
      rcases h with old | rfl
      · exact ih old
      obtain ⟨hl, hu, miss⟩ := hi
      refine ⟨⟨hl, ?_⟩, hu⟩
      apply (fresh_iff m (j+1)).mp
      rw [fresh, Bool.not_eq_true', ← Bool.not_eq_true, List.contains_iff_mem,
          Nat.add_sub_cancel, ← packed_seen, residue_eq, factorial]
      rw [packed_residue, Nat.mod_mul_mod] at miss
      simp [miss]
    · exact ih h

def unionBits (N : Nat) : List Nat → Nat
  | [] => 0
  | m :: ms => (packed m (min N (m-1))).2.2 ||| unionBits N ms

theorem union_sound {N n : Nat} (ms : List Nat) (h : (unionBits N ms).testBit n = true) :
    ∃ m, Separates n m ∧ m < 2*n := by
  induction ms with
  | nil => simp [unionBits] at h
  | cons m ms ih =>
    rw [unionBits, Nat.testBit_or, Bool.or_eq_true] at h
    rcases h with h | h
    · exact ⟨m, marked _ h⟩
    · exact ih h

theorem from_union (ms : List Nat) (N n : Nat)
    (cert : (unionBits N ms ||| 127) = 2^(N+1)-1)
    (hn : 7 ≤ n) (hN : n ≤ N) :
    ∃ d, Least n d ∧ Prime d ∧ d < 2*n := by
  have bits := congrArg (fun v : Nat => v.testBit n) cert
  change (unionBits N ms ||| 127).testBit n = (2^(N+1)-1).testBit n at bits
  rw [Nat.testBit_or, Nat.testBit_two_pow_sub_one, decide_eq_true (by omega : n < N+1),
      Nat.testBit_lt_two_pow (by
        have := Nat.pow_le_pow_right (by decide : 0 < 2) hn
        omega : 127 < 2^n), Bool.or_false] at bits
  exact reduce hn (union_sound ms bits)

#print axioms reduce
#print axioms from_union

end MathForge.A210642.Certificate
