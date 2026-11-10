# Builds the release zip: dist/concept_chat-<version>.zip with one chat/ folder inside.
# Only what a server needs goes in, plus the docs for server owners. Tests, CI, tools and
# files only meant for us (forum post, release notes, checklists) stay out. Run from anywhere:
#   powershell -ExecutionPolicy Bypass -File tools/package-release.ps1
# Works on Windows PowerShell 5.1 and PowerShell 7.

[CmdletBinding()]
param([string]$OutFile = '')

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $root
try {
    & node (Join-Path $PSScriptRoot 'check-release.mjs')
    if ($LASTEXITCODE -ne 0) { throw 'Release metadata check failed.' }
} finally { Pop-Location }
$manifest = Get-Content -Raw (Join-Path $root 'fxmanifest.lua')
if ($manifest -notmatch "(?m)^version\s+'([^']+)'") { throw 'No version in fxmanifest.lua' }
$version = $Matches[1]
if ($manifest -notmatch "(?m)^dependency\s+'concept_bridge'") { throw "fxmanifest.lua does not declare dependency 'concept_bridge'" }

# What goes in: files and whole folders, relative to the resource root.
$include = @(
    'fxmanifest.lua', 'config.lua', 'README.md', 'CHANGELOG.md', 'LICENSE', 'THIRD_PARTY_LICENSES.md',
    'client', 'server', 'shared', 'locales', 'html', 'docs'
)
# Never in the zip, even if it sits in an included folder.
$forbidden = @('theme.json', 'chat_settings.json', '.git', 'node_modules', 'test', 'tests', '.github', 'tools', 'dist')
# Files in docs/ that are only for us.
$devDocs = @('guide.md', 'FORUM_POST.md', 'RELEASE.md', 'RELEASE_CHECKLIST.md', 'CHAT_COMPAT.md', 'DEVELOPMENT.md')
$langs = 'hu', 'de', 'es', 'fr', 'it', 'pl', 'pt'

$files = foreach ($item in $include) {
    $path = Join-Path $root $item
    if (-not (Test-Path $path)) { throw "Missing: $item" }
    if (Test-Path $path -PathType Container) { Get-ChildItem $path -Recurse -File } else { Get-Item $path }
}
$files = $files | Where-Object { -not ($_.Directory.Name -eq 'docs' -and $devDocs -contains $_.Name) }
# docs/images holds the pictures for the GitHub page only
$files = $files | Where-Object { $_.Directory.Name -ne 'images' }

$zipPath = if ($OutFile) { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile) } else { Join-Path $root "dist/concept_chat-$version.zip" }
New-Item -ItemType Directory -Force (Split-Path -Parent $zipPath) | Out-Null
if (Test-Path $zipPath) { Remove-Item $zipPath }

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 'Create')
try {
    foreach ($f in $files) {
        $rel = $f.FullName.Substring($root.Length).TrimStart('\', '/') -replace '\\', '/'
        foreach ($bad in $forbidden) {
            if ($rel -eq $bad -or $rel.StartsWith("$bad/") -or $rel -match "/$([regex]::Escape($bad))(/|$)") { throw "Forbidden path in the zip: $rel" }
        }
        # forward slashes: Windows' own zip tools write backslashes, which break on Linux servers
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, "chat/$rel", 'Optimal') | Out-Null
    }
} finally {
    $zip.Dispose()
}

# Check the result.
$check = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    $names = $check.Entries | ForEach-Object { $_.FullName }
    $need = @('fxmanifest.lua', 'config.lua', 'html/index.html', 'client/main.lua', 'server/main.lua', 'docs/THEMES.md', 'LICENSE', 'THIRD_PARTY_LICENSES.md', 'README.md', 'CHANGELOG.md', 'locales/en.lua') + ($langs | ForEach-Object { "locales/$_.lua" })
    foreach ($n in $need) {
        if ($names -notcontains "chat/$n") { throw "Missing in the zip: $n" }
    }
    foreach ($d in $devDocs) {
        if ($names -contains "chat/docs/$d") { throw "Dev file in the zip: docs/$d" }
    }
    if ($names | Where-Object { $_ -match '\\' }) { throw 'Backslash in a zip path' }
    $kb = [math]::Round((Get-Item $zipPath).Length / 1KB)
    Write-Host "concept_chat $version -> $zipPath ($($names.Count) files, $kb KB)"
} finally {
    $check.Dispose()
}
