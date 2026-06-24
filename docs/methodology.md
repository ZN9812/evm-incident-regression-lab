# Incident-to-regression methodology

The objective is not to make an exploit operational. It is to identify the smallest broken security assumption that explains a publicly documented incident, then preserve that lesson as a regression test.

## Evidence ladder

1. Collect public incident claims from multiple sources.
2. Identify the relevant contracts, implementations, transactions, assets, and block.
3. Separate confirmed facts from analyst inference.
4. Reconstruct the minimum state preconditions in a local model.
5. Map every authenticated principal to every asset-flow principal.
6. Express the broken assumption as a defensive invariant.
7. Add a patched implementation or remediation pattern.
8. Verify the patch with a regression test.
9. Use a historical fork only when it materially confirms deployed behavior.
10. Document remaining uncertainty.

## Principal graph review

For authorization-heavy systems, label these roles explicitly:

- caller;
- signer;
- maker;
- receiver;
- payer or inventory;
- operator or registry owner;
- token source and token destination.

A signature check is not sufficient when the authenticated principal and the debited principal can differ without a separate authorization edge.

## Safety rules

- Prefer local mocks over live state.
- Pin historical forks to an exact past block.
- Never include broadcast scripts.
- Never include private keys or non-public evidence.
- Stop and use responsible disclosure if the issue may still endanger live funds.
