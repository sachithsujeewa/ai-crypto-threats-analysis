# Watchlist: new AI-and-cryptography research and news

[Index (README)](README.md) · [Knowledge base](KNOWLEDGE_BASE.md) · [Scripts](scripts/README.md)

A dated log of new papers, blog posts and news that may belong in the knowledge base. Items land here as candidates with status `to triage`. After review, each row's status becomes one of:

| Status | Meaning |
|---|---|
| `to triage` | Newly found; not yet reviewed |
| `added (#NN)` | Reviewed and added as summary `NN` under `papers/<layer>/` |
| `duplicate` | Already covered by an existing summary |
| `not relevant` | Out of scope |
| `watch` | Relevant, but wait for a final version, peer review or more detail |

**Layers:** 1 Algorithm-breaking claims · 2 Implementation and memory-safety bugs · 3 Side-channel and physical attacks on post-quantum crypto · 4 AI-written crypto code flaws · 5 Defender-side mitigations · `?` not yet classified · `KB` about the knowledge base itself.

**Tags:** `Concern` · `Bluff` · `Concern (with caveat)` · `Mitigation` · `Context` · `?` not yet tagged.

## How to check for new research

- **arXiv (automatic):** `powershell -ExecutionPolicy Bypass -File scripts\check-new-research.ps1 -Days 30 -DryRun` to preview, then without `-DryRun` to append a dated section below. Queries live in [scripts/queries.txt](scripts/queries.txt). See [scripts/README.md](scripts/README.md) for all options and the bash equivalent.
- **Vendor blogs and news (manual):** arXiv does not cover vendor blogs, so run the web searches below and add rows by hand.

### Manual web-search queries

Add the current year or month (for example `2026`) to narrow results to recent items.

| Source | Web-search query |
|---|---|
| Anthropic | `site:anthropic.com LLM zero-day vulnerabilities 2026` |
| Anthropic (red team) | `site:red.anthropic.com cryptography OR TLS exploit 2026` |
| OpenAI | `site:openai.com Codex Security OR Aardvark vulnerability 2026` |
| Google DeepMind / Project Zero | `site:deepmind.google OR site:projectzero.google AI vulnerability discovery patching 2026` |
| Trail of Bits | `site:blog.trailofbits.com AI audit cryptography constant-time 2026` |
| AISLE | `site:aisle.com OpenSSL OR cryptographic library vulnerabilities AI 2026` |
| Ledger Donjon | `site:donjon.ledger.com deep learning side-channel ML-KEM 2026` |
| NIST | `site:nist.gov post-quantum cryptography transition OR AI 2026` |
| General news | `"AI breaks encryption" OR "AI broke RSA" 2026` (check for hype) |
| General research | `arXiv LLM cryptanalysis 2026` ; `deep learning side-channel post-quantum 2026` ; `LLM-generated cryptographic code vulnerabilities 2026` |

## Log format

Each check gets its own `### YYYY-MM-DD` heading (optionally followed by a short note in brackets), then a table with these columns:

```markdown
### 2026-12-17

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-17 | 2026-12-15 | Example paper title | [arXiv:XXXX.XXXXX](https://arxiv.org/abs/XXXX.XXXXX) | 3 | One sentence on what it shows. | ? | to triage |
```

- **Checked:** the date the item was found or logged.
- **Date:** the publication or submission date of the item.
- **Title / Link:** the item's title and its primary source.
- **Proposed layer:** 1-5, `?`, or `KB`.
- **One-line finding:** one sentence on what the item shows.
- **Tag:** concern or bluff (see tags above).
- **Status:** see the status table above.

## Log

### 2026-12-10

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-10 | 2026-12-10 | Knowledge base created | [README.md](README.md) | KB | Repo restructured into a knowledge base: five-layer taxonomy in the index, distilled findings in KNOWLEDGE_BASE.md, this watchlist, and the 18 summaries moved into layer subfolders under papers/. | n/a | done |
