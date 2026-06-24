# Academic historical-fork PoC archive

This directory preserves 16 Foundry PoC tests produced during Web3 security study and academic-group activities. Each file studies an incident that was already public at the time of analysis.

## Status and scope

- These files are research artifacts, not deployment or broadcast scripts.
- They use Foundry fork state, impersonation cheatcodes, and public incident identifiers.
- They contain no real private keys or transaction-broadcast path.
- They are intentionally outside the root `test/` directory and are not compiled by default CI.
- Some artifacts require `forge-std`, chain aliases, an archive RPC, or a compatible Foundry version from the original research environment.
- A file's inclusion means the incident was investigated and replayed as an academic PoC; it does not mean the case has completed the repository's normalized regression-case standard.

The current CI-normalized case is [TrustedVolumes RFQ](../../docs/cases/trustedvolumes-rfq.md). The detailed Korean report is [DxSale v1 LP locker drain](../../docs/reports/dxsale-v1-lp-locker-drain-ko.md).

## Case catalog

Loss figures below are preserved from public-report estimates recorded in the source comments. They are contextual references, not independently audited accounting claims.

| Artifact | Chain | Public report estimate recorded in PoC | Historical fork anchor |
| --- | --- | ---: | --- |
| [AROS.t.sol](AROS.t.sol) | BNB Chain | ~$295K | attack transaction |
| [AdsharesBridge.t.sol](AdsharesBridge.t.sol) | Ethereum | ~$628K | block `25102962` |
| [DxSale.t.sol](DxSale.t.sol) | BNB Chain | ~$7.3M | block `101015196` |
| [Ekubo.t.sol](Ekubo.t.sol) | Ethereum | ~$1.4M | attack transaction |
| [FractalProtocol.t.sol](FractalProtocol.t.sol) | Arbitrum | ~$13.7K | block `465420020` |
| [INKFinance.t.sol](INKFinance.t.sol) | Polygon | ~$140K | attack transaction |
| [MAPProtocol.t.sol](MAPProtocol.t.sol) | Ethereum | ~$180K realized | block `25137571` |
| [MureDistribution.t.sol](MureDistribution.t.sol) | Ethereum | 4.85M QUEST / ~5.45 ETH | block `25141106` |
| [Renegade.t.sol](Renegade.t.sol) | Arbitrum | ~$209K | attack transaction |
| [SEAToken.t.sol](SEAToken.t.sol) | Arbitrum | ~$13.9K tx / ~$110K series | block `463840993` |
| [SQTokenStaking.t.sol](SQTokenStaking.t.sol) | BNB Chain | ~$346.1K | block `97836947` |
| [SharwaFinance.t.sol](SharwaFinance.t.sol) | Arbitrum | ~$32.8K | attack transaction |
| [SquidRouterModule.t.sol](SquidRouterModule.t.sol) | Ethereum | ~$3.07M multi-chain report | block `25170510` |
| [TrustedVolumes.t.sol](TrustedVolumes.t.sol) | Ethereum | ~$6.7M | attack transaction |
| [VerusBridge.t.sol](VerusBridge.t.sol) | Ethereum | ~$11.58M | block `25118334` |
| [WUSDGlove.t.sol](WUSDGlove.t.sol) | Ethereum | ~$200K | block `25170425` |

## Normalization path

An archived case becomes a CI-normalized regression case only after it has:

1. a minimal local model that runs without an RPC;
2. an exact historical chain/block guard;
3. a patched reference or concrete remediation;
4. defensive invariants and regression assertions;
5. public source citations and uncertainty labels;
6. a documented safety boundary.

Do not use these artifacts against live contracts. If new evidence suggests an issue may still affect live funds, stop public work and follow the affected project's responsible-disclosure process.
