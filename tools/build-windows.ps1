#requires -Version 7.0
<#
.SYNOPSIS
Import, check, export and package a Windows x86_64 release with Godot 4.5.1.
.DESCRIPTION
Install the standard Godot 4.5.1 editor and matching export templates first.
Use the console editor executable. OutputDirectory must be empty or new;
choose a new output/archive directory to preserve an earlier build.
Pass -Lan for the LAN lobby export and its session, practice and four-player checks.
#>
[CmdletBinding()]
param(
    [string]$Godot = $env:GODOT,
    [string]$OutputDirectory,
    [string]$ArchiveDirectory,
    [switch]$Lan
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repoRoot = Split-Path -Parent $PSScriptRoot
$projectDirectory = Join-Path $repoRoot 'game'
if (-not $Godot) { $Godot = 'godot' }
$engine = (Get-Command $Godot -CommandType Application -ErrorAction Stop).Source
$engineVersion = (& $engine --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $engineVersion -notmatch '^4\.5\.1\.stable(?:\.|$)') {
    throw "Godot 4.5.1 stable is required; found '$engineVersion'."
}

$project = Get-Content -LiteralPath (Join-Path $projectDirectory 'project.godot') -Raw
$versionMatch = [regex]::Match($project, '(?m)^config/version="([^"]+)"\s*$')
if (-not $versionMatch.Success) { throw 'The project has no config/version.' }
$version = $versionMatch.Groups[1].Value
if ($version -notmatch '^\d+\.\d+\.\d+(?:[-+][A-Za-z0-9.-]+)?$') {
    throw "Unsupported release version '$version'."
}

if ($Lan) {
    $preset = 'Windows LAN'
    $player = 'AEPUAH-Four-Player-LAN'
    $archiveName = "$player-Windows-x64.zip"
    if (-not $OutputDirectory) { $OutputDirectory = Join-Path $repoRoot 'build/windows-lan' }
} else {
    $preset = 'Windows Desktop'
    $player = 'AEPUAH'
    $archiveName = "AEPUAH-v$version-Windows.zip"
    if (-not $OutputDirectory) { $OutputDirectory = Join-Path $repoRoot 'build/windows' }
}
if (-not $ArchiveDirectory) { $ArchiveDirectory = Join-Path $repoRoot 'dist' }
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
$ArchiveDirectory = [IO.Path]::GetFullPath($ArchiveDirectory)
$archive = Join-Path $ArchiveDirectory $archiveName
if ((Test-Path -LiteralPath $OutputDirectory) -and
    (Get-ChildItem -LiteralPath $OutputDirectory -Force | Select-Object -First 1)) {
    throw "Output directory is not empty: $OutputDirectory. Choose a fresh -OutputDirectory."
}
if ((Test-Path -LiteralPath $archive) -or (Test-Path -LiteralPath "$archive.sha256")) {
    throw "Archive already exists: $archive. Choose a fresh -ArchiveDirectory."
}

$logs = Join-Path $repoRoot ('build/logs/windows-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $OutputDirectory, $ArchiveDirectory, $logs | Out-Null
Write-Host "Building AEPUAH $version ($preset) with $engineVersion"
Write-Host "Build logs: $logs"

function Invoke-CheckedGodot {
    param(
        [string]$Executable,
        [string]$Name,
        [string[]]$Arguments,
        [string]$ExpectedSummary = ''
    )
    $log = Join-Path $logs "$Name.log"
    $consoleLog = Join-Path $logs "$Name-console.log"
    # A pipeline waits for both the console editor and Windows GUI export.
    # Capture startup failures that happen before Godot opens --log-file.
    & $Executable --log-file $log @Arguments 2>&1 | Tee-Object -FilePath $consoleLog | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "$Name exited with code $LASTEXITCODE. See $consoleLog and $log" }
    $consoleText = if (Test-Path -LiteralPath $consoleLog) {
        Get-Content -LiteralPath $consoleLog -Raw
    } else { '' }
    if ($consoleText -match '(?m)SCRIPT ERROR|^\s*ERROR:|Shader compilation failed') {
        throw "$Name reported an error. See $consoleLog"
    }
    if (-not (Test-Path -LiteralPath $log)) { throw "$Name did not write its log: $log" }
    $logText = Get-Content -LiteralPath $log -Raw
    if ($logText -match '(?m)SCRIPT ERROR|^\s*ERROR:|Shader compilation failed') {
        throw "$Name reported an error. See $log"
    }
    if ($ExpectedSummary -and $logText -notmatch $ExpectedSummary) {
        throw "$Name did not reach its success summary. See $log"
    }
}

function Test-LanRoom {
    param([string]$Executable, [string]$TestRoot)
    # Run the extracted game in four separate processes on test-only loopback
    # ports. The same fixture exercises guest victory and a storm rematch on Mac.
    $peers = @{}
    try {
        foreach ($hero in 3, 0, 1, 2) {
            $start = [Diagnostics.ProcessStartInfo]::new($Executable)
            $start.WorkingDirectory = Split-Path -Parent $Executable
            $start.UseShellExecute = $false
            foreach ($arg in @('--headless', '--max-fps', '60', '--quit-after', '4200',
                '--log-file', (Join-Path $logs "lan-room-$hero.log"),
                '--script', "$TestRoot/lan_match_test.gd", '--', "$hero", '--expect-lobby', '--heroes=3012')) {
                $start.ArgumentList.Add($arg)
            }
            $peers[$hero] = [Diagnostics.Process]::Start($start)
        }
        foreach ($hero in $peers.Keys) {
            $peer = $peers[$hero]
            if (-not $peer.WaitForExit(120000)) { throw "LAN peer $hero timed out" }
            $text = Get-Content -LiteralPath (Join-Path $logs "lan-room-$hero.log") -Raw
            Write-Host $text
            if ($peer.ExitCode -ne 0 -or $text -match '(?m)SCRIPT ERROR|^\s*ERROR:' -or
                $text -notmatch "(?m)^LAN MATCH CHECKS \d+ roster=3012 host=3 hero=$hero failed \[\]") {
                throw "Four-player Windows check failed for hero $hero"
            }
        }
    } finally {
        foreach ($peer in $peers.Values) {
            if (-not $peer.HasExited) { $peer.Kill() }
            $peer.Dispose()
        }
    }
}

Invoke-CheckedGodot -Executable $engine -Name 'import' -Arguments @(
    '--headless', '--path', $projectDirectory, '--import'
)
Invoke-CheckedGodot -Executable $engine -Name 'roster' -Arguments @(
    '--headless', '--path', $projectDirectory, '--quit-after', '5'
) -ExpectedSummary 'AEPUAH! The Game \| native 3D \| ready'
Invoke-CheckedGodot -Executable $engine -Name 'combat' -Arguments @(
    '--headless', '--path', $projectDirectory, '--fixed-fps', '60',
    '--script', '../tools/combat_test.gd', '--quit-after', '100'
) -ExpectedSummary '(?m)^COMBAT CHECKS [0-9]+ failed \[\]'

$executable = Join-Path $OutputDirectory "$player.exe"
Invoke-CheckedGodot -Executable $engine -Name 'export' -Arguments @(
    '--headless', '--path', $projectDirectory,
    '--export-release', $preset, $executable
)
foreach ($requiredFile in @("$player.exe", "$player.pck")) {
    $path = Join-Path $OutputDirectory $requiredFile
    if (-not (Test-Path -LiteralPath $path) -or (Get-Item -LiteralPath $path).Length -eq 0) {
        throw "Export is missing $requiredFile."
    }
}

$notices = Join-Path $OutputDirectory 'licenses'
New-Item -ItemType Directory -Path $notices | Out-Null
Copy-Item -LiteralPath (Join-Path $projectDirectory 'art/Anton-LICENSE.txt') -Destination $notices
Copy-Item -LiteralPath (Join-Path $projectDirectory 'companions/LICENSE.txt') -Destination (Join-Path $notices 'Companions-LICENSE.txt')
Copy-Item -LiteralPath (Join-Path $repoRoot 'heroic/blender/neutral/NOTICE.md') -Destination (Join-Path $notices 'Neutral-head-NOTICE.md')
$readme = Join-Path $OutputDirectory 'README.txt'
if ($Lan) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'lan-readme.txt') -Destination $readme
} else {
    @"
AEPUAH! The Game $version - Windows x86_64

Extract the entire ZIP to a folder, then open AEPUAH.exe.
Keep AEPUAH.pck and all bundled DLLs beside the executable.
Use 1-4 to choose a fighter, Enter to play, C for Combo Lab or V for free walk.
This build uses Forward+ rendering and requires a Vulkan-capable graphics driver.

Built with Godot Engine 4.5.1: https://godotengine.org/license/
Asset notices are in the licenses folder.
Source: https://github.com/dyfaultt/aepuah-the-game
"@ | Set-Content -LiteralPath $readme -Encoding utf8
}

