#Requires -Version 7.4
[CmdletBinding()]
param(
    [string]$RepositoryRoot,
    [string]$ToolsRoot,
    [string]$ArchiveCacheRoot,
    [switch]$SkipHook,
    [switch]$IncludeTestDependencies
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (-not $RepositoryRoot) { $RepositoryRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent }
. (Join-Path $PSScriptRoot 'tools.ps1') -RepositoryRoot $RepositoryRoot

function Receive-NativeArtifact {
    param([string]$Uri, [string]$Destination)
    # PowerShell 7 uses the operating system's HTTPS protocol defaults.
    $savedProgressPreference = $ProgressPreference
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $Uri -OutFile $Destination
    } finally { $ProgressPreference = $savedProgressPreference }
}

function Test-NativeArtifactHash {
    param($Artifact, [string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Missing downloaded artifact $($Artifact.file)." }
    $hash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -cne $Artifact.sha256) { throw "SHA-256 mismatch for $($Artifact.file); expected $($Artifact.sha256), got $hash." }
    if ($Artifact.PSObject.Properties.Name -contains 'integrity') {
        $algorithm = [Security.Cryptography.SHA512]::Create()
        $stream = [IO.File]::OpenRead($Path)
        try { $integrity = 'sha512-' + [Convert]::ToBase64String($algorithm.ComputeHash($stream)) }
        finally { $stream.Dispose(); $algorithm.Dispose() }
        if ($integrity -cne $Artifact.integrity) { throw "npm integrity mismatch for $($Artifact.file)." }
    }
}

function Expand-NativeArtifact {
    param($Artifact, [string]$Path, [string]$Destination)
    $null = New-Item -ItemType Directory -Path $Destination -Force
    if ($Artifact.kind -eq 'exe') {
        Copy-Item -LiteralPath $Path -Destination (Join-Path $Destination ($Artifact.name + '.exe'))
    } elseif ($Artifact.kind -eq 'zip' -or $Artifact.kind -eq 'wheel') {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $archive = [IO.Compression.ZipFile]::OpenRead($Path)
        try {
            foreach ($entry in $archive.Entries) {
                $target = Resolve-NativeLockedPath -ToolsRoot $Destination -RelativePath $entry.FullName
                if (-not $entry.Name) { $null = New-Item -ItemType Directory -Path $target -Force; continue }
                $null = New-Item -ItemType Directory -Path (Split-Path $target -Parent) -Force
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
            }
        } finally { $archive.Dispose() }
    } elseif ($Artifact.kind -eq 'tar') {
        # Git's GNU tar can win PATH and interpret a Windows drive letter as a remote host.
        $tar = Join-Path $env:SystemRoot 'System32/tar.exe'
        if (-not (Test-Path -LiteralPath $tar -PathType Leaf)) { throw "Windows inbox tar is missing at '$tar'." }
        $listing = Invoke-NativeProcess -Command $tar -Arguments @('-tzf', $Path)
        if ($listing.ExitCode -ne 0) { throw "Cannot inspect $($Artifact.file): tar exit $($listing.ExitCode): $($listing.Output)" }
        foreach ($entry in ($listing.Output -split "`n")) {
            if ($entry) { $null = Resolve-NativeLockedPath -ToolsRoot $Destination -RelativePath $entry.TrimEnd("`r", '/') }
        }
        $result = Invoke-NativeProcess -Command $tar -Arguments @('-xzf', $Path, '-C', $Destination)
        if ($result.ExitCode -ne 0) { throw "Cannot extract $($Artifact.file): tar exit $($result.ExitCode): $($result.Output)" }
    } else { throw "Unsupported native artifact type $($Artifact.kind)." }
}

function Get-NativeHookContent {
    # Git's sh quotes paths (including UNC roots and spaces); PowerShell never depends on a profile or PATH formatter.
    @'
#!/bin/sh
# nix-config managed native pre-commit v2
root=$(git rev-parse --show-toplevel) || exit $?
if ! command -v pwsh.exe >/dev/null 2>&1; then
  echo 'Native development environment missing: PowerShell 7 is required; run windows/bootstrap.ps1.' >&2
  exit 1
fi
if [ ! -f "$root/windows/dev/tools.ps1" ]; then
  echo 'Native development environment missing: restore windows/dev/tools.ps1 and run windows/dev/bootstrap.ps1.' >&2
  exit 1
fi
exec pwsh.exe -NoProfile -NonInteractive -File "$root/windows/dev/tools.ps1" -HookName pre-commit -RepositoryRoot "$root"
'@ + "`n"
}

function Invoke-NativeHookGit {
    param([string]$RepositoryRoot, [string[]]$Arguments, [switch]$Optional)
    $result = Invoke-NativeProcess -Command 'git' -Arguments (@('-C', $RepositoryRoot) + $Arguments)
    if ($Optional -and $result.ExitCode -eq 1) { return }
    if ($result.ExitCode -ne 0) { throw "Cannot configure native hook: git exit $($result.ExitCode): $($result.Output)" }
    $result.Output
}

function Get-NativeHookLocation {
    param([string]$RepositoryRoot)
    $gitDir, $commonDir = (Invoke-NativeHookGit $RepositoryRoot @('rev-parse', '--path-format=absolute', '--absolute-git-dir', '--git-common-dir')) -split "`n"
    if ($gitDir -ne $commonDir) {
        $worktreeConfig = (Invoke-NativeHookGit $RepositoryRoot @('config', '--type=bool', '--get', 'extensions.worktreeConfig') -Optional) -eq 'true'
        if (-not $worktreeConfig) {
            $bare = Invoke-NativeHookGit $RepositoryRoot @('config', '--local', '--type=bool', '--get', 'core.bare') -Optional
            $worktree = Invoke-NativeHookGit $RepositoryRoot @('config', '--local', '--get', 'core.worktree') -Optional
            if ($bare -eq 'true' -or $null -ne $worktree) {
                throw 'Migrate shared core.bare or core.worktree settings before enabling Git worktree config for native hooks. See git help worktree.'
            }
        }
        if (-not $worktreeConfig -or $null -eq (Invoke-NativeHookGit $RepositoryRoot @('config', '--worktree', '--get', 'core.hooksPath') -Optional)) {
            return @{ Path = Join-Path $gitDir 'hooks/pre-commit'; SetWorktreePath = $true; EnableWorktreeConfig = -not $worktreeConfig }
        }
    }
    $path = Invoke-NativeHookGit $RepositoryRoot @('rev-parse', '--path-format=absolute', '--git-path', 'hooks/pre-commit')
    @{ Path = $path; SetWorktreePath = $false; EnableWorktreeConfig = $false }
}

function Get-NativeHookPath {
    param([string]$RepositoryRoot)
    (Get-NativeHookLocation -RepositoryRoot $RepositoryRoot).Path
}

function Assert-NativeHookOwnership {
    param([string]$HookPath)
    if (-not (Test-Path -LiteralPath $HookPath)) { return }
    $content = [IO.File]::ReadAllText($HookPath)
    if ($content -cne (Get-NativeHookContent)) {
        throw "Refusing to replace unrelated or modified hook '$HookPath'; review it before native bootstrap."
    }
}

function Install-NativeHook {
    param([string]$RepositoryRoot)
    $location = Get-NativeHookLocation -RepositoryRoot $RepositoryRoot
    $hookPath = $location.Path
    Assert-NativeHookOwnership -HookPath $hookPath
    if (-not (Test-Path -LiteralPath $hookPath)) {
        $null = New-Item -ItemType Directory -Path (Split-Path $hookPath -Parent) -Force
        [IO.File]::WriteAllText($hookPath, (Get-NativeHookContent), (New-Object Text.UTF8Encoding($false)))
    }
    if ($location.EnableWorktreeConfig) {
        $null = Invoke-NativeHookGit $RepositoryRoot @('config', '--local', 'extensions.worktreeConfig', 'true')
    }
    if ($location.SetWorktreePath) {
        $null = Invoke-NativeHookGit $RepositoryRoot @('config', '--worktree', 'core.hooksPath', (Split-Path $hookPath -Parent))
    }
}

function Remove-NativeRetiredTools {
    param([string]$ToolsRoot, [string]$Generation)
    foreach ($directory in Get-ChildItem -LiteralPath $ToolsRoot -Directory -Filter 'generation-*') {
        if ($directory.Name -ceq $Generation -or $directory.Name -cnotmatch '^generation-[0-9a-f]{32}$') { continue }
        try { Remove-Item -LiteralPath $directory.FullName -Recurse -Force }
        catch { Write-Warning "Cannot remove unselected native tools at '$($directory.FullName)': $($_.Exception.Message)" }
    }
}

function Invoke-NativeBootstrap {
    param([string]$RepositoryRoot, [string]$ToolsRoot, [string]$ArchiveCacheRoot, [switch]$SkipHook, [switch]$IncludeTestDependencies)
    if ($env:OS -ne 'Windows_NT') { throw 'The native bootstrap requires Windows x64; Darwin/Linux use the pinned Nix shell.' }
    if (-not [Environment]::Is64BitProcess) { throw 'Run the native bootstrap in a 64-bit PowerShell process.' }
    $RepositoryRoot = [IO.Path]::GetFullPath($RepositoryRoot)
    if (-not $ToolsRoot) { $ToolsRoot = Get-NativeToolsRoot -RepositoryRoot $RepositoryRoot }
    $ToolsRoot = [IO.Path]::GetFullPath($ToolsRoot)
    if ($ArchiveCacheRoot) {
        $ArchiveCacheRoot = [IO.Path]::GetFullPath($ArchiveCacheRoot)
        $separator = [IO.Path]::DirectorySeparatorChar
        $cachePrefix = $ArchiveCacheRoot.TrimEnd('\', '/') + $separator
        $toolsPrefix = $ToolsRoot.TrimEnd('\', '/') + $separator
        if ($cachePrefix.StartsWith($toolsPrefix, [StringComparison]::OrdinalIgnoreCase) -or $toolsPrefix.StartsWith($cachePrefix, [StringComparison]::OrdinalIgnoreCase)) {
            throw 'The archive cache and extracted tools directories must be separate, non-overlapping directories.'
        }
    }
    if (-not $SkipHook) { Assert-NativeHookOwnership -HookPath (Get-NativeHookPath -RepositoryRoot $RepositoryRoot) }
    $null = New-Item -ItemType Directory -Path $ToolsRoot -Force
    $guardPath = Join-Path $ToolsRoot 'bootstrap.lock'
    $guard = [IO.File]::Open($guardPath, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        Install-NativeTools -RepositoryRoot $RepositoryRoot -ToolsRoot $ToolsRoot -ArchiveCacheRoot $ArchiveCacheRoot -SkipHook:$SkipHook -IncludeTestDependencies:$IncludeTestDependencies
    } finally { $guard.Dispose() }
}

function Install-NativeTools {
    param([string]$RepositoryRoot, [string]$ToolsRoot, [string]$ArchiveCacheRoot, [switch]$SkipHook, [switch]$IncludeTestDependencies)
    $lock = Get-NativeDependencies
    $tools = @($lock.tools | Where-Object { -not $_.testOnly -or $IncludeTestDependencies })
    $artifacts = @($lock.artifacts | Where-Object { -not $_.testOnly -or $IncludeTestDependencies })
    $manifestPath = Join-Path $ToolsRoot 'tools.json'
    if (Test-Path -LiteralPath $manifestPath) {
        $current = $true
        try {
            $manifest = Read-NativeToolsManifest -Path $manifestPath
            $installedTools = @($lock.tools | Where-Object { -not $_.testOnly -or $manifest.includeTestDependencies })
            foreach ($definition in $installedTools) { $null = Get-NativeTool -Name $definition.id -ToolsRoot $ToolsRoot }
        } catch {
            # Keep the existing selection until the replacement verifies.
            Write-Output "Replacing native development tools at $ToolsRoot because they no longer match windows/dev/dependencies.lock.json"
            $current = $false
        }
        if ($current -and (-not $IncludeTestDependencies -or $manifest.includeTestDependencies)) {
            if ($ArchiveCacheRoot) {
                # Even an already-installed tool tree must not hide corruption in restored archives.
                foreach ($artifact in $artifacts) {
                    $cachedPath = Resolve-NativeLockedPath -ToolsRoot $ArchiveCacheRoot -RelativePath $artifact.file
                    if (Test-Path -LiteralPath $cachedPath) { Test-NativeArtifactHash -Artifact $artifact -Path $cachedPath }
                }
            }
            Remove-NativeRetiredTools -ToolsRoot $ToolsRoot -Generation $manifest.generation
            if (-not $SkipHook) { Install-NativeHook -RepositoryRoot $RepositoryRoot }
            Write-Output "Native development tools already installed at $ToolsRoot"
            return
        }
    }
    $generation = 'generation-' + [Guid]::NewGuid().ToString('N')
    $stage = Join-Path $ToolsRoot $generation
    $candidateManifest = Join-Path $ToolsRoot "$generation.json"
    $download = Join-Path ([IO.Path]::GetTempPath()) ('native-dev-download-' + [Guid]::NewGuid().ToString('N'))
    $published = $false
    try {
        $null = New-Item -ItemType Directory -Path $stage
        $null = New-Item -ItemType Directory -Path $download
        if ($ArchiveCacheRoot) { $null = New-Item -ItemType Directory -Path $ArchiveCacheRoot -Force }
        foreach ($artifact in $artifacts) {
            $cachedPath = if ($ArchiveCacheRoot) { Resolve-NativeLockedPath -ToolsRoot $ArchiveCacheRoot -RelativePath $artifact.file } else { $null }
            $path = if ($cachedPath -and (Test-Path -LiteralPath $cachedPath)) { $cachedPath } else { Join-Path $download $artifact.file }
            if ($path -ne $cachedPath) { Receive-NativeArtifact -Uri $artifact.url -Destination $path }
            Test-NativeArtifactHash -Artifact $artifact -Path $path
            if ($cachedPath -and $path -ne $cachedPath) { Copy-Item -LiteralPath $path -Destination $cachedPath }
            Expand-NativeArtifact -Artifact $artifact -Path $path -Destination (Resolve-NativeLockedPath -ToolsRoot $stage -RelativePath $artifact.target)
        }
        # Embedded Python is isolated from user/site/PYTHONPATH and contains only the hashed wheel closure.
        [IO.File]::WriteAllText((Join-Path $stage 'python/python313._pth'), "python313.zip`n.`nLib/site-packages`n", (New-Object Text.UTF8Encoding($false)))
        $manifest = [ordered]@{
            schemaVersion = 2
            generation = $generation
            lockSha256 = (Get-FileHash -LiteralPath $script:NativeLockPath -Algorithm SHA256).Hash.ToLowerInvariant()
            includeTestDependencies = [bool]$IncludeTestDependencies
            tools = $tools
        }
        [IO.File]::WriteAllText($candidateManifest, ($manifest | ConvertTo-Json -Depth 10) + "`n", (New-Object Text.UTF8Encoding($false)))
        foreach ($definition in $tools) {
            $null = Get-NativeTool -Name $definition.id -ToolsRoot $ToolsRoot -ManifestPath $candidateManifest
        }
        # Windows can refuse to rename a directory while a scanner holds an executable open.
        # Publish only the validated manifest. The executable tree is already at its final path.
        [IO.File]::Move($candidateManifest, $manifestPath, $true)
        $published = $true
        Remove-NativeRetiredTools -ToolsRoot $ToolsRoot -Generation $generation
        if (-not $SkipHook) { Install-NativeHook -RepositoryRoot $RepositoryRoot }
        Write-Output "Native development tools installed at $ToolsRoot"
    } finally {
        if (Test-Path -LiteralPath $candidateManifest) { Remove-Item -LiteralPath $candidateManifest -Force }
        if (-not $published -and (Test-Path -LiteralPath $stage)) {
            try { Remove-Item -LiteralPath $stage -Recurse -Force }
            catch { Write-Warning "Cannot remove unpublished native tools at '$stage': $($_.Exception.Message)" }
        }
        if (Test-Path -LiteralPath $download) { Remove-Item -LiteralPath $download -Recurse -Force }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    try { Invoke-NativeBootstrap -RepositoryRoot $RepositoryRoot -ToolsRoot $ToolsRoot -ArchiveCacheRoot $ArchiveCacheRoot -SkipHook:$SkipHook -IncludeTestDependencies:$IncludeTestDependencies }
    catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
}
