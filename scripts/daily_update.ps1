<#
.SYNOPSIS
  Daily update for the AI crypto threats knowledge base: checks five sources for new
  AI-and-cryptography items, logs candidates in WATCHLIST.md, writes a daily summary,
  and commits and pushes to GitHub. Fully non-interactive, Windows PowerShell 5.1 compatible.

.DESCRIPTION
  Sources (last -Hours hours, default 24):
    1. arXiv cs.CR        - export.arxiv.org API, each query in scripts/queries.txt restricted to cat:cs.CR
    2. IACR ePrint        - https://eprint.iacr.org/rss/rss.xml
    3. Trail of Bits blog - https://blog.trailofbits.com/feed/
    4. The Register       - https://www.theregister.com/security/headlines.atom (RSS 2.0)
    5. Anthropic red team - https://red.anthropic.com/ (no RSS found; light HTML scrape of post cards)
  Items are kept only if they match the relevance filter (scripts/relevance-filter.txt):
  at least one AI term AND at least one crypto/security term. Links already present in
  WATCHLIST.md or in any file under papers/ are skipped.

  EVERY DAY, WITHOUT EXCEPTION: the run rewrites logs/daily-summary-latest.md and appends a
  dated entry to logs/daily-summaries.md, commits (message "daily refresh: N new items (YYYY-MM-DD)"
  or "daily refresh: no new items (YYYY-MM-DD)", with --allow-empty as a fallback) and pushes to
  origin main. If a source fails, the run still commits and the summary names the failed source(s).
  The push is skipped only if git or the network itself fails; that is logged and the exit code is 1.
  Uses the existing GitHub credential helper / GitHub CLI sign-in; never prompts.

.PARAMETER Hours
  Look-back window in hours (default 24).

.PARAMETER NoPush
  Do everything except push (for testing).

.PARAMETER NoCommit
  Do not commit or push; leave changes in the working tree (for testing).

.EXAMPLE
  Manual run (from anywhere):
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Learn\research\ai-crypto-threats-analysis\scripts\daily_update.ps1

.NOTES
  Scheduled task: "AI Crypto Threats Daily Update" (current user, daily 07:00 local time, runs only
  when the user is logged on, StartWhenAvailable, 30-minute limit). Manage it in PowerShell:

    Run now:       Start-ScheduledTask   -TaskName "AI Crypto Threats Daily Update"
    Status:        Get-ScheduledTask     -TaskName "AI Crypto Threats Daily Update"
                   Get-ScheduledTaskInfo -TaskName "AI Crypto Threats Daily Update"
    Enable:        Enable-ScheduledTask  -TaskName "AI Crypto Threats Daily Update"
    Disable:       Disable-ScheduledTask -TaskName "AI Crypto Threats Daily Update"
    Change time:   Set-ScheduledTask -TaskName "AI Crypto Threats Daily Update" -Trigger (New-ScheduledTaskTrigger -Daily -At 08:30)
    Delete:        Unregister-ScheduledTask -TaskName "AI Crypto Threats Daily Update" -Confirm:$false

  Run logs (transcripts) go to logs/runs/ which is gitignored. The summaries in logs/ are committed.
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 8760)]
    [int]$Hours = 24,
    [switch]$NoPush,
    [switch]$NoCommit
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch { }

# Never prompt for credentials.
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'

$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot   = Split-Path -Parent $ScriptDir
$RepoPathExpected = 'C:\Learn\research\ai-crypto-threats-analysis'
if (Test-Path -LiteralPath $RepoPathExpected) { $RepoRoot = $RepoPathExpected }
Set-Location -LiteralPath $RepoRoot

$LogsDir    = Join-Path $RepoRoot 'logs'
$RunsDir    = Join-Path $LogsDir 'runs'
$LatestPath = Join-Path $LogsDir 'daily-summary-latest.md'
$AllPath    = Join-Path $LogsDir 'daily-summaries.md'
$Watchlist  = Join-Path $RepoRoot 'WATCHLIST.md'
$QueriesFile = Join-Path $ScriptDir 'queries.txt'
$FilterFile  = Join-Path $ScriptDir 'relevance-filter.txt'