# Check the actual distributable after extraction, away from the source project.
Compress-Archive -Path (Join-Path $OutputDirectory '*') -DestinationPath $archive -CompressionLevel Optimal
$unpackedDirectory = Join-Path $logs 'unpacked'
Expand-Archive -LiteralPath $archive -DestinationPath $unpackedDirectory
$previousLanTest = $env:AEPUAH_LAN_TEST
Push-Location -LiteralPath $unpackedDirectory
try {
    $unpacked = Join-Path $unpackedDirectory "$player.exe"
    Invoke-CheckedGodot -Executable $unpacked -Name 'exported-startup' -Arguments @(
        '--headless', '--quit-after', '5'
    ) -ExpectedSummary 'AEPUAH! The Game \| native 3D \| ready'
    if ($Lan) {
        $env:AEPUAH_LAN_TEST = '1'
        $testRoot = $PSScriptRoot.Replace('\', '/')
        Invoke-CheckedGodot -Executable $unpacked -Name 'lan-session' -Arguments @(
            '--headless', '--script', "$testRoot/lan_session_test.gd"
        ) -ExpectedSummary '(?m)^LAN SESSION CHECKS [0-9]+ failed \[\]'
        Invoke-CheckedGodot -Executable $unpacked -Name 'lan-practice' -Arguments @(
            '--headless', '--max-fps', '60', '--quit-after', '4200',
            '--script', "$testRoot/lan_match_test.gd",
            '--', '2', '--expect-lobby', '--heroes=2'
        ) -ExpectedSummary '(?m)^LAN MATCH CHECKS .*failed \[\]'
        Test-LanRoom -Executable $unpacked -TestRoot $testRoot
    }
} finally {
    if ($Lan) { $env:AEPUAH_LAN_TEST = $previousLanTest }
    Pop-Location
}

$hash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  $([IO.Path]::GetFileName($archive))" | Set-Content -LiteralPath "$archive.sha256" -Encoding ascii
Write-Host "Windows build: $executable"
Write-Host "Windows archive: $archive"
Write-Host "SHA256: $hash"
