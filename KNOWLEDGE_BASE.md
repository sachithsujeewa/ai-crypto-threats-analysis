# Knowledge Base: AI-Driven Threats to Cryptography

[Index (README)](README.md) · [Watchlist](WATCHLIST.md) · [Papers](papers/) · [Scripts](scripts/README.md)

This file holds the distilled findings of the eighteen summaries, organised by the five-layer taxonomy. Each layer lists what the sources actually show, the caveats, and the mitigations they cite. Every claim links to its source and to the local summary. The original overview from 9 December 2026 (TL;DR, research landscape, the full key-papers table, good practices, methodology and license) is preserved unchanged, apart from updated summary links, in [Appendix A](#appendix-a-original-overview-snapshot-9-december-2026).

**Last updated:** 10 December 2026.

## How to read the layers

| Layer | Question it answers | Overall verdict |
|---|---|---|
| 1. Algorithm-breaking claims | Can AI break the maths of a production cipher or PQC scheme? | No *published* break. Bluff or negligible for production crypto in anything published; real for weak or niche designs (paper 4). Undisclosed, officially acknowledged AI findings (reportedly ECC) and theoretical lattice results qualify this; see the 2026-12-10 update under Layer 1. |
| 2. Implementation and memory-safety bugs | Can AI find and exploit bugs in crypto libraries and stacks? | Yes, at scale. Real, high risk. |
| 3. Side-channel and physical attacks on PQC | Does deep learning make physical attacks on PQC cheaper? | Yes, against unprotected embedded implementations with physical access. |
| 4. AI-written crypto code flaws | Does AI write insecure crypto code? | Often. Real, common risk. |
| 5. Defender-side mitigations | What can defenders do, including with AI? | AI auditing, constant-time compilers, PQC migration. |

## Findings by layer

### Layer 1: Algorithm-breaking claims (bluff or negligible in anything published; qualified 2026-12-10)

**Distilled finding:** LLMs can do real cryptanalysis on weak, eliminated or scaled-down designs and have found new flaws in niche schemes, but no published work breaks full-strength AES, ChaCha20, RSA-2048, ECC, ML-KEM or ML-DSA. Machine-learning lattice attacks only recover unrealistically sparse secrets, and the D-Wave RSA story is toy-sized factoring.

**Update 2026-12-10, verdict qualified:** No *published* work shows AI breaking full-strength AES, ChaCha20, RSA-2048, ECC, ML-KEM or ML-DSA. However, the [OpenAI and Anthropic joint statement, 5 Dec 2026](https://openai.com/index/joint-statement-recent-advances-cryptography/) says that, while testing unreleased models, researchers at the two labs "separately found weaknesses in some of the cryptography that protects the internet". It says these are in the underlying mathematics, do not affect NIST's post-quantum standards, are not an immediate threat, and are unrelated to Anthropic's lattice papers; methods and timelines are withheld. [Decrypt, reporting The New York Times, 8 Dec 2026](https://decrypt.co/384794/anthropic-openai-found-flaw-in-weaker-version-of-elliptic-curve-cryptography-report) reports that the undisclosed finding involves elliptic-curve cryptography, with one source saying it appeared to affect only a weaker version. This is an officially acknowledged, undisclosed finding, not a demonstrated break. Separately, the [Anthropic lattice papers, 30 Nov 2026](https://github.com/anthropics/formal-math/blob/main/lattices/README.md) describe an AI-discovered quantum algorithm for some structured-lattice problems, which the [CIRG assessment, 30 Nov 2026](https://cirg.org/statements/1/) calls "galactic" at ML-KEM/ML-DSA parameters. Anthropic says it lowers long-term confidence in structured lattices. See [WATCHLIST.md](WATCHLIST.md) (60-day review, 10 Oct – 10 Dec 2026).

- **[4] [CryptanalysisBench: Can LLMs do Cryptanalysis?](https://arxiv.org/abs/2607.18538)** (ETH Zurich, Anthropic and others, 2026-07-20). 191 tasks across hashes, block ciphers, AEADs, KEMs, PKEs and signatures. Five frontier models broke 65%-86% of schemes with known practical breaks (Claude Mythos 5 best at 42/49). Novel results: a key-recovery attack on the SpoC AEAD and an error in KINDI's CCA-security proof. The challenge set (AES 7 rounds, ChaCha 7 rounds) was unsolved. *Tag: real for weak designs; bluff as "AI breaks encryption".* [Summary](papers/1-algorithm-breaking-claims/04-cryptanalysisbench.md)
- **[15] [Benchmarking Attacks on Learning with Errors](https://arxiv.org/abs/2408.00882)** (Meta AI et al., IEEE S&P 2025; context). The transformer-based SALSA attack recovered binomial secrets with Hamming weight up to about 9 for Kyber-like parameters (n=256, k=2, q=3329) in roughly 36 hours. Standard ML-KEM secrets are not sparse. *Tag: bluff when spun as "ML breaks lattice crypto".* [Summary](papers/1-algorithm-breaking-claims/15-meta-salsa-lwe-benchmark.md) · [Also](https://ai.meta.com/research/publications/benchmarking-attacks-on-learning-with-errors/)
- **[16] ['Chinese researchers break RSA with a D-Wave quantum computer' (hype case study)](https://arstechnica.com/information-technology/2024/10/the-sad-bizarre-tale-of-hype-fueling-fears-that-modern-cryptography-is-dead/)** (2024-10; context). Factored a 22-bit integer on a D-Wave annealer (up to 50 bits with a hybrid method); media called it breaking RSA. D-Wave itself said it was not a fundamental breakthrough. *Tag: bluff.* [Summary](papers/1-algorithm-breaking-claims/16-dwave-rsa-hype.md) · [Also](https://www.techtarget.com/news/Experts-slam-Chinese-research-on-quantum-encryption-attack/836921/)

**Caveats:** memorisation of known attacks cannot be fully ruled out in CryptanalysisBench; SALSA and D-Wave predate the review window. **Mitigations cited:** use CryptanalysisBench to stress-test new schemes; stick to well-analysed standardised primitives; avoid sparse secret distributions; follow the PQC migration timeline.

### Layer 2: Implementation and memory-safety bugs (real, high risk)

**Distilled finding:** Frontier models and AI analysers now find and exploit implementation bugs in heavily fuzzed C code at scale, including in crypto libraries such as OpenSSL, and they turn published patches into working exploits much faster than before. These are implementation and system-level results, not breaks of algorithms.

- **[1] [Evaluating and mitigating the growing risk of LLM-discovered 0-days](https://www.anthropic.com/research/zero-days)** (Anthropic Frontier Red Team, 2026-02-05). Claude Opus 4.6, with no special scaffolding, found 500+ high-severity vulnerabilities that Anthropic validated, e.g. GhostScript, OpenSC (smart-card utility) and CGIF. Bugs were patched. *Tag: concern.* [Summary](papers/2-implementation-memory-safety/01-anthropic-llm-discovered-0days.md)
- **[2] [Claude Mythos Preview's cybersecurity capabilities (+ CVD dashboard)](https://www.anthropic.com/research/mythos-preview)** (Anthropic Frontier Red Team, 2026-04-07). Found and exploited zero-days in every major OS and browser; wrote multi-vulnerability browser chains and a FreeBSD NFS unauthenticated root RCE. CVD dashboard (as of 5 Dec 2026): 5,279 vulnerabilities across 718 open-source projects, about 94.1% true positives after external triage. Relevant to TLS stacks, VPNs and key-handling code. *Tag: concern.* [Summary](papers/2-implementation-memory-safety/02-anthropic-mythos-preview-cyber.md) · [CVD dashboard](https://red.anthropic.com/2026/cvd/)
- **[3] [Measuring LLMs' impact on N-day exploits](https://www.anthropic.com/research/n-days)** (Anthropic Frontier Red Team, 2026-06-08). From 18 Firefox patches, Mythos Preview built 8 working exploits; from 21 Windows kernel patches, 8 full chains to SYSTEM. The patch gap shrinks (WannaCry: 59 days from patch to attack). *Tag: concern.* [Summary](papers/2-implementation-memory-safety/03-anthropic-n-day-exploits.md)
- **[5] [AISLE Discovered 12 out of 12 OpenSSL Vulnerabilities](https://aisle.com/blog/aisle-discovered-12-out-of-12-openssl-vulnerabilities)** (AISLE, 2026-01-27). AISLE's autonomous analyser found all 12 CVEs in OpenSSL's 27 Jan 2026 release: 1 High (CVE-2025-15467, CMS AuthEnvelopedData stack overflow), 1 Moderate (CVE-2025-11187, PKCS#12 PBMAC1), 10 Low. Earlier, 3 of 4 fall 2025 CVEs, including CVE-2025-9231, an SM2 timing side channel on 64-bit ARM. *Tag: concern.* [Summary](papers/2-implementation-memory-safety/05-aisle-openssl-zero-days.md) · [Also](https://www.lesswrong.com/posts/7aJwgbMEiKq5egQbd/ai-found-12-of-12-openssl-zero-days-while-curl-cancelled-its)

**Caveats:** most Mythos details are withheld under coordinated disclosure; exploit development is only one step of a campaign; OpenSSL's advisories credit named human researchers and never mention AI, and 10 of 12 January CVEs were Low severity. **Mitigations cited:** patch fast and treat security releases as urgent; run AI-assisted auditing before attackers do; defensive parsing of untrusted CMS/PKCS#12 input; memory-safe languages; platform-specific constant-time review.

### Layer 3: Side-channel and physical attacks on post-quantum crypto

**Distilled finding:** Deep learning cuts the number of power or EM traces needed for physical side-channel attacks on unprotected PQC implementations on Cortex-M4-class microcontrollers, and removes the need for a leakage model or a clone device. These attacks need physical access and break the implementation, not ML-KEM itself.

- **[8] [Deep Learning Based Side-Channel Attack on Polynomial Multiplication in Post-Quantum Cryptography](https://doi.org/10.1145/3807506)** (Meng et al., ACM TECS 2026). Full key recovery on NTRU, Saber and Kyber polynomial multiplication on ARM Cortex-M4 with 7, 9 and 19 traces, 62%-95.5% fewer than two prior state-of-the-art attacks. *Tag: concern (embedded); bluff as "Kyber is broken".* [Summary](papers/3-pqc-side-channels/08-meng-dl-sca-polymul-pqc.md)
- **[9] [Non-Profiled Deep Learning Side-Channel Attacks on ML-KEM (Part 2)](https://donjon.ledger.com/blog/non-profiled-deep-learning-sca-ml-kem/)** (Ledger Donjon, 2026-06-11). A small MLP trained per key hypothesis on about 400 EM traces recovers secret coefficients from the official ML-KEM reference basemul on STM32F4. Classical CPA needed only about 40 traces on the unprotected target, so DL adds generality, not efficiency. *Tag: concern.* [Summary](papers/3-pqc-side-channels/09-ledger-donjon-nonprofiled-dl-mlkem.md)
- **[10] [Deep-learning side-channel analysis of embedded ML-KEM: Single-trace message recovery, cross-device generalization, and frequency-band leakage characterization](https://pmc.ncbi.nlm.nih.gov/articles/PMC13734496/)** (Kuo et al., PLOS ONE, 2026-11-04). A single power trace recovers the 32-byte ML-KEM message with 99.98% byte accuracy; a model trained on one device transfers to three others, with full-message success of 75.6%-97.2%. *Tag: concern, wrapped in hype.* [Summary](papers/3-pqc-side-channels/10-kuo-plosone-single-trace-mlkem.md)
- **[11] [Breaking ML-KEM's Message Decoding with Deep Learning Based Side Channel Analysis](https://doi.org/10.1109/(isctrkiye)72907.2026.11779150)** (Duran et al., ISCTürkiye 2026). Profiled MLP on unmasked ML-KEM-512 decapsulation: 14.9% full 256-bit message recovery without enumeration, 59.6% within 2^7 candidates and 91.4% within 2^20. Recovers session key material, not the long-term secret key. *Tag: concern (unmasked hardware only).* [Summary](papers/3-pqc-side-channels/11-duran-isct-mlkem-message-decoding.md)

**Caveats:** all targets are unprotected or unmasked; byte accuracy overstates end-to-end success; physical access required. **Mitigations cited:** masking, shuffling and desynchronisation; masked decapsulation and message decoding; power/EM acquisition-path conditioning; never ship unprotected reference code on devices an attacker can touch.

### Layer 4: AI-written crypto code flaws (real, common risk)

**Distilled finding:** LLM-generated crypto code frequently contains classic misuse such as nonce reuse, static IVs, hardcoded keys and weak key derivation, and "write it securely" prompting does not reliably fix it. General-purpose static analysis (CodeQL) missed most issues.

- **[13] [An Empirical Security Evaluation of LLM-Generated Cryptographic Rust Code](https://arxiv.org/abs/2604.27001)** (Elsayed, Fulton, Yang, 2026). 240 Rust samples (AES-256-GCM, ChaCha20-Poly1305) from Gemini 2.5 Pro, GPT-4o and DeepSeek Coder: only 23.3% compiled, and a crypto-specific analyser found vulnerabilities in 57% of the compiled samples. *Tag: top concern.* [Summary](papers/4-ai-written-crypto-flaws/13-elsayed-llm-crypto-rust.md)
- **[14] [CIPHER: Cryptographic Insecurity Profiling via Hybrid Evaluation of Responses](https://arxiv.org/abs/2602.01438)** (Manolov et al., 2026). Benchmark of LLM-generated Python crypto with insecure, neutral and secure prompts; explicit secure prompting reduces some targeted issues but does not reliably eliminate cryptographic vulnerabilities. *Tag: concern.* [Summary](papers/4-ai-written-crypto-flaws/14-cipher-benchmark.md)

**Caveats:** small sample and older models (paper 13); preprint, not yet peer reviewed (paper 14). **Mitigations cited:** never accept AI-written crypto without crypto-specific static analysis and expert review; misuse-resistant high-level APIs; enforce linting and vetted libraries.

### Layer 5: Defender-side mitigations

**Distilled finding:** The same AI capability that finds bugs can be used by defenders: agentic scanners, auto-patching and AI-built formal tooling. Compiler support for constant-time code and NIST's PQC transition timeline complete the defence picture. The real long-term algorithmic risk is quantum, not AI.

- **[6] [Introducing Aardvark: OpenAI's agentic security researcher (now Codex Security)](https://openai.com/index/introducing-aardvark/)** (OpenAI, 2025-10-30; context). GPT-5 agent that finds, sandboxes-validates and patches vulnerabilities; 92% recall on OpenAI's own benchmark repos; ten CVEs. *Tag: mitigation (dual-use).* [Summary](papers/5-defender-mitigations/06-openai-aardvark.md)
- **[7] [Introducing CodeMender: an AI agent for code security (with Big Sleep context)](https://deepmind.google/blog/introducing-codemender-an-ai-agent-for-code-security/)** (Google DeepMind; Project Zero, 2025-10-06; context). 72 upstreamed security fixes in six months; bounds-safety annotations on libwebp; Big Sleep found exploitable SQLite bugs and pre-empted one exploit in the wild. *Tag: mitigation.* [Summary](papers/5-defender-mitigations/07-google-codemender-bigsleep.md) · [Big Sleep](https://projectzero.google/2024/10/from-naptime-to-big-sleep.html)
- **[12] [Auditing in the age of (good enough) AI](https://blog.trailofbits.com/2026/09/18/auditing-in-the-age-of-good-enough-ai/)** (Trail of Bits, 2026-09-18). Agents built a decompiler, static analyser and Lean model for the Miden zkVM and found a high-severity under-constrained advice value that would let a malicious prover forge Falcon signatures, plus two arithmetic bugs tests missed; 95 machine-checked Lean proofs. *Tag: mitigation, and a concern.* [Summary](papers/5-defender-mitigations/12-trailofbits-miden-ai-audit.md)
- **[17] [Introducing constant-time support for LLVM to protect cryptographic code](https://blog.trailofbits.com/2025/12/02/introducing-constant-time-support-for-llvm-to-protect-cryptographic-code/)** (Trail of Bits, 2025-12-02). Proposes compiler built-ins (e.g. `__builtin_ct_select`) that keep crypto code constant-time; upstream RFC under review at publication. *Tag: mitigation.* [Summary](papers/5-defender-mitigations/17-trailofbits-llvm-constant-time.md)
- **[18] [NIST IR 8547: Transition to Post-Quantum Cryptography Standards (final)](https://www.nist.gov/news-events/news/2026/10/nist-report-provides-guidelines-transition-post-quantum-cryptography)** (NIST, 2026-10-27). RSA and ECC deprecated after 2030 and disallowed after 2035; Executive Order 14412 sets federal key-establishment migration by 2030 and signatures by 2031; ML-KEM first, hybrids accommodated. *Tag: mitigation / policy anchor.* [Summary](papers/5-defender-mitigations/18-nist-ir-8547.md) · [NIST CSRC](https://csrc.nist.gov/pubs/ir/8547/final)

**Caveats:** Aardvark and CodeMender are vendor-reported and not crypto-specific; the Miden bug is in a custom VM library, not Falcon itself. **Mitigations cited:** continuous AI-assisted scanning with human review; proactive hardening; AI-built static analysis and formal proofs; compiler-enforced constant-time primitives; crypto inventory and agility.

## Concerns vs. bluffs (as in the index)

The same section appears in [README.md](README.md#concerns-vs-bluffs):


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

## Appendix A: Original overview (snapshot 9 December 2026)

The sections below are the full text of the original top-level README.md from the initial commit (10f85cb, 9 December 2026), kept here so nothing is lost in the restructure. The only changes are that the summary links now point to the layer subfolders, and the section headings were moved down one level.

Original README introduction:

> A curated review of recently published research and articles on how new large language models (LLMs) and other AI/deep-learning techniques affect the security of encryption algorithms and cryptographic implementations.
>
> **Compiled:** 9 December 2026. **Window:** roughly December 2025 to December 2026, plus a few slightly older items marked as context.

### TL;DR

- **No published work shows AI breaking full-strength AES, ChaCha20, RSA-2048, ECC, ML-KEM or ML-DSA mathematically.** The strongest LLM cryptanalysis result (CryptanalysisBench, July 2026) breaks weak, eliminated or scaled-down designs, and finds some new design flaws, but leaves the production ciphers standing.
- **The real, current risk is at the implementation layer:** AI is now finding bugs in crypto libraries (all 12 CVEs in OpenSSL's January 2026 release were reported by AISLE's AI system, including earlier a timing side channel in SM2), and frontier models (Claude Mythos Preview) find and exploit zero-days at scale.
- **Deep learning makes physical side-channel attacks on post-quantum crypto much cheaper:** single-trace or few-trace recovery against *unprotected* ML-KEM / Kyber on Cortex-M4 microcontrollers.
- **AI-written crypto code is often insecure:** nonce reuse, hardcoded keys, static IVs, weak KDFs. "Write it securely" prompts do not fix this reliably.
- **Patch gaps are shrinking:** frontier models turn published patches into working exploits in a fraction of the time it used to take.

> **Note added 2026-12-10 (the snapshot above is unchanged):** The first TL;DR bullet still holds for *published* work. However, the [OpenAI and Anthropic joint statement, 5 Dec 2026](https://openai.com/index/joint-statement-recent-advances-cryptography/) says unreleased models at the two labs separately found undisclosed mathematical weaknesses in "some of the cryptography that protects the internet", and [Decrypt, reporting The New York Times, 8 Dec 2026](https://decrypt.co/384794/anthropic-openai-found-flaw-in-weaker-version-of-elliptic-curve-cryptography-report) reports that the finding concerns elliptic-curve cryptography. No technical details have been published.

### Research landscape

| Theme | What AI changes | Threat today |
|---|---|---|
| LLM cryptanalysis of algorithms | Can break weak or known-broken schemes, sometimes finds new flaws; not production ciphers | Medium (rising) |
| AI vulnerability discovery in crypto libraries / TLS stacks | Finds memory-safety bugs and timing leaks at scale, faster than humans | High |
| Exploit development / N-day patch diffing | Shrinks time from patch to working exploit | High |
| Deep-learning side-channel analysis (embedded PQC, AES) | Far fewer traces; no leakage model needed; cross-device transfer | Medium (needs physical access) |
| AI-generated crypto code | Introduces classic crypto misuse | High (very common) |
| ML attacks on LWE math | Only works on sparse / toy secrets | Low |
| "AI/quantum breaks RSA" headlines | Toy-sized results presented as breaks | Low (hype) |

### Key papers and articles (18)

| # | Title | Authors / org | Date | Category | Threat | Summary |
|---|---|---|---|---|---|---|
| 1 | [Evaluating and mitigating the growing risk of LLM-discovered 0-days](https://www.anthropic.com/research/zero-days) | Nicholas Carlini, Keane Lucas, Evyatar Ben Asher, Newton Che... | 2026-02-05 | AI vulnerability discovery | High | [summary](papers/2-implementation-memory-safety/01-anthropic-llm-discovered-0days.md) |
| 2 | [Claude Mythos Preview's cybersecurity capabilities (+ CVD dashboard)](https://www.anthropic.com/research/mythos-preview) | Anthropic Frontier Red Team | 2026-04-07 | AI vulnerability discovery & exploitation | High | [summary](papers/2-implementation-memory-safety/02-anthropic-mythos-preview-cyber.md) |
| 3 | [Measuring LLMs' impact on N-day exploits](https://www.anthropic.com/research/n-days) | Winnie Xiao, Tim Abbott, Nicholas Carlini, Newton Cheng, Dav... | 2026-06-08 | Patch-diffing / exploit speed | High | [summary](papers/2-implementation-memory-safety/03-anthropic-n-day-exploits.md) |
| 4 | [CryptanalysisBench: Can LLMs do Cryptanalysis?](https://arxiv.org/abs/2607.18538) | Lukas Fluri, Avital Shafran | 2026-07-20 | LLM-driven cryptanalysis | Medium | [summary](papers/1-algorithm-breaking-claims/04-cryptanalysisbench.md) |
| 5 | [AISLE Discovered 12 out of 12 OpenSSL Vulnerabilities](https://aisle.com/blog/aisle-discovered-12-out-of-12-openssl-vulnerabilities) | AISLE | 2026-01-27 | AI bugs in crypto libraries | High | [summary](papers/2-implementation-memory-safety/05-aisle-openssl-zero-days.md) |
| 6 | [Introducing Aardvark: OpenAI's agentic security researcher (now Codex Security)](https://openai.com/index/introducing-aardvark/) | OpenAI | 2025-10-30 | AI vulnerability discovery (defensive tool) | Medium | [summary](papers/5-defender-mitigations/06-openai-aardvark.md) |
| 7 | [Introducing CodeMender: an AI agent for code security (with Big Sleep context)](https://deepmind.google/blog/introducing-codemender-an-ai-agent-for-code-security/) | Google DeepMind; Google Project Zero | 2025-10-06 | AI vulnerability discovery & auto-patching | Medium | [summary](papers/5-defender-mitigations/07-google-codemender-bigsleep.md) |
| 8 | [Deep Learning Based Side-Channel Attack on Polynomial Multiplication in Post-Quantum Cryptography](https://doi.org/10.1145/3807506) | Yuxuan Meng, Baosheng Wang, Qianqian Xing, Xiaofeng Wang, Da... | 2026 | AI side-channel analysis (PQC) | Medium | [summary](papers/3-pqc-side-channels/08-meng-dl-sca-polymul-pqc.md) |
| 9 | [Non-Profiled Deep Learning Side-Channel Attacks on ML-KEM (Part 2)](https://donjon.ledger.com/blog/non-profiled-deep-learning-sca-ml-kem/) | Karim M. Abdellatif, Alain Magazin | 2026-06-11 | AI side-channel analysis (PQC) | Medium | [summary](papers/3-pqc-side-channels/09-ledger-donjon-nonprofiled-dl-mlkem.md) |
| 10 | [Deep-learning side-channel analysis of embedded ML-KEM: Single-trace message recovery, cross-device generalization, and frequency-band leakage characterization](https://pmc.ncbi.nlm.nih.gov/articles/PMC13734496/) | Chung-Wei Kuo, Yu-I Hung, Kai-Lun Lin | 2026-11-04 | AI side-channel analysis (PQC) | Medium | [summary](papers/3-pqc-side-channels/10-kuo-plosone-single-trace-mlkem.md) |
| 11 | [Breaking ML-KEM's Message Decoding with Deep Learning Based Side Channel Analysis](https://doi.org/10.1109/(isctrkiye)72907.2026.11779150) | Furkan Duran, Nihan Çaydaş, Kerem Numan Çakir, Zeynel Bozkur... | 2026-10 | AI side-channel analysis (PQC) | Medium | [summary](papers/3-pqc-side-channels/11-duran-isct-mlkem-message-decoding.md) |
| 12 | [Auditing in the age of (good enough) AI](https://blog.trailofbits.com/2026/09/18/auditing-in-the-age-of-good-enough-ai/) | Fredrik Dahlgren | 2026-09-18 | AI-assisted crypto auditing | Medium | [summary](papers/5-defender-mitigations/12-trailofbits-miden-ai-audit.md) |
| 13 | [An Empirical Security Evaluation of LLM-Generated Cryptographic Rust Code](https://arxiv.org/abs/2604.27001) | Mohamed Elsayed, Kenneth Fulton, Jeong Yang | 2026 | AI-introduced crypto weaknesses | High | [summary](papers/4-ai-written-crypto-flaws/13-elsayed-llm-crypto-rust.md) |
| 14 | [CIPHER: Cryptographic Insecurity Profiling via Hybrid Evaluation of Responses](https://arxiv.org/abs/2602.01438) | Max Manolov, Tony Gao, Siddharth Shukla, Cheng-Ting Chou, Ry... | 2026 | AI-introduced crypto weaknesses | Medium | [summary](papers/4-ai-written-crypto-flaws/14-cipher-benchmark.md) |
| 15 | [Benchmarking Attacks on Learning with Errors](https://arxiv.org/abs/2408.00882) | Emily Wenger, Eshika Saxena, Mohamed Malhou, Ellie Thieu, Kr... | arXiv | ML-assisted lattice cryptanalysis | Low | [summary](papers/1-algorithm-breaking-claims/15-meta-salsa-lwe-benchmark.md) |
| 16 | ['Chinese researchers break RSA with a D-Wave quantum computer' (hype case study)](https://arstechnica.com/information-technology/2024/10/the-sad-bizarre-tale-of-hype-fueling-fears-that-modern-cryptography-is-dead/) | Wang Chao et al. | 2024-10 | Bluff / hype | Low | [summary](papers/1-algorithm-breaking-claims/16-dwave-rsa-hype.md) |
| 17 | [Introducing constant-time support for LLVM to protect cryptographic code](https://blog.trailofbits.com/2025/12/02/introducing-constant-time-support-for-llvm-to-protect-cryptographic-code/) | Julius Alexandre | 2025-12-02 | Mitigation | n/a (defence) | [summary](papers/5-defender-mitigations/17-trailofbits-llvm-constant-time.md) |
| 18 | [NIST IR 8547: Transition to Post-Quantum Cryptography Standards (final)](https://www.nist.gov/news-events/news/2026/10/nist-report-provides-guidelines-transition-post-quantum-cryptography) | NIST | 2026-10-27 | Mitigation / policy | n/a (defence) | [summary](papers/5-defender-mitigations/18-nist-ir-8547.md) |

### Concerns vs. bluffs

### Real concerns
1. **AI is becoming the main finder of crypto-library bugs.** AISLE reported 13 of 14 OpenSSL zero-days for 2025, including CVE-2025-9231 (an SM2 timing side channel on 64-bit ARM) and CVE-2025-15467 (a High-severity CMS parsing overflow). Anthropic's red team has reported 5,279 vulnerabilities across 718 open-source projects (as of 5 Dec 2026).
2. **Exploit speed.** Mythos Preview built working exploits for 8 of 18 recent Firefox patches and 8 full SYSTEM chains from 21 Windows kernel patches. Slow patching of TLS/VPN/crypto components is now much riskier.
3. **LLM cryptanalysis is real and getting better.** Models broke 65-86% of known-broken schemes in CryptanalysisBench and found new results (a SpoC AEAD key recovery, an error in KINDI's CCA proof). Custom, niche or "roll-your-own" designs are the first to fall.
4. **Deep-learning side channels on PQC.** 7-19 traces for full key recovery against unprotected Kyber/Saber/NTRU polynomial multiplication; single-trace ML-KEM message recovery with cross-device transfer.
5. **AI-written crypto is a growing attack surface.** 57% of compiled LLM-generated Rust AES-GCM/ChaCha20-Poly1305 samples had vulnerabilities (nonce reuse among them).

### Bluffs / overstated claims
1. **"AI broke AES/RSA."** No. CryptanalysisBench's AES successes are on round-reduced variants. The 7-round AES and 7-round ChaCha challenge tasks were not solved, and the best known attacks on those reduced variants are still around 2^97 to 2^128 operations.
2. **"Quantum (or quantum + AI) already broke RSA."** The 2024 D-Wave papers factored 22-bit (direct) and up to 50-bit (hybrid) numbers. RSA-2048 is unaffected. D-Wave itself said there was no fundamental breakthrough.
3. **"ML breaks lattice crypto."** SALSA-style ML attacks recover only unrealistically sparse LWE secrets. Standard ML-KEM parameters are not affected.
4. **"Single-trace attacks break ML-KEM."** Only against *unmasked* embedded implementations, by an attacker with physical access to the device. They break the implementation, not the algorithm.
5. **"An AI found 12/12 bugs" vs. official credit.** The results are real, but OpenSSL credits named human researchers, most of the bugs were Low severity, and one was co-found by an outside human. Read vendor claims together with the advisories.

### Good practices

1. **Use vetted, standard primitives and libraries.** Use AES-GCM, ChaCha20-Poly1305, ML-KEM, ML-DSA and SLH-DSA from maintained libraries (OpenSSL, BoringSSL, libsodium, RustCrypto, AWS-LC). Avoid custom or niche designs. AI breaks those first (CryptanalysisBench).
2. **Patch fast.** Treat crypto-library security releases as urgent, because AI shrinks the patch gap (Anthropic N-days; AISLE/OpenSSL).
3. **Write constant-time code and verify it.** Use compiler-enforced constant-time selection (Trail of Bits `__builtin_ct_select`), plus dudect, ct-verif or Timecop testing, and constant-time comparisons for MACs/tags.
4. **Harden embedded and PQC implementations against side channels.** Use masking, shuffling and desynchronisation, and condition the power/EM acquisition path. Never ship unprotected reference code on devices an attacker can touch (TECS 2026, Ledger Donjon, PLOS ONE 2026, ISCTürkiye 2026).
5. **Migrate to PQC with hybrids and crypto agility.** Inventory your crypto. Move key establishment to ML-KEM first (hybrid with X25519/ECDH) because of harvest-now-decrypt-later, then move signatures. NIST IR 8547 deprecates RSA/ECC after 2030 and disallows them after 2035.
6. **Use AI defensively, and before attackers do.** Run AI-assisted auditing (Claude, Codex Security/Aardvark, CodeMender, AISLE-style pipelines) together with fuzzing. Have humans validate findings and patches.
7. **Never trust AI-generated crypto code by default.** Use misuse-resistant APIs, crypto-specific static analysis (general tools like CodeQL missed most issues) and expert review. Watch for nonce reuse, static IVs, hardcoded keys and weak KDFs.
8. **Manage keys properly.** Use HSMs/KMS, rotate keys, never hardcode secrets, and validate all untrusted inputs (CMS/PKCS#12 parsing bugs, the under-constrained prover input in Trail of Bits' Miden audit).
9. **Use formal methods where it matters.** AI makes Lean/formal proofs and custom static analysers cheap enough to use routinely (Trail of Bits Miden audit: 95 machine-checked proofs).

### Methodology

- Sources were found by web search and checked by opening each primary page (vendor blog, arXiv abstract, DOI/Crossref metadata, PMC). Titles, authors, dates and numbers come from those pages.
- Priority sources: Anthropic, OpenAI, Google DeepMind / Project Zero, peer-reviewed venues (ACM TECS, PLOS ONE, IEEE ISCTürkiye, IEEE S&P), arXiv preprints, and security vendors (Trail of Bits, Ledger Donjon, AISLE).
- Excluded: a Zenodo preprint ("Deep Learning Side-Channel Attacks on NIST-Standardised Post-Quantum Cryptography: A Systematic Cross-Scheme Evaluation...", doi:10.5281/zenodo.24581142). It claims single-trace key recovery on unprotected ML-KEM, but it is not peer reviewed and its metadata could not be verified.
- Threat levels are the author's judgement for a typical organisation: **High** = practical and remote/at scale now; **Medium** = practical but needs physical access, weak primitives, or specific conditions; **Low** = theoretical, toy-scale or hype.
- This is a snapshot as of 9 December 2026. The field is moving fast.

### License

Text licensed under [CC BY 4.0](LICENSE). Linked works belong to their respective authors.