$NowLocal = Get-Date
$Today    = $NowLocal.ToString('yyyy-MM-dd')
$CutoffUtc = $NowLocal.ToUniversalTime().AddHours(-$Hours)
$GitName  = 'Sachith Jayasinghe'
$GitEmail = 'sachithsujeewa@gmail.com'
$UA       = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) ai-crypto-threats-kb-daily/1.0'

New-Item -ItemType Directory -Force -Path $LogsDir, $RunsDir | Out-Null
$RunLog = Join-Path $RunsDir ("daily-update-{0}.log" -f $NowLocal.ToString('yyyyMMdd-HHmmss'))
$script:Transcribing = $false
try { Start-Transcript -Path $RunLog -Force | Out-Null; $script:Transcribing = $true } catch { }

$errors = New-Object System.Collections.Generic.List[string]
$sourceStatus = [ordered]@{}
$exitCode = 0

function Write-Log { param([string]$Message) Write-Host ("[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $Message) }

function Invoke-Git {
    # Runs git, returns @{ Code; Output }. Never throws.
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & git @GitArgs 2>&1 | ForEach-Object { "$_" }
        $code = $LASTEXITCODE
    } catch {
        $out = @($_.Exception.Message); $code = 1
    } finally { $ErrorActionPreference = $prev }
    return @{ Code = $code; Output = ($out -join "`n") }
}

function Get-WebText {
    # Downloads raw bytes and decodes them as UTF-8. Windows PowerShell 5.1's Invoke-WebRequest
    # decodes responses without a charset as ISO-8859-1, which garbles UTF-8 characters (e.g. en dashes).
    param([string]$Url)
    $req = [System.Net.HttpWebRequest]::Create($Url)
    $req.UserAgent = $UA
    $req.Timeout = 60000
    $req.ReadWriteTimeout = 60000
    $req.AutomaticDecompression = [System.Net.DecompressionMethods]::GZip -bor [System.Net.DecompressionMethods]::Deflate
    $resp = $req.GetResponse()
    try {
        $ms = New-Object System.IO.MemoryStream
        $stream = $resp.GetResponseStream()
        $stream.CopyTo($ms)
        $bytes = $ms.ToArray()
    } finally {
        $resp.Close()
    }
    $offset = 0
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $offset = 3 }
    return [Text.Encoding]::UTF8.GetString($bytes, $offset, $bytes.Length - $offset)
}

function ConvertTo-PlainText {
    param([string]$Html)
    if ([string]::IsNullOrEmpty($Html)) { return '' }
    $t = [regex]::Replace($Html, '(?is)<(script|style)[^>]*>.*?</\1>', ' ')
    $t = [regex]::Replace($t, '<[^>]+>', ' ')
    $t = [System.Net.WebUtility]::HtmlDecode($t)
    return ([regex]::Replace($t, '\s+', ' ')).Trim()
}

function ConvertTo-Cell {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    $t = ([regex]::Replace($Text, '\s+', ' ')).Trim()
    return ($t -replace '\|', '\|')
}

function Get-FirstSentence {
    param([string]$Text, [int]$Max = 220)
    $a = if ($Text) { ([regex]::Replace($Text, '\s+', ' ')).Trim() } else { '' }
    $m = [regex]::Match($a, '^(.+?[.!?])(\s|$)')
    $s = if ($m.Success) { $m.Groups[1].Value } else { $a }
    if ($s.Length -gt $Max) { $s = $s.Substring(0, $Max - 3).TrimEnd() + '...' }
    return $s
}

