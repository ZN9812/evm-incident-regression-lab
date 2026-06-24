# TrustedVolumes RFQ authorization boundary

## Scope

This case studies the vulnerability class publicly reported for the TrustedVolumes custom RFQ proxy incident on 2026-05-07. The reconstruction is intentionally minimal and is not claimed to be byte-for-byte deployed source.

## Security hypothesis

An RFQ fill authenticated a signer for one principal while allowing a different caller-controlled principal to be used as the ERC-20 `transferFrom` source.

The dangerous relationship can be summarized as:

```text
signer -> authorized for receiver
inventory -> approved RFQ proxy
order -> chooses receiver and inventory independently
fill -> checks receiver's signer, then debits inventory
```

## Broken assumptions

1. A public signer registry is safe only if the registered principal can spend its own assets.
2. The principal used for authorization must be bound to the principal whose assets are debited.
3. Every order field affecting asset flow must be signed or safely derived from signed data.
4. Replay-protection reads and writes must use the same principal and order identity.

## Defensive invariants

- A signer authorized by `receiver` cannot debit `inventory` unless `inventory` separately authorized that relationship.
- A public registration call cannot create spend authority over third-party balances.
- `transferFrom(from, to, amount)` can use only a `from` bound to the authenticated maker or inventory authorization.
- Every field controlling token, source, destination, amount, expiry, chain, verifying contract, and nonce belongs to the signed domain.
- An accepted order cannot be submitted twice.

## Remediation modeled here

The patched reference keys signer authorization by the debited inventory address. The inventory must register the signer before its allowance can be used. Order status is also keyed by inventory so the state transition follows the same principal boundary.

Production systems should additionally scope approvals, add emergency revocation, validate the full EIP-712 domain, and fuzz distinct role addresses.

## Historical fork boundary

The historical test:

- runs only on Ethereum mainnet chain ID `1` at block `25039669`;
- uses Foundry impersonation and a demo signer only inside local fork state;
- returns immediately on any other chain or block;
- contains no transaction broadcast or deployment path.

## Public sources

- [BlockSec weekly roundup](https://blocksec.com/blog/weekly-web3-security-roundup-2026-05-10)
- [Halborn incident explanation](https://www.halborn.com/blog/post/explained-the-trustedvolumes-hack-may-2026)
- [QuillAudits analysis](https://www.quillaudits.com/blog/hack-analysis/trustedvolumes-rfq-hack)
- [Rekt report](https://rekt.news/trustedvolumes-rekt)
- [Banteg public reconstruction](https://gist.github.com/banteg/3475d43a80fb6e0ab81f2fa549b88c1b)

Public reporting may differ on aggregate loss estimates. This repository focuses on the authorization invariant and makes no independent accounting claim.
