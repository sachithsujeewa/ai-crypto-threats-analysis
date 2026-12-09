# AISLE Discovered 12 out of 12 OpenSSL Vulnerabilities

- **Authors / org:** AISLE (Stanislav Fort et al.)
- **Date:** 2026-01-27 (OpenSSL security release); fall 2025 results earlier
- **Venue:** AISLE blog; LessWrong cross-post
- Link: https://aisle.com/blog/aisle-discovered-12-out-of-12-openssl-vulnerabilities
- Also: https://www.lesswrong.com/posts/7aJwgbMEiKq5egQbd/ai-found-12-of-12-openssl-zero-days-while-curl-cancelled-its
- **Category:** AI bugs in crypto libraries

## Core claims
- AISLE's autonomous analyzer found all 12 CVEs in OpenSSL's 27 Jan 2026 release: 1 High (CVE-2025-15467, stack overflow in CMS AuthEnvelopedData parsing, before any crypto verification), 1 Moderate (CVE-2025-11187, PKCS#12 PBMAC1), 10 Low.
- Fall 2025: 3 of 4 OpenSSL CVEs, including CVE-2025-9231, a timing side channel in SM2 signatures on 64-bit ARM that could in principle allow private-key recovery, and CVE-2025-9230 (RFC 3211 KEK unwrap OOB, present since 2009).
- CVE-2026-28386 was independently found by both AISLE and Anthropic.

## What is real
Real CVEs credited by OpenSSL. Shows AI is now finding crypto-implementation flaws, including side channels, faster than humans.

## What is overstated / caveats
OpenSSL's advisories credit human researchers and never mention AI; one CVE was co-reported by an outside human; 10 of 12 were Low severity. Severity ratings differed between OpenSSL, NVD and CISA (stingrai.io analysis).

## Realistic threat level
**High** -- The most-used crypto library had almost all of its 2025 zero-days found by an AI system, including a timing side channel.

## Mitigations cited
- Keep OpenSSL/BoringSSL etc. patched promptly.
- Constant-time code review for platform-specific arithmetic (the SM2/ARM bug).
- Parse untrusted CMS/PKCS#12 input defensively; memory-safe languages where possible.
