# EVM Incident Regression Lab

[![CI](https://github.com/ZN9812/evm-incident-regression-lab/actions/workflows/ci.yml/badge.svg)](https://github.com/ZN9812/evm-incident-regression-lab/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/ZN9812/evm-incident-regression-lab)](https://github.com/ZN9812/evm-incident-regression-lab/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

EVM Incident Regression Lab turns publicly documented smart-contract incidents into safe local reproductions, historical read-only fork tests, patched reference implementations, and reusable security invariants.

The project is built for smart-contract auditors, protocol maintainers, security students, and incident responders who want executable evidence instead of incident summaries alone.

## Why this exists

Incident reports often explain what happened without leaving maintainers a regression test they can run. This repository closes that gap by translating public evidence into four artifacts:

1. a minimal local model of the vulnerability class;
2. an optional historical fork test pinned to a past block;
3. a patched reference implementation;
4. defensive invariants that can be reused during reviews.

## Research portfolio

This repository now documents a broader body of academic Web3 security work:

- **16 historical-fork Foundry PoC artifacts** covering public incidents on Ethereum, BNB Chain, Arbitrum, and Polygon;
- **1 CI-normalized regression case** with a local model, exact historical guard, patched reference, and defensive tests;
- **1 long-form Korean DxSale report** showing fact/inference separation, trace analysis, selector decoding, root-cause reasoning, and remediation;
- **1 reusable defensive analysis prompt** used to standardize PoC and report production under explicit safety constraints.

See the [research portfolio](docs/research-portfolio.md) and [academic PoC catalog](research/academic-pocs/README.md). Archived PoCs preserve research history but are not presented as CI-normalized or production-ready cases.

## CI-normalized case

### TrustedVolumes RFQ authorization boundary

The first case models the authorization-boundary failure publicly reported for the TrustedVolumes custom RFQ proxy on 2026-05-07.

- [Case study](docs/cases/trustedvolumes-rfq.md)
- [Research methodology](docs/methodology.md)
- [Vulnerable reconstruction](src/cases/trustedvolumes/ReconstructedTrustedVolumesRfq.sol)
- [Patched reference](src/cases/trustedvolumes/PatchedTrustedVolumesRfq.sol)
- [Local regression tests](test/cases/trustedvolumes/TrustedVolumesLocalModel.t.sol)
- [Historical fork tests](test/cases/trustedvolumes/TrustedVolumesHistoricalFork.t.sol)

## Quick start

Prerequisites: [Foundry](https://book.getfoundry.sh/getting-started/installation) and Solidity `0.8.26`.

```sh
git clone https://github.com/ZN9812/evm-incident-regression-lab.git
cd evm-incident-regression-lab
forge test -vv
```

The default test command runs only local models. Historical tests return immediately unless the chain ID and block number match the documented historical fork.

To run the historical reproduction, use an Ethereum archive RPC capable of serving block `25039669`:

```sh
ETH_RPC_URL="https://your-archive-rpc.example" \
forge test \
  --match-path test/cases/trustedvolumes/TrustedVolumesHistoricalFork.t.sol \
  --fork-url "$ETH_RPC_URL" \
  --fork-block-number 25039669 \
  -vv
```

## Safety boundary

This is a defensive research repository.

- Do not broadcast transactions or target live contracts.
- Historical tests use a local, read-only fork pinned to a past block.
- Demo keys and addresses do not grant access to real funds.
- The repository contains no deployment or broadcast scripts.
- Report newly discovered live vulnerabilities through the affected project's security process, not through a public issue here.

## Contributing

New cases should be based on public evidence and must include a local model, defensive invariant, remediation, sources, and a clearly documented safety boundary. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Maintainer automation

The [defensive incident-analysis prompt](prompts/defensive-incident-analysis.md) guides evidence collection, historical fork construction, test verification, and Korean report generation. It is a research harness rather than an autonomous source of truth: every address, selector, amount, claim, and test result must be reviewed before publication.

## Roadmap

See [ROADMAP.md](ROADMAP.md) for planned case families and maintainer work.

## Disclaimer

This repository is independent defensive research and is not affiliated with the affected protocols. It is provided for education, testing, and prevention, without warranty.

## License

MIT License. See [LICENSE](LICENSE).
