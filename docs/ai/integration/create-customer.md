# Create a customer and share their KYC

> Create the customer with a share token and the user's contact data, or first with your user id alone.

This path is for routes whose `kyc.mode` is `partner_kyc` in [your config](https://docs.rheon.io/integration/ai/integration/config.md):
you verify the user in your own identity verification service, and the route's provider verifies the user from the KYC
you share. For a `provider_kyc` route, see
[The payment provider verifies users](https://docs.rheon.io/integration/ai/integration/provider-kyc.md), and for how to tell the two
apart, [How your users are verified](https://docs.rheon.io/integration/ai/integration/verification.md).

Every user becomes a customer with `POST /v1/customers`. You send `externalId`, `contact` and
`identity` with a share token: [Share your KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md#share-your-kyc).
You can also create the customer with `externalId` alone and share their KYC later:
[A customer without identity](https://docs.rheon.io/integration/ai/integration/create-customer.md#a-customer-without-identity).
When the selected route advertises `kyc.onboarding` as `contact_only`, use
[Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding) instead.

Every customer has two ids. Store both with your user:

| Id | What it is | Where you use it |
| --- | --- | --- |
| `customerId` | Rheon's id for the customer, such as `cus_01m3282x4v7c0m8h3n9k2q7f5e`. Rheon makes it and returns it when the customer is created. | In the path of every customer call, such as `GET /v1/customers/{id}`, and in the body of a new virtual account. |
| `externalId` | Your own stable id for the user, the one in your own system, up to 200 characters. You choose it when you create the customer, once per user. | To create the customer. Creating it again answers `409 customer_exists` with the `customerId`. |

A quote names the customer by `customerId` or by your `externalId`, never both.

In the examples, "target_from_config" stands for a `target` from `identityTargets` in
`GET /v1/config`: send the one your config lists.

## Share your KYC

The route's provider verifies the user from the KYC you already did in your own identity verification service.

Before the call:

- Set up KYC sharing with the provider in the route's `kyc.shareToken.target` once, in your
  own identity verification service. Rheon introduces you to the provider; the sharing link is between your
  account there and the provider's, and Rheon does not give you a recipient id.
- Generate a share token for the user in your identity verification service, with the user's consent, for that
  provider. A token works once: generate a new one for every share.
- Check which `contact` fields the target needs: each entry of `identityTargets` in
  [your config](https://docs.rheon.io/integration/ai/integration/config.md) lists them in `requiredContactFields`. Only some providers
  use the user's employment status: they record it on the user's account, and Rheon only passes
  it on. When the target lists `contact.employmentStatus`, ask your user about it and send
  their own answer as `contact.employmentStatus`: `employed`, `self_employed`, `unemployed`,
  `retired` or `student`. Sending it for another target is fine too: it is checked against
  these values whenever you send it. A new share token for a customer that already has an
  account at the provider goes without `contact`, see
  [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md).

```http
POST /v1/customers
Idempotency-Key: 5b1f6c1e-2c9a-4a57-9f55-0d8e3c1a7b42
Content-Type: application/json

{
  "externalId": "partner-user-42",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com",
    "phone": "+447700900123",
    "country": "GB",
    "nationality": "GB",
    "employmentStatus": "employed"
  },
  "identity": {
    "provider": "sumsub",
    "shareToken": "_act-sbx-...",
    "target": "target_from_config"
  }
}
```

- `contact.firstName`, `lastName`, `email` and `country` are required. `country` is the
  country the user lives in. Countries are two-letter ISO codes.
- `contact.employmentStatus` is required too when the target's `requiredContactFields` lists
  it, since only some providers use it (see above). Without it, the answer is
  `400 invalid_request` with the missing fields in `details.missingFields`, and nothing is
  created.
- `phone` (international format, such as `+447700900123`) and `nationality` are optional.
  When you send them, they spare the user some questions at the provider.
- `identity.target` is the route's `kyc.shareToken.target`, one of the `identityTargets` in
  your config. `identity.provider` names the identity verification service the share token comes from:
  send `sumsub`, the one value the API takes.
- `contact` and `identity` go together: a body with only one of the two answers
  `400 invalid_request` and creates nothing.
- Some bank routes ask for the user's acceptance of the provider's terms before the user's
  account opens. On such a route, `GET /v1/terms` gives the links to show (see
  [Show the provider's terms](https://docs.rheon.io/integration/ai/integration/create-customer.md#show-the-providers-terms)); on these
  routes the links are the same for every user. Once the user accepts, add
  `"termsAccepted": true` and the `termsVersion` you showed inside `identity`, here and on the
  first `POST /v1/customers/{id}/identity`. Without it, the answer is `400 invalid_request` with
  `details.reason` `terms_consent_required`, and nothing is stored or sent. When `GET /v1/terms`
  on the route answers `400 invalid_request` with `details.reason` `terms_not_served`, the route
  has no terms step.

The answer is `201` with the identity `pending`. That means stored, not verified: Rheon passes
the user to the provider and shares the token in the background.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "target_from_config",
      "providerEnvironment": "sandbox",
      "state": "pending",
      "nextAction": { "type": "wait_for_review" },
      "dataRequests": [],
      "updatedAt": "2026-09-21T15:06:53.467Z"
    }
  ],
  "createdAt": "2026-09-21T15:06:53.467Z"
}
```

## A customer without identity

`externalId` alone creates a customer. The answer is `201` with `identity: []`:
nothing is shared and no provider is contacted, so the customer is not `pending`.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [],
  "createdAt": "2026-09-21T15:06:53.467Z"
}
```

To share the user's KYC later, send the first share token with the user's `contact` to
`POST /v1/customers/{id}/identity`, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md).

## Contact-only onboarding

> **Note:** Contact-only onboarding is enabled per route. Check your route in `GET /v1/config` for
> `kyc.onboarding` as `contact_only`. If the marker is absent, keep the existing share-token flow.

Use this body only when the selected route in `GET /v1/config` advertises
`kyc.onboarding` as `contact_only`. The route still uses `partner_kyc`: a share token is
requested later if the provider needs full verification. Otherwise keep the existing body.

```http
POST /v1/customers
Idempotency-Key: 63bf6405-6c84-4206-9bb0-09a60fc46460
Content-Type: application/json

{
  "externalId": "partner-user-42",
  "target": "target_from_config",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com"
  },
  "userIp": "8.8.8.8",
  "termsAccepted": true
}
```

Send the user's real public IP as seen by your backend, not the example address. Set
`termsAccepted` to `true` only after the user accepts the provider's terms. It stays required:
the quote signs the user in at the provider to read their verification requirements, and the
provider allows that only once the user has accepted its terms, so no quote returns the
provider's verification answer for a user whose acceptance is not on file. Send the route's
`kyc.shareToken.target` as `target`. No `identity`, share token, `contact.country` or other
extra field belongs in this strict body.

The answer is `201` with identity `pending` and `nextAction.type` `none`. Creation stores the
contact context without contacting the provider; it is not verification or permission to pay.
A customer created with `externalId` alone is not upgraded by a quote or by this body: see
[Upgrade a customer created with externalId alone](https://docs.rheon.io/integration/ai/integration/create-customer.md#upgrade-a-customer-created-with-externalid-alone).

Then follow the selected route's quote flow. An estimate is anonymous and cannot decide
this user's eligibility. The quote signs in or registers the user with the provider, reads
their own price and verification requirements, and may ask questionnaires before pricing.
If full verification is needed, follow `provide_share_token`: send the first token through
`POST /v1/customers/{id}/identity`, without repeating contact when it is already kept, then
quote again. See [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md).

The provider decides eligibility, cumulative usage and any additional checks. There is no
guaranteed amount a user can spend without full verification. Route limits, country blocks
and payment stops still apply; a rejected user cannot restart by sending another token.

## Show the provider's terms

The provider's terms depend on where the user is. Read the links to show with
`GET /v1/terms`, sending the user's public IP as `userIp` (or their two-letter `country` when you
have no IP; with both, the provider decides by the IP):

```http
GET /v1/terms?target=target_from_config&routeId=rte_01m3282v8k3q0d6f2g7h9j4k5m&userIp=8.8.8.8
```

The answer lists every link to show, in order, and a `termsVersion` that names this set of
links. Show all of them and ask the user to accept before you send `termsAccepted: true`. Send
the `termsVersion` you showed next to it (optional): Rheon keeps it with the user's acceptance
and its time. A `termsVersion` Rheon did not give you answers `400 invalid_request` with
`details.reason` `terms_version_unknown`, and nothing is stored. When the provider cannot give
the links right now, the answer is `502 upstream_error` with `details.reason`
`provider_terms_unavailable`; retry shortly.

## Upgrade a customer created with externalId alone

> **Note:** The upgrade is switched on per account. Until Rheon switches it on for you, it answers
> `400 invalid_request` with `details.reason` `contact_upgrade_not_available` and changes nothing.

A customer you created with `externalId` alone (`identity: []`) that has nothing else yet can
take contact-only onboarding without a new customer: it keeps its `customerId` and
`externalId`. The route must advertise `kyc.onboarding` as `contact_only`. Send the
contact-only body above without `externalId`:

```http
POST /v1/customers/cus_01m3282x4v7c0m8h3n9k2q7f5e/contact
Idempotency-Key: 4d1f0f7e-2b9a-4c55-9a3e-7c1b2d0e6f11
Content-Type: application/json

{
  "target": "target_from_config",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com"
  },
  "userIp": "8.8.8.8",
  "termsAccepted": true
}
```

The answer is `200` with identity `pending` and `nextAction.type` `none`, and the provider is
not contacted. Then quote exactly as after a contact-only creation.

- A customer that already has an identity, a quote, a payment or any other activity answers
  `400 invalid_request` with `details.reason` `customer_not_upgradable`, and nothing changes.
  So does a second upgrade with a new `Idempotency-Key`; the same key replays the first answer.
- A route that is not contact-only answers `400 invalid_request` with `details.reason`
  `contact_only_not_available`.
- An id your key cannot see answers `404 not_found`.

## Errors

- Creating the same `externalId` again, with either body, answers `409 customer_exists` with
  the existing id in `details.customerId`, and changes nothing on that customer.
- A target your key cannot use answers `403 permission_denied` with `details.stage`
  `onboarding`, and nothing is stored.
- Any other key next to a lone `externalId` answers `400 invalid_request`.

Then [follow the identity](https://docs.rheon.io/integration/ai/integration/identity-status.md).
