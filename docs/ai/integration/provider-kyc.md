# The payment provider verifies users

> Create the customer with your user id alone, then follow the provider's verification steps before or during payment.

This path is for routes whose `kyc.mode` is `provider_kyc` in
[your config](https://docs.rheon.io/integration/ai/integration/config.md): the payment provider verifies the user itself, on its own
page, before or during payment. You send no share token. Create the customer with your user id
alone, then follow the route's readiness step: hosted verification before payment takes contact
data in a separate start request, while verification during payment follows the transaction.
The mode is set for each route in your config, so read `kyc.mode` for every route you use: for
example, your config may show `provider_kyc` on a native Apple Pay route and `partner_kyc` on a
bank route. For a `partner_kyc` route, see
[You verify users and share their KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md).

## Create the customer

Send your own id for the user, `externalId`, and nothing else:

```http
POST /v1/customers
Idempotency-Key: 7e3a9c51-4b2d-4f8e-a6c0-9d1b5e7f2a48
Content-Type: application/json

{
  "externalId": "partner-user-42"
}
```

The answer is `201` with `identity: []`: nothing is shared and no provider is contacted. Store
the `customerId` with your user. For hosted verification before payment, start the check below
and follow the customer's identity entry. For verification during payment, follow the transaction.

- Creating the same `externalId` again answers `409 customer_exists` with the existing id in
  `error.details.customerId` and your reference in `error.details.externalId`, and changes
  nothing on that customer.
- Any other key next to `externalId` answers `400 invalid_request`.
- Send no share token for this provider: a share token for it, in `POST /v1/customers` or in
  `POST /v1/customers/{id}/identity`, answers `403 permission_denied` with `details.reason`
  `not_enabled`, and nothing is stored.

## Before the payment

Whether the customer is enough to pay depends on the product, not on the mode.
`GET /v1/routes/{id}/readiness` tells you for each route and customer before you quote, as in
[Quote](https://docs.rheon.io/integration/ai/products/quote.md#check-a-customer-before-you-quote). On native Apple Pay and card
checkout, send the user's email with it in the `User-Email` header (on the quote it goes in the
body).

- With no customer yet, `status` is `action_required` with `nextAction` `create_customer`,
  `missing` is `["externalId"]` and `checks.kyc` is `unknown`.
- Native Apple Pay quotes a customer the provider has not verified yet, and so does card checkout: with the customer,
  `status` is `ready` and `checks.kyc` is `unknown`. `unknown` means the provider may still ask
  the user to verify during the payment, so plan for that step in your UI.
- A customer whose identity at the provider is `rejected` reads `unavailable` with
  `nextAction` `contact_support`: contact Rheon with the `customerId`.
- When the provider verifies the user before payment, an unverified customer reads
  `action_required` with `nextAction.type` `start_provider_kyc`. Start hosted verification below.

## Hosted verification before payment

Use this flow when readiness answers `start_provider_kyc`. The step gives you `target` and
`endpoint`; `missing` lists the start fields. For a route whose `provider` is `due`, send the
following body to the endpoint, replacing the route id with one from `GET /v1/config` that is
available for payments and belongs to that target. Replace the path's `id` with your `customerId`.

```http
POST /v1/customers/{id}/identity
Idempotency-Key: 38aeb913-7dd1-4b1e-a355-3fdb91613fdc
Content-Type: application/json

{
  "target": "due",
  "routeId": "rte_your_route",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex@example.com",
    "country": "PL",
    "employmentStatus": "employed"
  },
  "returnUrl": "https://your-app.example/verification-return"
}
```

Ask the user for their contact data. `country` is their country of residence (ISO 3166-1
alpha-2). Only some providers ask for `employmentStatus`, required only for this start body,
with one of `employed`, `self_employed`, `unemployed`, `retired` or `student`.
`returnUrl` is optional: an HTTPS address of your app, at most 2000 characters. It is passed to
the provider for its return pages; do not make a redirect a condition for continuing the flow.
Send no `provider`, `shareToken` or `termsAccepted` in this body. The user accepts the provider's
terms on the provider's page, not through your API request.

The first start answers `202` with the customer's identity entry `pending` and
`nextAction.type` `wait_for_review` while the account opens. This is not a verification result
and contains no page URL. Keep the same Idempotency-Key when retrying the same request, as in
[Requests and retries](https://docs.rheon.io/integration/ai/concepts/requests.md). Starting an existing check returns its current entry
without opening another account.

### Open the current page and poll the customer

Read `GET /v1/customers/{id}` and find the entry in `identity` whose `target` matches your start
request. Follow that entry's `nextAction`, one step at a time:

| Identity entry | What to do |
| --- | --- |
| `pending`, `wait_for_review` | Keep polling the customer while the account opens or the provider reviews the user. |
| `needs_more_data`, `open_provider_page`, purpose `provider_terms` | Open the provider's terms page for the user to accept. |
| `needs_more_data`, `open_provider_page`, purpose `provider_kyc` | Open the provider's identity-check page for the user. |
| `verified`, `none` | The identity check passed and the user accepted the provider's terms. Check the route's readiness again before proceeding. |
| `rejected`, `contact_support` | Stop this flow and contact Rheon with the `customerId`. |

The terms page comes first, then the identity-check page. The current link is
`identity[].providerPage.url`, with `providerPage.purpose` matching the step. It is present
only on `GET /v1/customers/{id}` while `nextAction.type` is `open_provider_page`, not on the
start response, readiness or a quote error. Open it for this user in a new tab or popup, never
in a frame: the provider's pages cannot be framed. It is a one-person link: never store or log it,
and never share it with another user. Read the customer again each time you need the link.
`providerPage.expiresAt` is null, not a promise that the link lasts indefinitely.

If the provider asks the user to resubmit, the entry returns to `open_provider_page` with purpose
`provider_kyc` and a new page URL. Read and open that current URL, not a saved copy. If the entry
instead asks for `start_provider_kyc`, submit the start body again with a new Idempotency-Key;
`failureReason`, when present, explains why the account was not opened.

The provider can also ask for its terms again after the identity check passes, for example
when the user's country of residence moves their account to another of the provider's entities.
This can happen even after the entry was `verified`: the entry returns to `needs_more_data`
with `open_provider_page`, purpose `provider_terms`, and a new page URL. Open that current URL
for the user; the entry reads `verified` again once they accept the new terms.

### Sandbox and returning to your app

In sandbox, the hosted identity-check page is the provider's simulator. It does not redirect
to your `returnUrl` after the KYC step, so keep polling the customer even if the page stays
open. In every environment, a return to your app is not evidence of verification: the customer
entry is the result. Do not wait for a redirect to read it.

On the deployed sandbox, terms acceptance appeared as the next KYC step in under 10 seconds.
After accepting terms, you can approve the sandbox identity check with
`POST /v1/customers/{id}/simulate-verification`, using the selected route's provider as `target`,
as in [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#verify-a-customer). Its `202` means accepted, not verified; for a bank
on-ramp, keep polling until the customer's identity entry is `verified`. This step takes seconds on the deployed
sandbox. These are observations, not guaranteed response times. Use bounded polling with
backoff for up to five minutes, then show a pending/support state rather than repeat the start.

If using the hosted simulator instead, its approval button can be disabled and its identity
SDK link unavailable. Use **`Simulate Sumsub event`**, choose review answer
`GREEN` and review type applicantReviewed, and enter your sandbox test person's names.
Leave the other prefilled defaults unchanged unless the provider instructs otherwise.
Then keep polling the customer. A disabled Approve button is not a failed wallet or KYC
result, and submitting the simulator form does not itself prove verification.

Existing customers whose checks were started with a share token keep that flow unchanged.
Continue following their identity entry and the
[share-token path](https://docs.rheon.io/integration/ai/integration/share-token.md); do not restart them with this hosted-check body.

## During the payment

On native Apple Pay, when the provider needs to verify the user, the transaction reads
`action_required` with `instructions.type` `open_url` and `purpose` `provider_kyc`. Open its
`url` for your user before its `expiresAt`, for example in a new browser window on your website or in a browser view in
your app, and tell them they verify with the payment provider to finish the payment. The result
lands on the same transaction: keep polling it. What happens to the payment while the user
verifies, and the statuses after it, are in
[When the user has to verify their identity](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-the-user-has-to-verify-their-identity).
On card checkout, the user verifies on the provider's card page, and the provider can also hold
the card payment until the user verifies, see
[When the user has to verify](https://docs.rheon.io/integration/ai/products/card-checkout.md#when-the-user-has-to-verify).
