# What your key can do

> GET /v1/config: whether your key may onboard, and which KYC each route needs.

Access is granted in stages, and the API enforces each one. Onboarding is the stage of
creating and reading customers and their data requests. Start with `GET /v1/config`: it
creates nothing and shows what your key can do right now. Shortened to the fields onboarding
uses (the full response is in the API reference):

```json
{
  "environment": "sandbox",
  "access": {
    "onboarding": { "enabled": true, "reason": null }
  },
  "identityTargets": [
    {
      "target": "target_from_config",
      "providerEnvironment": "sandbox",
      "availability": { "enabled": true, "reason": null },
      "requiredContactFields": [
        "contact.firstName",
        "contact.lastName",
        "contact.email",
        "contact.country",
        "contact.employmentStatus"
      ]
    }
  ]
}
```

In these examples, "target_from_config" and "provider_from_config" stand for the provider codes
your own config shows.

- `access.onboarding` shows whether your key may onboard customers.
- `identityTargets` lists the providers you share your users' KYC with, by share token.
  You send one of them as `identity.target` when you
  [create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md).
- `requiredContactFields` lists the `contact` fields a body must include when it opens the
  user's account at that target. `contact.firstName`, `contact.lastName`, `contact.email` and
  `contact.country` are on every target's list. Only some providers use
  `contact.employmentStatus`, so it is listed only for a target that needs it. Other `contact`
  fields are optional for that target.
- Every availability is `enabled` plus a `reason`, which is null when enabled. For onboarding
  the reasons are `not_enabled` (not switched on for your account yet, ask Rheon) and
  `temporarily_unavailable` (paused on Rheon's or the provider's side, try later). A stage or
  target that is not enabled for you is still listed, with its status.

## Which KYC each route needs

Each entry of `routes` has `kyc`: who verifies your users on that route. Read it before you
build a screen for a route: it differs by provider. Shortened to what onboarding uses:

```json
{
  "routes": [
    {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
      "provider": "provider_from_config",
      "kyc": {
        "mode": "partner_kyc",
        "shareToken": {
          "type": "sumsub_share_token",
          "target": "target_from_config"
        }
      }
    }
  ]
}
```

`provider` is who runs the route. Read `kyc` on the selected route; its onboarding option can
differ between routes of the same provider. `kyc.mode` is one of:

- `partner_kyc`: you verify the user in your own identity verification service and share their KYC with a share
  token. `kyc.shareToken.target` is the provider the share token is for, and what you send as
  `identity.target`. See [You verify users and share their KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md).
- `provider_kyc`: the provider verifies the user itself, so `kyc.shareToken` is null, and a
  provider that verifies all your users itself is not listed in `identityTargets`. See
  [The payment provider verifies users](https://docs.rheon.io/integration/ai/integration/provider-kyc.md).
- `not_available`: no way to verify the route's users is set up for your key. Ask Rheon.

When an Apple Pay route also advertises `kyc.onboarding` as `contact_only`, create the
customer with contact details and terms consent, without a share token. Its mode remains
`partner_kyc`; the quote decides whether to ask for a token. Use
[Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding) only while
that marker is present. The target's `requiredContactFields` still describes the existing
token-first body, not this separate contact-only body.

Which path to follow, and what each one needs, is in
[How your users are verified](https://docs.rheon.io/integration/ai/integration/verification.md).

`kyc` is null on a route that acts for no customer: you create no customer for it.

Bridge routes, which move crypto between chains with no customer and no KYC, are listed apart:
`bridgeRoutes` (one token to another) and `bridgeCatalogues` (open routes). See
[Move crypto between chains](https://docs.rheon.io/integration/ai/products/bridge.md).

Your config can also list routes that these docs do not describe, such as a `product` or
`paymentMethod` they do not cover. Skip a route you do not know: use only the
routes these docs describe.

Apart from `requiredContactFields`, the config does not list request fields. What to send to
each endpoint is in these pages and in the [API reference](https://docs.rheon.io/integration/ai/api-reference.md).
