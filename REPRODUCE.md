# Reproducing the finite verification

Run the commands from a clean copy of the repository or the extracted release archive. The driver uses Python's standard library and a local compiler with C++17 support. It expects a writable working tree and space for temporary binaries and bit masks. The largest saved prime list takes less than 2 KiB. The full bit stream is reconstructed locally.

## Recommended check

```sh
python -I -B replay.py
```

If your Python 3 executable is named `python3`, substitute that name. The driver looks for `g++` or `clang++`. To choose a compiler, set `CXX` to a single executable name or path without options. The reference release was tested with Python 3.12.10 and MinGW-w64 GCC 16.2.0 on Windows.

The driver checks the first six exact values, confirms that the three lists are nested, recompiles both C++ sources, and verifies every list. It compares all candidate bits and checks the regenerated CSV text against the saved rows, allowing for host line endings. Any mismatch exits with an error. Compare the summaries with [results/expected.txt](results/expected.txt).

The following files are inputs and per-prime audit summaries.

| Maximum index | Prime list | Summary |
|---:|---|---|
| 100,000 | [p100000.txt](certificates/p100000.txt) | [rows100000.csv](certificates/rows100000.csv) |
| 1,000,000 | [p1000000.txt](certificates/p1000000.txt) | [rows1000000.csv](certificates/rows1000000.csv) |
| 10,000,000 | [p10000000.txt](certificates/p10000000.txt) | [rows10000000.csv](certificates/rows10000000.csv) |

Each list contains space-separated primes in increasing order. In a CSV row, `p` identifies the prime, `count` counts its successful indices, `sum_indices` sums those indices, and `essential` equals one if at least one of them has no other listed witness. The rows provide consistency checks. The verifier determines coverage from the actual residue history.

## Direct C++ check of the largest list

In a POSIX shell, use a fresh temporary directory for the outputs.

```sh
set -eu
out=$(mktemp -d)
g++ -std=c++17 -O3 extend.cpp -o "$out/forward"
g++ -std=c++17 -O3 wilson.cpp -o "$out/wilson"
"$out/forward" verify 10000000 certificates/p10000000.txt "$out/rows.csv" "$out/masks.bin"
"$out/wilson" 10000000 certificates/p10000000.txt "$out/masks.bin"
```

Omit the last argument of the Wilson command to verify coverage independently without reading any forward output. Only the two-program comparison checks every bit against its counterpart.

For each prime in input order, the forward program writes a byte-aligned mask starting at $n=(p+1)/2$ and ending at $\min(N,p-1)$. The first candidate is the low bit of the first byte. The next prime starts in a fresh byte. Unused high bits in a final byte are padding.

## Optional reconstruction

```sh
python -I -B compress/verify.py
python -I -B replay.py --regenerate
```

The first command checks the [93-prime seed](compress/primes93.txt) with Python integers, using the [earlier 96-prime list](compress/baseline.txt) for a comparison of the changed entries. The seed has the same prime sequence as the 100,000 certificate.

The second command starts with the seed and rebuilds the two larger lists in temporary storage. For the first uncovered index $n$, the generator starts near $1.97n$ and tries unused primes in $(n,2n)$. It retains the earlier list and attempts to remove redundant additions in descending order. It compares the resulting lists to the saved versions. This particular search order is irrelevant to verification. [The mathematical argument](PROOF.md) uses only the final lists.

## Integrity

```sh
python -I -B verify_files.py
```

This checks the SHA-256 digests of the release files listed in [SHA256SUMS](SHA256SUMS). It is independent of the arithmetic check. For Lean instructions and trust assumptions, see [lean/README.md](lean/README.md).
