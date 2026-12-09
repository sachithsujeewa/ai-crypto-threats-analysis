# Claude Mythos Preview's cybersecurity capabilities (+ CVD dashboard)

- **Authors / org:** Anthropic Frontier Red Team
- **Date:** 2026-04-07 (dashboard figures as of 2026-12-05)
- **Venue:** Anthropic research blog / red.anthropic.com
- Link: https://www.anthropic.com/research/mythos-preview
- Also: https://red.anthropic.com/2026/cvd/
- **Category:** AI vulnerability discovery & exploitation

## Core claims
- Mythos Preview identified and exploited zero-days in every major OS and web browser when directed; oldest bug found was a 27-year-old (now patched) OpenBSD bug.
- Wrote multi-vulnerability browser chains (JIT heap spray, sandbox escapes) and a FreeBSD NFS unauthenticated root RCE.
- Over 99% of found vulnerabilities were unpatched at publication. Prior model Opus 4.6 had near-0% autonomous exploit success.
- CVD dashboard (as of 5 Dec 2026): 5,279 vulnerabilities reported across 718 open-source projects; 1,424 known patched; 311 CVEs + 599 GHSAs issued; ~94.1% true-positive rate after external triage.

## What is real
A real step change in exploit-development capability, with external human triage. Relevant to crypto because TLS stacks, VPNs, and key-handling code are part of the attack surface.

## What is overstated / caveats
Again implementation/system-level, not algorithmic. Most details are withheld under CVD, so independent verification of the full set is limited.

## Realistic threat level
**High** -- Autonomous zero-day discovery and exploit-writing across every major OS and browser; non-experts can drive it.

## Mitigations cited
- Industry-wide coordinated defensive action; patch faster.
- Run AI-assisted auditing on your own code before attackers do.
- Restricted access to the most capable model.
