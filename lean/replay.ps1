param([switch]$Extended,[switch]$Split,[switch]$Native)
$ErrorActionPreference = 'Stop'
$compiler = Join-Path $HOME '.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean.exe'
if (-not (Test-Path -LiteralPath $compiler)) { $compiler = (Get-Command lean).Source }
$saved = $env:LEAN_PATH
Push-Location -LiteralPath $PSScriptRoot
try {
    $env:LEAN_PATH = $PSScriptRoot
    & $compiler --version
    if ($LASTEXITCODE -ne 0) { throw 'Lean version check failed' }
    foreach ($source in 'A210642','Bridge') {
        & $compiler -DwarningAsError=true -o "$source.olean" "$source.lean"
        if ($LASTEXITCODE -ne 0) { throw "Build failed for $source" }
    }
    & $compiler -DwarningAsError=true -s 65536 Finite1024.lean
    if ($LASTEXITCODE -ne 0) { throw 'Kernel failed at 1024' }
    & $compiler -DwarningAsError=true Small.lean
    if ($LASTEXITCODE -ne 0) { throw 'Kernel failed at the six small cases' }
    if ($Extended) {
        & $compiler -DwarningAsError=true -s 131072 -M 1600 Finite2048.lean
        if ($LASTEXITCODE -ne 0) { throw 'Kernel failed at 2048' }
    }
    if ($Split) {
        & $compiler -DwarningAsError=true -j1 -s 131072 -M 1600 Split10000.lean
        if ($LASTEXITCODE -ne 0) { throw 'Kernel failed at 10000' }
    }
    if ($Native) {
        & $compiler -DwarningAsError=true -j1 -s 196608 -M 1900 Native100000.lean
        if ($LASTEXITCODE -ne 0) { throw 'Native decision failed at 100000' }
    }
} finally {
    $env:LEAN_PATH=$saved
    Pop-Location
}
