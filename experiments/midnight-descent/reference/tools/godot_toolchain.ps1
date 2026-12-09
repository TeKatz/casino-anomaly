# Shared Windows Godot editor and selective export-template bootstrap.
# Dot-source this helper from either export entry point.
function Get-CasinoGodotEditor {
    param([Parameter(Mandatory = $true)][string[]]$RequiredTemplates)

    $root = Split-Path -Parent $PSScriptRoot
    $version = (Get-Content (Join-Path $root "games/godot-version.txt") -Raw).Trim()
    if ($version -notmatch '^\d+\.\d+\.\d+$') { throw "Invalid pinned Godot version: $version" }
    $tempRoot = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { [IO.Path]::GetTempPath() }
    $work = Join-Path $tempRoot "casino-godot-$version"
    $editorDir = Join-Path $work "editor"
    $editorZip = Join-Path $work "editor.zip"
    $editor = Join-Path $editorDir "Godot_v$version-stable_win64_console.exe"
    $templates = Join-Path $env:APPDATA "Godot/export_templates/$version.stable"
    $base = "https://github.com/godotengine/godot-builds/releases/download/$version-stable"
    $allowed = @("web_nothreads_release.zip", "windows_release_x86_64.exe")

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    New-Item -ItemType Directory -Force $work, $editorDir, $templates | Out-Null
    if (!(Test-Path $editor -PathType Leaf)) {
        Invoke-WebRequest "$base/Godot_v$version-stable_win64.exe.zip" -OutFile $editorZip
        Expand-Archive $editorZip $editorDir -Force
        Remove-Item $editorZip -Force
    }
    if (!(Test-Path $editor -PathType Leaf)) { throw "Pinned Godot editor missing: $editor" }

    foreach ($name in $RequiredTemplates) {
        if ($name -notin $allowed) { throw "Unsupported Godot template: $name" }
    }
    $missing = @($RequiredTemplates | Where-Object { !(Test-Path (Join-Path $templates $_) -PathType Leaf) })
    if ($missing.Count -gt 0) {
        $templateArchivePath = Join-Path $work "godot-templates.tpz"
        Invoke-WebRequest "$base/Godot_v$version-stable_export_templates.tpz" -OutFile $templateArchivePath
        $archive = [IO.Compression.ZipFile]::OpenRead($templateArchivePath)
        try {
            foreach ($name in $missing) {
                $destination = Join-Path $templates $name
                $entry = $archive.GetEntry("templates/$name")
                if ($null -eq $entry) { throw "Missing Godot $version export template: $name" }
                # A partially extracted file must not masquerade as a valid cached template.
                $temporary = "$destination.partial"
                try {
                    [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $temporary, $true)
                    Move-Item $temporary $destination -Force
                } finally {
                    if (Test-Path $temporary) { Remove-Item $temporary -Force }
                }
            }
        } finally { $archive.Dispose() }
        Remove-Item $templateArchivePath -Force
    }
    return $editor
}

function Invoke-CasinoGodot {
    param([Parameter(Mandatory = $true)][string]$Editor,
          [Parameter(Mandatory = $true)][string[]]$Arguments,
          [switch]$StrictImportErrors)

    $lines = @(& $Editor @Arguments 2>&1)
    $status = $LASTEXITCODE
    $lines | ForEach-Object { Write-Host $_ }
    if ($status -ne 0) { throw "Godot exited with code $status for $($Arguments -join ' ')." }
    $pattern = if ($StrictImportErrors) {
        "(?m)(SCRIPT ERROR:|Parse Error:|Failed to load script|^ERROR:)"
    } else {
        "(?m)(SCRIPT ERROR:|Parse Error:|Failed to load script)"
    }
    if (($lines -join [Environment]::NewLine) -match $pattern) {
        throw "Godot reported script/import errors for $($Arguments -join ' ')."
    }
    return $lines
}

function Copy-CasinoGodotNotices {
    param([Parameter(Mandatory = $true)][string]$OutputDirectory)
    $root = Split-Path -Parent $PSScriptRoot
    $licenses = Join-Path $root "games/shared/licenses"
    foreach ($name in @("GODOT-LICENSE.txt", "GODOT-COPYRIGHT.txt")) {
        Copy-Item (Join-Path $licenses $name) $OutputDirectory -Force
    }
}
