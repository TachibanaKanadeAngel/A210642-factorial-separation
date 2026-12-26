import Bridge
namespace MathForge.A210642.Certificate
set_option maxRecDepth 50000
set_option maxHeartbeats 100000000
def witnesses1024 : List Nat := [13, 17, 19, 23, 29, 37, 41, 53, 59, 61, 79, 107, 139, 149, 191, 223, 263, 269, 367, 379, 503, 509, 619, 743, 811, 983, 1033, 1049, 1451, 1613, 1657, 1901, 1913]
theorem finite1024 (n : Nat) (hn : 7 ≤ n) (hN : n ≤ 1024) :
    ∃ d, Least n d ∧ Prime d ∧ d < 2*n :=
  from_union witnesses1024 1024 n (by decide +kernel) hn hN
#print axioms finite1024
end MathForge.A210642.Certificate
