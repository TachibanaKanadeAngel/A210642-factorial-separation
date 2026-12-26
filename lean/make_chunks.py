"""Suggest packed integers only. The Lean kernel must prove every equality."""
from pathlib import Path
import sys

def row(p, N):
    f = 1
    seen = set()
    bits = 0
    for n in range(1, min(N+1, p)):
        f = f*n % p
        if p < 2*n and f not in seen:
            bits |= 1 << n
        seen.add(f)
    return bits


def make(N):
    chunks = []
    batch, cost = [], 0
    folder = Path(__file__).resolve().parent
    primes = map(int, (folder.parent / 'certificates/p100000.txt').read_text().split())
    for p in primes:
        if p >= 2*N:
            break
        if batch and cost + min(N, p-1) > 10000:
            chunks.append(batch)
            batch, cost = [], 0
        batch.append(p)
        cost += min(N, p-1)
    if batch:
        chunks.append(batch)
    out = ["""import Bridge
namespace MathForge.A210642.Certificate.Split
set_option maxRecDepth 100000
set_option maxHeartbeats 200000000
set_option exponentiation.threshold 20000

def Good (bits : Nat) : Prop :=
  ∀ n : Nat, bits.testBit n = true → ∃ m, Separates n m ∧ m < 2*n

theorem block (N : Nat) (ps : List Nat) (v : Nat) (h : unionBits N ps = v) : Good v := by
  intro n hn
  rw [← h] at hn
  exact union_sound ps hn

theorem join {a b : Nat} (ha : Good a) (hb : Good b) : Good (a ||| b) := by
  intro n hn
  rw [Nat.testBit_or, Bool.or_eq_true] at hn
  exact hn.elim (ha n) (hb n)

theorem finish {v : Nat} (N : Nat) (hv : Good v)
    (h : (v ||| 127) = 2^(N+1)-1) (n : Nat) (hn : 7 ≤ n) (hN : n ≤ N) :
    ∃ d, Least n d ∧ Prime d ∧ d < 2*n := by
  have bits := congrArg (fun w : Nat => w.testBit n) h
  change (v ||| 127).testBit n = (2^(N+1)-1 : Nat).testBit n at bits
  rw [Nat.testBit_or, Nat.testBit_two_pow_sub_one, decide_eq_true (by omega : n < N+1),
      Nat.testBit_lt_two_pow (by
        have := Nat.pow_le_pow_right (by decide : 0 < 2) hn
        omega : 127 < 2^n), Bool.or_false] at bits
  exact reduce hn (hv n bits)
"""]
    aggregate = 0
    for i, primes in enumerate(chunks):
        v = 0
        for p in primes:
            v |= row(p, N)
        aggregate |= v
        out.append(f"theorem c{i} : Good {v:#x} :=\n  block {N} {primes} _ (by decide +kernel)\n")
    if aggregate | 127 != (1 << (N+1)) - 1:
        raise ValueError("not covered")
    merged = 'c0'
    for i in range(1, len(chunks)):
        merged = f'(join {merged} c{i})'
    out.append(f"""theorem finite{N} (n : Nat) (hn : 7 ≤ n) (hN : n ≤ {N}) :
    ∃ d, Least n d ∧ Prime d ∧ d < 2*n :=
  finish {N} {merged} (by decide +kernel) n hn hN

#print axioms finite{N}
end MathForge.A210642.Certificate.Split
""")
    (folder/f'Split{N}.lean').write_text('\n'.join(out), encoding='utf-8')
    print(f"blocks={len(chunks)}")


if __name__ == "__main__":
    make(int(sys.argv[1]) if len(sys.argv)>1 else 10000)
