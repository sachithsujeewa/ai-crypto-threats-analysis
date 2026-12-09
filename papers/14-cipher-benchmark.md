# CIPHER: Cryptographic Insecurity Profiling via Hybrid Evaluation of Responses

- **Authors / org:** Max Manolov, Tony Gao, Siddharth Shukla, Cheng-Ting Chou, Ryan Lagasse
- **Date:** 2026 (arXiv Feb 2026)
- **Venue:** arXiv:2602.01438
- Link: https://arxiv.org/abs/2602.01438
- **Category:** AI-introduced crypto weaknesses

## Core claims
- Benchmark of crypto vulnerability incidence in LLM-generated Python code with insecure/neutral/secure prompt variants.
- Explicit 'secure' prompting reduces some targeted issues but does not reliably eliminate cryptographic vulnerabilities.
- Frequent issues across models include hardcoded keys, predictable salts, weak key derivation, nonce reuse and timing-unsafe comparisons.

## What is real
Consistent with other studies.

## What is overstated / caveats
Preprint from independent researchers; not yet peer reviewed.

## Realistic threat level
**Medium** -- Common, easily-exploited flaws (static IVs, hardcoded keys) persist even with 'secure' prompts.

## Mitigations cited
- Secure prompting alone is insufficient; enforce linting/static analysis and vetted libraries.
