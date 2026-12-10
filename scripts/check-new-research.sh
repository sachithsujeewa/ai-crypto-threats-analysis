#!/usr/bin/env bash
# Optional bash equivalent of scripts/check-new-research.ps1.
# Checks arXiv for new research on AI-driven threats to cryptography and appends
# candidate rows (status "to triage") to WATCHLIST.md. Needs bash, curl, python3. No API keys.
#
# Usage (from the repo root):
#   scripts/check-new-research.sh [--days N] [--dry-run] [--max-results N]
set -euo pipefail

DAYS=30
DRYRUN=0
MAXRES=50
while [ $# -gt 0 ]; do
  case "$1" in
    --days) DAYS="$2"; shift 2 ;;
    --dry-run) DRYRUN=1; shift ;;
    --max-results) MAXRES="$2"; shift 2 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
QUERIES="$SCRIPT_DIR/queries.txt"
WATCHLIST="$REPO_ROOT/WATCHLIST.md"
[ -f "$QUERIES" ] || { echo "Query list not found: $QUERIES" >&2; exit 2; }
[ -f "$WATCHLIST" ] || { echo "Watchlist not found: $WATCHLIST" >&2; exit 2; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

first=1
i=0
total=$(sed -E 's/(^|[[:space:]])#.*$//' "$QUERIES" | grep -cvE '^[[:space:]]*$' || true)
while IFS= read -r line || [ -n "$line" ]; do
  q="$(printf '%s' "$line" | sed -E 's/(^|[[:space:]])#.*$//' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
  [ -z "$q" ] && continue
  i=$((i+1))
  [ $first -eq 1 ] || sleep 3   # arXiv asks for >= 3 s between requests
  first=0
  # Plain words -> all:word AND all:word (arXiv treats a bare multi-word query as OR).
  if printf '%s' "$q" | grep -qE '(^|[[:space:](])(ti|au|abs|co|jr|cat|rn|id|all):|[[:space:]](AND|OR|ANDNOT)[[:space:]]'; then
    aq="$q"
  else
    aq="$(printf '%s' "$q" | awk '{for (i = 1; i <= NF; i++) printf "%sall:%s", (i > 1 ? " AND " : ""), $i}')"
  fi
  enc="$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$aq")"
  url="https://export.arxiv.org/api/query?search_query=$enc&sortBy=submittedDate&sortOrder=descending&start=0&max_results=$MAXRES"
  printf '[%d/%d] %s\n' "$i" "$total" "$aq"
  if curl -fsSL --max-time 60 -A 'ai-crypto-threats-kb-watchlist/1.0' "$url" -o "$TMP/feed_$i.xml"; then
    printf '%s\n' "$q" > "$TMP/query_$i.txt"
  else
    echo "  query failed" >&2
    rm -f "$TMP/feed_$i.xml"
  fi
done < "$QUERIES"

python3 - "$TMP" "$WATCHLIST" "$REPO_ROOT/README.md" "$DAYS" "$DRYRUN" <<'PY'
import sys, os, re, glob, datetime, xml.etree.ElementTree as ET

tmp, watchlist, readme, days, dry = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), sys.argv[5] == '1'
NS = {'a': 'http://www.w3.org/2005/Atom'}
ID_RE = re.compile(r'(?i)arxiv\.org/(?:abs|pdf)/([a-z\-]+(?:\.[A-Z]{2})?/\d{7}|\d{4}\.\d{4,5})|arxiv:\s*([a-z\-]+(?:\.[A-Z]{2})?/\d{7}|\d{4}\.\d{4,5})')

known = set()
for f in (watchlist, readme):
    if os.path.exists(f):
        for m in ID_RE.finditer(open(f, encoding='utf-8').read()):
            known.add((m.group(1) or m.group(2)).lower())
print(f"Known arXiv IDs in {os.path.basename(watchlist)}, {os.path.basename(readme)}: {len(known)}")

def norm_id(u):
    i = re.sub(r'^https?://arxiv\.org/(abs|pdf)/', '', u)
    i = re.sub(r'\.pdf$', '', i)
    return re.sub(r'v\d+$', '', i).lower()

def one_line(s):
    return re.sub(r'\s+', ' ', s or '').strip()

