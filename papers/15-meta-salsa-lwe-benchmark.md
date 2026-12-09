# Benchmarking Attacks on Learning with Errors

- **Authors / org:** Emily Wenger, Eshika Saxena, Mohamed Malhou, Ellie Thieu, Kristin Lauter (Meta AI et al.)
- **Date:** arXiv 2024-08-01; IEEE S&P 2025
- **Venue:** IEEE S&P 2025; arXiv:2408.00882
- Link: https://arxiv.org/abs/2408.00882
- Also: https://ai.meta.com/research/publications/benchmarking-attacks-on-learning-with-errors/
- **Category:** ML-assisted lattice cryptanalysis

## Core claims
- Benchmarks the transformer-based SALSA attack against lattice-reduction attacks on Kyber-like Module-LWE parameters.
- For Kyber parameters (n=256, k=2, q=3329) SALSA recovered binomial secrets with Hamming weight up to ~9 in roughly 36 hours.

## What is real
ML is a legitimate cryptanalysis research tool for LWE.

## What is overstated / caveats
Low-Hamming-weight (sparse) secrets are far easier than real ML-KEM secrets; older than the Dec 2025 window (context only).

## Realistic threat level
**Low** -- Only recovers unrealistically sparse secrets; standard Kyber/ML-KEM secrets are not affected.

## Mitigations cited
- Avoid sparse/low-weight secret distributions; use standard ML-KEM parameters.
