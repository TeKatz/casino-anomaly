param(
    [Parameter(Mandatory = $true)][string]$OutputDirectory
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root "games/midnight-descent"
$output = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force $output | Out-Null
. (Join-Path $PSScriptRoot "godot_toolchain.ps1")
$editor = Get-CasinoGodotEditor -RequiredTemplates @("windows_release_x86_64.exe")

Invoke-CasinoGodot -Editor $editor -Arguments @("--headless", "--path", $project, "--editor", "--import")
$smoke = Invoke-CasinoGodot -Editor $editor -Arguments @("--headless", "--path", $project, "--quit-after", "240", "--", "--smoke-test")
if (($smoke -join "`n") -notmatch "Midnight Descent menu smoke PASS") { throw "Godot menu smoke did not complete." }
$runSmoke = Invoke-CasinoGodot -Editor $editor -Arguments @("--headless", "--path", $project, "--quit-after", "240", "res://run.tscn", "--", "--run-smoke")
if (($runSmoke -join "`n") -notmatch "Midnight Descent gameplay scene smoke PASS") { throw "Godot gameplay scene smoke did not complete." }
Invoke-CasinoGodot -Editor $editor -Arguments @("--headless", "--path", $project, "--export-release", "Windows Desktop", (Join-Path $output "MidnightDescent.exe"))
foreach ($file in @("MidnightDescent.exe", "MidnightDescent.pck")) {
    if (!(Test-Path (Join-Path $output $file))) { throw "Missing Godot export: $file" }
}
Copy-CasinoGodotNotices -OutputDirectory $output
foreach ($name in @("OFL-AlegreyaSans.txt", "OFL-Cinzel.txt")) {
    Copy-Item -LiteralPath (Join-Path $project "fonts/$name") -Destination $output -Force
}
Write-Host "Midnight Descent exported to $output"
