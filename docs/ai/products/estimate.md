# Estimate

> A price without a customer.

An estimate prices an amount on a route. It needs no customer and no KYC, reserves nothing
and creates nothing. Use it to show a price before the user signs up.

```http
POST /v1/estimate
Idempotency-Key: 3c8e5a21-7f4d-4b6a-9e2c-1d5f8a0b7c43
Content-Type: application/json

{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

In the examples, "provider_from_config" stands for the route's `provider` from
`GET /v1/config`: send it exactly as your config gives it.

- `exactMode` `exact_in` fixes `amount` in the route's `from` asset, what the user gives.
  `exact_out` fixes it in the `to` asset, what the user gets. The bank off-ramp takes
  `exact_in` only.
- Amounts are decimal strings, never numbers.
- Send only these four keys. Any other key is ignored today and may be refused later with
  `400 invalid_request` naming it in `details.issues`.

The answer is `200`:

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "provider_from_config",
  "product": "bank_onramp",
  "exactMode": "exact_in",
  "sourceAmount": { "amount": "25.00", "asset": { "code": "EUR" } },
  "expectedDeliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "totalFee": { "amount": "1.03", "asset": { "code": "EUR" } },
  "fxRate": "0.87335524404",
  "indicative": true
}
```

- `sourceAmount` is what the user gives, `expectedDeliveredAmount` what they should get.
- `totalFee` is every fee, the provider's and Rheon's, in the source asset. It is already inside
  `sourceAmount`, not added on top.
- `fxRate` is source units per one destination unit.
- `indicative: true`: the price can change. Only a quote fixes it.

Bank on-ramp, bank off-ramp, native Apple Pay, native Google Pay and card checkout routes have an
estimate. A virtual account route is not priced: an estimate on it answers `400 invalid_request`
with `details.reason` `product_mismatch`. Nothing is priced, and trying again gives the same
answer.

## Native Apple Pay

On a native Apple Pay route (`product` `apple_pay_onramp`), the estimate is the provider's price
with no user. Send the same four keys: there is no customer, no KYC, no wallet, no IP address and
no country. Native Apple Pay takes `exact_in` only: `exact_out` answers `400 invalid_request`.

- The numbers follow the quote's rules: `sourceAmount` is the amount, the provider's fee is
  inside it, and Rheon adds no fee of its own on native Apple Pay.
- The estimate does not tell whether a given user gets native Apple Pay, or what that user must
  do first. The quote decides: a user shown an estimate can still be refused with `400 no_route`
  and `details.reason` `not_available_for_user` (for example for the user's country, or a
  country in the route's `blockedCountries`), or get `422 identity_required`. See
  [Pay with Apple Pay through Rheon](https://docs.rheon.io/integration/ai/products/apple-pay.md).
- A user's quote can differ from the estimate, because the provider prices that user.
- A location the provider refuses answers `400 no_route` with `details.reason`
  `not_available_for_user`, and the provider's own amount limits answer `400 invalid_request`.
  When the provider gives no usable answer, the answer is `502 upstream_error`: send the same
  request with the same key after `retry.afterMs`.
- When the provider refuses the estimate as invalid although it carries no user data, Rheon's own
  setup of the route is wrong: the answer is `502 upstream_error` with `partnerCode`
  `provider_unavailable` and `retry.safe` true. There is nothing to fix in your request; show no
  estimate and try again later. A quote refused this way still answers `400 invalid_request`.
- In the sandbox, on a route set to Rheon's test price, the estimate is that price (1.00 USD per
  unit of crypto after one test fee of 3%, USD only), and it has no `simulated` field.

## Native Google Pay

On a native Google Pay route (`product` `google_pay_onramp`), the estimate works as on
[native Apple Pay](#native-apple-pay): the provider's Google Pay price with no user, the same four
keys, the same answer, `exact_in` only, and the same refusals.

- The estimate does not tell whether a given user gets native Google Pay. The quote decides: a
  user shown an estimate can still be refused with `400 no_route` and `details.reason`
  `not_available_for_user`, for example for the user's country. See
  [Pay with Google Pay through Rheon](https://docs.rheon.io/integration/ai/products/google-pay.md).
- A user's quote can differ from the estimate, because the provider prices that user.
- Native Google Pay has no sandbox test price: in the sandbox, the estimate is the provider's
  sandbox price.

## Card checkout

On a card checkout route (`product` `card_onramp`), the estimate works as on
[native Apple Pay](#native-apple-pay): the provider's card price with no user, the same four keys,
the same answer, `exact_in` only, and the same refusals.

- The estimate does not tell whether a given user can pay by card, or what that user must do
  first. The quote decides: it prices the user's wallet, IP address and country, and a user shown
  an estimate can still be refused with `400 no_route` and `details.reason`
  `not_available_for_user`, for example for a country in the route's `blockedCountries`. See
  [Card checkout](https://docs.rheon.io/integration/ai/products/card-checkout.md).
- A user's quote can differ from the estimate, because the provider prices that user. The
  provider's page can show other numbers again at payment time.
- Rheon adds no fee of its own on card checkout.
