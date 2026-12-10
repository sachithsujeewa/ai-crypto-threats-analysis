# AI vs. Cryptography: Threats, Hype, and Good Practices (Dec 2025 - Dec 2026)

A curated, maintained knowledge base of recently published research and articles on how new large language models (LLMs) and other AI/deep-learning techniques affect the security of encryption algorithms and cryptographic implementations.

**Compiled:** 9 December 2026. **Window:** roughly December 2025 to December 2026, plus a few slightly older items marked as context. **Restructured as a knowledge base:** 10 December 2026. **Last reviewed:** 2026-12-10 (60-day review of 10 Oct – 10 Dec 2026). **Watchlist:** 19 reviewed items from that review (18 in-window + the 28 Jul 2026 HAWK gap), logged in [WATCHLIST.md](WATCHLIST.md) and not yet summary files; paper summaries remain 18.

## Start here

| File | What it holds |
|---|---|
| [README.md](README.md) | This index: the five-layer taxonomy, the Concerns vs. bluffs summary, and the update procedure |
| [KNOWLEDGE_BASE.md](KNOWLEDGE_BASE.md) | Distilled findings per layer with sources, plus the original overview (TL;DR, research landscape, full key-papers table, good practices, methodology) |
| [WATCHLIST.md](WATCHLIST.md) | Dated log of new papers and news found by the research check, waiting to be triaged |
| [papers/](papers/) | The eighteen individual summaries, in one subfolder per layer |
| [scripts/](scripts/) | `check-new-research.ps1` (Windows PowerShell, no API keys), a bash equivalent, the arXiv query list, and `daily_update.ps1` (daily scheduled update) |
| [logs/](logs/) | Daily summaries from the scheduled update (`daily-summary-latest.md`, `daily-summaries.md`) |

## Taxonomy: five layers

All eighteen summaries are filed by the layer where the risk (or the defence) lives. The rule of thumb: the real concerns are about how crypto is implemented and deployed, and the bluffs are "AI broke the algorithm" headlines.

| Layer | Folder | Papers | Verdict |
|---|---|---|---|
| 1. Algorithm-breaking claims | [papers/1-algorithm-breaking-claims/](papers/1-algorithm-breaking-claims/) | 4, 15, 16 | Bluff or negligible for production crypto *in anything published*; see the 2026-12-10 qualification below |
| 2. Implementation and memory-safety bugs | [papers/2-implementation-memory-safety/](papers/2-implementation-memory-safety/) | 1, 2, 3, 5 | Real, high risk |
| 3. Side-channel and physical attacks on post-quantum crypto | [papers/3-pqc-side-channels/](papers/3-pqc-side-channels/) | 8, 9, 10, 11 | Real, needs physical access and unprotected code |
| 4. AI-written crypto code flaws | [papers/4-ai-written-crypto-flaws/](papers/4-ai-written-crypto-flaws/) | 13, 14 | Real, common risk |
| 5. Defender-side mitigations | [papers/5-defender-mitigations/](papers/5-defender-mitigations/) | 6, 7, 12, 17, 18 | Defences |

### Layer 1: Algorithm-breaking claims (bluff or negligible in anything published; qualified 2026-12-10)

