# CryptanalysisBench: Can LLMs do Cryptanalysis?

- **Authors / org:** Lukas Fluri, Avital Shafran (ETH Zurich); Nicholas Carlini, Matthew Jagielski, Milad Nasr (Anthropic); Orr Dunkelman (Haifa / TU Berlin); Eyal Ronen (Tel Aviv University); Florian Tramèr (ETH Zurich)
- **Date:** 2026-07-20 (v2 2026-07-29)
- **Venue:** arXiv:2607.18538 [cs.CR]
- Link: https://arxiv.org/abs/2607.18538
- **Category:** LLM-driven cryptanalysis

## Core claims
- 191 tasks across hash functions, block ciphers, AEADs, KEMs, PKEs and signatures, mostly from NIST competitions (AES, SHA-3, LWC, PQC).
- Five frontier models break 65%-86% of Tier 1 schemes (those with known practical breaks); Claude Mythos 5 best at 42/49.
- 6-12 Tier 2 schemes broken at full strength; 24-61 across scaled-down variants. ~78% of Tier 1 breaks were genuine cryptanalysis rather than reference-code bugs.
- Novel results: a key-recovery attack on the SpoC AEAD exploiting a design flaw, and an error in KINDI's published CCA-security proof.
- Challenge set (AES 7/10 rounds, ChaCha 7/20 rounds, etc.) remains unsolved; NIST competition winners other than AES are excluded by design.

## What is real
This is the strongest evidence that LLMs can do real cryptanalysis on real (non-toy) primitives, including novel findings.

## What is overstated / caveats
Headlines claiming 'AI breaks encryption' are wrong: successes are on eliminated candidates, scaled-down variants, and known-broken schemes; some reduced-variant wins were scaling artifacts. Memorization of known attacks cannot be fully ruled out.

## Realistic threat level
**Medium** -- Models break weak/eliminated designs and found new flaws, but nothing against full-strength AES, ChaCha or the NIST winners.

## Mitigations cited
- Use the benchmark to stress-test new/candidate schemes before deployment.
- Stick to well-analysed standardized primitives (AES, ChaCha20, ML-KEM, ML-DSA) rather than niche/custom designs.

## Update 2026-12-10

- **Venue:** presented at NeurIPS 2026 (poster, 8 Dec 2026) ([NeurIPS](https://neurips.cc/virtual/2026/poster/139647)). arXiv is still v2 (29 Jul 2026).
- **Extended by:** [MiniMax, "Practical cryptanalysis with MiniMax's latest Internal Model", 20 Nov 2026](https://www.minimax.io/blog/practical-cryptanalysis-with-minimaxs-latest-internal-model). Using CryptanalysisBench's Tier 2 (schemes with no known practical attacks), MiniMax's internal model reported first practical breaks of Waterfall-256, Blender-256, LOCKER and ROLLO-I, new attacks on COLM and SBC-VOLE, and 55 previously unsolved TII McEliece challenge keys. Other later AI-cryptanalysis results: [Wishful Cryptanalysis (arXiv:2611.27729), 20 Nov 2026](https://arxiv.org/abs/2611.27729), [MechCrypto (ePrint 2026/3050), 27 Nov 2026](https://eprint.iacr.org/2026/3050), and [Meta on AEGIS-128L, 2 Dec 2026](https://engineering.fb.com/2026/12/02/security/using-ai-to-expand-the-cryptanalytic-frontiers-of-aegis-128l/).
- **Framing:** see the Layer 1 qualification of 2026-12-10 in the [README](../../README.md#taxonomy-five-layers). There is still no published practical break of full-strength standards, but the [OpenAI and Anthropic joint statement, 5 Dec 2026](https://openai.com/index/joint-statement-recent-advances-cryptography/) acknowledges undisclosed mathematical weaknesses found by unreleased models.
