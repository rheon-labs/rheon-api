# Pay by card on the provider's page

> Card checkout: quote, transaction, the provider's card page, verification and status.

With card checkout, your user pays by card on the payment provider's own page, and the route's
crypto arrives in their wallet. Rheon gives you the link to that page and keeps the status. The
page takes the card, can ask the user to verify their identity, and prices the payment itself.

A card checkout route has `product` `card_onramp` and `paymentMethod` `card` in
[your config](https://docs.rheon.io/integration/ai/integration/config.md). Rheon switches it on for each partner: until then its
`availability` reads `enabled` false with `reason` `not_enabled`. Ask Rheon. Use its `routeId`
and `provider` exactly as the config gives them.

> **Note:** **In the sandbox,** you can finish a card checkout without a card:
> `POST /v1/transactions/{id}/simulate-checkout` plays `paid`, `failed` or `delivered` on your own
> card checkout transaction, see [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#card-checkout).

## The card API: card details only

> **Note:** **In production for testing only.** The card API takes real card payments in production, USD to
> USDC on `solana`, for your own testers. It is not open to all users yet, so don't offer it to your
> users. Rheon switches it on for each partner and tells you when your route can be tested.

The card API uses the same requests, fields and statuses as the rest of this page. Only what the
link opens changes:

- **The quote** (`POST /v1/quote`, step 1 below) is priced by the provider's card API for this
  user. It stays `indicative` `true`.
- **The transaction** (`POST /v1/transactions`, step 2) answers `201` `action_required` with
  `instructions.type` `open_url` and `purpose` `card_checkout`, as below. Before it answers, Rheon
  signs the user in at the provider with the quote's `email`, and with the customer's first and
  last name when the provider has not verified the user yet, so the link is ready to use.
- **The link** opens a card form that asks for the card details and, when the bank needs it,
  3D Secure. It asks for no email code. Open it before `instructions.expiresAt`: it works for one
  hour and once.
- **Reading the transaction** (`GET /v1/transactions/{id}`) answers the same link while the user
  has to act, with or without the `User-Email` header.
- **Status and delivery** are as in step 4: `processing`, then `completed` with
  `deliveredAmount` and `deliveryProof`.

### Who the card API serves

Rheon offers the card API to users outside the EEA, the UK and the US only, judged by the
`country` and `userIp` you send with the quote. A user whose country of residence or IP location is in the EEA,
the UK or the US, or whose country cannot be told, gets `400 no_route` with `details.reason`
`not_available_for_user`, and nothing is stored.

Cards issued in the US do not work at the moment either, wherever the user is. Rheon never sees
the card, so the quote is still priced and the payment then fails on the card form. Ask the user
for a card issued outside the US.

For now, the card also has to be issued in the country the user's connection (IP address) is in.

A card that was already used for a card payment can't be entered again at the moment, whether that
payment was declined or went through. The card form then
says "The result of this submission is unavailable. It may have been received." Read the transaction
before the user pays again: while it is `action_required`, the user can enter a different card on
the same page.

The card provider refuses no other cards. The user's own bank can still decline a payment, for
example over a card limit. The provider doesn't send Rheon the decline reason at the moment, so a
`failed` transaction can't say why the card was declined.

### KYC stays on your side

On a `partner_kyc` route, create the customer with `contact` and the share token as in
[Create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md). Rheon keeps the token and hands it to the
provider once, on the user's first card quote, so the user is not verified again, as described in
[A share token kept for Apple Pay](#a-share-token-kept-for-apple-pay-on-request). Rheon
switches this hand-over on per route. A share the provider fails answers
`400 no_route` with `partnerCode` `provider_kyc_failed`, and nothing is priced.

The card form needs the user's first and last name, unless the provider has already verified
the user. For a customer the provider has not verified and Rheon has no name for,
`GET /v1/routes/{id}/readiness` and the quote answer `action_required` with `nextAction.type`
`provide_share_token` and `contact.firstName` and `contact.lastName` in `missing` (the quote as
`422 identity_required`), and nothing is priced. Send the share token with `contact`, as in
[Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md), then quote again.

### The quote says when verification is needed

This part is for a card route where Rheon switched on the KYC check in the quote. Your config does
not show this setting: ask Rheon which of your routes have it.

On such a route every card quote asks the provider whether this user needs full verification for
the amount. The quote is priced only when none is needed, or when the provider says in that same
quote that the user's verification is complete. A priced quote says `checks.kyc` `not_required`.

Otherwise the answer is `422 identity_required` with one next step in `nextAction`, in the same
shape as on native Apple Pay, and nothing is priced or stored:

| `nextAction.type` | What you do |
| --- | --- |
| `provide_share_token` | Send a share token with the fields in `missing`, as in [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md), then quote again. |
| `wait_for_review` | The provider is still checking the user. Quote again: each quote reads the status again. |
| `contact_support` | The user can't pay this amount by card now. Offer another route. `error.partnerCode` `provider_kyc_not_possible` means a share token was already sent and the verification is not complete. |

The other codes are the ones in
[Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment). Send the quote with
the `email` the share token came with: another one answers `400 invalid_request` with
`details.reason` `email_mismatch`. On such a route, `GET /v1/routes/{id}/readiness` can answer
`unknown` for a user where it answered `ready` before: the quote decides.

### When the card form does not open

Creating the transaction asks the provider for the form once. If it does not open, nothing is
charged, the transaction ends, and the answer tells you why. Take a new quote in every case:

| HTTP and `code` | Transaction | What it means |
| --- | --- | --- |
| 400 `quote_expired` | `expired` | The provider's price for this quote ran out. |
| 400 `no_route`, `details.reason` `not_available_for_user` | `failed` | The provider does not serve this user now. |
| 400 `no_route`, `details.reason` `flow_not_available` | `failed` | The route is not available now. |
| 400 `invalid_request` | `failed` | The provider does not take this wallet. |
| 400 `invalid_request`, `details.reason` `names_required` | `failed` | Rheon has no first and last name for this customer. Send them in `contact`. |
| 502 `upstream_error`, `partnerCode` `provider_unavailable` | `failed` | The provider did not answer in time. |

## The flow at a glance

```text
 You                     Rheon              Provider
 |                          |                     |
 |-1 quote (email) -------->|-- price for user -->|
 |<-- quote, indicative ----|                     |
 |-2 transaction ---------->|                     |
 |<-- action_required ------|                     |
 |   open_url, card_checkout|                     |
 |-3 open the url for the user                    |
 |-4 the user pays on the provider's page ------->|
 |-5 poll the status ------>|                     |
 |<-- processing, completed |                     |
```

## The customer

Card checkout needs a customer, as in [Create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md). The
route's `kyc.mode` in your config says how the user is verified:

- `partner_kyc`: you create the customer with `contact` and a share token. The provider opens
  an account for the user and needs their consent to its terms: show the user the provider's
  terms in your UI and send `identity.termsAccepted` `true` once they accept. Without it, the
  answer is `400 invalid_request` with `identity.termsAccepted` in `details.missingFields`, and
  nothing is stored. Users who live in the EU, or whose country Rheon cannot tell, verify on
  the provider's own page instead: for them the share token is not used, and no terms consent
  is needed.
- `provider_kyc`: you create the customer with `externalId` alone, and the provider verifies the
  user on its own page, see [The payment provider verifies users](https://docs.rheon.io/integration/ai/integration/provider-kyc.md).

Either way, the provider can still ask the user to verify during the payment, see
[When the user has to verify](https://docs.rheon.io/integration/ai/products/card-checkout.md#when-the-user-has-to-verify).

### A share token kept for Apple Pay (on request)

A customer's share token can read `shareToken.status` `kept_for_payment`: Rheon keeps it for the
user's first Apple Pay quote. On a card route where Rheon switched this on for you (ask Rheon),
a card quote passes that kept token to the provider too:

- Only once. A share token works once: after a card quote sent it, a later Apple Pay quote
  reads the user's status at the provider and sends nothing. The provider can hold a separate user
  for Apple Pay, so that status can be unfinished even when the card one is complete, see
  [Identity status](https://docs.rheon.io/integration/ai/integration/identity-status.md#the-share-token-on-native-apple-pay).
- While `shareToken.status` reads `sent`, `under_review` or `not_finished`, every later card quote
  with the token's email reads the user's verification status at the provider again: it turns
  `accepted` once the provider verified the user. Nothing reads it between quotes.
- Only with the email the token came with. Another `email` on the quote sends nothing and keeps
  the token.
- Only while the token is fresh (about 18 minutes after Rheon got it), as on Apple Pay.
- If the provider fails the user's verification, the quote answers `400 no_route` with
  `partnerCode` `provider_kyc_failed`.
- If the provider refuses the token because the user's identity document or proof of address is
  no longer current, the quote answers `422 identity_required` with `nextAction`
  `provide_share_token` and `partnerCode` `share_token_documents_outdated`, and nothing is priced.
  Verify the user again on your side, send a fresh share token, then quote again.

The card page may still ask for billing details or other data.

## Pay by card

Every POST needs an `Idempotency-Key`, as in [Requests, retries and polling](https://docs.rheon.io/integration/ai/concepts/requests.md).

**1. Quote.** An [estimate](https://docs.rheon.io/integration/ai/products/estimate.md#card-checkout) is optional: it shows the provider's
card price before you know the user, with no customer, wallet, IP address or country. Then send
`POST /v1/quote` with the route's `provider` and `routeId`, the customer (`customerId` or your
`externalId`), `exactMode` `exact_in` and `amount`, as in [Quote](https://docs.rheon.io/integration/ai/products/quote.md). Card checkout
takes `exact_in` only: `exact_out` answers `400 invalid_request`, and nothing is priced. A card
checkout route needs four more fields:

| Field | What you send |
| --- | --- |
| `email` | The user's email. Rheon uses it for this request only and keeps it nowhere. At most 64 characters: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`. |
| `destination.walletAddress` | The user's wallet that receives the route's crypto, on the route's chain. |
| `userIp` | The user's own public IP address, as your backend saw it. A private or other non-public address answers `400`. |
| `country` | The user's country of residence, as an ISO 3166-1 alpha-2 code. |

The answer carries `indicative` `true`: the provider's page prices the payment itself at
payment time. `sourceAmount`, `expectedDeliveredAmount` (what reaches the wallet) and
`totalFee` are the provider's estimate for this user now, and the page may show other numbers.
What the user paid and received comes from the transaction. Rheon adds no fee of its own on this
route. The quote is valid until its `expiresAt` and can be used for one transaction.

A route can refuse the users of some countries: the ISO 3166-1 alpha-2 codes in its
`blockedCountries` in [your config](https://docs.rheon.io/integration/ai/products/routes.md), empty when none. A user whose `country` is
in the list gets `400 no_route` with `details.reason` `not_available_for_user` and `partnerCode`
`country_not_supported_for_route`, before any provider call, and nothing is stored. No other
product is offered. On card checkout only the `country` you send is checked against the list, not
the user's IP address.

**2. Create the transaction** from the quote.

```http
POST /v1/transactions
Idempotency-Key: 7d3f9b5a-2c8e-4f4b-8a7d-1e9c3b5f7d24
Content-Type: application/json

{
  "quoteId": "qte_01m3283n2p3q4r5s6t7u8v9w0x",
  "destination": { "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72" },
  "userIp": "81.2.69.160",
  "email": "user-8842@example.com",
  "redirectUrl": "https://partner.example/return"
}
```

- `destination.walletAddress` must be the wallet the quote was made for: another one answers
  `400 invalid_request` with `details.reason` `wallet_mismatch`.
- `userIp` is the user's public IP as your backend saw it. The provider's page is signed for
  it, so open the link from the same connection.
- `email` is the user's email, used for this request only and kept nowhere.
- `redirectUrl` is optional: an https address of yours, at most 2048 characters, where the page
  sends the user back after the payment.

Nothing is charged here. The answer is `201` with the status `action_required` and
`instructions.type` `open_url` with `purpose` `card_checkout`.

**3. Open the page.** Open `instructions.url` for the user before `instructions.expiresAt` (at
most one hour), for example in a new browser window or in a browser view in your app. The page
takes the card, may ask the user to verify, and prices the payment. The amount, the currencies
and the wallet are fixed from the quote.

A user the provider already holds for you may arrive signed in. That sign-in is in the answer to
creating the transaction only, never in a replay of it. To get a signed-in link again, read the
transaction with the user's email in the `User-Email` header, never in the URL:

```http
GET /v1/transactions/txn_01m3283p4q5r6s7t8u9v0w1x2y
User-Email: user-8842@example.com
```

Each such read gets a fresh sign-in; the rest of the link does not change. Without the header
the link opens the page signed out. A URL that also names another email answers
`400 invalid_request` with `details.reason` `email_conflict` before anything is read, and a
malformed email `email_invalid`.

**4. Follow the status.** Poll `GET /v1/transactions/{id}`:

- `action_required`: the user still has to act. `instructions` is the card page before its
  `expiresAt`, or the verification step below.
- `processing`: the payment is in progress at the provider. This is not proof that the user paid:
  keep polling until it moves on.
- `completed`: the crypto reached the wallet. `deliveredAmount` is what arrived, and
  `deliveryProof` has the on-chain `transactionHash` and `chain`.
- `failed`: the payment failed. Take a new quote for a new payment.
- `expired`: the page was not used in time. Take a new quote for a new payment. If the user
  still pays on the old page later, that payment lands on this same transaction, so keep
  reading it: it moves on to `processing` and `completed`, or to `manual_review`.
- `manual_review`: Rheon checks the payment, for example when the amount or the wallet is not
  as quoted, or when there is a second payment. Tell the user the payment is being checked, and
  do not ask the user to pay again.

`instructions` is present only while the user has to act; in every other status it is null.

## When the user has to verify

The provider can ask the user to verify their identity after they entered their card. Then the
transaction reads `action_required` with `instructions.type` `open_url`, `purpose`
`provider_kyc` and `paymentHold.status` `held_until`: the card is authorized and held until the
user passes the provider's verification. No end time is given. Keep polling the same
transaction: the provider's decision moves it on.

## Errors of the payment

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | On the quote: `exactMode` `exact_out` (send `exact_in`), or `details.reason` `wallet_address_invalid` (a `destination.walletAddress` that is not an address on the route's chain) or `user_ip_invalid` (a `userIp` that is not a public IP address). On the transaction: `details.reason` `wallet_mismatch` (another wallet than the quote's). On a read with `User-Email`: `email_conflict`, `email_invalid` or `email_too_long`. Fix the request. |
| 400 `quote_expired` | The quote's `expiresAt` passed before you created the transaction. Take a new quote. |

The other codes are on [Payment errors](https://docs.rheon.io/integration/ai/concepts/payment-errors.md).