def cell(s):
    return one_line(s).replace('|', '\\|')

def short_finding(a):
    a = one_line(a)
    m = re.match(r'^(.+?[.!?])(\s|$)', a)
    s = m.group(1) if m else a
    if len(s) > 220:
        s = s[:217].rstrip() + '...'
    return s

def layer(title, abstract):
    t = one_line(f"{title} {abstract}").lower()
    pqc = r'ml-kem|kyber|dilithium|ml-dsa|ntru|saber|post-quantum|post quantum|lattice-based|pqc'
    sca = r'side-channel|side channel|sidechannel|power analysis|power trace|electromagnetic|sca '
    if re.search(sca, t) and re.search(pqc, t): return '3'
    if re.search(r'(generated|written) (cryptographic |crypto )?code|code generation|coding assistant|copilot|insecure code', t): return '4'
    if re.search(r'cryptanaly|break(ing)? (aes|rsa|encryption)|cipher|learning with errors|\blwe\b', t): return '1'
    if re.search(r'patch|repair|mitigat|defen[cs]e|defensive|constant-time|migration|audit', t): return '5'
    if re.search(r'vulnerabilit|zero-day|0-day|n-day|exploit|fuzz|memory safety|bug', t): return '2'
    if re.search(sca, t): return '3'
    return '?'

today = datetime.date.today()
cutoff = today - datetime.timedelta(days=days)
cands = {}
ok = 0
feeds = sorted(glob.glob(os.path.join(tmp, 'feed_*.xml')), key=lambda p: int(re.search(r'_(\d+)\.xml$', p).group(1)))
for fp in feeds:
    n = re.search(r'_(\d+)\.xml$', fp).group(1)
    qf = os.path.join(tmp, f'query_{n}.txt')
    q = open(qf).read().strip() if os.path.exists(qf) else ''
    try:
        root = ET.parse(fp).getroot()
    except ET.ParseError:
        continue
    ok += 1
    for e in root.findall('a:entry', NS):
        idn = e.find('a:id', NS)
        if idn is None or 'arxiv.org/abs/' not in (idn.text or ''):
            continue
        pid = norm_id(idn.text)
        title = one_line(e.find('a:title', NS).text)
        pub = e.find('a:published', NS).text[:10]
        pdate = datetime.date.fromisoformat(pub)
        if pdate < cutoff or pid in known:
            continue
        if pid in cands:
            continue
        cands[pid] = dict(id=pid, date=pub, title=title, abstract=one_line(e.find('a:summary', NS).text))

if ok == 0:
    print('All arXiv queries failed (no network, proxy, or arXiv unavailable).', file=sys.stderr)
    sys.exit(1)

checked = today.isoformat()
items = sorted(cands.values(), key=lambda c: c['title'])
items = sorted(items, key=lambda c: c['date'], reverse=True)
rows = []
for c in items:
    rows.append(f"| {checked} | {c['date']} | {cell(c['title'])} | [arXiv:{c['id']}](https://arxiv.org/abs/{c['id']}) | "
                f"{layer(c['title'], c['abstract'])} | {cell(short_finding(c['abstract']))} | ? | to triage |")
print(f"\nNew candidates: {len(rows)}")
for r in rows:
    print(r)
if dry:
    print("\n[DryRun] WATCHLIST.md was not modified.")
    sys.exit(0)
if not rows:
    print("Nothing new to append.")
    sys.exit(0)
raw = open(watchlist, 'rb').read()
nl = '\r\n' if b'\r\n' in raw else '\n'
text = raw.decode('utf-8')
prefix = ''
if text and not text.endswith('\n'):
    prefix = nl
if text and not text.endswith(nl + nl):
    prefix += nl
section = [f"### {checked} (arXiv check, last {days} days)", '',
           f"Found by `scripts/check-new-research.sh` across arXiv queries. Review each row and set Status to `added (#NN)`, `duplicate`, `not relevant` or `watch`.", '',
           '| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |',
           '|---|---|---|---|---|---|---|---|'] + rows
with open(watchlist, 'ab') as fh:
    fh.write((prefix + nl.join(section) + nl).encode('utf-8'))
print(f"\nAppended {len(rows)} candidate row(s) to {watchlist}")
PY
