# Introducing Aardvark: OpenAI's agentic security researcher (now Codex Security)

- **Authors / org:** OpenAI
- **Date:** 2025-10-30 (renamed Codex Security, research preview, March 2026)
- **Venue:** OpenAI blog
- Link: https://openai.com/index/introducing-aardvark/
- **Category:** AI vulnerability discovery (defensive tool)

## Core claims
- GPT-5-powered agent that analyses repositories, validates vulnerabilities in a sandbox, and proposes patches.
- Identified 92% of known and synthetically-introduced vulnerabilities on 'golden' benchmark repos.
- Responsibly disclosed numerous open-source vulnerabilities, ten with CVEs.

## What is real
Vendor-reported results; real CVEs.

## What is overstated / caveats
Benchmark recall is on OpenAI's own test repos; not crypto-specific; just before the Dec 2025 window (included for context).

## Realistic threat level
**Medium** -- Defensive tool, but demonstrates the same dual-use capability.

## Mitigations cited
- Continuous AI-assisted code scanning with human review of patches.
