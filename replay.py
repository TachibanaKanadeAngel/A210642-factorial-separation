"""Rebuild and compare the two A210642 verifiers, with no network access.

python -I -B replay.py               # verify the three saved certificates
python -I -B replay.py --regenerate  # also reconstruct larger lists from the small one
"""
import argparse
import csv
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
LIMITS = (100_000, 1_000_000, 10_000_000)


def run(*args):
    result = subprocess.run([str(s) for s in args], stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True)
    if result.returncode:
        raise RuntimeError(f"{args[0]} failed ({result.returncode}): {result.stderr}")
    return result


def compile_tools(folder):
    compiler = shutil.which(os.environ.get("CXX", "g++")) or shutil.which("clang++")
    if not compiler:
        raise FileNotFoundError("C++17 compiler (g++ or clang++) needed")
    tools = []
    for name in ("extend", "wilson"):
        dest = folder/(name+(".exe" if os.name == "nt" else ""))
        run(compiler, "-std=c++17", "-O3", "-Wall", "-Wextra",
            ROOT/(name+".cpp"), "-o", dest)
        tools.append(dest)
    return tools


def trim(primes, n, rows, masks, prefix):
    # Keep the previous certificate. Every row with a unique witness
    # is mandatory as well. For all other rows, greedily test deletion.
    with rows.open(newline="", encoding="ascii") as f:
        compulsory = {int(row["p"]) for row in csv.DictReader(f) if row["essential"] == "1"}
    compulsory.update(prefix)
    retained = 127  # reserve slots 0..6, verified separately
    options = {}
    with masks.open("rb") as f:
        for p in primes:  # masks written in generator input order
            start = p//2+1
            size = (min(n, p-1)-start+8)//8
            blob = f.read(size)
            if len(blob) != size:
                raise ValueError("truncated masks")
            flag = int.from_bytes(blob, "little") << start
            if p in compulsory:
                retained |= flag
            else:
                options[p] = flag
        if f.read(1):
            raise ValueError("invalid mask lengths")
    target = (1 << (n+1))-1
    for p in sorted(options, reverse=True):
        others = retained
        for q, flags in options.items():
            if q != p:
                others |= flags
        if others == target:
            del options[p]
    return sorted(compulsory.union(options))


def build(forward, n, parent, folder):
    prior = list(map(int, parent.read_text(encoding="ascii").split()))
    raw, masks = folder/"generated.csv", folder/"generated.bin"
    proc = run(forward, "generate", n, parent, raw, masks)
    # Generator stdout is sorted. For the raw mask order, use the same
    # primes in a fresh, explicitly ordered forward verification pass.
    tmp = folder/"ordered.txt"
    tmp.write_text(proc.stdout, encoding="ascii")
    ps = list(map(int, proc.stdout.split()))
    run(forward, "verify", n, tmp, raw, masks)
    return trim(ps, n, raw, masks, prior)


def small_values():
    from math import factorial
    values = []
    for n in range(1, 7):
        values.append(next(m for m in range(2, 2*n+1)
                           if all((factorial(n)-factorial(j)) % m for j in range(1, n))))
    if values != [2, 2, 3, 4, 5, 9]:
        raise ArithmeticError(values)
    return values


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--regenerate", action="store_true",
                        help="generate larger lists in temporary storage and compare to saved files")
    parser.add_argument("--output", type=Path, help="create a NEW directory for the certificates")
    parser.add_argument("--base", type=Path, default=ROOT/"compress"/"primes93.txt")
    args = parser.parse_args()
    dest = args.output or ROOT/"certificates"
    if args.output:
        dest.mkdir(parents=True, exist_ok=False)
    print("a(1)..a(6):", small_values(), flush=True)
    with tempfile.TemporaryDirectory(prefix="replay-", dir=ROOT) as temp:
        folder = Path(temp)
        forward, mirror = compile_tools(folder)
        previous, parent = set(), None
        for n in LIMITS:
            saved = dest/f"p{n}.txt"
            if args.output or args.regenerate:
                ps = (sorted(map(int, args.base.read_text(encoding="ascii").split()))
                      if parent is None else build(forward, n, parent, folder))
                if args.output:
                    saved.write_text(" ".join(map(str, ps))+"\n", encoding="ascii")
                elif ps != list(map(int, saved.read_text(encoding="ascii").split())):
                    raise ValueError(f"reconstruction failed for {saved.name}")
            current = set(map(int, saved.read_text(encoding="ascii").split()))
            if not previous.issubset(current):
                raise ValueError("not nested")
            csv_path = folder/"verified.csv"
            masks = folder/"witnesses.bin"
            checked = run(forward, "verify", n, saved, csv_path, masks)
            print(checked.stderr.strip(), flush=True)
            print(run(mirror, n, saved, masks).stdout.strip(), flush=True)
            stats = dest/f"rows{n}.csv"
            if args.output:
                shutil.copyfile(csv_path, stats)
            elif csv_path.read_text(encoding="ascii") != stats.read_text(encoding="ascii"):
                raise ValueError(f"summary mismatch: {n}")
            previous, parent = current, saved
    print("PASS: all forward and inverse-residue witness bits agree.")


if __name__ == "__main__":
    main()
