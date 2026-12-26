# Lean 4 verification

The files use the Lean standard library. The recorded version is [Lean 4.36.0](lean-toolchain). Use an installed toolchain if you want to work offline. An unconfigured toolchain manager may otherwise attempt to download Lean.

## Scope of the proofs

- [A210642.lean](A210642.lean) proves that the residue history for positive indices implements the first-occurrence predicate. The list model excludes the initial residue of $0!$.
- [Bridge.lean](Bridge.lean) defines `Separates`, `Least` and `Prime`. The last predicate uses the elementary divisor definition. `reduce` proves the implication from a witness below $2n$ for $n\ge7$. `from_union` applies it to a packed bitwise union. The mask `127` fills positions 0 through 6 only.
- [Small.lean](Small.lean) proves the first six least moduli by checking the witness and every smaller candidate. [Finite1024.lean](Finite1024.lean) and [Finite2048.lean](Finite2048.lean) provide smaller trial runs.
- [Split10000.lean](Split10000.lean) uses `decide +kernel` for 23 separate block equalities, then proves their union. `finite10000` applies to every index from 7 to 10,000. [make_chunks.py](make_chunks.py) proposes constants from the 100,000 list. Their correctness is checked inside Lean. Running that generator is unnecessary.
- [Native100000.lean](Native100000.lean) provides a separate `native_decide` proof for 7 to 100,000. This adds a compiler-dependent axiom. It is optional.

The [reference axiom report](../results/lean-windows.txt) lists `propext`, `Classical.choice` and `Quot.sound` for `finite10000`. The additional native axiom appears only in the 100,000 check. The ten-million result uses the two separate C++ checkers.

## Replay

From the repository root in PowerShell with Lean installed, run

```powershell
& ./lean/replay.ps1 -Extended -Split
```

Add `-Native` to include the compiler-assisted check. On Windows, the script prefers the local Lean 4.36.0 toolchain. If unavailable it uses `lean` on the path. Check the version printed at the start.

From a POSIX shell, the equivalent kernel checks are

```sh
set -eu
cd lean
export LEAN_PATH="$PWD"
lean --version
lean -DwarningAsError=true -o A210642.olean A210642.lean
lean -DwarningAsError=true -o Bridge.olean Bridge.lean
lean -DwarningAsError=true Small.lean
lean -DwarningAsError=true -s 65536 Finite1024.lean
lean -DwarningAsError=true -s 131072 -M 1600 Finite2048.lean
lean -DwarningAsError=true -j1 -s 131072 -M 1600 Split10000.lean
```

For the optional native check, in the same shell and directory, run `lean -DwarningAsError=true -j1 -s 196608 -M 1900 Native100000.lean`. The build writes intermediate `.olean` files in this directory.
