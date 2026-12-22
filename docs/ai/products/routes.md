# Routes

> The ways your key can move money, from GET /v1/config.

Access is granted in stages, and the API enforces each one: **pricing** (estimates and
quotes) and **payments** on each route (transactions and virtual accounts) come after
onboarding. In `GET /v1/config`, `access.pricing` shows whether your key may ask for estimates
and quotes:

```json
{
  "access": {
    "onboarding": { "enabled": true, "reason": null },
    "pricing": { "enabled": true, "reason": null }
  }
}
```

In the examples, "provider_from_config" stands for the route's `provider` from
`GET /v1/config`: send it exactly as your config gives it.

A route is one way to move money, and you name it in every pricing and payment call. Your
routes are in `GET /v1/config`, under `routes`. Shortened:

```json
{
  "routes": [
    {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
      "product": "bank_onramp",
      "provider": "provider_from_config",
      "providerEnvironment": "sandbox",
      "from": { "code": "EUR" },
      "to": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      },
      "paymentMethod": "sepa_bank_transfer",
      "limits": { "minSourceAmount": "5.00", "maxSourceAmount": "5000.00" },
      "availability": {
        "pricing": { "enabled": true, "reason": null },
        "payments": { "enabled": true, "reason": null }
      }
    },
    {
      "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
      "product": "virtual_account",
      "provider": "provider_from_config",
      "providerEnvironment": "sandbox",
      "from": { "code": "EUR" },
      "to": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      },
      "paymentMethod": "sepa_bank_transfer",
      "availability": {
        "pricing": { "enabled": false, "reason": "not_supported" },
        "payments": { "enabled": true, "reason": null }
      }
    },
    {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n",
      "product": "bank_offramp",
      "provider": "provider_from_config",
      "providerEnvironment": "sandbox",
      "from": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      },
      "to": { "code": "EUR" },
      "paymentMethod": "sepa_payout",
      "limits": { "minSourceAmount": "5.000000", "maxSourceAmount": "5000.000000" },
      "availability": {
        "pricing": { "enabled": true, "reason": null },
        "payments": { "enabled": true, "reason": null }
      }
    }
  ]
}
```

- `product` is what the route does: `bank_onramp`, `virtual_account` or `bank_offramp` in
  these docs. Your config can list other products and payment methods too: skip a route you do
  not know.
- `from` is what the user gives, `to` what they get. A token carries its `chain` and
  `contract`. In the sandbox, USDC on `base-sepolia` is the provider's test token
  `0xd25F95273291F9108A500844050A43bc5f42d74F`, the only USDC the sandbox recognises: other
  USDC on Base Sepolia, such as Circle's from a public faucet, is not credited. To get test
  USDC for an off-ramp, see [Bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md).
- `paymentMethod` is `sepa_bank_transfer` (the user pays by SEPA transfer) or `sepa_payout`
  (the provider pays out by SEPA transfer to the user's bank account).
- `limits` are in the `from` asset. A bound the route does not have is left out, and a route
  without bounds answers `"limits": {}`. An amount outside them answers
  `403 execution_capped`.
- Amounts are decimal strings with the decimals of their asset: for example, USDC amounts come
  with 6 (`"5.000000"`) and EUR amounts with 2 (`"5.00"`). An amount you send as `"25.00"`
  USDC comes back as `"25.000000"`. Compare amounts as numbers, not as strings.
- `availability.pricing` and `availability.payments` show what your key may do on the route
  right now. Read the config again before you show a route to your users.
- Every availability is `enabled` plus a `reason`, which is null when enabled. The reasons
  are `not_enabled` (not switched on for your account yet, ask Rheon),
  `temporarily_unavailable` (paused on Rheon's or the provider's side, try later) and
  `not_supported` (the route does not offer that stage, such as pricing on a virtual account
  route).

- `kyc` says who verifies your users on the route, in `kyc.mode`: `partner_kyc`,
  `provider_kyc` or `not_available`. See
  [How your users are verified](https://docs.rheon.io/integration/ai/integration/verification.md). It is left out of the
  example above. What to send to each endpoint is on the page of each request.
- `blockedCountries` lists the countries whose users the route refuses, as ISO 3166-1 alpha-2
  codes in upper case. It is empty (`[]`) when there are none, and left out of the example
  above. Rheon sets it for your route on your request; for now Rheon can set it on sandbox
  routes only. A quote for a user in one of them
  answers `400 no_route`, see [Pricing errors](https://docs.rheon.io/integration/ai/concepts/pricing-errors.md). An estimate has no
  user and is not affected.

Use `routeId` and `provider` exactly as the config gives them.