function ConvertTo-UtcDate {
    # Parses RFC 822 / ISO 8601 / "MMM d, yyyy" dates; returns $null if unparseable.
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $t = $Text.Trim()
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $styles = [Globalization.DateTimeStyles]::AdjustToUniversal -bor [Globalization.DateTimeStyles]::AssumeUniversal
    $formats = @('ddd, dd MMM yyyy HH:mm:ss zzz', 'ddd, d MMM yyyy HH:mm:ss zzz', 'ddd, dd MMM yyyy HH:mm:ss K',
                 'yyyy-MM-ddTHH:mm:ssZ', 'yyyy-MM-ddTHH:mm:ssK', 'yyyy-MM-ddTHH:mm:ss.fffZ',
                 'MMM d, yyyy', 'MMMM d, yyyy', 'yyyy-MM-dd')
    foreach ($f in $formats) {
        $dto = [datetimeoffset]::MinValue
        if ([datetimeoffset]::TryParseExact($t, $f, $inv, $styles, [ref]$dto)) { return $dto.UtcDateTime }
    }
    $dto = [datetimeoffset]::MinValue
    if ([datetimeoffset]::TryParse($t, $inv, $styles, [ref]$dto)) { return $dto.UtcDateTime }
    return $null
}

function Get-NormalizedLink {
    param([string]$Link)
    if (-not $Link) { return '' }
    $l = $Link.Trim().ToLowerInvariant()
    $l = $l -replace '^http://', 'https://'
    $l = $l -replace '#.*$', ''
    $l = $l.TrimEnd('/')
    return $l
}

function ConvertTo-ArxivQuery {
    param([string]$Text)
    if ($Text -match '(^|[\s(])(ti|au|abs|co|jr|cat|rn|id|all):' -or $Text -match '\s(AND|OR|ANDNOT)\s') { return $Text }
    $words = $Text -split '\s+' | Where-Object { $_ -ne '' }
    return (($words | ForEach-Object { "all:$_" }) -join ' AND ')
}

# ---- Relevance filter -------------------------------------------------------
function Read-KeywordGroups {
    param([string]$Path)
    $groups = @{ ai = New-Object System.Collections.Generic.List[string]; crypto = New-Object System.Collections.Generic.List[string] }
    $current = $null
    foreach ($line in (Get-Content -LiteralPath $Path -Encoding UTF8)) {
        $l = $line.Trim()
        if ($l -eq '' -or $l.StartsWith('#')) { continue }
        if ($l -match '^\[(.+)\]$') { $current = $Matches[1].ToLowerInvariant(); continue }
        if ($current -and $groups.ContainsKey($current)) { $groups[$current].Add($l) }
    }
    return $groups
}

