# Auditing in the age of (good enough) AI

- **Authors / org:** Fredrik Dahlgren (Trail of Bits)
- **Date:** 2026-09-18
- **Venue:** Trail of Bits blog
- Link: https://blog.trailofbits.com/2026/09/18/auditing-in-the-age-of-good-enough-ai/
- **Category:** AI-assisted crypto auditing

## Core claims
- Agents (Claude + Codex) built an LSP server, decompiler, abstract-interpretation static analyser and a Lean model for the Miden zkVM's custom assembly.
- Found a high-severity under-constrained advice value in mod_12289 that would let a malicious prover forge Falcon signatures and drain accounts.
- Flagged 400+ locations needing type validation; produced 95 machine-checked Lean proofs; found two arithmetic bugs unit tests missed.

## What is real
Concrete: AI makes deep tooling and formal verification cheap enough to do routinely.

## What is overstated / caveats
Bug is in a custom VM library, not in Falcon itself.

## Realistic threat level
**Medium** -- Shows AI tooling surfaces subtle crypto bugs (signature forgery) that tests missed -- usable by attackers too.

## Mitigations cited
- AI-built static analysis and formal proofs as part of crypto audits; validate all prover-supplied inputs.
