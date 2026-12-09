# Deep Learning Based Side-Channel Attack on Polynomial Multiplication in Post-Quantum Cryptography

- **Authors / org:** Yuxuan Meng, Baosheng Wang, Qianqian Xing, Xiaofeng Wang, Da Zhou, Linye Liu
- **Date:** 2026 (online May-June 2026)
- **Venue:** ACM Transactions on Embedded Computing Systems, doi:10.1145/3807506
- Link: https://doi.org/10.1145/3807506
- **Category:** AI side-channel analysis (PQC)

## Core claims
- DL attack on polynomial multiplication in NTRU, Saber and Kyber (NIST round-3) on ARM Cortex-M4 (schoolbook, Toom-Cook, NTT).
- Full key recovery with 7 traces (NTRU, CNN/Transformer), 9 (Saber, Transformer), 19 (Kyber, MLP).
- 62%-95.5% fewer traces than two prior state-of-the-art attacks.

## What is real
Credible peer-reviewed result: deep learning makes physical side-channel attacks on PQC far more trace-efficient.

## What is overstated / caveats
Targets unprotected implementations with fixed chosen ciphertexts; does not break ML-KEM mathematically.

## Realistic threat level
**Medium** -- Full key recovery from very few traces, but needs physical access and an unprotected Cortex-M4 implementation.

## Mitigations cited
- Masking and shuffling of polynomial multiplication; avoid unprotected reference code on devices exposed to physical attackers.