| # | Title | Date | Threat | Tag | Summary |
|---|---|---|---|---|---|
| 4 | [CryptanalysisBench: Can LLMs do Cryptanalysis?](https://arxiv.org/abs/2607.18538) | 2026-07-20 | Medium | Real for weak designs; bluff as "AI breaks encryption" | [04](papers/1-algorithm-breaking-claims/04-cryptanalysisbench.md) |
| 15 | [Benchmarking Attacks on Learning with Errors](https://arxiv.org/abs/2408.00882) | arXiv 2024-08-01; IEEE S&P 2025 | Low | Bluff | [15](papers/1-algorithm-breaking-claims/15-meta-salsa-lwe-benchmark.md) |
| 16 | ['Chinese researchers break RSA with a D-Wave quantum computer' (hype case study)](https://arstechnica.com/information-technology/2024/10/the-sad-bizarre-tale-of-hype-fueling-fears-that-modern-cryptography-is-dead/) | 2024-10 | Low | Bluff | [16](papers/1-algorithm-breaking-claims/16-dwave-rsa-hype.md) |

> **Update 2026-12-10, Layer 1 verdict qualified:** No *published* work shows AI breaking full-strength AES, ChaCha20, RSA-2048, ECC, ML-KEM or ML-DSA, so "AI broke the algorithm" headlines remain bluffs. However, the [OpenAI and Anthropic joint statement, 5 Dec 2026](https://openai.com/index/joint-statement-recent-advances-cryptography/) says that, while testing unreleased models, researchers at the two labs "separately found weaknesses in some of the cryptography that protects the internet". It says the weaknesses are in the underlying mathematics, do not affect NIST's post-quantum standards, are not an immediate threat, and are unrelated to Anthropic's lattice papers. The labs are not publishing methods or timelines. [Decrypt, reporting The New York Times, 8 Dec 2026](https://decrypt.co/384794/anthropic-openai-found-flaw-in-weaker-version-of-elliptic-curve-cryptography-report) reports that the undisclosed finding involves elliptic-curve cryptography, with one source saying it appeared to affect only a weaker version. No technical details are public, so this is an officially acknowledged, undisclosed finding, not a demonstrated break. Separately, the [Anthropic lattice papers, 30 Nov 2026](https://github.com/anthropics/formal-math/blob/main/lattices/README.md) describe an AI-discovered quantum algorithm for some structured-lattice problems. The [CIRG assessment, 30 Nov 2026](https://cirg.org/statements/1/) calls it "galactic" at ML-KEM/ML-DSA parameters, and Anthropic says it lowers long-term confidence in structured lattices. It is a theoretical long-term concern, not a practical break. See [WATCHLIST.md](WATCHLIST.md) (60-day review).

### Layer 2: Implementation and memory-safety bugs (real, high risk)

| # | Title | Date | Threat | Tag | Summary |
|---|---|---|---|---|---|
| 1 | [Evaluating and mitigating the growing risk of LLM-discovered 0-days](https://www.anthropic.com/research/zero-days) | 2026-02-05 | High | Concern | [01](papers/2-implementation-memory-safety/01-anthropic-llm-discovered-0days.md) |
| 2 | [Claude Mythos Preview's cybersecurity capabilities (+ CVD dashboard)](https://www.anthropic.com/research/mythos-preview) | 2026-04-07 | High | Concern | [02](papers/2-implementation-memory-safety/02-anthropic-mythos-preview-cyber.md) |
| 3 | [Measuring LLMs' impact on N-day exploits](https://www.anthropic.com/research/n-days) | 2026-06-08 | High | Concern | [03](papers/2-implementation-memory-safety/03-anthropic-n-day-exploits.md) |
| 5 | [AISLE Discovered 12 out of 12 OpenSSL Vulnerabilities](https://aisle.com/blog/aisle-discovered-12-out-of-12-openssl-vulnerabilities) | 2026-01-27 | High | Concern | [05](papers/2-implementation-memory-safety/05-aisle-openssl-zero-days.md) |

### Layer 3: Side-channel and physical attacks on post-quantum crypto

| # | Title | Date | Threat | Tag | Summary |
|---|---|---|---|---|---|
| 8 | [Deep Learning Based Side-Channel Attack on Polynomial Multiplication in Post-Quantum Cryptography](https://doi.org/10.1145/3807506) | 2026 | Medium | Concern (embedded); bluff as "Kyber is broken" | [08](papers/3-pqc-side-channels/08-meng-dl-sca-polymul-pqc.md) |
| 9 | [Non-Profiled Deep Learning Side-Channel Attacks on ML-KEM (Part 2)](https://donjon.ledger.com/blog/non-profiled-deep-learning-sca-ml-kem/) | 2026-06-11 | Medium | Concern | [09](papers/3-pqc-side-channels/09-ledger-donjon-nonprofiled-dl-mlkem.md) |
| 10 | [Deep-learning side-channel analysis of embedded ML-KEM: Single-trace message recovery, cross-device generalization, and frequency-band leakage characterization](https://pmc.ncbi.nlm.nih.gov/articles/PMC13734496/) | 2026-11-04 | Medium | Concern, wrapped in hype | [10](papers/3-pqc-side-channels/10-kuo-plosone-single-trace-mlkem.md) |
| 11 | [Breaking ML-KEM's Message Decoding with Deep Learning Based Side Channel Analysis](https://doi.org/10.1109/(isctrkiye)72907.2026.11779150) | 2026-10 | Medium | Concern (unmasked hardware only) | [11](papers/3-pqc-side-channels/11-duran-isct-mlkem-message-decoding.md) |

### Layer 4: AI-written crypto code flaws (real, common risk)

| # | Title | Date | Threat | Tag | Summary |
|---|---|---|---|---|---|
| 13 | [An Empirical Security Evaluation of LLM-Generated Cryptographic Rust Code](https://arxiv.org/abs/2604.27001) | 2026 | High | Top concern | [13](papers/4-ai-written-crypto-flaws/13-elsayed-llm-crypto-rust.md) |
| 14 | [CIPHER: Cryptographic Insecurity Profiling via Hybrid Evaluation of Responses](https://arxiv.org/abs/2602.01438) | 2026 | Medium | Concern | [14](papers/4-ai-written-crypto-flaws/14-cipher-benchmark.md) |

### Layer 5: Defender-side mitigations

| # | Title | Date | Threat | Tag | Summary |
|---|---|---|---|---|---|
| 6 | [Introducing Aardvark: OpenAI's agentic security researcher (now Codex Security)](https://openai.com/index/introducing-aardvark/) | 2025-10-30 | Medium | Mitigation (dual-use) | [06](papers/5-defender-mitigations/06-openai-aardvark.md) |
| 7 | [Introducing CodeMender: an AI agent for code security (with Big Sleep context)](https://deepmind.google/blog/introducing-codemender-an-ai-agent-for-code-security/) | 2025-10-06 | Medium | Mitigation | [07](papers/5-defender-mitigations/07-google-codemender-bigsleep.md) |
| 12 | [Auditing in the age of (good enough) AI](https://blog.trailofbits.com/2026/09/18/auditing-in-the-age-of-good-enough-ai/) | 2026-09-18 | Medium | Mitigation, and a concern | [12](papers/5-defender-mitigations/12-trailofbits-miden-ai-audit.md) |
| 17 | [Introducing constant-time support for LLVM to protect cryptographic code](https://blog.trailofbits.com/2025/12/02/introducing-constant-time-support-for-llvm-to-protect-cryptographic-code/) | 2025-12-02 | n/a (defence) | Mitigation | [17](papers/5-defender-mitigations/17-trailofbits-llvm-constant-time.md) |
| 18 | [NIST IR 8547: Transition to Post-Quantum Cryptography Standards (final)](https://www.nist.gov/news-events/news/2026/10/nist-report-provides-guidelines-transition-post-quantum-cryptography) | 2026-10-27 | n/a (defence) | Mitigation / policy anchor | [18](papers/5-defender-mitigations/18-nist-ir-8547.md) |

Distilled findings for each layer, with sources, are in [KNOWLEDGE_BASE.md](KNOWLEDGE_BASE.md#findings-by-layer).

## Concerns vs. bluffs

### Real concerns
1. **AI is becoming the main finder of crypto-library bugs.** AISLE reported 13 of 14 OpenSSL zero-days for 2025, including CVE-2025-9231 (an SM2 timing side channel on 64-bit ARM) and CVE-2025-15467 (a High-severity CMS parsing overflow). Anthropic's red team has reported 5,279 vulnerabilities across 718 open-source projects (as of 5 Dec 2026).
2. **Exploit speed.** Mythos Preview built working exploits for 8 of 18 recent Firefox patches and 8 full SYSTEM chains from 21 Windows kernel patches. Slow patching of TLS/VPN/crypto components is now much riskier.
3. **LLM cryptanalysis is real and getting better.** Models broke 65-86% of known-broken schemes in CryptanalysisBench and found new results (a SpoC AEAD key recovery, an error in KINDI's CCA proof). Custom, niche or "roll-your-own" designs are the first to fall. Later, [MiniMax, 20 Nov 2026](https://www.minimax.io/blog/practical-cryptanalysis-with-minimaxs-latest-internal-model) reported first practical breaks of further NIST candidates (Waterfall, Blender, LOCKER, ROLLO-I) and new attacks on COLM and SBC-VOLE. [Anthropic, 28 Jul 2026](https://www.anthropic.com/research/discovering-cryptographic-weaknesses) reported an improved attack on the HAWK signature candidate, which was withdrawn from NIST's additional-signatures process on 29 Jul 2026.
4. **Deep-learning side channels on PQC.** 7-19 traces for full key recovery against unprotected Kyber/Saber/NTRU polynomial multiplication; single-trace ML-KEM message recovery with cross-device transfer.
5. **AI-written crypto is a growing attack surface.** 57% of compiled LLM-generated Rust AES-GCM/ChaCha20-Poly1305 samples had vulnerabilities (nonce reuse among them).
6. **Undisclosed, officially acknowledged AI-found weaknesses in deployed cryptography.** The [OpenAI and Anthropic joint statement, 5 Dec 2026](https://openai.com/index/joint-statement-recent-advances-cryptography/) confirms undisclosed mathematical weaknesses in "some of the cryptography that protects the internet", and the [ONCD/NSA/CISA joint statement, 2 Dec 2026](https://www.cisa.gov/news-events/news/joint-statement-recent-advances-cryptographic-and-cybersecurity-capabilities) says frontier AI companies "disclosed discoveries that impact the security of some cryptography currently in use" that "do not present an immediate and widespread threat". [Decrypt, reporting The New York Times, 8 Dec 2026](https://decrypt.co/384794/anthropic-openai-found-flaw-in-weaker-version-of-elliptic-curve-cryptography-report) reports the finding concerns elliptic-curve cryptography. No technical details are public.

### Bluffs / overstated claims
1. **"AI broke AES/RSA."** No. CryptanalysisBench's AES successes are on round-reduced variants. The 7-round AES and 7-round ChaCha challenge tasks were not solved, and the best known attacks on those reduced variants are still around 2^97 to 2^128 operations.
2. **"Quantum (or quantum + AI) already broke RSA."** The 2024 D-Wave papers factored 22-bit (direct) and up to 50-bit (hybrid) numbers. RSA-2048 is unaffected. D-Wave itself said there was no fundamental breakthrough.
3. **"ML breaks lattice crypto."** SALSA-style ML attacks recover only unrealistically sparse LWE secrets. Standard ML-KEM parameters are not affected. The [Anthropic lattice papers, 30 Nov 2026](https://github.com/anthropics/formal-math/blob/main/lattices/README.md) are a different, theoretical result: a quantum algorithm that the [CIRG assessment, 30 Nov 2026](https://cirg.org/statements/1/) says costs "vastly more computation than the best previously known attacks" at NIST parameters. It is not practical for ML-KEM/ML-DSA, but it lowers long-term confidence in structured lattices.
4. **"Single-trace attacks break ML-KEM."** Only against *unmasked* embedded implementations, by an attacker with physical access to the device. They break the implementation, not the algorithm.
5. **"An AI found 12/12 bugs" vs. official credit.** The results are real, but OpenSSL credits named human researchers, most of the bugs were Low severity, and one was co-found by an outside human. Read vendor claims together with the advisories.

## Good practices (short)

The full list is in [KNOWLEDGE_BASE.md: Good practices](KNOWLEDGE_BASE.md#good-practices). In brief:

1. Use vetted, standard primitives and maintained crypto libraries; avoid custom designs.
2. Patch crypto libraries fast, because AI shrinks the patch gap.
3. Write and verify constant-time code, and harden embedded PQC against side channels (masking, shuffling).
4. Migrate to post-quantum crypto with hybrids and crypto agility (NIST IR 8547).
5. Use AI defensively, and never trust AI-generated crypto code without crypto-specific analysis and expert review.

## Update procedure

Keep the paper numbers stable: never renumber an existing summary, and give each new paper the next free number (19, 20, ...). Use dates in `YYYY-MM-DD` format.

### A. Add a new paper

1. **Create the summary file** in the layer subfolder: `papers/<layer-folder>/NN-short-slug.md`. Use the same layout as the existing summaries: a title heading; metadata bullets (Authors / org, Date, Venue, Link, Also, Category); then `## Core claims`, `## What is real`, `## What is overstated / caveats`, `## Realistic threat level` and `## Mitigations cited`.
2. **Record the five fields** for the paper: **date**, **title**, **layer** (1-5), **one-line finding**, and the **concern-or-bluff tag** (`Concern`, `Bluff`, `Concern (with caveat)`, `Mitigation`, or `Context`).
3. **Update the index (this README):** add a row to the paper's layer table in [Taxonomy: five layers](#taxonomy-five-layers) with #, title (linked to the source), date, threat level, tag and the summary link.
4. **Update the knowledge base:** add the paper to its layer in [KNOWLEDGE_BASE.md: Findings by layer](KNOWLEDGE_BASE.md#findings-by-layer) (one or two sentences plus the source link), and add a row to the full key-papers table there, under [Appendix A](KNOWLEDGE_BASE.md#appendix-a-original-overview-snapshot-9-december-2026), incrementing the count in that table's heading.
5. **If it changes the overall picture,** adjust the [Concerns vs. bluffs](#concerns-vs-bluffs) section above (and the TL;DR in the appendix) and note the change in the watchlist log.
6. **If the paper came from [WATCHLIST.md](WATCHLIST.md),** set that row's status to `added (#NN)`.

### B. Log watchlist items

- **Automatically:** run the research check from the repo root (see [scripts/README.md](scripts/README.md)):
  ```powershell
  pwsh -File scripts/check-new-research.ps1 -Days 30 -DryRun   # preview only
  pwsh -File scripts/check-new-research.ps1 -Days 30           # append candidates to WATCHLIST.md
  ```
  It queries the arXiv API for every line in [scripts/queries.txt](scripts/queries.txt), keeps only papers from the last `-Days` days, skips links already in `WATCHLIST.md` or `README.md`, and appends a `### YYYY-MM-DD` section of candidate rows with status `to triage`.
- **Manually (vendor blogs and news):** run the web-search queries listed in [WATCHLIST.md: Manual web-search queries](WATCHLIST.md#manual-web-search-queries) and add rows to the same table format: `| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |`.
- **Triage:** for each `to triage` row, open the source, then set the status to `added (#NN)`, `duplicate`, `not relevant` or `watch`. Only `added` rows become summary files (procedure A).

### C. Refresh the index

1. Make sure every file under `papers/` has a row in its layer table here, and that every row's summary link points to an existing file.
2. Check that every relative link in the root Markdown files resolves (relative links only; external `http(s)` links are skipped):
   ```bash
   for f in README.md KNOWLEDGE_BASE.md WATCHLIST.md scripts/README.md; do
     grep -oE '\]\([^)h#][^)]*\)' "$f" | sed -E 's/^\]\(//; s/\)$//; s/#.*$//' | while read -r l; do
       [ -e "$l" ] || echo "broken in $f: $l"
     done
   done
   ```
   No output means all relative links resolve.
3. Update the counts in the layer table of the taxonomy if papers were added.
4. Commit with a clear message, for example `KB update 2026-12-17: add #19 (layer 3), triage watchlist`.

### D. Daily automated update

`scripts/daily_update.ps1` runs every day at **07:00 local time (Asia/Colombo)** on the work PC as the Windows scheduled task **"AI Crypto Threats Daily Update"**. It is fully non-interactive and uses the existing GitHub credential helper / GitHub CLI sign-in.

What one run does:

1. `cd` to `C:\Learn\research\ai-crypto-threats-analysis` and runs `git pull --ff-only`.
2. Collects items from the last 24 hours (`-Hours` changes the window) from five sources:
   - **arXiv cs.CR**: the export.arxiv.org API, with each query in [scripts/queries.txt](scripts/queries.txt) restricted to `cat:cs.CR`.
   - **IACR ePrint**: https://eprint.iacr.org/rss/rss.xml
   - **Trail of Bits blog**: https://blog.trailofbits.com/feed/
   - **The Register security**: https://www.theregister.com/security/headlines.atom
   - **Anthropic Frontier Red Team**: https://red.anthropic.com/ (no RSS feed, so it reads the post cards from the page; if the layout changes it fails gracefully).
3. Keeps only relevant items with the keyword filter in [scripts/relevance-filter.txt](scripts/relevance-filter.txt): the title plus summary must contain **at least one AI term** (AI, LLM, large language model, machine learning, deep learning, Claude, ...) **and at least one crypto/security term** (cryptanalysis, side-channel, ML-KEM, Kyber, OpenSSL, TLS, encryption, nonce, constant-time, vulnerability, ...). It skips links already in `WATCHLIST.md`, `README.md` or `papers/`.
4. Appends new items to [WATCHLIST.md](WATCHLIST.md) under a `### YYYY-MM-DD (daily update, last 24 h)` heading, with date, title, link, a proposed layer from a keyword heuristic, a one-line finding (first sentence of the abstract or summary), tag `concern?/bluff? (to triage)` and status `to triage`.
5. Writes a summary under 150 words to `logs/daily-summary-latest.md` and appends it to `logs/daily-summaries.md` (what was new, or "Nothing new found", plus the status of each source). Run transcripts go to `logs/runs/`, which is gitignored; the summaries in `logs/` are committed.
6. **Commits and pushes every day, without exception**, even with zero new findings. The commit message is `daily refresh: N new items (YYYY-MM-DD)`, or `daily refresh: no new items (YYYY-MM-DD)` when nothing was found (`git commit --allow-empty` is the fallback). If a source fails, it still commits and the summary names the failed source(s). The push is skipped only if git or the network itself fails, and that is logged (exit code 1).
7. Does **not** change the layer paper counts in the index automatically; update those by hand when a watchlist item becomes a summary (procedure A).

Run it manually:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Learn\research\ai-crypto-threats-analysis\scripts\daily_update.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Learn\research\ai-crypto-threats-analysis\scripts\daily_update.ps1 -Hours 72      # wider window
powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Learn\research\ai-crypto-threats-analysis\scripts\daily_update.ps1 -NoPush     # commit locally, no push
```

Manage the scheduled task (PowerShell, no admin needed):

```powershell
Start-ScheduledTask      -TaskName "AI Crypto Threats Daily Update"   # run now
Get-ScheduledTask        -TaskName "AI Crypto Threats Daily Update"   # state
Get-ScheduledTaskInfo    -TaskName "AI Crypto Threats Daily Update"   # last run time/result, next run time
Enable-ScheduledTask     -TaskName "AI Crypto Threats Daily Update"
Disable-ScheduledTask    -TaskName "AI Crypto Threats Daily Update"
Set-ScheduledTask        -TaskName "AI Crypto Threats Daily Update" -Trigger (New-ScheduledTaskTrigger -Daily -At 08:30)   # change the time
Unregister-ScheduledTask -TaskName "AI Crypto Threats Daily Update" -Confirm:$false   # delete
```

## License

Text licensed under [CC BY 4.0](LICENSE). Linked works belong to their respective authors.
