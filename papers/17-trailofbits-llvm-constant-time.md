# Introducing constant-time support for LLVM to protect cryptographic code

- **Authors / org:** Julius Alexandre (Trail of Bits), with ETH Zurich System Security Group
- **Date:** 2025-12-02
- **Venue:** Trail of Bits blog
- Link: https://blog.trailofbits.com/2025/12/02/introducing-constant-time-support-for-llvm-to-protect-cryptographic-code/
- **Category:** Mitigation

## Core claims
- Adds __builtin_ct_select intrinsics so Clang/LLVM optimisations cannot silently turn constant-time code into branching code.
- Cites ETH 'Breaking Bad' study: compilers break constant-time guarantees across 19 libraries / 5 compilers.
- Lowers to cmov (x86-64), CSEL (AArch64), masked arithmetic elsewhere; initial results show minimal overhead.

## What is real
Upstream RFC under review at publication.

## What is overstated / caveats
Not yet in a released LLVM at time of the post.

## Realistic threat level
**n/a (defence)** -- Addresses timing side channels that AI tools are increasingly good at finding.

## Mitigations cited
- Use compiler-enforced constant-time primitives; verify with dudect/ct-verif (Trail of Bits also ships Claude Code skills for constant-time analysis and testing).
