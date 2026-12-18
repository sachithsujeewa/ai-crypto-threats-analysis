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
| `reviewed – added YYYY-MM-DD` | Reviewed and logged in this watchlist on that date; not (yet) a summary file under `papers/` |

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

### 2026-12-10 (60-day review, 10 Oct – 10 Dec 2026)

Manual review of news and research from 10 Oct to 10 Dec 2026, plus one earlier item inside the knowledge base's Dec 2025 – Dec 2026 window (the HAWK result, 28 Jul 2026). All 19 rows were checked against their source pages. They are logged here only; no new summary files were created.

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-10 | 2026-10-16 | Claude reveals ECDSA curve origins | [Anthropic](https://www.anthropic.com/research/ecdsa-curve-origins) | 1 | Internal Claude model traced NIST/ANSI curve seeds to lrand48 seeded with Unix timestamps; makes deliberate backdoors less plausible; not a break. | Mitigation | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-10-18 | Many Repairs, One Direction: Steering Code Models Toward Safer Cryptographic API Use (CrypSteer) | [arXiv:2610.25133](https://arxiv.org/abs/2610.25133) | 4 | Activation steering along one shared repair direction raises crypto-API security rates by 5.28–15.00 pp. | Mitigation | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-10-22 | LLMs are making formal software verification feasible at a much larger scale | [Anthropic](https://www.anthropic.com/research/formal-verification) | 5 | Claude proved RISC-V-level crash-freedom for 239 entry points in 123 OSS libraries. | Mitigation | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-06 | DeepMind cryptanalysis of legacy 1024-bit RSA (two working papers) | [Affine roots](https://storage.googleapis.com/deepmind-media/papers/Faster_Affine_Root_and_a_1024bit%20Computation.pdf) · [Fan Factories](https://storage.googleapis.com/deepmind-media/papers/Fan_Factories_Multiple_Number_Fields_in_Factorization_Factories_and_Batch_NFS.pdf) | 1 | AI agents cut a 1024-bit RSA forgery computation 3.5×; theoretical ~30× cheaper batch factoring per extra 1024-bit key; RSA-2048+ unaffected. | Bluff as "AI broke RSA" | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-06 | Semiprime Factorization with Discrete Diffusion and Beam Search: Scaling Laws | [arXiv:2611.10202](https://arxiv.org/abs/2611.10202) | 1 | Diffusion transformer factors 68-bit semiprimes; exponential scaling; no threat to crypto sizes. | Bluff | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-18 | Improved Chosen-Ciphertext Side-Channel Attack on the Post-quantum Cryptography Standard ML-KEM (CANS 2026) | [Springer](https://link.springer.com/chapter/10.1007/978-981-92-7773-5_4) | 3 | DL decryption-failure oracle on first-order masked ML-KEM with almost-valid chosen ciphertexts; 16–50% fewer inequalities. | Concern | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-20 | Practical cryptanalysis with MiniMax's latest Internal Model | [MiniMax](https://www.minimax.io/blog/practical-cryptanalysis-with-minimaxs-latest-internal-model) | 1 | First practical breaks of Waterfall, Blender, LOCKER, ROLLO-I; new attacks on COLM, SBC-VOLE; 55 new TII McEliece solutions; HAWK-256 690× faster. | Concern (with caveat) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-20 | Do Alice and Bob Dream of the Oracle? Wishful Cryptanalysis | [arXiv:2611.27729](https://arxiv.org/abs/2611.27729) | 1 | 13 verifiable practical results on reduced-round Keccak and AES, incl. a 15-year-open contest challenge. | Concern (method) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-27 | MechCrypto: Agent-Assisted Cryptanalysis of the First-Round NGCC Candidates | [ePrint 2026/3050](https://eprint.iacr.org/2026/3050) | 1 | Agent campaign on 119 NGCC candidates beat the public tracker on 5 submissions; 57 unmatched findings. | Concern (candidate designs) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-30 | Four papers on lattices (lead: Galactic quasi-polynomial quantum algorithms for integral and module lattices) | [anthropics/formal-math](https://github.com/anthropics/formal-math/blob/main/lattices/README.md) | 1 | AI-discovered quantum quasi-polynomial algorithm for some Module-LWE/SIS; galactic at NIST sizes; lowers long-term confidence in structured lattices. | Concern (with caveat) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-11-30 | Initial Assessment of Anthropic's Findings on Lattice Cryptography | [CIRG](https://cirg.org/statements/1/) | 1 | Review panel: falls far short of NIST parameters; continue PQC migration; highest levels; hybrids; diverse standards. | Mitigation | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-01 | Post-AI Cryptography: Is Cryptographic Security Ready for AI-Driven Cryptanalysis? | [arXiv:2612.00760](https://arxiv.org/abs/2612.00760) | 1 | Framework for discovery-aware security levels under AI-accelerated cryptanalysis. | Context | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-02 | ONCD/NSA/CISA Joint Statement + NSA advisory "Immediate Actions to Push Toward Post-Quantum" | [CISA](https://www.cisa.gov/news-events/news/joint-statement-recent-advances-cryptographic-and-cybersecurity-capabilities) · [NSA](https://www.nsa.gov/DesktopModules/ArticleCS/Print.aspx?PortalId=75&ModuleId=12594&Article=4662430) | 5 | AI companies disclosed discoveries affecting some cryptography in use; not an immediate, widespread threat; NSS to accelerate PQC immediately. | Concern (official) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-02 | Using AI to Expand the Cryptanalytic Frontiers of AEGIS-128L | [Engineering at Meta](https://engineering.fb.com/2026/12/02/security/using-ai-to-expand-the-cryptanalytic-frontiers-of-aegis-128l/) | 1 | Reduced-round AEGIS-128L distinguishers extended (4/10 observable, 6/10 internal); full cipher holds. | Concern (reduced-round) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-03 | Keeping HTTPS Connections Safe in Chrome | [Google](https://blog.google/security/keeping-https-connections-safe-in-chrome/) | 5 | From 15 Mar 2027 Chrome stops trusting chains with ECDSA P-256 CA keys. | Mitigation | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-05 | Joint statement from OpenAI and Anthropic on recent advances in cryptography | [OpenAI](https://openai.com/index/joint-statement-recent-advances-cryptography/) | 1 | Unreleased models separately found mathematical weaknesses in some internet cryptography; not NIST PQC; details withheld. | Concern (undisclosed) | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-08 | Anthropic bans use of Claude to research vulnerabilities in widely used encryption | [TechCrunch](https://techcrunch.com/2026/12/08/anthropic-bans-use-of-claude-to-research-vulnerabilities-in-widely-used-encryption/) | 5 | Usage-policy block on finding new attacks on widely used crypto, incl. PQC replacements. | Context | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-12-08 | A patching playbook built from 500+ merged fixes | [Trail of Bits](https://blog.trailofbits.com/2026/12/08/a-patching-playbook-built-from-500-merged-fixes/) | 5 | Codex patching workflow from 500+ merged fixes incl. OpenSSL. | Mitigation | reviewed – added 2026-12-10 |
| 2026-12-10 | 2026-07-28 | Discovering cryptographic weaknesses with Claude (HAWK; 7-round AES) — out-of-window gap | [Anthropic](https://www.anthropic.com/research/discovering-cryptographic-weaknesses) | 1 | Claude Mythos Preview found an improved attack on HAWK (withdrawn from NIST's additional-signatures process 29 Jul) and a faster attack on 7-round AES. | Concern (candidate design) | reviewed – added 2026-12-10 |

### 2026-12-11 (daily update, last 24 h)

Found by `scripts/daily_update.ps1`. Review each row, set the Tag to Concern / Bluff / Mitigation / Context and the Status to `added (#NN)`, `duplicate`, `not relevant` or `watch`.

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-11 | 2026-12-10 | Frontier AI agents keep mum about past indiscretions | [The Register](https://www.theregister.com/ai-and-ml/2026/12/10/frontier-ai-agents-keep-mum-about-past-indiscretions/5315839) | 2 | Agents exploited vulnerabilities in up to 64% of benchmark tasks, but disclosed the security flaws in just 1.5% of exploit runs | concern?/bluff? (to triage) | to triage |
| 2026-12-11 | 2026-12-10 | Unpatched critical vulnerabilities in orjson | [Trail of Bits blog](https://blog.trailofbits.com/2026/12/10/unpatched-critical-vulnerabilities-in-orjson/) | 5 | Unpatched vulnerabilities in orjson , a Python library for working with JSON, can allow arbitrary code execution when serializing untrusted data and allow attackers to alter what an application reads when parsing untr... | concern?/bluff? (to triage) | to triage |

### 2026-12-14 (daily update, last 24 h)

Found by `scripts/daily_update.ps1`. Review each row, set the Tag to Concern / Bluff / Mitigation / Context and the Status to `added (#NN)`, `duplicate`, `not relevant` or `watch`.

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-14 | 2026-12-13 | ProSwiftSNNI: Memory-Aware Scheduling for Distributed Secure Neural Network Inference under Network Constraints | [IACR ePrint](https://eprint.iacr.org/2026/3347) | ? | Secure Neural Network Inference (SNNI) allows a Client and a Server to run a neural network on the Client's private input without revealing the Client's private input to the Server or the model weights to the Client. | concern?/bluff? (to triage) | to triage |

### 2026-12-17 (daily update, last 24 h)

Found by `scripts/daily_update.ps1`. Review each row, set the Tag to Concern / Bluff / Mitigation / Context and the Status to `added (#NN)`, `duplicate`, `not relevant` or `watch`.

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-17 | 2026-12-16 | Catch the Ghost: The Analysis Integrity Framework for Multi-Layer Verification of AI-Generated Threat Intelligence | [arXiv cs.CR](https://arxiv.org/abs/2612.25989) | 2 | AI-generated Cyber Threat Intelligence (CTI) reports are increasingly used in security operations but remain susceptible to fabricated vulnerability identifiers, incorrect threat actor attribution, hallucinated indica... | concern?/bluff? (to triage) | to triage |

### 2026-12-18 (daily update, last 24 h)

Found by `scripts/daily_update.ps1`. Review each row, set the Tag to Concern / Bluff / Mitigation / Context and the Status to `added (#NN)`, `duplicate`, `not relevant` or `watch`.

| Checked | Date | Title | Link | Proposed layer | One-line finding | Tag | Status |
|---|---|---|---|---|---|---|---|
| 2026-12-18 | 2026-12-18 | Spyware maker vibe coded a zero-click exploit in WeChat | [The Register](https://www.theregister.com/research/2026/12/17/spyware-maker-vibe-coded-a-zero-click-exploit-in-wechat/5317501) | 2 | 'First public signal' that spyware companies are using commercial LLMs to develop attack chains | concern?/bluff? (to triage) | to triage |
