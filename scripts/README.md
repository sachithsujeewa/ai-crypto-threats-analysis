# scripts/

Tools for checking for new AI-and-cryptography research and logging candidates in [WATCHLIST.md](../WATCHLIST.md).

| File | Purpose |
|---|---|
| [check-new-research.ps1](check-new-research.ps1) | Windows PowerShell 5.1+ / PowerShell 7. Queries the public arXiv API, filters by date, skips known links, appends a dated `to triage` section to `WATCHLIST.md`. No API keys. |
| [check-new-research.sh](check-new-research.sh) | Optional bash equivalent (needs `bash`, `curl`, `python3`). Same queries, filters and output format. |
| [queries.txt](queries.txt) | The arXiv search queries, one per line. `#` starts a comment. |
| [daily_update.ps1](daily_update.ps1) | Daily scheduled update: five sources (arXiv cs.CR, IACR ePrint, Trail of Bits, The Register, Anthropic red team), relevance filter, WATCHLIST.md, daily summaries in `logs/`, commit and push every day. |
| [relevance-filter.txt](relevance-filter.txt) | Keyword filter for the daily update: at least one `[ai]` term and one `[crypto]` term. |

## PowerShell usage

Run from the repo root (Windows PowerShell or `pwsh`):

```powershell
# Preview what would be appended; writes nothing
powershell -ExecutionPolicy Bypass -File scripts\check-new-research.ps1 -Days 30 -DryRun

# Append new candidates to WATCHLIST.md
powershell -ExecutionPolicy Bypass -File scripts\check-new-research.ps1 -Days 30
```

Parameters:

| Parameter | Default | Meaning |
|---|---|---|
| `-Days` | `30` | Only keep papers submitted to arXiv within the last N days. |
| `-DryRun` | off | Print the candidates that would be added, but do not modify `WATCHLIST.md`. |
| `-MaxResults` | `50` | Maximum arXiv results fetched per query (sorted newest first). |
| `-QueriesFile` | `scripts/queries.txt` | Query list to use. |
| `-WatchlistPath` | `WATCHLIST.md` | Watchlist to append to. |
| `-KnownLinksFiles` | `WATCHLIST.md`, `README.md` | Files scanned for links that should be skipped as already known. |

Exit codes: `0` success; `1` all queries failed (for example no network); `2` a required file is missing. If only some queries fail, the script warns and continues with the rest.

## How it works

1. Reads each non-comment line of `queries.txt` and sends it to `https://export.arxiv.org/api/query` as `search_query`, sorted by `submittedDate` descending. If a line already contains an arXiv field prefix (`ti:`, `abs:`, `au:`, `cat:`, `all:`, ...) or a boolean operator, it is sent as written; otherwise every word is matched against all fields with `AND` (so `LLM cryptanalysis` becomes `all:LLM AND all:cryptanalysis`).
2. Parses the Atom feed. For each entry it records the arXiv ID (version suffix removed, so `v1` and `v2` count as the same paper), title, abstract and first-submission date.
3. Drops entries older than `-Days` days.
4. Drops entries whose arXiv ID already appears anywhere in `WATCHLIST.md` or `README.md` (in any `arxiv.org/abs`, `arxiv.org/pdf` or `arXiv:` form).
5. De-duplicates across queries, recording every query that matched a paper.
6. Suggests a layer from simple keyword rules (post-quantum side channels -> 3; LLM-generated crypto code -> 4; cryptanalysis -> 1; defensive tools, mitigations, PQC transition -> 5; vulnerability discovery and exploitation -> 2; otherwise `?`). The suggestion is only a hint for triage.
7. Appends a section headed `### YYYY-MM-DD (arXiv check, last N days)` to `WATCHLIST.md` with one table row per candidate, status `to triage`. If nothing new was found, nothing is written.

arXiv asks for no more than one request every 3 seconds, so the script waits 3 seconds between queries.

## Bash usage (optional)

```bash
scripts/check-new-research.sh --days 30 --dry-run
scripts/check-new-research.sh --days 30
```

## Manual checks

Vendor blogs (Anthropic, OpenAI, Google DeepMind, Trail of Bits, AISLE, Ledger Donjon, NIST) are not on arXiv. Use the manual web-search queries in [WATCHLIST.md](../WATCHLIST.md#manual-web-search-queries).

## Daily scheduled update

See [README.md: D. Daily automated update](../README.md#d-daily-automated-update) for what `daily_update.ps1` does, how to run it manually, and how to enable, disable, reschedule or delete the scheduled task "AI Crypto Threats Daily Update".
