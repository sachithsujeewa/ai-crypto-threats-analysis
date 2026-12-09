# AI vs. Cryptography: Threats, Hype, and Good Practices (Dec 2025 - Dec 2026)

A curated review of recently published research and articles on how new large language models (LLMs) and other AI/deep-learning techniques affect the security of encryption algorithms and cryptographic implementations.

**Compiled:** 9 December 2026. **Window:** roughly December 2025 to December 2026, plus a few slightly older items marked as context.

## TL;DR

- **No published work shows AI breaking full-strength AES, ChaCha20, RSA-2048, ECC, ML-KEM or ML-DSA mathematically.** The strongest LLM cryptanalysis result (CryptanalysisBench, July 2026) breaks weak, eliminated or scaled-down designs, and finds some new design flaws, but leaves the production ciphers standing.
- **The real, current risk is at the implementation layer:** AI is now finding bugs in crypto libraries (all 12 CVEs in OpenSSL's January 2026 release were reported by AISLE's AI system, including earlier a timing side channel in SM2), and frontier models (Claude Mythos Preview) find and exploit zero-days at scale.
- **Deep learning makes physical side-channel attacks on post-quantum crypto much cheaper:** single-trace or few-trace recovery against *unprotected* ML-KEM / Kyber on Cortex-M4 microcontrollers.
- **AI-written crypto code is often insecure:** nonce reuse, hardcoded keys, static IVs, weak KDFs. "Write it securely" prompts do not fix this reliably.
- **Patch gaps are shrinking:** frontier models turn published patches into working exploits in a fraction of the time it used to take.

## Research landscape

| Theme | What AI changes | Threat today |
|---|---|---|
| LLM cryptanalysis of algorithms | Can break weak or known-broken schemes, sometimes finds new flaws; not production ciphers | Medium (rising) |
| AI vulnerability discovery in crypto libraries / TLS stacks | Finds memory-safety bugs and timing leaks at scale, faster than humans | High |
| Exploit development / N-day patch diffing | Shrinks time from patch to working exploit | High |
| Deep-learning side-channel analysis (embedded PQC, AES) | Far fewer traces; no leakage model needed; cross-device transfer | Medium (needs physical access) |
| AI-generated crypto code | Introduces classic crypto misuse | High (very common) |
| ML attacks on LWE math | Only works on sparse / toy secrets | Low |
| "AI/quantum breaks RSA" headlines | Toy-sized results presented as breaks | Low (hype) |

## Key papers and articles (18)

