# Quote

> A firm price for a customer, or the one next step before it.

A quote is the [estimate](https://docs.rheon.io/integration/ai/products/estimate.md) body plus the customer: its `customerId`, or
your own `externalId` that you created it with. Send one of the two, never both: both answer
`400 invalid_request`.

Bank on-ramp, virtual account and bank off-ramp routes do not need the user's email: leave
`email` out, they ignore it. Only a route whose provider needs the
user's email on every request takes it, and there a quote without it answers
`400 invalid_request` with `email` in `details.missingFields`, before anything is read. On such
a route, send it as `email` on every quote: Rheon uses it for that request only and keeps it
nowhere. The one exception is native Apple Pay for a customer whose share token Rheon kept for
this same email: there Rheon keeps the email with the quote until a few minutes after the quote
expires, only to check that the transaction has the same email, see
[Pay with Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md#pay-with-apple-pay).

A card checkout quote is the provider's estimate, not a fixed price: it answers `indicative`
`true`, and the provider's card page prices the payment at payment time, see
[Pay by card](https://docs.rheon.io/integration/ai/products/card-checkout.md).

```http
POST /v1/quote
Idempotency-Key: 8a4f2d6b-0c1e-4b3a-a7d9-5e6f7a8b9c01
Content-Type: application/json

{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

In the examples, "provider_from_config" stands for the route's `provider` from
`GET /v1/config`, and "target_from_config" for a `target` from its `identityTargets`: send them
exactly as your config gives them.

Or, with your own id:

```json
{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "externalId": "partner-user-42",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

The answer is `201` with the same fields as the estimate, plus `quoteId`, `customerId`,
`expiresAt` and `checks`, and without `indicative`. The quote fixes the route, the fee and the
rate. Amounts come with the decimals of their asset, for example USDC with 6 and EUR with 2 (see
[Routes](https://docs.rheon.io/integration/ai/products/routes.md)).

- `checks.kyc` is `not_required` when the provider verified the customer, and `unknown` when only
  the provider can tell. `checks.kyc` `not_required` on a native Apple Pay route with KYC before
  the payment means the provider needs no KYC step for this payment, or its status read in this
  quote said the user's verification is complete. A quote never guarantees that the provider will
  not ask the user for more.

- A quote is valid for a short time, until `expiresAt`. On the routes these docs describe that
  is about 110 seconds after the quote is created: the provider holds its price for 2 minutes, and
  Rheon ends the quote 10 seconds earlier so that the transaction still reaches the provider in time.
  Always go by `expiresAt`. Create the transaction right after the user confirms. An expired
  quote answers `400 quote_expired`: take a new quote.
- A quote makes one transaction. A quote already used also answers `400 quote_expired`.
- Send only the keys of the quote body. Any other key is ignored today and may be refused later
  with `400 invalid_request` naming it in `details.issues`.

## When the customer is not ready

A customer that is not ready for the route answers `422 identity_required`. Nothing is priced
or stored, and no provider is called. `details` gives one next step. For an `externalId` that
is not a customer yet:

```json
{
  "error": {
    "code": "identity_required",
    "message": "The customer is not ready for this route",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6c",
    "details": {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
      "provider": "provider_from_config",
      "customerId": null,
      "status": "action_required",
      "checks": { "kyc": "required" },
      "missing": [
        "externalId",
        "contact.firstName",
        "contact.lastName",
        "contact.email",
        "contact.country",
        "contact.employmentStatus",
        "identity.provider",
        "identity.shareToken",
        "identity.target"
      ],
      "nextAction": { "type": "create_customer", "endpoint": "POST /v1/customers" },
      "identity": []
    }
  }
}
```

- `status` is `action_required` (you have something to send), `pending` (wait), `unknown` or
  `unavailable`. With `unavailable` and `nextAction` null there is no step for you through the
  API: offer the user another route, or contact Rheon with the `customerId`.
- `nextAction` is the one step to take, and null when there is nothing to do through the API:

| `nextAction.type` | What you do |
| --- | --- |
| `create_customer` | [Create the customer](https://docs.rheon.io/integration/ai/integration/create-customer.md), then quote again. |
| `provide_share_token` | [Send a new share token](https://docs.rheon.io/integration/ai/integration/share-token.md) for the `target` named in `nextAction`. |
| `provide_data` | Answer the [data requests](https://docs.rheon.io/integration/ai/integration/data-requests.md) in `dataRequestIds`. |
| `wait_for_review` | Wait for the provider's decision: [follow the identity](https://docs.rheon.io/integration/ai/integration/identity-status.md), then quote again. |
| `contact_support` | Stop and contact Rheon with the `customerId`. |

- `missing` lists the fields that step's request cannot go without, as paths in that request's
  body: every required field of a new customer, or `provider`, `shareToken` and `target` for a
  new share token, plus the required contact fields when the customer has no account at the
  provider yet. The contact fields are the ones the target lists in `requiredContactFields` in
  your config: only some providers use `contact.employmentStatus`, so it is in `missing` only
  for a target that lists it, as in the example above. It is empty when there is nothing to
  send.
- `checks.kyc` says whether the provider still has to verify the customer for this route.
- `error.partnerCode` is there mostly on a native Apple Pay route with KYC before the payment,
  with `contact_support`: it says why the user cannot pay there, such as
  `provider_kyc_failed`, `provider_questionnaire_repeated` or
  `provider_questionnaire_not_supported`. A `contact_support` can also come without it; handle
  it the same way. `provide_data` and `wait_for_review` never carry a `partnerCode`.
  `provide_share_token` carries `share_token_documents_outdated` on native Apple Pay and card
  checkout when the provider refused the user's share token because a document behind it is no
  longer current: verify the user again on your side and send a fresh token. See
  [Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment).
- `customerId` is null when there is no customer yet. `identity` is the customer's identity, as
  in `GET /v1/customers/{id}`.
- A `customerId` that is unknown or not yours answers `404 not_found`, without `details`.

## Check a customer before you quote

`GET /v1/routes/{id}/readiness` gives the same answer as a quote on that route, without
pricing anything. It never creates anything. Send `provider`, and the customer as
`customerId` in the query, or as your own `externalId` in the `Customer-External-Id` header (or
neither, for a user you have not created yet):

```http
GET /v1/routes/rte_01m3282v8k3q0d6f2g7h9j4k5m/readiness?provider=provider_from_config&customerId=cus_01m3282x4v7c0m8h3n9k2q7f5e
```

```http
GET /v1/routes/rte_01m3282v8k3q0d6f2g7h9j4k5m/readiness?provider=provider_from_config
Customer-External-Id: partner-user-42
```

Your own id goes in the header, never in the URL: it may be the user's email, and proxies and
logs keep whole URLs. Send `customerId` or the header, never both: both answer
`400 invalid_request`. A request whose URL also names another `externalId` answers
`400 invalid_request` with `details.reason` `external_id_conflict`: send it in the header only.

On a route whose provider needs the user's email on every request (native Apple Pay and card
checkout), send the
email in the `User-Email` header, never in the URL, so it stays out of the URLs that proxies
and logs keep. Rheon uses it for this read only and keeps it nowhere:

```http
GET /v1/routes/rte_01m3282v8k3q0d6f2g7h9j4k5m/readiness?provider=provider_from_config&customerId=cus_01m3282x4v7c0m8h3n9k2q7f5e
User-Email: user-8842@example.com
```

Without it such a route answers `400 invalid_request` with `details.reason` `email_required`;
a malformed email answers `email_invalid`, and one longer than 64 characters `email_too_long`,
before any provider call. Other routes ignore the header.

The answer is `200` with `status`, `checks`, `missing` and `nextAction` as above. `status` is
`ready` when a quote would be priced:

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "provider_from_config",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "action_required",
  "checks": { "kyc": "required" },
  "missing": ["provider", "shareToken", "target"],
  "nextAction": { "type": "provide_share_token", "target": "target_from_config" }
}
```
