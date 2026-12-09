# Non-Profiled Deep Learning Side-Channel Attacks on ML-KEM (Part 2)

- **Authors / org:** Karim M. Abdellatif, Alain Magazin (Ledger Donjon)
- **Date:** 2026-06-11
- **Venue:** Ledger Donjon blog
- Link: https://donjon.ledger.com/blog/non-profiled-deep-learning-sca-ml-kem/
- **Category:** AI side-channel analysis (PQC)

## Core claims
- A small MLP trained per key hypothesis on ~400 EM traces recovers secret coefficients from the official CRYSTALS ML-KEM reference basemul on STM32F4.
- Part 1 showed classical CPA needs only ~40 traces on pqm4 -- so DL here is about generality (no leakage model), not raw efficiency.
- Uses Ledger's open-source scadl tool.

## What is real
Shows non-profiled DL works on ML-KEM reference code with no prior leakage model.

## What is overstated / caveats
Classical CPA was 10x more efficient on the unprotected target; the DL value is for future protected targets (not yet shown).

## Realistic threat level
**Medium** -- No clone device needed, minutes of EM capture; but requires physical proximity and unprotected code.

## Mitigations cited
- Masking, shuffling, desynchronisation; don't ship unprotected reference implementations on hardware wallets/embedded devices.
