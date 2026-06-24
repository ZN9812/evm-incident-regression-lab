# Contributing

Contributions should make public EVM incident knowledge safer, more reproducible, and easier to reuse during audits.

## Good contributions

- add a local model for a publicly documented vulnerability class;
- convert a published remediation into an executable regression test;
- improve the accuracy, readability, or source trail of an existing case;
- add a reusable invariant or review checklist;
- propose a case through the case-request issue template.

## Required case artifacts

Every new case must include:

1. links to public primary or reputable secondary evidence;
2. a minimal local model that does not depend on live funds;
3. at least one failing security assumption expressed as a test;
4. a patched implementation or concrete remediation pattern;
5. a regression test showing the remediation holds;
6. a safety section explaining the execution boundary.

Historical fork tests are optional. When included, they must be pinned to a past block, return early on the wrong chain or block, and avoid deployment or broadcast scripts.

## Pull request checklist

- Run `forge fmt --check`.
- Run `forge test -vv` without an RPC URL.
- Confirm no secrets, private RPC URLs, private keys, or non-public evidence are included.
- Keep claims separated into confirmed facts and researcher inference.
- Use the MIT SPDX identifier for source files.

Do not open a public issue or pull request for a vulnerability that may still place live user funds at risk. Follow the affected project's responsible-disclosure process first.
