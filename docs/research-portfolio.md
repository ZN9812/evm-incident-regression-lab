# Research portfolio and workflow

This repository combines executable regression engineering with an archive of Web3 incident research produced during academic security activities.

## Portfolio snapshot

- 16 historical-fork Foundry PoC artifacts
- 4 represented execution environments: Ethereum, BNB Chain, Arbitrum, and Polygon
- 1 CI-normalized case with a local model, historical guard, patch, and regression tests
- 1 long-form Korean DxSale case-study report
- 1 reusable defensive incident-analysis prompt

The counts describe artifacts in this repository. They are not claims about unique vulnerabilities discovered, losses independently verified, or production audits completed.

## Analysis pattern

The DxSale report demonstrates the working method used across the portfolio:

1. identify the chain, transaction, block, principals, contracts, and assets;
2. separate on-chain facts from report claims and researcher inference;
3. reduce the transaction trace to the minimum relevant call flow;
4. decode selectors and calldata when verified source is incomplete;
5. state the root cause as a precise broken state or authorization invariant;
6. replay only historical behavior in a local Foundry fork;
7. assert balance and state deltas;
8. extract remediations, monitoring ideas, and reusable regression checks.

## Representative example: DxSale

The [DxSale report](reports/dxsale-v1-lp-locker-drain-ko.md) distinguishes the operational enabler from the exploit primitive:

- ownership control and fee changes enabled attack preparation;
- `unlockToken(uint256)` failed to enforce maturity;
- the lock amount was not consumed after withdrawal;
- shared contract balance was treated as if it were position-specific liquidity;
- EIP-7702 delegated execution amplified repeated calls but was not the underlying bug.

That separation is important because a useful regression test must target the broken accounting invariant, not merely replay the attacker's transaction shape.

## Maintainer automation

The reusable [defensive incident-analysis prompt](../prompts/defensive-incident-analysis.md) standardizes evidence collection, uncertainty labels, Foundry fork constraints, PoC verification, and Korean report structure.

Automation is used as a research harness, not as an authority. Addresses, selectors, loss estimates, root-cause claims, and test results require human verification before publication. The prompt explicitly forbids private keys, broadcasts, live targeting, invented evidence, and public treatment of a potentially undisclosed vulnerability.

## Two publication tiers

| Tier | Meaning | CI status |
| --- | --- | --- |
| Academic PoC archive | Historical replay artifact from study activities; dependencies and original environment may vary | Not compiled by default |
| Normalized regression case | Local model, historical guard, patch, defensive invariants, documentation, and repeatable tests | Required to pass root CI |

This distinction preserves the research history without presenting every archived artifact as production-ready security tooling.
