# Repository guidance

This repository contains defensive smart-contract security research.

## Required boundaries

- Keep reproductions local or pinned to an exact historical fork.
- Do not add deployment, broadcast, live-targeting, or fund-movement scripts.
- Do not add secrets, private RPC endpoints, private keys, or non-public incident evidence.
- Preserve the wrong-chain and wrong-block guards on every historical fork test.
- Route potentially live vulnerabilities through responsible disclosure before public work.
- Keep imported academic PoCs under `research/academic-pocs/` until they satisfy the normalized-case requirements.
- Treat prompts as research harnesses; verify every generated address, selector, amount, source, claim, and test result before publication.

## Verification

Before completing a change, run:

```sh
forge fmt --check
forge build
forge test -vv
```

New incident cases must include sources, a local model, a defensive invariant, a remediation pattern, a regression test, and a documented safety boundary.
