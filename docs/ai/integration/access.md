# Get access

> Your sandbox API key, and how to send it.

> **Note:** **Get a sandbox key:** fill the form at [dashboard.rheon.io/sandbox](https://dashboard.rheon.io/sandbox). A person at Rheon checks each request, usually within one working day. Then you get an email invite to the Rheon dashboard, where you make your keys.

A sandbox key starts with `rk_sbx_`. Call the API from your backend only, and keep the key out of browsers and apps.
Send it as a Bearer token on every request:

```http
GET /v1/config HTTP/1.1
Host: api.sandbox.rheon.io
Authorization: Bearer rk_sbx_...
```

The host decides the environment, not the key: the sandbox is `https://api.sandbox.rheon.io`.
A key works only on the host of its own environment; on another host it answers
`401 unauthorized`, the same as an unknown key. Every id you get belongs to your partner in that
environment; an id your key cannot see answers `404 not_found`.

Start with `GET /v1/config`: it creates nothing and shows what your key can do right now. See
[What your key can do](https://docs.rheon.io/integration/ai/integration/config.md).

## What a new sandbox includes

A new sandbox starts with three test routes switched on, each with small test limits:

- Bank on-ramp: EUR to USDC on Base Sepolia.
- Bank off-ramp: USDC on Base Sepolia to EUR.
- Virtual account (a reusable IBAN): EUR to USDC on Base Sepolia.

Your key can also create customers and get prices. Every other product and route starts off:
card checkout, Apple Pay, Google Pay, card cash-out, cross-chain transfers, card issuing and
wallets each need their own setup per company. To add one, contact Rheon.
`GET /v1/config` shows exactly which routes your key can use and each route's limits.
