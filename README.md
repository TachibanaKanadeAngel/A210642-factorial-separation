# A210642 · Factorial separation up to ten million

**A certificate of 213 primes covers every index from 7 through 10,000,000.** Two C++17 programs agree on all 186,996,339 candidate witness bits in the largest certificate. The first six values are checked separately.

For a positive integer $n$, let $a(n)$ be the **least** integer $m>1$ such that

$$
n! \not\equiv k! \pmod m \quad\text{for every } 1\le k<n.
$$

The finite result is that $a(n)$ is prime and at most $2n$ for $1\le n\le 10^7$, with exactly the exceptions $a(4)=4$ and $a(6)=9$. This verifies a finite range of [Zhi-Wei Sun's Conjecture 5.2(ii)](https://arxiv.org/pdf/1202.6589#page=18), also recorded as [OEIS A210642](https://oeis.org/A210642). The general conjecture remains beyond the scope of this verification.

[**213-prime list**](certificates/p10000000.txt) · [**Proof and algorithms**](PROOF.md) · [**Expected output**](results/expected.txt) · [**Lean checks**](lean/README.md)

## Verify the certificates

Use Python 3.10 or later and a C++17 compiler (`g++` or `clang++`). Run from the repository root in a writable directory. No Python packages, web services or prebuilt binaries are needed.

```sh
python -I -B replay.py
```

The driver builds both programs in a temporary directory, verifies the three lists, compares the witness bits and checks the per-prime rows. A successful run ends with

```text
PASS: all forward and inverse-residue witness bits agree.
```

The full check goes through ten million. For a quick check through 100,000 with **Python alone**, run `python -I -B compress/verify.py`. It compares a forward scan with a backward scan and checks which primes can be removed from the 93-prime list. See [reproduction notes](REPRODUCE.md) to regenerate the larger lists or run each C++ program separately.

## What the certificates show

For $n\ge7$, one separating modulus below $2n$ suffices. Every composite number below $2n$ divides $(n-1)!$ and hence also $n!$. Thus the least separating modulus must be prime if one exists below $2n$. The certificate checks the stronger witness condition $n<p<2n$. It does not compute the least modulus for each index.

| Upper limit | Primes | Indices covered from 7 | Missing | Indices with a single listed witness | Bits compared |
|---:|---:|---:|---:|---:|---:|
| [100,000](certificates/p100000.txt) | 93 | 99,994 | 0 | 1,231 | 1,069,749 |
| [1,000,000](certificates/p1000000.txt) | 148 | 999,994 | 0 | 1,631 | 15,492,052 |
| [10,000,000](certificates/p10000000.txt) | 213 | 9,999,994 | 0 | 2,297 | 186,996,339 |

The lists are nested. Each listed prime has a witness index that no other prime in its list covers. Removing that prime would leave a gap. A shorter cover using other primes may exist.

## Verification boundaries

| Scope | Evidence |
|---|---|
| All $n\ge7$ | [Lean reduction](lean/Bridge.lean) from **existence** of a separating modulus below $2n$ to the assertion about the least modulus |
| $1\le n\le6$ | Direct checks and [exact values in Lean](lean/Small.lean) |
| $7\le n\le10^4$ | [Lean kernel check](lean/Split10000.lean) with 23 blocks |
| $7\le n\le10^5$ | [Optional Lean check](lean/Native100000.lean) using `native_decide`, which additionally trusts the compiler |
| $7\le n\le10^7$ | [Forward scan](extend.cpp) and [Wilson reflection](wilson.cpp) with different prime tests and residue histories |

The C++ implementations and the ten-million computation have no end-to-end Lean proof. The two checkers share their input lists and the mathematical definition. Agreement tests their implementations. It does not constitute external peer review.

## Source and credit

Jiazhou Li, *A reproducible verification of Sun's factorial separation conjecture up to ten million*, version 1.0.0. [Citation metadata](CITATION.cff) · [Release files](https://github.com/TachibanaKanadeAngel/A210642-factorial-separation/releases/tag/v1.0.0)

The conjecture is due to Zhi-Wei Sun, “On functions taking only prime values,” *Journal of Number Theory* **133** (2013), 2794–2812, [doi:10.1016/j.jnt.2013.02.003](https://doi.org/10.1016/j.jnt.2013.02.003). Related public work includes the [Lean reductions at Left to Solve](https://lefttosolve.com/p/oeis-a210642). No priority or record claim is made here.

AI tools assisted in developing the arguments, preparing code, checking the certificates and writing the documentation. Please report reproducibility issues with the version, command, compiler and first failing line. No open-source license has been selected for this release.
