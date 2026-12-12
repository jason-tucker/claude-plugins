<#
.SYNOPSIS
  Prints a deterministic fingerprint of a git working tree (read-only).
.DESCRIPTION
  Usage: tree-fingerprint.ps1 [-Path <dir>]
  Covers: HEAD commit id and, for every path differing from HEAD in the working tree (tracked
  changes staged or not, untracked non-ignored files), its path and working-tree content hash
  (deleted paths marked). Independent of the index: staging never changes the value.
  Output (2 lines):
    TREE-FP v2 <head12>-<hash16>
    head=<sha> changed-paths=<n>
  Exit 2 with a one-line stderr message if not a git repo or no commits.
  Limits: changes inside submodules and nested repositories are not covered. Git may run a
  repository's own fsmonitor hook (core.fsmonitor) while the status commands execute.
#>
param([string]$Path = '.')

$ErrorActionPreference = 'Stop'

function Fail([string]$msg) {
    [Console]::Error.WriteLine("tree-fingerprint: $msg")
    exit 2
}

function Q([string]$s) { '"' + ($s -replace '"', '\"') + '"' }

# Runs git with raw byte stdout/stdin (nothing goes through a PowerShell pipe).
function Invoke-Git([string[]]$GitArgs, [string]$WorkDir, [byte[]]$StdinBytes, [string]$StdinFile) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $script:GitExe
    $psi.Arguments = (($GitArgs | ForEach-Object { Q $_ }) -join ' ')
    if ($StdinFile) {
        # stdin from a file via cmd redirection: byte exact (a redirected .NET StandardInput
        # writer would prepend a UTF-8 BOM).
        $psi.FileName = $env:ComSpec
        $psi.Arguments = '/d /s /c "' + (Q $script:GitExe) + ' ' + $psi.Arguments + ' < ' + (Q $StdinFile) + '"'
    }
    $psi.WorkingDirectory = $WorkDir
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = ($null -ne $StdinBytes)
    $psi.EnvironmentVariables['GIT_OPTIONAL_LOCKS'] = '0'
    $p = [System.Diagnostics.Process]::Start($psi)
    $ms = New-Object System.IO.MemoryStream
    $outTask = $p.StandardOutput.BaseStream.CopyToAsync($ms)
    $errTask = $p.StandardError.ReadToEndAsync()
    if ($null -ne $StdinBytes) {
        $p.StandardInput.BaseStream.Write($StdinBytes, 0, $StdinBytes.Length)
        $p.StandardInput.BaseStream.Flush()
        $p.StandardInput.Close()
    }
    $outTask.Wait()
    $errTask.Wait()
    $p.WaitForExit()
    $res = New-Object PSObject -Property @{ Code = $p.ExitCode; Out = $ms.ToArray(); Err = $errTask.Result }
    $p.Dispose()
    return $res
}

function AsciiText([byte[]]$b) { [System.Text.Encoding]::ASCII.GetString($b).Trim() }

$gitCmd = Get-Command git -ErrorAction SilentlyContinue
if (-not $gitCmd) { Fail 'git not found on PATH' }
$script:GitExe = $gitCmd.Source

if (-not (Test-Path -LiteralPath $Path -PathType Container)) { Fail "not a directory: $Path" }
$start = (Resolve-Path -LiteralPath $Path).ProviderPath

$r = Invoke-Git @('rev-parse', '--show-toplevel') $start $null
if ($r.Code -ne 0) { Fail "not inside a git repository: $start" }
$root = [System.Text.Encoding]::UTF8.GetString($r.Out).Trim()
$root = $root.Replace('/', '\')

$r = Invoke-Git @('rev-parse', '--verify', 'HEAD') $root $null
if ($r.Code -ne 0) { Fail 'repository has no commits' }
$head = AsciiText $r.Out

$tmpList = Join-Path $env:TEMP ('tree-fp-' + [guid]::NewGuid().ToString('N') + '.lst')
try {
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $set = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)

    # Paths whose working-tree state differs from HEAD (tracked, staged or not; independent of
    # the index for content). Paths only, no content goes through a pipe.
    $r = Invoke-Git @('-c', 'core.quotepath=false', 'diff', 'HEAD', '--name-only', '-z', '--no-renames',
        '--no-ext-diff', '--no-textconv') $root $null
    if ($r.Code -ne 0) { Fail 'git diff failed' }
    foreach ($f in $utf8.GetString($r.Out).Split([char]0, [System.StringSplitOptions]::RemoveEmptyEntries)) {
        if ($f.Length -gt 0) { [void]$set.Add($f) }
    }
    # Untracked, non-ignored files (also covers intent-to-add paths via the diff above).
    $r = Invoke-Git @('-c', 'core.quotepath=false', 'ls-files', '--others', '--exclude-standard', '-z') $root $null
    if ($r.Code -ne 0) { Fail 'git ls-files failed' }
    foreach ($f in $utf8.GetString($r.Out).Split([char]0, [System.StringSplitOptions]::RemoveEmptyEntries)) {
        if ($f.Length -gt 0) { [void]$set.Add($f) }
    }

    $files = New-Object System.Collections.Generic.List[string]
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($f in $set) {
        $full = Join-Path $root ($f.TrimEnd('/').Replace('/', '\'))
        if ($f.EndsWith('/') -or [System.IO.Directory]::Exists($full)) { $lines.Add($f + "`tdir") }
        elseif ([System.IO.File]::Exists($full)) { $files.Add($f) }
        else { $lines.Add($f + "`tdeleted") }
    }
    if ($files.Count -gt 0) {
        [System.IO.File]::WriteAllBytes($tmpList, $utf8.GetBytes(($files -join "`n") + "`n"))
        $r = Invoke-Git @('hash-object', '--no-filters', '--stdin-paths') $root $null $tmpList
        if ($r.Code -ne 0) { Fail ('git hash-object failed: ' + $r.Err.Trim()) }
        $ids = @((AsciiText $r.Out) -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
        if ($ids.Count -ne $files.Count) { Fail 'hash count mismatch' }
        for ($i = 0; $i -lt $files.Count; $i++) { $lines.Add($files[$i] + "`t" + $ids[$i]) }
    }
    $lines.Sort([System.StringComparer]::Ordinal)
    $changedCount = $lines.Count

    $material = "head`n$head`nchanged`n" + ($lines -join "`n") + "`n"
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $hex = ($sha.ComputeHash($utf8.GetBytes($material)) | ForEach-Object { $_.ToString('x2') }) -join ''
}
finally {
    if (Test-Path -LiteralPath $tmpList) { Remove-Item -LiteralPath $tmpList -Force -ErrorAction SilentlyContinue }
}

[Console]::Out.Write("TREE-FP v2 $($head.Substring(0,12))-$($hex.Substring(0,16))`n")
[Console]::Out.Write("head=$head changed-paths=$changedCount`n")
exit 0
