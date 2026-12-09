# An Empirical Security Evaluation of LLM-Generated Cryptographic Rust Code

- **Authors / org:** Mohamed Elsayed, Kenneth Fulton, Jeong Yang (Texas A&M University-San Antonio)
- **Date:** 2026 (arXiv April 2026; SSE workshop June 2026, Glasgow)
- **Venue:** arXiv:2604.27001
- Link: https://arxiv.org/abs/2604.27001
- **Category:** AI-introduced crypto weaknesses

## Core claims
- 240 Rust samples (AES-256-GCM, ChaCha20-Poly1305) from Gemini 2.5 Pro, GPT-4o, DeepSeek Coder under four prompt strategies.
- Only 23.3% compiled; a crypto-specific analyser found vulnerabilities in 57% of compiled samples; CodeQL caught almost nothing.
- Systematic failures include nonce reuse and API hallucinations; chain-of-thought prompting performed 5x worse than zero-shot on compilation.

## What is real
Strong evidence that AI-generated crypto code is a real attack surface.

## What is overstated / caveats
Small sample; older models (GPT-4o era).

## Realistic threat level
**High** -- Developers increasingly ship AI-written crypto code; misuse (nonce reuse) silently breaks AES-GCM/ChaCha20-Poly1305.

## Mitigations cited
- Never accept AI-written crypto without crypto-specific static analysis and expert review; use misuse-resistant high-level APIs.
