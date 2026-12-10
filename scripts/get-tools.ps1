# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Install the pinned tools on Windows and check every download against tools.lock (AUTHORING §13.9).
# Nothing from a download runs before its SHA-256 matches.
#
#   scripts\get-tools.ps1          elan and the pinned Lean toolchain, then a commit check
#   scripts\get-tools.ps1 -Math    also the Mathlib build cache for math\ (lake exe cache get)
#
# ELAN_HOME (default $HOME\.elan) says where elan and its toolchains live.
param([switch]$Math)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
# Windows PowerShell 5.1 offers TLS 1.0 by default, which GitHub refuses
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$root = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $root '.tools'
$lockFile = Join-Path $root 'tools.lock'
$elanHome = if ($env:ELAN_HOME) { $env:ELAN_HOME } else { Join-Path $HOME '.elan' }

function Get-Lock([string]$key) {
    foreach ($line in Get-Content $lockFile) {
        if ($line -match "^\s*$([regex]::Escape($key))\s*=\s*(.+?)\s*$") { return $Matches[1] }
    }
    throw "tools.lock has no $key"
}

function Get-Sha256([string]$path) { (Get-FileHash -Algorithm SHA256 -Path $path).Hash.ToLowerInvariant() }

function Get-Verified([string]$want, [string]$dest, [string]$url) {
    $tmp = "$dest.part"
    if (Test-Path $tmp) { Remove-Item $tmp -Force }
    Write-Host "get-tools: downloading $url"
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp
    $got = Get-Sha256 $tmp
    if ($got -eq $want) { Move-Item -Force $tmp $dest; Write-Host "get-tools:   SHA-256 ok ($want)"; return }
    Remove-Item $tmp -Force
    throw "SHA-256 mismatch for $url`: got $got, tools.lock pins $want; discarded"
}

New-Item -ItemType Directory -Force -Path $tools | Out-Null

# --- elan ---
$elan = Join-Path $elanHome 'bin\elan.exe'
if (Test-Path $elan) {
    Write-Host "get-tools: elan already installed ($(& $elan --version))"
} else {
    $zip = Join-Path $tools 'elan.zip'
    Get-Verified (Get-Lock 'elan.windows-x64.sha256') $zip (Get-Lock 'elan.windows-x64.url')
    $unpack = Join-Path $tools 'elan.unpack'
    if (Test-Path $unpack) { Remove-Item -Recurse -Force $unpack }
    New-Item -ItemType Directory -Force -Path $unpack | Out-Null
    tar.exe -xf $zip -C $unpack
    if ($LASTEXITCODE -ne 0) { throw "tar could not unpack $zip" }
    $env:ELAN_HOME = $elanHome
    & (Join-Path $unpack 'elan-init.exe') -y --no-modify-path --default-toolchain none
    if ($LASTEXITCODE -ne 0) { throw 'elan-init failed' }
    Remove-Item -Recurse -Force $unpack, $zip
    Write-Host "get-tools: elan $(Get-Lock 'elan.version') installed into $elanHome"
}

# --- the Lean toolchain ---
$commit = Get-Lock 'lean.commit'
$tc = Join-Path $elanHome (Join-Path 'toolchains' (Get-Lock 'lean.elan-dir'))
$lean = Join-Path $tc 'bin\lean.exe'
function Get-TcCommit { if (Test-Path $lean) { if ((& $lean --version) -match 'commit ([0-9a-f]+)') { return $Matches[1] } }; return '' }
if (Test-Path $lean) {
    if ((Get-TcCommit) -ne $commit) { throw "$tc exists but its lean prints commit '$(Get-TcCommit)', not $commit. Remove that folder and run this script again." }
    Write-Host "get-tools: $(Get-Lock 'lean.toolchain') already installed (commit $commit)"
} else {
    $zip = Join-Path $tools 'lean-toolchain.zip'
    Get-Verified (Get-Lock 'lean.windows-x64.zip.sha256') $zip (Get-Lock 'lean.windows-x64.zip.url')
    $unpack = Join-Path $elanHome "toolchains\.unpack-$PID"
    if (Test-Path $unpack) { Remove-Item -Recurse -Force $unpack }
    New-Item -ItemType Directory -Force -Path $unpack | Out-Null
    # tar.exe (bsdtar, in Windows 10 and later) unpacks the toolchain in seconds; Expand-Archive takes minutes
    tar.exe -xf $zip -C $unpack
    if ($LASTEXITCODE -ne 0) { throw "tar could not unpack $zip" }
    $top = Get-ChildItem -Directory $unpack | Select-Object -First 1
    if (-not (Test-Path (Join-Path $top.FullName 'bin\lean.exe'))) { throw 'the archive did not contain bin\lean.exe' }
    Move-Item $top.FullName $tc
    Remove-Item -Recurse -Force $unpack, $zip
    if ((Get-TcCommit) -ne $commit) { throw "the installed lean prints commit '$(Get-TcCommit)', not $commit" }
    Write-Host "get-tools: $(Get-Lock 'lean.toolchain') installed into $tc (commit $commit)"
}

# --- Mathlib cache (math package) ---
if ($Math) {
    $rev = Get-Lock 'mathlib.rev'
    if (-not (Select-String -Quiet -SimpleMatch "`"rev`": `"$rev`"" (Join-Path $root 'math\lake-manifest.json'))) {
        throw "math\lake-manifest.json does not pin Mathlib $rev (tools.lock)"
    }
    Write-Host 'get-tools: fetching the Mathlib build cache for math\ (several GB; see START.md)'
    Push-Location (Join-Path $root 'math')
    try { & (Join-Path $elanHome 'bin\lake.exe') exe cache get; if ($LASTEXITCODE -ne 0) { throw 'lake exe cache get failed' } } finally { Pop-Location }
}

# put elan's bin folder on the user PATH, so that every new terminal finds lean and lake
$elanBin = Join-Path $elanHome 'bin'
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not (($userPath -split ';') -contains $elanBin)) {
    [Environment]::SetEnvironmentVariable('Path', $(if ($userPath) { "$elanBin;$userPath" } else { $elanBin }), 'User')
    Write-Host "get-tools: added $elanBin to your user PATH"
}
Write-Host 'get-tools: done. Close and reopen the terminal, then run: .\prove.cmd doctor'
