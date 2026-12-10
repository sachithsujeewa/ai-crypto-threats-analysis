# Evaluating and mitigating the growing risk of LLM-discovered 0-days

- **Authors / org:** Nicholas Carlini, Keane Lucas, Evyatar Ben Asher, Newton Cheng, Hasnain Lakhani, David Forsythe, Kyla Guru (Anthropic Frontier Red Team)
- **Date:** 2026-02-05
- **Venue:** Anthropic research blog
- Link: https://www.anthropic.com/research/zero-days
- **Category:** AI vulnerability discovery

## Core claims
- Claude Opus 4.6, with no special scaffolding, found and Anthropic validated 500+ high-severity vulnerabilities in open-source projects.
- Examples include a GhostScript bug found by reading git history for incomplete fixes, a buffer overflow in OpenSC (smart-card utility), and an LZW-related overflow in CGIF.
- The model reasons about code like a human researcher, reaching code paths fuzzers rarely hit.

## What is real
Real and validated by humans; bugs were patched. These are memory-safety / implementation bugs, not breaks of cryptographic algorithms.

## What is overstated / caveats
Nothing here shows AI breaking an encryption algorithm. Bugs were focused on memory corruption because it is easy to validate.

## Realistic threat level
**High** -- Implementation bugs in heavily-fuzzed C code (incl. smart-card/crypto tooling like OpenSC) are now found by off-the-shelf models.

## Mitigations cited
- Defenders should use AI to find and fix bugs first; human validation before reporting.
- Anthropic added cyber-specific activation probes and real-time intervention against misuse.
- Disclosure norms (90-day windows) may need to evolve to handle AI-scale bug volumes.
