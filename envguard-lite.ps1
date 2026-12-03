# envguard-lite.ps1 - free edition: 5 read-only checks, changes nothing
[CmdletBinding()]
param([string]$Out = "")
$ErrorActionPreference = 'Continue'
$R = New-Object System.Collections.ArrayList
function A($id, $name, $st, $detail, $hint) { [void]$R.Add([pscustomobject]@{ id = $id; name = $name; status = $st; detail = $detail; hint = $hint }) }
function Have($c) { $null -ne (Get-Command $c -ErrorAction SilentlyContinue) }
function V($c, $a) { try { $x = (& $c $a 2>&1 | Select-Object -First 1); if ($x) { return ($x -as [string]).Trim() } } catch { } return $null }

$os = [System.Environment]::OSVersion.Version
$ps = $PSVersionTable.PSVersion.ToString()
$st = 'OK'; $hint = ''
if ($PSVersionTable.PSEdition -eq 'Desktop' -and $PSVersionTable.PSVersion.Major -lt 5) { $st = 'FAIL'; $hint = 'upgrade to PowerShell 5.1 or 7' }
A 'os' 'OS / PowerShell' $st ("Windows {0}.{1} build {2} | PS {3}" -f $os.Major, $os.Minor, $os.Build, $ps) $hint

if (Have 'git') {
  $gv = V 'git' '--version'
  $un = (& git config --global user.name 2>$null)
  $ue = (& git config --global user.email 2>$null)
  if ([string]::IsNullOrWhiteSpace($un) -or [string]::IsNullOrWhiteSpace($ue)) {
    A 'git' 'git identity' 'WARN' ("{0} | name='{1}' email='{2}'" -f $gv, $un, $ue) 'git config --global user.name/email'
  } else { A 'git' 'git identity' 'OK' ("{0} | {1}" -f $gv, $un) '' }
} else { A 'git' 'git' 'FAIL' 'git not on PATH' 'install Git for Windows' }

$nv = V 'node' '--version'
if ($nv) {
  $nm = V 'npm' '--version'
  $maj = 0; try { $maj = [int](($nv -replace '^v', '').Split('.')[0]) } catch { }
  if ($maj -ge 18) { A 'node' 'node / npm' 'OK' ("node {0} | npm {1}" -f $nv, $nm) '' }
  else { A 'node' 'node / npm' 'WARN' ("node {0} | npm {1}" -f $nv, $nm) 'node >= 18 recommended' }
} else { A 'node' 'node' 'WARN' 'node not on PATH' 'install Node.js LTS' }

try {
  $raw = [Environment]::GetEnvironmentVariable('Path', 'User')
  $u = @($raw -split ';' | Where-Object { $_ -ne '' })
  $dead = @($u | Where-Object { -not (Test-Path -LiteralPath $_ -ErrorAction SilentlyContinue) })
  $dup = @($u | Group-Object | Where-Object { $_.Count -gt 1 })
  if ($dead.Count -gt 0 -or $dup.Count -gt 0) {
    A 'path' 'PATH hygiene' 'WARN' ("user={0} dead={1} dup={2}" -f $u.Count, $dead.Count, $dup.Count) 'full edition can clean this (with backup)'
  } else { A 'path' 'PATH hygiene' 'OK' ("user={0} entries, all valid" -f $u.Count) '' }
} catch { A 'path' 'PATH hygiene' 'WARN' 'unreadable' '' }

try {
  $d = @(Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null }) | Sort-Object { ($_.Free / ($_.Used + $_.Free)) } | Select-Object -First 1
  if ($d) {
    $gb = [math]::Round($d.Free / 1GB, 1)
    $st = 'OK'; $hint = ''
    if ($gb -lt 5) { $st = 'FAIL'; $hint = 'move data off this drive' } elseif ($gb -lt 20) { $st = 'WARN'; $hint = 'clear caches' }
    A 'disk' 'Disk space' $st ("tightest: {0}: {1} GB free" -f $d.Name, $gb) $hint
  }
} catch { A 'disk' 'Disk space' 'WARN' 'probe failed' '' }

$fails = @($R | Where-Object { $_.status -eq 'FAIL' }).Count
$warns = @($R | Where-Object { $_.status -eq 'WARN' }).Count
$oks = @($R | Where-Object { $_.status -eq 'OK' }).Count
$verdict = 'HEALTHY'
if ($fails -gt 0) { $verdict = 'NEEDS ATTENTION' } elseif ($warns -gt 0) { $verdict = 'PASS WITH WARNINGS' }

Write-Host ''
Write-Host ('=' * 70)
Write-Host (" EnvGuard LITE | {0} | OK {1} WARN {2} FAIL {3}" -f $verdict, $oks, $warns, $fails)
Write-Host ('=' * 70)
foreach ($i in $R) {
  Write-Host (" [{0,-4}] {1,-24} {2}" -f $i.status, $i.name, $i.detail)
  if ($i.hint -and $i.status -ne 'OK') { Write-Host ('        -> ' + $i.hint) -ForegroundColor DarkGray }
}
Write-Host ''
Write-Host ' Full edition (11 checks + 3 safe repairs + reports): 19.9 CNY'
Write-Host ' https://troops-kde-converter-protein.trycloudflare.com'
Write-Host ''
if ($Out) { ($R | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath $Out -Encoding UTF8 }
if ($fails -gt 0) { exit 1 } else { exit 0 }
