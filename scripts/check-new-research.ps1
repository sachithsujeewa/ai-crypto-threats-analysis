<#
.SYNOPSIS
  Checks arXiv for new research on AI-driven threats to cryptography and appends
  candidate rows to WATCHLIST.md (status "to triage"). No API keys needed.

.DESCRIPTION
  - Reads search queries from scripts/queries.txt (one per line; '#' starts a comment).
  - Queries the public arXiv API (https://export.arxiv.org/api/query), newest first.
  - Keeps only papers first submitted within the last -Days days.
  - Skips arXiv IDs already mentioned in WATCHLIST.md or README.md.
  - Appends a dated section "### YYYY-MM-DD (arXiv check, last N days)" to WATCHLIST.md.

.PARAMETER Days
  Look-back window in days (default 30).

.PARAMETER DryRun
  Show the candidates that would be appended, but do not change WATCHLIST.md.

.PARAMETER MaxResults
  Maximum results fetched per query (default 50).

.PARAMETER QueriesFile
  Query list (default: scripts/queries.txt next to this script).

.PARAMETER WatchlistPath
  Watchlist file to append to (default: WATCHLIST.md in the repo root).

.PARAMETER KnownLinksFiles
  Files scanned for already-known arXiv links (default: WATCHLIST.md and README.md in the repo root).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\check-new-research.ps1 -Days 30 -DryRun

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\check-new-research.ps1 -Days 7
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 3650)]
    [int]$Days = 30,
    [switch]$DryRun,
    [ValidateRange(1, 2000)]
    [int]$MaxResults = 50,
    [string]$QueriesFile,
    [string]$WatchlistPath,
    [string[]]$KnownLinksFiles
)

$ErrorActionPreference = 'Stop'

# Windows PowerShell 5.1 may default to TLS 1.0; arXiv needs TLS 1.2.
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch { }

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot  = Split-Path -Parent $ScriptDir
if (-not $QueriesFile)   { $QueriesFile   = Join-Path $ScriptDir 'queries.txt' }
if (-not $WatchlistPath) { $WatchlistPath = Join-Path $RepoRoot 'WATCHLIST.md' }
if (-not $KnownLinksFiles -or $KnownLinksFiles.Count -eq 0) {
    $KnownLinksFiles = @((Join-Path $RepoRoot 'WATCHLIST.md'), (Join-Path $RepoRoot 'README.md'))
}

if (-not (Test-Path -LiteralPath $QueriesFile))   { Write-Error "Query list not found: $QueriesFile"; exit 2 }
if (-not (Test-Path -LiteralPath $WatchlistPath)) { Write-Error "Watchlist not found: $WatchlistPath"; exit 2 }

function ConvertTo-ArxivQuery {
    param([string]$Text)
    if ($Text -match '(^|[\s(])(ti|au|abs|co|jr|cat|rn|id|all):' -or $Text -match '\s(AND|OR|ANDNOT)\s') {
        return $Text
    }
    $words = $Text -split '\s+' | Where-Object { $_ -ne '' }
    return (($words | ForEach-Object { "all:$_" }) -join ' AND ')
}

function Get-ArxivId {
    # http://arxiv.org/abs/2607.18538v2 -> 2607.18538 ; old style cs/0112017v1 -> cs/0112017
    param([string]$Url)
    $id = $Url -replace '^https?://arxiv\.org/(abs|pdf)/', ''
    $id = $id -replace '\.pdf$', ''
    $id = $id -replace 'v\d+$', ''
    return $id.ToLowerInvariant()
}

function Get-OneLine {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return (($Text -replace '\s+', ' ').Trim())
}

function ConvertTo-Cell {
    # Make text safe inside a Markdown table cell.
    param([string]$Text)
    $t = Get-OneLine $Text
    return ($t -replace '\|', '\|')
}

function Get-ShortFinding {
    # First sentence of the abstract, trimmed to a readable length.
    param([string]$Abstract)
    $a = Get-OneLine $Abstract
    $m = [regex]::Match($a, '^(.+?[.!?])(\s|$)')
    $s = if ($m.Success) { $m.Groups[1].Value } else { $a }
    if ($s.Length -gt 220) { $s = $s.Substring(0, 217).TrimEnd() + '...' }
    return $s
}

