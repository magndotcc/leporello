# Packs build/leporello.exe into dist/ as an installer.
param([string]$v)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force dist | Out-Null
# Two copies of the same program: one opens without a console window, one is for terminals and agents.
Copy-Item build/leporello.exe build/Leporello-app.exe
editbin /NOLOGO /SUBSYSTEM:WINDOWS build/Leporello-app.exe
if ($LASTEXITCODE) { throw "editbin failed" }
$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { choco install innosetup -y --no-progress | Out-Null; $iscc = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" }
& $iscc /Q "/DVersion=$v" packaging\windows\leporello.iss
if ($LASTEXITCODE) { throw "Inno Setup failed" }
# Install and remove it once, to know that it works.
$setup = Resolve-Path "dist\Leporello-$v-windows-setup.exe"
Start-Process $setup -ArgumentList "/VERYSILENT","/SUPPRESSMSGBOXES","/LANG=de","/DIR=$env:RUNNER_TEMP\lep" -Wait
& "$env:RUNNER_TEMP\lep\leporello.exe" list_products | Select-Object -First 3
if ($LASTEXITCODE) { throw "the installed program doesn't run" }
python tools/update_test.py "$env:RUNNER_TEMP\lep\leporello.exe" $setup $v
if ($LASTEXITCODE) { throw "the update failed" }
# The app starts in the language chosen here, and an update keeps it.
if ((Get-Content "$env:RUNNER_TEMP\lep\language.txt") -ne "de") { throw "the chosen language was lost" }
Start-Process "$env:RUNNER_TEMP\lep\unins000.exe" -ArgumentList "/VERYSILENT" -Wait
