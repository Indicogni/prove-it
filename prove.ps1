# SPDX-License-Identifier: MIT
# a new terminal after scripts\get-tools.ps1 may not have elan on PATH yet
if (-not (Get-Command lake -ErrorAction SilentlyContinue)) {
    $elanBin = Join-Path $(if ($env:ELAN_HOME) { $env:ELAN_HOME } else { Join-Path $HOME '.elan' }) 'bin'
    $env:Path = "$elanBin;$env:Path"
}
& lake --dir $PSScriptRoot exe prove @args
exit $LASTEXITCODE
