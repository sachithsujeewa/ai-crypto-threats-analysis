# Introducing CodeMender: an AI agent for code security (with Big Sleep context)

- **Authors / org:** Google DeepMind; Google Project Zero (Big Sleep)
- **Date:** 2025-10-06 (CodeMender); Big Sleep results 2024-2025
- **Venue:** Google DeepMind blog
- Link: https://deepmind.google/blog/introducing-codemender-an-ai-agent-for-code-security/
- Also: https://projectzero.google/2024/10/from-naptime-to-big-sleep.html
- **Category:** AI vulnerability discovery & auto-patching

## Core claims
- CodeMender upstreamed 72 security fixes to open-source projects in its first six months.
- Applied -fbounds-safety annotations to libwebp (whose CVE-2023-4863 was used in a zero-click iOS exploit) to eliminate classes of buffer overflows.
- Big Sleep (Project Zero + DeepMind) found an exploitable SQLite bug in late 2024 and CVE-2025-6965 in 2025.

## What is real
Real upstreamed fixes; Google reports Big Sleep pre-empted an in-the-wild exploit.

## What is overstated / caveats
Not crypto-specific; slightly before the Dec 2025 window.

## Realistic threat level
**Medium** -- Mostly defensive; context for how fast AI-found bugs are becoming routine.

## Mitigations cited
- Proactive hardening (bounds-safety annotations, memory-safe rewrites), not only bug-by-bug fixes.