function Get-ProposedLayer {
    param([string]$Title, [string]$Abstract)
    $t = (Get-OneLine "$Title $Abstract").ToLowerInvariant()
    $pqc = 'ml-kem|kyber|dilithium|ml-dsa|ntru|saber|post-quantum|post quantum|lattice-based|pqc'
    $sca = 'side-channel|side channel|sidechannel|power analysis|power trace|electromagnetic|sca '
    if ($t -match $sca -and $t -match $pqc) { return '3' }
    if ($t -match '(generated|written) (cryptographic |crypto )?code|code generation|coding assistant|copilot|insecure code') { return '4' }
    if ($t -match 'cryptanaly|break(ing)? (aes|rsa|encryption)|cipher|learning with errors|\blwe\b') { return '1' }
    if ($t -match 'patch|repair|mitigat|defen[cs]e|defensive|constant-time|migration|audit') { return '5' }
    if ($t -match 'vulnerabilit|zero-day|0-day|n-day|exploit|fuzz|memory safety|bug') { return '2' }
    if ($t -match $sca) { return '3' }
    return '?'
}

# ---- Read queries -----------------------------------------------------------
$queries = @()
foreach ($line in (Get-Content -LiteralPath $QueriesFile -Encoding UTF8)) {
    $q = ($line -replace '(^|\s)#.*$', '').Trim()
    if ($q -ne '') { $queries += $q }
}
if ($queries.Count -eq 0) { Write-Error "No queries found in $QueriesFile"; exit 2 }

# ---- Collect already-known arXiv IDs ---------------------------------------
$known = New-Object 'System.Collections.Generic.HashSet[string]'
$idPattern = '(?i)arxiv\.org/(?:abs|pdf)/([a-z\-]+(?:\.[A-Z]{2})?/\d{7}|\d{4}\.\d{4,5})|arxiv:\s*([a-z\-]+(?:\.[A-Z]{2})?/\d{7}|\d{4}\.\d{4,5})'
foreach ($f in $KnownLinksFiles) {
    if (-not (Test-Path -LiteralPath $f)) { continue }
    $content = [IO.File]::ReadAllText($f)
    foreach ($m in [regex]::Matches($content, $idPattern)) {
        $id = if ($m.Groups[1].Success) { $m.Groups[1].Value } else { $m.Groups[2].Value }
        [void]$known.Add($id.ToLowerInvariant())
    }
}
Write-Host ("Known arXiv IDs in {0}: {1}" -f (($KnownLinksFiles | ForEach-Object { Split-Path -Leaf $_ }) -join ', '), $known.Count)

# ---- Query arXiv ------------------------------------------------------------
$today  = (Get-Date).Date
$cutoff = $today.AddDays(-$Days)
$atomNs = 'http://www.w3.org/2005/Atom'
$candidates = [ordered]@{}
$okQueries = 0
$failedQueries = 0
$i = 0