function Test-Keyword {
    # Terms wrapped in slashes are regexes; others are whole-word, case-insensitive literals.
    param([string]$Text, [string]$Term)
    if ($Term.Length -gt 2 -and $Term.StartsWith('/') -and $Term.EndsWith('/')) {
        return [regex]::IsMatch($Text, $Term.Substring(1, $Term.Length - 2), [Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    return [regex]::IsMatch($Text, '(?<![\w])' + [regex]::Escape($Term) + '(?![\w])', [Text.RegularExpressions.RegexOptions]::IgnoreCase)
}

function Get-Relevance {
    param([string]$Text, $Groups)
    $ai = $false; $crypto = $false
    foreach ($t in $Groups.ai)     { if (Test-Keyword $Text $t) { $ai = $true; break } }
    foreach ($t in $Groups.crypto) { if (Test-Keyword $Text $t) { $crypto = $true; break } }
    return ($ai -and $crypto)
}

function Get-ProposedLayer {
    param([string]$Text)
    $t = $Text.ToLowerInvariant()
    $pqc = 'ml-kem|kyber|dilithium|ml-dsa|ntru|saber|post-quantum|post quantum|lattice|pqc'
    $sca = 'side-channel|side channel|sidechannel|power analysis|power trace|electromagnetic'
    if ($t -match $sca -and $t -match $pqc) { return '3' }
    if ($t -match '(generated|written) (cryptographic |crypto )?code|code generation|coding assistant|copilot|insecure code') { return '4' }
    if ($t -match 'cryptanaly|break(ing)? (aes|rsa|encryption)|cipher|learning with errors|\blwe\b|lattice') { return '1' }
    if ($t -match 'patch|repair|mitigat|defen[cs]e|defensive|constant-time|migration|audit|formal verification') { return '5' }
    if ($t -match 'vulnerabilit|zero-day|0-day|n-day|exploit|fuzz|memory safety|bug|openssl|tls') { return '2' }
    if ($t -match $sca) { return '3' }
    return '?'
}

# ---- Known links ------------------------------------------------------------
function Get-KnownText {
    $sb = New-Object System.Text.StringBuilder
    if (Test-Path -LiteralPath $Watchlist) { [void]$sb.AppendLine([IO.File]::ReadAllText($Watchlist)) }
    $papersDir = Join-Path $RepoRoot 'papers'
    if (Test-Path -LiteralPath $papersDir) {
        foreach ($f in (Get-ChildItem -LiteralPath $papersDir -Recurse -File -Filter *.md)) {
            [void]$sb.AppendLine([IO.File]::ReadAllText($f.FullName))
        }
    }
    $readme = Join-Path $RepoRoot 'README.md'
    if (Test-Path -LiteralPath $readme) { [void]$sb.AppendLine([IO.File]::ReadAllText($readme)) }
    return $sb.ToString().ToLowerInvariant()
}

function Test-Known {
    param([string]$Link, [string]$KnownText, [string]$ArxivId, [string]$EprintId)
    $n = Get-NormalizedLink $Link
    if ($n -and $KnownText.Contains($n)) { return $true }
    if ($ArxivId -and $KnownText -match ('arxiv[:/\s]+(abs/|pdf/)?' + [regex]::Escape($ArxivId))) { return $true }
    if ($EprintId -and $KnownText.Contains('eprint.iacr.org/' + $EprintId)) { return $true }
    return $false
}

# ---- Source parsers ---------------------------------------------------------
function Read-FeedItems {
    # RSS 2.0 <item> or Atom <entry>.
    param([string]$XmlText, [string]$SourceName)
    $doc = New-Object System.Xml.XmlDocument
    $doc.LoadXml($XmlText)
    $result = @()
    $nodes = $doc.SelectNodes('//*[local-name()="item" or local-name()="entry"]')
    foreach ($n in $nodes) {
        $title = ''; $link = ''; $dateText = ''; $desc = ''; $encoded = ''
        foreach ($c in $n.ChildNodes) {
            switch ($c.LocalName) {
                'title' { if (-not $title) { $title = $c.InnerText } }
                'link' {
                    if ($c.Attributes -and $c.Attributes['href']) {
                        $rel = if ($c.Attributes['rel']) { $c.Attributes['rel'].Value } else { 'alternate' }
                        if (-not $link -or $rel -eq 'alternate') { $link = $c.Attributes['href'].Value }
                    } elseif (-not $link) { $link = $c.InnerText }
                }
                'pubDate'   { if (-not $dateText) { $dateText = $c.InnerText } }
                'published' { if (-not $dateText) { $dateText = $c.InnerText } }
                'updated'   { if (-not $dateText) { $dateText = $c.InnerText } }
                'description' { if (-not $desc) { $desc = $c.InnerText } }
                'summary'     { if (-not $desc) { $desc = $c.InnerText } }
                'encoded'     { if (-not $encoded) { $encoded = $c.InnerText } }
            }
        }
        # The Register's <description> is a standfirst that can be unrelated to the article, and the
        # full article text (<content:encoded>) mentions AI and vulnerabilities too often to filter on.
        # So for The Register the title plus standfirst are used for the relevance filter.
        if (-not $link) {
            $g = $n.SelectSingleNode('*[local-name()="guid"]')
            if ($g -and $g.InnerText -match '^https?://') { $link = $g.InnerText }
        }
        $result += [pscustomobject]@{
            Source   = $SourceName
            Title    = ConvertTo-PlainText $title
            Link     = $link.Trim()
            DateUtc  = ConvertTo-UtcDate $dateText
            DateText = $dateText
            Summary  = ConvertTo-PlainText $desc
        }
    }
    return $result
}

function Read-AnthropicRedTeam {
    # Light HTML scrape: each post is an <article> card with <time>Date</time> and a title link.
    param([string]$Html)
    $result = @()
    $cards = [regex]::Split($Html, '<article\b')
    for ($i = 1; $i -lt $cards.Count; $i++) {
        $c = $cards[$i]
        $end = $c.IndexOf('</article>')
        if ($end -ge 0) { $c = $c.Substring(0, $end) }
        $tm = [regex]::Match($c, '(?is)<time[^>]*>(.*?)</time>')
        $am = [regex]::Match($c, '(?is)<a\b[^>]*class="[^"]*metaTitleLink[^"]*"[^>]*href="([^"]+)"[^>]*>(.*?)</a>')
        if (-not $am.Success) {
            $am = [regex]::Match($c, '(?is)<h3\b[^>]*>\s*<a\b[^>]*href="([^"]+)"[^>]*>(.*?)</a>')
        }
        if (-not $am.Success) { continue }
        $href = [System.Net.WebUtility]::HtmlDecode($am.Groups[1].Value)
        if ($href.StartsWith('/')) { $href = 'https://red.anthropic.com' + $href }
        $result += [pscustomobject]@{
            Source   = 'Anthropic red team'
            Title    = ConvertTo-PlainText $am.Groups[2].Value
            Link     = $href
            DateUtc  = if ($tm.Success) { ConvertTo-UtcDate (ConvertTo-PlainText $tm.Groups[1].Value) } else { $null }
            DateText = if ($tm.Success) { ConvertTo-PlainText $tm.Groups[1].Value } else { '' }
            Summary  = ''
        }
    }
    return $result
}

# =============================================================================
Write-Log "Daily update started in $RepoRoot (window: last $Hours h, cutoff UTC $($CutoffUtc.ToString('yyyy-MM-dd HH:mm')))"

# ---- 1. git pull --ff-only --------------------------------------------------
$pull = Invoke-Git pull --ff-only origin main
if ($pull.Code -ne 0) {
    $errors.Add("git pull --ff-only failed: $($pull.Output)")
    Write-Log "WARNING: git pull failed: $($pull.Output)"
} else {
    Write-Log "git pull: $($pull.Output.Trim())"
}

# ---- 2. Load filter and known links -----------------------------------------
$groups = $null
try {
    $groups = Read-KeywordGroups $FilterFile
    if ($groups.ai.Count -eq 0 -or $groups.crypto.Count -eq 0) { throw "relevance-filter.txt must define [ai] and [crypto] groups" }
} catch {
    $errors.Add("Could not load relevance filter: $($_.Exception.Message)")
}
$knownText = Get-KnownText

# ---- 3. Fetch sources -------------------------------------------------------
$allItems = @()

# 3a. arXiv cs.CR
$arxivOk = 0; $arxivFail = 0; $arxivItems = @()
try {
    $queries = @()
    foreach ($line in (Get-Content -LiteralPath $QueriesFile -Encoding UTF8)) {
        $q = ($line -replace '(^|\s)#.*$', '').Trim()
        if ($q -ne '') { $queries += $q }
    }
    $qi = 0
    foreach ($q in $queries) {
        $qi++
        if ($qi -gt 1) { Start-Sleep -Seconds 3 }
        $aq = 'cat:cs.CR AND (' + (ConvertTo-ArxivQuery $q) + ')'
        $url = 'https://export.arxiv.org/api/query?search_query=' + [uri]::EscapeDataString($aq) +
               '&sortBy=submittedDate&sortOrder=descending&start=0&max_results=100'
        try {
            $items = Read-FeedItems -XmlText (Get-WebText $url) -SourceName 'arXiv cs.CR'
            $arxivItems += $items
            $arxivOk++
            Write-Log ("arXiv [{0}/{1}] {2}: {3} entries" -f $qi, $queries.Count, $aq, @($items).Count)
        } catch {
            $arxivFail++
            Write-Log ("arXiv [{0}/{1}] failed: {2}" -f $qi, $queries.Count, $_.Exception.Message)
        }
    }
} catch {
    $arxivFail++
    Write-Log "arXiv query list error: $($_.Exception.Message)"
}
if ($arxivOk -gt 0 -and $arxivFail -eq 0) { $sourceStatus['arXiv cs.CR'] = 'ok' }
elseif ($arxivOk -gt 0) { $sourceStatus['arXiv cs.CR'] = "partial ($arxivFail of $($arxivOk + $arxivFail) queries failed)" }
else { $sourceStatus['arXiv cs.CR'] = 'FAILED' }
$allItems += $arxivItems

# 3b-3d. Feeds
$feeds = [ordered]@{
    'IACR ePrint'        = 'https://eprint.iacr.org/rss/rss.xml'
    'Trail of Bits blog' = 'https://blog.trailofbits.com/feed/'
    'The Register'       = 'https://www.theregister.com/security/headlines.atom'
}
foreach ($name in $feeds.Keys) {
    try {
        $items = Read-FeedItems -XmlText (Get-WebText $feeds[$name]) -SourceName $name
        if (@($items).Count -eq 0) { throw 'feed contained no items' }
        $allItems += $items
        $sourceStatus[$name] = 'ok'
        Write-Log ("{0}: {1} entries" -f $name, @($items).Count)
    } catch {
        $sourceStatus[$name] = 'FAILED'
        Write-Log ("{0} failed: {1}" -f $name, $_.Exception.Message)
    }
}

# 3e. Anthropic red team (HTML scrape)
try {
    $items = Read-AnthropicRedTeam (Get-WebText 'https://red.anthropic.com/')
    if (@($items).Count -eq 0) { throw 'no post cards found (page layout may have changed)' }
    $allItems += $items
    $sourceStatus['Anthropic red team'] = 'ok (HTML scrape)'
    Write-Log ("Anthropic red team: {0} posts" -f @($items).Count)
} catch {
    $sourceStatus['Anthropic red team'] = 'FAILED'
    Write-Log ("Anthropic red team failed: {0}" -f $_.Exception.Message)
}

# ---- 4. Filter: window, relevance, known, duplicates ------------------------
$stats = [ordered]@{}
foreach ($s in $sourceStatus.Keys) { $stats[$s] = @{ fetched = 0; inWindow = 0; relevant = 0; known = 0; new = 0 } }
$new = [ordered]@{}
foreach ($it in $allItems) {
    $st = $stats[$it.Source]
    $st.fetched++
    if ($null -eq $it.DateUtc) { continue }
    if ($it.DateUtc -lt $CutoffUtc) { continue }
    $st.inWindow++
    $text = "$($it.Title) $($it.Summary)"
    if (-not $groups -or -not (Get-Relevance -Text $text -Groups $groups)) { continue }
    $st.relevant++
    $arxivId = $null; $eprintId = $null
    if ($it.Link -match 'arxiv\.org/(?:abs|pdf)/([^v\s]+?)(v\d+)?$') { $arxivId = $Matches[1].ToLowerInvariant() }
    if ($it.Link -match 'eprint\.iacr\.org/(\d{4}/\d+)') { $eprintId = $Matches[1] }
    if (Test-Known -Link $it.Link -KnownText $knownText -ArxivId $arxivId -EprintId $eprintId) { $st.known++; continue }
    if ($arxivId) { $it.Link = "https://arxiv.org/abs/$arxivId" }
    $key = if ($arxivId) { "arxiv:$arxivId" } elseif ($eprintId) { "eprint:$eprintId" } else { Get-NormalizedLink $it.Link }
    if ($new.Contains($key)) { continue }
    $st.new++
    $finding = Get-FirstSentence $it.Summary
    if (-not $finding) { $finding = $it.Title }
    $new[$key] = [pscustomobject]@{
        Source  = $it.Source
        Date    = $it.DateUtc.ToLocalTime().ToString('yyyy-MM-dd')
        DateUtc = $it.DateUtc
        Title   = $it.Title
        Link    = ($it.Link -replace '^http://', 'https://')
        Layer   = Get-ProposedLayer $text
        Finding = $finding
    }
}
$newItems = @($new.Values | Sort-Object -Property DateUtc -Descending)
foreach ($s in $stats.Keys) {
    $x = $stats[$s]
    Write-Log ("{0}: status={1}; fetched={2}, in window={3}, relevant={4}, already known={5}, new={6}" -f $s, $sourceStatus[$s], $x.fetched, $x.inWindow, $x.relevant, $x.known, $x.new)
}

# ---- 5. Append to WATCHLIST.md ----------------------------------------------
function Add-TextToFile {
    param([string]$Path, [string]$Text, [switch]$EnsureBlankLineBefore)
    $hasBom = $false; $existing = ''
    if (Test-Path -LiteralPath $Path) {
        $bytes = [IO.File]::ReadAllBytes($Path)
        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
        $existing = [Text.Encoding]::UTF8.GetString($bytes)
        if ($hasBom -and $existing.Length -gt 0 -and $existing[0] -eq [char]0xFEFF) { $existing = $existing.Substring(1) }
    }
    $nl = "`n"
    $prefix = ''
    if ($EnsureBlankLineBefore -and $existing.Length -gt 0) {
        if (-not $existing.EndsWith("`n")) { $prefix = $nl }
        if (-not $existing.EndsWith("$nl$nl")) { $prefix += $nl }
    }
    $enc = New-Object System.Text.UTF8Encoding($hasBom)
    [IO.File]::WriteAllText($Path, $existing + $prefix + $Text, $enc)
}

if ($newItems.Count -gt 0) {
    $rows = foreach ($c in $newItems) {
        $label = $c.Source
        '| {0} | {1} | {2} | [{3}]({4}) | {5} | {6} | concern?/bluff? (to triage) | to triage |' -f `
            $Today, $c.Date, (ConvertTo-Cell $c.Title), $label, $c.Link, $c.Layer, (ConvertTo-Cell $c.Finding)
    }
    $section = @(
        "### $Today (daily update, last $Hours h)",
        '',
        "Found by ``scripts/daily_update.ps1``. Review each row, set the Tag to Concern / Bluff / Mitigation / Context and the Status to ``added (#NN)``, ``duplicate``, ``not relevant`` or ``watch``.",
        '',
        '| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |',
        '|---|---|---|---|---|---|---|---|'
    ) + $rows
    try {
        Add-TextToFile -Path $Watchlist -Text (($section -join "`n") + "`n") -EnsureBlankLineBefore
        Write-Log "Appended $($newItems.Count) row(s) to WATCHLIST.md"
    } catch {
        $errors.Add("Could not append to WATCHLIST.md: $($_.Exception.Message)")
    }
}

# ---- 6. Daily summary (< 150 words) -----------------------------------------
$failedSources = @($sourceStatus.Keys | Where-Object { $sourceStatus[$_.ToString()] -like 'FAILED*' -or $sourceStatus[$_.ToString()] -like 'partial*' })
$sum = New-Object System.Collections.Generic.List[string]
$sum.Add("### $Today daily update (run $($NowLocal.ToString('HH:mm')) local, window last $Hours h)")
$sum.Add('')
if ($newItems.Count -eq 0) {
    $sum.Add("**Nothing new found.** No new relevant AI-and-cryptography items in the last $Hours hours.")
} else {
    $sum.Add("**$($newItems.Count) new item(s)** added to WATCHLIST.md as ``to triage``:")
    $sum.Add('')
    $shown = 0
    foreach ($c in $newItems) {
        if ($shown -ge 8) { $sum.Add("- ... and $($newItems.Count - $shown) more (see WATCHLIST.md)."); break }
        $t = $c.Title; if ($t.Length -gt 110) { $t = $t.Substring(0, 107) + '...' }
        $sum.Add("- $($c.Date) [$t]($($c.Link)) ($($c.Source), layer $($c.Layer))")
        $shown++
    }
}
$sum.Add('')
$sum.Add('Sources: ' + (($sourceStatus.Keys | ForEach-Object { "$_ = $($sourceStatus[$_.ToString()])" }) -join '; ') + '.')
if ($failedSources.Count -gt 0) { $sum.Add('') ; $sum.Add("**Source failures:** $($failedSources -join ', ').") }
$summaryBody = $sum -join "`n"


# ---- 7. Commit and push every day -------------------------------------------
$commitMsg = if ($newItems.Count -gt 0) { "daily refresh: $($newItems.Count) new items ($Today)" } else { "daily refresh: no new items ($Today)" }
$commitResult = 'not attempted'; $pushResult = 'not attempted'; $commitHash = ''

function Write-Summaries {
    param([string]$Body)
    $full = $Body + "`n"
    try {
        $enc = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($LatestPath, "# Daily summary (latest)`n`n" + $full, $enc)
        if (-not (Test-Path -LiteralPath $AllPath)) {
            [IO.File]::WriteAllText($AllPath, "# Daily summaries`n`nOne entry per run of ``scripts/daily_update.ps1``, newest at the bottom.`n", $enc)
        }
        Add-TextToFile -Path $AllPath -Text $full -EnsureBlankLineBefore
    } catch {
        $errors.Add("Could not write logs: $($_.Exception.Message)")
    }
}

Write-Summaries -Body $summaryBody

if ($NoCommit) {
    $commitResult = 'skipped (-NoCommit)'; $pushResult = 'skipped (-NoCommit)'
} else {
    # Stage only knowledge-base content; never logs/runs (gitignored). Untracked files under these paths are included.
    $add = Invoke-Git add -A -- WATCHLIST.md KNOWLEDGE_BASE.md README.md logs scripts papers .gitignore
    if ($add.Code -ne 0) { $errors.Add("git add failed: $($add.Output)") }
    $c = Invoke-Git -c "user.name=$GitName" -c "user.email=$GitEmail" commit -m $commitMsg
    if ($c.Code -ne 0) {
        Write-Log "Normal commit failed, retrying with --allow-empty: $($c.Output)"
        $c = Invoke-Git -c "user.name=$GitName" -c "user.email=$GitEmail" commit --allow-empty -m $commitMsg
    }
    if ($c.Code -ne 0) {
        $commitResult = 'FAILED'
        $errors.Add("git commit failed: $($c.Output)")
    } else {
        $h = Invoke-Git rev-parse --short HEAD
        $commitHash = $h.Output.Trim()
        $commitResult = "$commitHash `"$commitMsg`""
        Write-Log "Committed $commitResult"
    }

    if ($commitResult -eq 'FAILED') {
        $pushResult = 'skipped (commit failed)'
    } elseif ($NoPush) {
        $pushResult = 'skipped (-NoPush)'
    } else {
        $p = Invoke-Git push origin main
        if ($p.Code -ne 0) {
            # Maybe the remote moved; try one ff-only pull and push again.
            Write-Log "Push failed, trying git pull --ff-only and retrying: $($p.Output)"
            $null = Invoke-Git pull --ff-only origin main
            $p = Invoke-Git push origin main
        }
        if ($p.Code -ne 0) {
            $pushResult = 'FAILED'
            $errors.Add("git push failed: $($p.Output)")
        } else {
            $pushResult = 'ok'
            Write-Log "Pushed to origin main"
        }
    }
}

# ---- 8. Report --------------------------------------------------------------
Write-Host ''
Write-Host '===== Daily summary ====='
Write-Host $summaryBody
Write-Host "Git: commit $commitResult; push $pushResult."
if ($errors.Count -gt 0) {
    Write-Host ''
    Write-Host '===== Errors ====='
    foreach ($e in $errors) { Write-Host "ERROR: $e" }
    $exitCode = 1
}
if ($failedSources.Count -gt 0 -and $exitCode -eq 0) {
    # Source failures are reported in the summary; exit 0 so the task history shows the commit succeeded.
    Write-Log "Completed with source failures: $($failedSources -join ', ')"
}
Write-Log "Daily update finished with exit code $exitCode"
if ($script:Transcribing) { try { Stop-Transcript | Out-Null } catch { } }
exit $exitCode
