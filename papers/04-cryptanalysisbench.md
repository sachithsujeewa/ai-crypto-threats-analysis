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
