# Deep-learning side-channel analysis of embedded ML-KEM: Single-trace message recovery, cross-device generalization, and frequency-band leakage characterization

- **Authors / org:** Chung-Wei Kuo, Yu-I Hung, Kai-Lun Lin (Feng Chia University, Taiwan)
- **Date:** 2026-11-04
- **Venue:** PLOS ONE, doi:10.1371/journal.pone.0358974
- Link: https://pmc.ncbi.nlm.nih.gov/articles/PMC13734496/
- **Category:** AI side-channel analysis (PQC)

## Core claims
- A single power trace recovers the 32-byte ML-KEM message with 99.98% byte accuracy on ARM Cortex-M4.
- A model trained on one device transfers to three others with >99% byte accuracy, but full-message success drops to 75.6%-97.2%.
- Much of the exploitable leakage is in higher-frequency components.

## What is real
Cross-device generalisation makes profiled attacks more practical.

## What is overstated / caveats
Byte accuracy overstates the end-to-end success; the authors themselves note offline filtering does not model a realistic defence.

## Realistic threat level
**Medium** -- Single-trace message recovery on Cortex-M4 with cross-device transfer; physical access required.

## Mitigations cited
- Masking, shuffling, desynchronisation, acquisition-path power/EM conditioning.
