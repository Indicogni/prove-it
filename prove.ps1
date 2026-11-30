# SPDX-License-Identifier: MIT
& lake --dir $PSScriptRoot exe prove @args
exit $LASTEXITCODE