| # | Title | Authors / org | Date | Category | Threat | Summary |
|---|---|---|---|---|---|---|
| 1 | [Evaluating and mitigating the growing risk of LLM-discovered 0-days](https://www.anthropic.com/research/zero-days) | Nicholas Carlini, Keane Lucas, Evyatar Ben Asher, Newton Che... | 2026-02-05 | AI vulnerability discovery | High | [summary](papers/01-anthropic-llm-discovered-0days.md) |
| 2 | [Claude Mythos Preview's cybersecurity capabilities (+ CVD dashboard)](https://www.anthropic.com/research/mythos-preview) | Anthropic Frontier Red Team | 2026-04-07 | AI vulnerability discovery & exploitation | High | [summary](papers/02-anthropic-mythos-preview-cyber.md) |
| 3 | [Measuring LLMs' impact on N-day exploits](https://www.anthropic.com/research/n-days) | Winnie Xiao, Tim Abbott, Nicholas Carlini, Newton Cheng, Dav... | 2026-06-08 | Patch-diffing / exploit speed | High | [summary](papers/03-anthropic-n-day-exploits.md) |
| 4 | [CryptanalysisBench: Can LLMs do Cryptanalysis?](https://arxiv.org/abs/2607.18538) | Lukas Fluri, Avital Shafran | 2026-07-20 | LLM-driven cryptanalysis | Medium | [summary](papers/04-cryptanalysisbench.md) |
| 5 | [AISLE Discovered 12 out of 12 OpenSSL Vulnerabilities](https://aisle.com/blog/aisle-discovered-12-out-of-12-openssl-vulnerabilities) | AISLE | 2026-01-27 | AI bugs in crypto libraries | High | [summary](papers/05-aisle-openssl-zero-days.md) |
| 6 | [Introducing Aardvark: OpenAI's agentic security researcher (now Codex Security)](https://openai.com/index/introducing-aardvark/) | OpenAI | 2025-10-30 | AI vulnerability discovery (defensive tool) | Medium | [summary](papers/06-openai-aardvark.md) |
| 7 | [Introducing CodeMender: an AI agent for code security (with Big Sleep context)](https://deepmind.google/blog/introducing-codemender-an-ai-agent-for-code-security/) | Google DeepMind; Google Project Zero | 2025-10-06 | AI vulnerability discovery & auto-patching | Medium | [summary](papers/07-google-codemender-bigsleep.md) |
| 8 | [Deep Learning Based Side-Channel Attack on Polynomial Multiplication in Post-Quantum Cryptography](https://doi.org/10.1145/3807506) | Yuxuan Meng, Baosheng Wang, Qianqian Xing, Xiaofeng Wang, Da... | 2026 | AI side-channel analysis (PQC) | Medium | [summary](papers/08-meng-dl-sca-polymul-pqc.md) |
| 9 | [Non-Profiled Deep Learning Side-Channel Attacks on ML-KEM (Part 2)](https://donjon.ledger.com/blog/non-profiled-deep-learning-sca-ml-kem/) | Karim M. Abdellatif, Alain Magazin | 2026-06-11 | AI side-channel analysis (PQC) | Medium | [summary](papers/09-ledger-donjon-nonprofiled-dl-mlkem.md) |
| 10 | [Deep-learning side-channel analysis of embedded ML-KEM: Single-trace message recovery, cross-device generalization, and frequency-band leakage characterization](https://pmc.ncbi.nlm.nih.gov/articles/PMC13734496/) | Chung-Wei Kuo, Yu-I Hung, Kai-Lun Lin | 2026-11-04 | AI side-channel analysis (PQC) | Medium | [summary](papers/10-kuo-plosone-single-trace-mlkem.md) |
| 11 | [Breaking ML-KEM's Message Decoding with Deep Learning Based Side Channel Analysis](https://doi.org/10.1109/(isctrkiye)72907.2026.11779150) | Furkan Duran, Nihan Çaydaş, Kerem Numan Çakir, Zeynel Bozkur... | 2026-10 | AI side-channel analysis (PQC) | Medium | [summary](papers/11-duran-isct-mlkem-message-decoding.md) |
| 12 | [Auditing in the age of (good enough) AI](https://blog.trailofbits.com/2026/09/18/auditing-in-the-age-of-good-enough-ai/) | Fredrik Dahlgren | 2026-09-18 | AI-assisted crypto auditing | Medium | [summary](papers/12-trailofbits-miden-ai-audit.md) |
| 13 | [An Empirical Security Evaluation of LLM-Generated Cryptographic Rust Code](https://arxiv.org/abs/2604.27001) | Mohamed Elsayed, Kenneth Fulton, Jeong Yang | 2026 | AI-introduced crypto weaknesses | High | [summary](papers/13-elsayed-llm-crypto-rust.md) |
| 14 | [CIPHER: Cryptographic Insecurity Profiling via Hybrid Evaluation of Responses](https://arxiv.org/abs/2602.01438) | Max Manolov, Tony Gao, Siddharth Shukla, Cheng-Ting Chou, Ry... | 2026 | AI-introduced crypto weaknesses | Medium | [summary](papers/14-cipher-benchmark.md) |
| 15 | [Benchmarking Attacks on Learning with Errors](https://arxiv.org/abs/2408.00882) | Emily Wenger, Eshika Saxena, Mohamed Malhou, Ellie Thieu, Kr... | arXiv | ML-assisted lattice cryptanalysis | Low | [summary](papers/15-meta-salsa-lwe-benchmark.md) |
| 16 | ['Chinese researchers break RSA with a D-Wave quantum computer' (hype case study)](https://arstechnica.com/information-technology/2024/10/the-sad-bizarre-tale-of-hype-fueling-fears-that-modern-cryptography-is-dead/) | Wang Chao et al. | 2024-10 | Bluff / hype | Low | [summary](papers/16-dwave-rsa-hype.md) |
| 17 | [Introducing constant-time support for LLVM to protect cryptographic code](https://blog.trailofbits.com/2025/12/02/introducing-constant-time-support-for-llvm-to-protect-cryptographic-code/) | Julius Alexandre | 2025-12-02 | Mitigation | n/a (defence) | [summary](papers/17-trailofbits-llvm-constant-time.md) |
| 18 | [NIST IR 8547: Transition to Post-Quantum Cryptography Standards (final)](https://www.nist.gov/news-events/news/2026/10/nist-report-provides-guidelines-transition-post-quantum-cryptography) | NIST | 2026-10-27 | Mitigation / policy | n/a (defence) | [summary](papers/18-nist-ir-8547.md) |

## Concerns vs. bluffs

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

## Good practices

1. **Use vetted, standard primitives and libraries.** Use AES-GCM, ChaCha20-Poly1305, ML-KEM, ML-DSA and SLH-DSA from maintained libraries (OpenSSL, BoringSSL, libsodium, RustCrypto, AWS-LC). Avoid custom or niche designs. AI breaks those first (CryptanalysisBench).
2. **Patch fast.** Treat crypto-library security releases as urgent, because AI shrinks the patch gap (Anthropic N-days; AISLE/OpenSSL).
3. **Write constant-time code and verify it.** Use compiler-enforced constant-time selection (Trail of Bits `__builtin_ct_select`), plus dudect, ct-verif or Timecop testing, and constant-time comparisons for MACs/tags.
4. **Harden embedded and PQC implementations against side channels.** Use masking, shuffling and desynchronisation, and condition the power/EM acquisition path. Never ship unprotected reference code on devices an attacker can touch (TECS 2026, Ledger Donjon, PLOS ONE 2026, ISCTürkiye 2026).
5. **Migrate to PQC with hybrids and crypto agility.** Inventory your crypto. Move key establishment to ML-KEM first (hybrid with X25519/ECDH) because of harvest-now-decrypt-later, then move signatures. NIST IR 8547 deprecates RSA/ECC after 2030 and disallows them after 2035.
6. **Use AI defensively, and before attackers do.** Run AI-assisted auditing (Claude, Codex Security/Aardvark, CodeMender, AISLE-style pipelines) together with fuzzing. Have humans validate findings and patches.
7. **Never trust AI-generated crypto code by default.** Use misuse-resistant APIs, crypto-specific static analysis (general tools like CodeQL missed most issues) and expert review. Watch for nonce reuse, static IVs, hardcoded keys and weak KDFs.
8. **Manage keys properly.** Use HSMs/KMS, rotate keys, never hardcode secrets, and validate all untrusted inputs (CMS/PKCS#12 parsing bugs, the under-constrained prover input in Trail of Bits' Miden audit).
9. **Use formal methods where it matters.** AI makes Lean/formal proofs and custom static analysers cheap enough to use routinely (Trail of Bits Miden audit: 95 machine-checked proofs).

## Methodology

- Sources were found by web search and checked by opening each primary page (vendor blog, arXiv abstract, DOI/Crossref metadata, PMC). Titles, authors, dates and numbers come from those pages.
- Priority sources: Anthropic, OpenAI, Google DeepMind / Project Zero, peer-reviewed venues (ACM TECS, PLOS ONE, IEEE ISCTürkiye, IEEE S&P), arXiv preprints, and security vendors (Trail of Bits, Ledger Donjon, AISLE).
- Excluded: a Zenodo preprint ("Deep Learning Side-Channel Attacks on NIST-Standardised Post-Quantum Cryptography: A Systematic Cross-Scheme Evaluation...", doi:10.5281/zenodo.24581142). It claims single-trace key recovery on unprotected ML-KEM, but it is not peer reviewed and its metadata could not be verified.
- Threat levels are the author's judgement for a typical organisation: **High** = practical and remote/at scale now; **Medium** = practical but needs physical access, weak primitives, or specific conditions; **Low** = theoretical, toy-scale or hype.
- This is a snapshot as of 9 December 2026. The field is moving fast.

## License

Text licensed under [CC BY 4.0](LICENSE). Linked works belong to their respective authors.
