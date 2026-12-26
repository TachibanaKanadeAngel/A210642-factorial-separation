"""Check the A210642 finite cover using standard-library integer arithmetic.
Usage: python verify.py [primes93.txt]
"""
from math import isqrt
from pathlib import Path
from sys import argv

ROOT = Path(__file__).resolve().parent
N = 100000


def read_primes(path):
    table = list(map(int, path.read_text(encoding="ascii").split()))
    if sorted(set(table)) != table:
        raise ValueError("primes must be distinct and sorted")
    for p in table:
        if not (7 < p < 2*N) or any(p % d == 0 for d in range(2, isqrt(p)+1)):
            raise ValueError(p)
    return table


def check_prime(p):
    # At inspection n, seen contains exactly the classes for 1! through (n-1)!.
    seen = bytearray(p)
    forward = set()
    r = 1
    for n in range(1, min(N+1, p)):
        r = (r*n) % p
        if n >= 7 and 2*n > p and not seen[r]:
            forward.add(n)
        seen[r] = 1

    # Wilson supplies (p-1)! even for p>N. Moving backwards, a smaller
    # index for the same residue supersedes every larger-index occurrence.
    r = p-1
    earliest = [0]*p
    for n in range(p-1, 0, -1):
        earliest[r] = n
        r = r*pow(n, -1, p) % p
    backward = {n for n in earliest if 7 <= n <= N and 2*n > p}
    if r != 1 or forward != backward:
        raise ArithmeticError(p)
    return forward


def main():
    original = read_primes(ROOT / "baseline.txt")
    chosen = read_primes(Path(argv[1]) if len(argv)>1 else ROOT / "primes93.txt")
    added = set(chosen) - set(original)
    removed = set(original) - set(chosen)
    print("removed", sorted(removed), "added", sorted(added))
    counts = [0]*(N+1)
    new = {}
    witnesses = [0]*(N+1)
    for p in chosen:
        positions = check_prime(p)
        if p in added:
            new[p] = positions
        for n in positions:
            counts[n] += 1
            witnesses[n] = p
    if not all(counts[7:]):
        raise ArithmeticError([n for n in range(7, N+1) if not counts[n]][:20])
    singles = {witnesses[n] for n in range(7, N+1) if counts[n] == 1}
    print("count", len(chosen), "covered", N-6, "holes", 0)
    print("forward steps", sum(min(p-1, N) for p in chosen))
    print("single-witness indices", counts.count(1))
    print("removable individually", sorted(set(chosen)-singles))
    for p in added:
        for n in new[p]:
            counts[n] -= 1
    missing = {n for n in range(7, N+1) if counts[n] == 0}
    print("holes after removals", len(missing))
    print("repaired by each added prime", {p: len(new[p]&missing) for p in sorted(added)})


if __name__ == "__main__":
    main()
