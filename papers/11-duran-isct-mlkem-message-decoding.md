# Breaking ML-KEM's Message Decoding with Deep Learning Based Side Channel Analysis

- **Authors / org:** Furkan Duran, Nihan Çaydaş, Kerem Numan Çakir, Zeynel Bozkurt, Yasir Emre Bulut
- **Date:** 2026-10
- **Venue:** 19th International Conference on Information Security and Cryptology (ISCTürkiye 2026), IEEE
- Link: https://doi.org/10.1109/(isctrkiye)72907.2026.11779150
- **Category:** AI side-channel analysis (PQC)

## Core claims
- Profiled MLP on power traces of unmasked ML-KEM-512 decapsulation, with cut-and-join preprocessing.
- Over 1,000 single-trace attacks: 14.9% full 256-bit message recovery without enumeration; 59.6% within 2^7 candidates and 91.4% within 2^20 using re-encryption checks.

## What is real
Shows single-trace message recovery is practical when combined with modest enumeration.

## What is overstated / caveats
Unmasked target only; message (session key material) recovery, not long-term secret key.

## Realistic threat level
**Medium** -- Practical against unmasked ML-KEM-512 decapsulation with physical access.

## Mitigations cited
- Masked decapsulation / message decoding as specified in hardened PQC implementations.
