<#
.SYNOPSIS
  Picks N persona cards from personas.json, deterministic for a given seed (and state).
.PARAMETER Count
  Number of cards to pick (1..30, default 5).
.PARAMETER Seed
  Integer seed (0..2147483647). When omitted one is generated and printed.
.PARAMETER StateFile
  Optional path. Keeps the unused part of the pool: every card is used once before any
  repeats (a full cycle of all cards), so consecutive runs rotate. Updated after each run.
.PARAMETER Personas
  Path to personas.json (default: next to this script).
#>
param(
    [string]$Count = '5',
    [string]$Seed = '',
    [string]$StateFile = '',
    [string]$Personas = ''
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Stop-Clean {
    param([string]$Message)
    [Console]::Error.WriteLine("pick-personas: $Message")
    exit 2
}
# Count and Seed arrive as text so a bad value gives one clean message, not a parameter trace.
$n0 = 0
if (-not [int]::TryParse($Count, [ref]$n0)) { Stop-Clean "Count must be a whole number" }
[int]$CountN = $n0
$s0 = -1
if ($Seed -ne '') {
    if (-not [int]::TryParse($Seed, [ref]$s0) -or $s0 -lt 0) { Stop-Clean "Seed must be a whole number from 0 to 2147483647" }
}
[int]$SeedN = $s0

if ([string]::IsNullOrEmpty($Personas)) { $Personas = Join-Path $PSScriptRoot 'personas.json' }
if (-not (Test-Path -LiteralPath $Personas)) { Stop-Clean "personas file not found: $Personas" }
$parsed = ConvertFrom-Json -InputObject (Get-Content -LiteralPath $Personas -Raw -Encoding UTF8)
$all = @(foreach ($x in $parsed) { $x })   # unroll: PS 5.1 can return the array as one object
if ($CountN -lt 1 -or $CountN -gt $all.Count) { Stop-Clean "Count must be between 1 and $($all.Count)" }
if ($SeedN -lt 0) { $SeedN = (New-Object System.Random).Next(1, 2000000000) }

# State: line 1 "pool: id id ..." = cards not yet used in this cycle; line 2 "last: id id ..." = previous picks.
# Unknown or repeated ids are dropped; a state file that cannot be read starts a new cycle.
$allIds = @($all | ForEach-Object { $_.id })
$pool = @(); $last = @(); $stateNote = ''; $saveNote = ''
if ($PSBoundParameters.ContainsKey('StateFile') -and [string]::IsNullOrWhiteSpace($StateFile)) { Stop-Clean "StateFile is empty; omit -StateFile to run without state" }
if ($StateFile -ne '') {
    $StateFile = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($StateFile)
    $sd0 = [System.IO.Path]::GetDirectoryName($StateFile)
    if ([string]::IsNullOrEmpty($sd0) -or $sd0 -eq [System.IO.Path]::GetPathRoot($StateFile)) { Stop-Clean "StateFile must be inside a folder, not a drive root: $StateFile" }
}
if ($StateFile -ne '' -and (Test-Path -LiteralPath $StateFile -PathType Leaf)) {
    try {
        foreach ($line in @(Get-Content -LiteralPath $StateFile -Encoding ASCII)) {
            if ($line -match '^pool:\s*(.*)$') { $pool = @($Matches[1] -split '\s+' | Where-Object { $allIds -contains $_ } | Select-Object -Unique) }
            elseif ($line -match '^last:\s*(.*)$') { $last = @($Matches[1] -split '\s+' | Where-Object { $allIds -contains $_ } | Select-Object -Unique) }
        }
    } catch {
        $pool = @(); $last = @(); $stateNote = 'state file unreadable, new cycle started'
    }
}
$cycleStart = $false
if ($StateFile -eq '' -or $pool.Count -eq 0) { $pool = $allIds; $cycleStart = $true }
$excluded = @($allIds | Where-Object { $pool -notcontains $_ })

$rng = New-Object System.Random($SeedN)
function Get-Shuffle {
    param($Items, $Rng)
    $a = @($Items)
    for ($i = $a.Count - 1; $i -gt 0; $i--) {
        $j = $Rng.Next(0, $i + 1)
        $t = $a[$i]; $a[$i] = $a[$j]; $a[$j] = $t
    }
    return ,$a
}

if ($StateFile -ne '' -and $cycleStart) {
    # new cycle: previous run's picks go last so back-to-back runs do not repeat when possible
    $order = @((Get-Shuffle @($pool | Where-Object { $last -notcontains $_ }) $rng)) + @((Get-Shuffle @($pool | Where-Object { $last -contains $_ }) $rng))
} else {
    $order = @((Get-Shuffle $pool $rng))
}
$pickIds = @($order | Select-Object -First $CountN)
$remaining = @($order | Select-Object -Skip $CountN)
if ($pickIds.Count -lt $CountN) {
    # pool ran short: cycle ends, refill with the rest of the cards and take what is still needed;
    # cards not in the previous run come first, so back-to-back runs do not repeat when possible
    $rest = @($allIds | Where-Object { $pickIds -notcontains $_ })
    $others = @((Get-Shuffle @($rest | Where-Object { $last -notcontains $_ }) $rng)) + @((Get-Shuffle @($rest | Where-Object { $last -contains $_ }) $rng))
    $need = $CountN - $pickIds.Count
    $pickIds = @($pickIds) + @($others | Select-Object -First $need)
    $remaining = @($others | Select-Object -Skip $need)
    $excluded = @()
}

if ($StateFile -ne '') {
    try {
        $sd = [System.IO.Path]::GetDirectoryName($StateFile)
        if (-not [string]::IsNullOrEmpty($sd)) { [void][System.IO.Directory]::CreateDirectory($sd) }
        Set-Content -LiteralPath $StateFile -Value @(('pool: ' + ($remaining -join ' ')), ('last: ' + ($pickIds -join ' '))) -Encoding ASCII
    } catch {
        $saveNote = 'state not saved'
    }
}

"seed: $SeedN"
"count: $($pickIds.Count)"
"excluded: $(if ($excluded.Count -gt 0) { $excluded -join ' ' } else { '(none)' })"
"previous: $(if ($last.Count -gt 0) { $last -join ' ' } else { '(none)' })"
if ($StateFile -ne '') { "note: with a state file, the same seed gives the same picks only from the same state file contents" }
if ($stateNote -ne '') { "note: $stateNote" }
if ($saveNote -ne '') { "note: $saveNote" }
$n = 0
foreach ($id in $pickIds) {
    $p = $all | Where-Object { $_.id -eq $id } | Select-Object -First 1
    $n++
    ""
    "[$n] $($p.id) - $($p.name)"
    "Viewpoint: $($p.viewpoint)"
    "Looks for: $($p.looks_for)"
}
