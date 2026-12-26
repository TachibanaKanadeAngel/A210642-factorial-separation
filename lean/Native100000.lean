import Bridge

/- Optional larger check using the Lean compiler. See Split10000.lean
   for a separately kernel-evaluated certificate with no native_decide. -/
namespace MathForge.A210642.Certificate.Implementation
set_option maxRecDepth 200000
set_option maxHeartbeats 200000000
set_option exponentiation.threshold 200000
def witnesses : List Nat := [13, 17, 19, 23, 29, 37, 41, 53, 59, 61, 79, 107, 139, 149, 191, 223, 263, 269, 367, 379, 503, 509, 619, 743, 811, 983, 1033, 1049, 1451, 1613, 1657, 1901, 1913, 2087, 2647, 3061, 3083, 3527, 3643, 3719, 4027, 4481, 5701, 6211, 6917, 7177, 7621, 7841, 7919, 8923, 11173, 11239, 12281, 12433, 13963, 15299, 15497, 16567, 16691, 20509, 22343, 23677, 25919, 26627, 28477, 29873, 30389, 34583, 36527, 36997, 46573, 47387, 49523, 51577, 52837, 54331, 62731, 63521, 68351, 73309, 83561, 84691, 94649, 103613, 103837, 109883, 113591, 118633, 126041, 126989, 133979, 135977, 167879]
theorem finite100000 (n : Nat) (hn : 7 ≤ n) (hN : n ≤ 100000) :
    ∃ d, Least n d ∧ Prime d ∧ d < 2*n :=
  from_union witnesses 100000 n (by native_decide) hn hN

#print axioms finite100000
end MathForge.A210642.Certificate.Implementation
