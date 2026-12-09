# 'Chinese researchers break RSA with a D-Wave quantum computer' (hype case study)

- **Authors / org:** Wang Chao et al. (Shanghai University), Chinese Journal of Computers; analysis by Ars Technica, TechTarget
- **Date:** 2024-10 (coverage); context only
- **Venue:** Ars Technica; TechTarget
- Link: https://arstechnica.com/information-technology/2024/10/the-sad-bizarre-tale-of-hype-fueling-fears-that-modern-cryptography-is-dead/
- Also: https://www.techtarget.com/news/Experts-slam-Chinese-research-on-quantum-encryption-attack/836921/
- **Category:** Bluff / hype

## Core claims
- A May 2024 paper factored a 22-bit integer on a D-Wave annealer (hybrid method up to 50 bits); a separate paper found integral distinguishers for up to 9 rounds of PRESENT, GIFT-64, RECTANGLE.
- Media framed it as breaking RSA / 'military-grade encryption'.

## What is real
Small-scale annealing experiments.

## What is overstated / caveats
Nothing threatens 2048/4096-bit RSA; D-Wave itself said it 'does not represent a new fundamental breakthrough'. Similar framing is now appearing around 'AI + quantum breaks encryption'.

## Realistic threat level
**Low** -- 22-bit / 50-bit toy factoring; RSA-2048 is untouched.

## Mitigations cited
- Ignore the headline; follow the PQC migration timeline (see NIST IR 8547).