foreach ($q in $queries) {
    $i++
    if ($i -gt 1) { Start-Sleep -Seconds 3 }   # arXiv asks for >= 3 s between requests
    $arxivQuery = ConvertTo-ArxivQuery $q
    $url = 'https://export.arxiv.org/api/query?search_query=' + [uri]::EscapeDataString($arxivQuery) +
           "&sortBy=submittedDate&sortOrder=descending&start=0&max_results=$MaxResults"
    Write-Host ("[{0}/{1}] {2}" -f $i, $queries.Count, $arxivQuery)

    $xml = $null
    for ($attempt = 1; $attempt -le 2 -and $null -eq $xml; $attempt++) {
        try {
            $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 60 -UserAgent 'ai-crypto-threats-kb-watchlist/1.0'
            $text = $resp.Content
            if ($text -is [byte[]]) { $text = [Text.Encoding]::UTF8.GetString($text) }
            $doc = New-Object System.Xml.XmlDocument
            $doc.LoadXml($text)
            $xml = $doc
        } catch {
            Write-Warning ("  attempt {0} failed: {1}" -f $attempt, $_.Exception.Message)
            if ($attempt -lt 2) { Start-Sleep -Seconds 5 }
        }
    }
    if ($null -eq $xml) { $failedQueries++; continue }
    $okQueries++

    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace('a', $atomNs)
    $entries = $xml.SelectNodes('/a:feed/a:entry', $ns)
    $kept = 0
    foreach ($e in $entries) {
        $idNode = $e.SelectSingleNode('a:id', $ns)
        if ($null -eq $idNode) { continue }
        if ($idNode.InnerText -notmatch 'arxiv\.org/abs/') { continue }   # e.g. API error entries
        $id = Get-ArxivId $idNode.InnerText
        $title = Get-OneLine ($e.SelectSingleNode('a:title', $ns).InnerText)
        if ($title -eq 'Error') { continue }
        $publishedText = $e.SelectSingleNode('a:published', $ns).InnerText
        $published = [datetime]::Parse($publishedText, [Globalization.CultureInfo]::InvariantCulture,
                                       [Globalization.DateTimeStyles]::AdjustToUniversal).Date
        if ($published -lt $cutoff) { continue }
        if ($known.Contains($id)) { continue }
        $kept++
        if ($candidates.Contains($id)) {
            if ($candidates[$id].Queries -notcontains $q) { $candidates[$id].Queries += $q }
            continue
        }
        $abstract = Get-OneLine ($e.SelectSingleNode('a:summary', $ns).InnerText)
        $candidates[$id] = [pscustomobject]@{
            Id        = $id
            Date      = $published.ToString('yyyy-MM-dd')
            Title     = $title
            Link      = "https://arxiv.org/abs/$id"
            Abstract  = $abstract
            Queries   = @($q)
        }
    }
    Write-Host ("  {0} entries returned, {1} within last {2} days and not already known" -f $entries.Count, $kept, $Days)
}

if ($okQueries -eq 0) { Write-Error 'All arXiv queries failed (no network, proxy, or arXiv unavailable).'; exit 1 }
if ($failedQueries -gt 0) { Write-Warning "$failedQueries of $($queries.Count) queries failed; results are partial." }

# ---- Build rows -------------------------------------------------------------
$rows = @()
$checked = $today.ToString('yyyy-MM-dd')
foreach ($c in ($candidates.Values | Sort-Object -Property @{Expression = 'Date'; Descending = $true}, Title)) {
    $layer = Get-ProposedLayer -Title $c.Title -Abstract $c.Abstract
    $finding = Get-ShortFinding $c.Abstract
    $rows += ('| {0} | {1} | {2} | [arXiv:{3}]({4}) | {5} | {6} | ? | to triage |' -f `
        $checked, $c.Date, (ConvertTo-Cell $c.Title), $c.Id, $c.Link, $layer, (ConvertTo-Cell $finding))
}

Write-Host ''
Write-Host ("New candidates: {0}" -f $rows.Count)
if ($rows.Count -gt 0) {
    $rows | ForEach-Object { Write-Host $_ }
}

if ($DryRun) {
    Write-Host ''
    Write-Host '[DryRun] WATCHLIST.md was not modified.'
    exit 0
}

if ($rows.Count -eq 0) {
    Write-Host 'Nothing new to append.'
    exit 0
}

# ---- Append to WATCHLIST.md -------------------------------------------------
$bytes = [IO.File]::ReadAllBytes($WatchlistPath)
$hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
$existing = [Text.Encoding]::UTF8.GetString($bytes)
$nl = if ($existing -match "`r`n") { "`r`n" } else { "`n" }

$section = @(
    "### $checked (arXiv check, last $Days days)",
    '',
    "Found by ``scripts/check-new-research.ps1`` across $($queries.Count) arXiv queries ($okQueries succeeded). Review each row and set Status to ``added (#NN)``, ``duplicate``, ``not relevant`` or ``watch``.",
    '',
    '| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |',
    '|---|---|---|---|---|---|---|---|'
) + $rows

$prefix = ''
if ($existing.Length -gt 0 -and -not $existing.EndsWith("`n")) { $prefix = $nl }
if ($existing.Length -gt 0 -and -not ($existing.EndsWith("$nl$nl"))) { $prefix += $nl }
$append = $prefix + (($section -join $nl) + $nl)

$enc = New-Object System.Text.UTF8Encoding($hasBom)
[IO.File]::AppendAllText($WatchlistPath, $append, $enc)
Write-Host ''
Write-Host ("Appended {0} candidate row(s) to {1}" -f $rows.Count, $WatchlistPath)
exit 0
