# Pay with Apple Pay through Rheon

> The native Apple Pay flow with the Rheon API, on a website or in an iOS app: quote, transaction, Apple Pay sheet, token and status.

With native Apple Pay, your user pays with the Apple Pay sheet on your website or in your iOS
app, and the route's crypto arrives in their wallet. You show the sheet. Rheon prices the
payment, sends it to the payment provider and keeps its status. The API steps are the same for
both platforms: only the sheet and the token differ, and both are shown below.

Before the first payment, prepare your Apple account and your website or app: see
[Prepare Apple Pay](https://docs.rheon.io/integration/ai/products/prepare-apple-pay.md).

A native Apple Pay route has `product` `apple_pay_onramp` and `paymentMethod` `apple_pay` in
[your config](https://docs.rheon.io/integration/ai/integration/config.md). Rheon switches it on for each partner: until then its
`availability` reads `enabled` false with `reason` `not_enabled`. Ask Rheon.
Rheon switches it on in the sandbox first. In production, native Apple Pay runs from USD to USDC on
`solana`, and Rheon switches it on for each partner separately. Use its `routeId` and `provider`
exactly as the config gives them.

> **Note:** **In the sandbox,** a native Apple Pay route can use Rheon's test price. If your sandbox quote
> returns `simulated: true`, Rheon priced it itself (1.00 USD per unit of crypto after one test fee
> of 3%, USD only), and `GET /v1/transactions/{id}` says `simulated` `true` on its transaction
> too. For that quote only, you send Rheon's test token instead of a real token, and you finish
> the payment with
> `POST /v1/transactions/{id}/simulate-checkout`: it plays `paid`, `failed` or `delivered`, see
> [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#native-apple-pay). Other quotes are priced by the provider's sandbox and follow
> the steps on this page.

## The flow at a glance

> **Note:** Contact-only onboarding is enabled per route. Check your route in `GET /v1/config` for
> `kyc.onboarding` as `contact_only`. If the marker is absent, keep the existing share-token flow.

On a route whose `kyc.mode` is `partner_kyc`, you share the user's KYC on the customer (step 0
below), unless the route advertises `kyc.onboarding` as `contact_only`: then create the
customer with contact and consent first, and send a token only if the quote asks for it (see
[Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding)). Rheon
passes a kept share token to the provider during the quote when needed (see
[When you verify users](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-you-verify-users-share-their-kyc)). The
provider's own verification page is the fallback only, for the cases listed there. On a
`provider_kyc` route there is no share token: the provider asks for the verification page when a
payment needs it.

```text
 You                     Rheon              Provider
 |                          |                     |
 |-0 customer, contact,---->| keeps the token     |
 |   share token, terms     | send window: 18 min |
 |-1 quote (email) -------->|-- price for user -->|
 |                          |-- share token, ---->| verifies
 |                          |   if full KYC       | your KYC
 |<-- quote ----------------|                     |
 |-2 transaction ---------->|                     |
 |<-- present_apple_pay ----|                     |
 |-3 Apple Pay sheet        |                     |
 |-4 Apple Pay token ------>|-- payment --------->|
 |-5 poll the status ------>|                     |
 |<-- processing, completed |                     |

Fallback only: no share token, the share could not
be used, extra questions, or the review is not done.
 |<-5.1 action_required ----|                     |
 |   open_url, provider_kyc |                     |
 |-5.2 open the url for the user                  |
 |-5.3 the user verifies on the provider's page ->|
 |   held payment: it goes on after that          |
 |   cancelled payment (US): the user pays again  |
 |   on the provider's page                       |
 |-5.4 keep polling ------->| same transaction,   |
 |   no new Apple Pay sheet |                     |
```

## Pay with Apple Pay

Every POST needs an `Idempotency-Key`, as in [Requests, retries and polling](https://docs.rheon.io/integration/ai/concepts/requests.md).

**1. Quote.** An [estimate](https://docs.rheon.io/integration/ai/products/estimate.md#native-apple-pay) is optional: it shows the
provider's price with no user, before you know who pays, and does not tell whether this user gets
native Apple Pay. The quote decides that. Send
`POST /v1/quote` with the route's `provider` and `routeId`, the customer (`customerId` or your
`externalId`), `exactMode` `exact_in` and `amount`, as in [Quote](https://docs.rheon.io/integration/ai/products/quote.md). Native
Apple Pay takes `exact_in` only: `amount` is what the user pays, in the route's `from`
currency. `exact_out` answers `400 invalid_request`, and nothing is priced. A native Apple Pay
route needs four more fields:

| Field | What you send |
| --- | --- |
| `email` | The user's email. Send the same email on the transaction. On a `partner_kyc` route, it is also the customer's `contact.email`. Rheon keeps it nowhere, except for a customer whose share token Rheon kept for this same email (a `shareToken.status` other than `not_kept`): then Rheon keeps it with the quote until a few minutes after the quote expires, only to check that the transaction has the same email. |
| `destination.walletAddress` | The user's wallet that receives the route's crypto, on the route's chain. |
| `userIp` | The user's own public IP address, as your backend saw it. A private or other non-public address answers `400`. |
| `country` | The user's country of residence, as an ISO 3166-1 alpha-2 code. |

The provider prices for exactly that wallet and location. `expectedDeliveredAmount` is what
reaches the wallet, and `fxRate` is the price of one unit of the route's crypto in the currency
the user pays. A native Apple Pay quote is valid for a few minutes only, until its `expiresAt`:
show the sheet right after it. Keep the `userIp` you sent: the token must come with the same
address.

A user in the US needs one more step on a route with
[KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment). Unless they
are fully verified, the quote is not priced: it asks for their SSN (`422 identity_required` with
`provide_ssn`, on a route with [SSN light KYC](https://docs.rheon.io/integration/ai/products/apple-pay.md#us-users-ssn-light-kyc)), or
without SSN light KYC it answers `contact_support`. The examples on this page use a US user. Ask Rheon
whether your route has these settings: your config does not show them.

**2. Create the transaction** from the quote, with the user's email again. There is no amount
and no wallet: the quote fixed them.

```http
POST /v1/transactions
Idempotency-Key: 5c2e8a4f-1b7d-4e3a-9f6c-0d8b2a4e6c13
Content-Type: application/json

{
  "quoteId": "qte_01m3283b5c6d7e8f9g0h1j2k3m",
  "email": "user-8842@example.com"
}
```

Nothing is charged yet: Rheon only reads from the provider which terms this user must accept.
The answer is `201` with the status `action_required` and `instructions.type`
`present_apple_pay`: everything you need for the sheet, the same on every platform.

For a user in the US, Rheon creates the transaction only once it has read the US terms. When
that read fails, the answer is `502 upstream_error` with `retry.safe` true and `retry.action`
`replay`: nothing was created, and the quote stays valid until its `expiresAt`. Send the same
request with the same `Idempotency-Key` again after `retry.afterMs`. Outside the US, a failed
read does not stop the transaction: Rheon gives the provider's general terms instead.

**3. Show the Apple Pay sheet.** Build the payment request from `instructions`, with exactly
these values. On a website that is an `ApplePayPaymentRequest` (Apple Pay JS) or an
`ApplePayRequest` (the Payment Request API); in an iOS app it is a `PKPaymentRequest`.

| In `instructions` | On a website (`ApplePayPaymentRequest`) | In an iOS app (`PKPaymentRequest`) |
| --- | --- | --- |
| `amount` and `currency` | `ApplePayPaymentRequest.total.amount` and `ApplePayPaymentRequest.currencyCode` | The amount of the total, the last item of `PKPaymentRequest.paymentSummaryItems`, and `PKPaymentRequest.currencyCode` |
| `processorName` | The label of the total, `ApplePayPaymentRequest.total.label` | The label of the total |
| `merchantCountryCode` | `ApplePayPaymentRequest.countryCode` | `PKPaymentRequest.countryCode` |
| `supportedNetworks` | `ApplePayPaymentRequest.supportedNetworks`, as given (such as `"visa"`, `"masterCard"`) | `PKPaymentRequest.supportedNetworks`, the matching `PKPaymentNetwork` values (such as `.visa`, `.masterCard`) |
| `merchantCapabilities` | `ApplePayPaymentRequest.merchantCapabilities`, as given (such as `"supports3DS"`, `"supportsCredit"`, `"supportsDebit"`) | `PKPaymentRequest.merchantCapabilities`, the matching `PKMerchantCapability` values (such as `.threeDSecure`, `.credit`, `.debit`) |
| `requiredBillingContactFields` | `ApplePayPaymentRequest.requiredBillingContactFields`, as given (`"postalAddress"`, `"name"`) | `PKPaymentRequest.requiredBillingContactFields`, the matching `PKContactField` values (`.postalAddress`, `.name`) |
| `requiredShippingContactFields` | `ApplePayPaymentRequest.requiredShippingContactFields`, as given (`"email"`) | `PKPaymentRequest.requiredShippingContactFields`, the matching `PKContactField` value (`.emailAddress`) |
| `termsLinks` | Show each link with its `name`. The user must see and accept these terms before paying. | The same |
| `expiresAt` | Send the token before this time. A late token answers `400 quote_expired`, or `409 invalid_state` once Rheon expired the transaction, both with `retry.action` `create_new_quote`: take a new quote. | The same |
| `submit` | Where to send the token: `POST` to `submit.path`. | The same |

- The label of the total must name who processes the payment, in this form:
  `Pay <processorName> (via <your company name>)`.
- With the Payment Request API, the payment method is `https://apple.com/apple-pay` and its
  data is an `ApplePayRequest`, with the same fields as in the table. The amount and currency
  go in the total of the payment details instead.
- Your merchant ID is your own: in an iOS app, set `PKPaymentRequest.merchantIdentifier`; with
  the Payment Request API, `ApplePayRequest.merchantIdentifier`. On a website, your backend
  also validates the merchant session with Apple before the sheet opens, as in
  [Prepare Apple Pay](https://docs.rheon.io/integration/ai/products/prepare-apple-pay.md).
- The email comes with the sheet's shipping contact: Apple returns only the name and the postal
  address in the billing contact. Fill the sheet's shipping contact with the email you sent with
  the transaction, so the user sees it there: `ApplePayPaymentRequest.shippingContact` (or the
  same field of `ApplePayRequest`) on a website, `PKPaymentRequest.shippingContact` in an iOS
  app, each with its email address set.
- Show the sheet only while the transaction is `action_required` with `present_apple_pay`.

**The terms depend on the user.** `termsLinks` holds the terms for where the provider places
this user, from the user's IP address. Outside the US, that is the provider's terms of service
and its privacy policy. A user in the US gets two US terms of service instead of the one, and
the privacy policy. Do not keep a fixed list: show exactly the links of each transaction, and
take the user's acceptance before you open the sheet.

**4. Send the token.** When the user authorizes the payment, send what the sheet returned:

```http
POST /v1/transactions/txn_01m3283c7d8e9f0g1h2j3k4m5n/apple-pay
Idempotency-Key: 9e1f3a5c-7b2d-4c6e-8a0f-2d4b6c8e0a17
Content-Type: application/json

{
  "paymentToken": "eyJ2ZXJzaW9uIjoiRUNfdjEiLCJkYXRhIjoiLi4uIiwic2lnbmF0dXJlIjoiLi4uIiwiaGVhZGVyIjp7ImVwaGVtZXJhbFB1YmxpY0tleSI6Ii4uLiIsInB1YmxpY0tleUhhc2giOiIuLi4iLCJ0cmFuc2FjdGlvbklkIjoiYzBmZmVlMDEyMyJ9fQ==",
  "email": "user-8842@example.com",
  "firstName": "Alex",
  "lastName": "Taylor",
  "billingAddress": {
    "countryCode": "US",
    "streetLine1": "Asden Ct",
    "streetLine2": "123",
    "stateCode": "OH",
    "city": "Reynoldsburg",
    "zipCode": "43068"
  },
  "userIp": "8.8.8.8"
}
```

`paymentToken` is the base64 of the Apple Pay token's `paymentData` alone: the JSON object with
exactly `version`, `data`, `signature` and `header`, as text in UTF-8, then base64 encoded. It is
the same on a website and in an iOS app. The token above only shows the shape: a real one comes
from the sheet and cannot be made by hand. Never send the whole token with `paymentMethod` and
`transactionIdentifier`: it is refused (`payment_token_not_payment_data`).

- **On a website,** it is `ApplePayPayment.token.paymentData` as Apple Pay returns it, serialized
  with `JSON.stringify`, then base64 encoded. With Apple Pay JS, your page gets the token in
  `ApplePaySession.onpaymentauthorized`; with the Payment Request API, it is `token` of the
  `ApplePayPayment` in the payment response's details. Your page sends it to your backend, which
  encodes it, for example in Node.js:

```js
// token: the ApplePayPayment.token your page received, for example event.payment.token
const paymentToken = Buffer.from(JSON.stringify(token.paymentData), 'utf8').toString('base64');
```

- **In an iOS app,** `PKPaymentToken.paymentData` already holds that JSON as bytes. Base64 encode
  them as they are, with nothing added or changed:

```swift
// payment: the PKPayment of the authorized sheet
let paymentToken = payment.token.paymentData.base64EncodedString()
```

Then:

- With Apple Pay JS, close the sheet with `ApplePaySession.completePayment` within 30 seconds
  of the authorization.
- When the answer is `unknown`, close the sheet as submitted, never as a failure: on a website
  `completePayment(ApplePaySession.STATUS_SUCCESS)`, in an iOS app `PKPaymentAuthorizationResult`
  with status `.success`. The payment may have been taken, see `unknown` in step 5. Rheon waits
  for the provider for 20 seconds by default, plus its own processing and network time, so an
  answer before the sheet's deadline is not guaranteed.
- `email` comes from the sheet's shipping contact: `ApplePayPayment.shippingContact.emailAddress`
  on a website, `PKPayment.shippingContact.emailAddress` in an iOS app.
- `firstName`, `lastName` and `billingAddress` come from the sheet's billing contact:
  `ApplePayPayment.billingContact` on a website, `PKPayment.billingContact` in an iOS app.
  `streetLine2` and `stateCode` are optional.

| Rheon field | On a website (`ApplePayPaymentContact`) | In an iOS app (`PKContact`) |
| --- | --- | --- |
| `firstName` | `ApplePayPaymentContact.givenName` | `PKContact.name.givenName` |
| `lastName` | `ApplePayPaymentContact.familyName` | `PKContact.name.familyName` |
| `billingAddress.countryCode` | `ApplePayPaymentContact.countryCode` | `PKContact.postalAddress.isoCountryCode` |
| `billingAddress.streetLine1` | `ApplePayPaymentContact.addressLines[0]` | The first line of `PKContact.postalAddress.street` |
| `billingAddress.streetLine2` | `ApplePayPaymentContact.addressLines[1]` | The second line of `PKContact.postalAddress.street` |
| `billingAddress.stateCode` | `ApplePayPaymentContact.administrativeArea` | `PKContact.postalAddress.state` |
| `billingAddress.city` | `ApplePayPaymentContact.locality` | `PKContact.postalAddress.city` |
| `billingAddress.zipCode` | `ApplePayPaymentContact.postalCode` | `PKContact.postalAddress.postalCode` |

- `userIp` must be the same address you sent with the quote: the provider priced the quote for
  that address. Another address is refused (`user_ip_mismatch`).
- `email` must be the same address you sent with the transaction (letter case and spaces around
  it aside): the payment provider gets this email with the payment.
  Another email is refused (`email_mismatch`) before anything is sent to the provider.
- No amount, currency or wallet: the quote fixed them, and any such key is refused.

Rheon submits the payment to the provider at most once, under its transaction id, and answers
the transaction once it has accepted your submission. It never makes a second call for the same
payment: when the outcome is not known, it looks the payment up by its id. Rheon keeps the token,
the payer's data and the email for this payment only.

**5. Follow the status** in the answer, then poll `GET /v1/transactions/{id}` until it is
`completed`, `failed` or `manual_review`:

| `status` | What it means, and what you do |
| --- | --- |
| `processing` | The payment was submitted and is in progress, or paid and the crypto is on its way. It is not proof that the money was taken or the crypto delivered. Keep polling. |
| `action_required` with an `open_url` step | The user has to verify their identity first, see below. |
| `completed` | The crypto was sent to the user's wallet. `deliveredAmount` is what was sent, and `deliveryProof` has the `chain` and the `transactionHash` of the transfer. It can differ from `expectedDeliveredAmount`, the quote's estimate, which never changes. |
| `manual_review` | The payment needs a check by Rheon: the crypto could not be sent after the payment, something in the payment does not match the quote, or a second payment was made for the same transaction. Rheon resolves it. Tell the user the payment is being checked, and do not ask them to pay again. |
| `failed` | The payment was refused, declined or cancelled. A `failureReason` that starts with `create_new_quote` means: take a new quote. |
| `expired` | The time ran out: the token came after `expiresAt`, or the user did not verify in time. On a route with KYC before the payment, `expired` with a `failureReason` that starts with `provider_kyc_required` means the provider still asked the user to verify at payment: take a new quote, see [Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment). This is not always the end: a payment that arrives late moves the transaction on, to `processing` when Rheon can count it as this payment (the original Apple Pay payment, or the new payment of a user in the US that matches the quote exactly), or to `manual_review` when it cannot (the user's money may already be taken). Do not offer a new payment for the same order straight away: read the transaction again first, and contact Rheon if it moved to `manual_review`. |
| `unknown` | The provider did not answer the payment in time, and the payment may have been taken. Rheon looks the payment up by its id without submitting it again; when it finds the payment, the transaction follows its status. Close the Apple Pay sheet as submitted, never as a failure (see step 4), show a waiting screen and keep polling until the status changes. Never show "failed, try again", and never start a new payment or a new quote for this user while it reads `unknown`: the user could pay twice. If Rheon cannot establish the outcome, the transaction can stay `unknown` until Rheon checks it: contact Rheon support. |

`completed` and `failed` are final: a transaction never leaves them. `expired` is not: a payment
that arrives late moves the transaction to `processing` when Rheon can count it as this payment,
or to `manual_review`, where Rheon checks it, when it cannot. So read an
expired transaction again before you tell the user it is over or offer a new payment for the
same order. You read the status; a [webhook](https://docs.rheon.io/integration/ai/integration/webhooks.md) can tell you when
to read it again. `instructions` holds a step only in
`action_required` (the sheet, or the verification page below). In every other status it is
null, so a payment that is in progress, done or ended never shows its step again, and the user
is never asked to pay twice.

## When you verify users: share their KYC

When the route's `kyc.mode` is `partner_kyc` in [your config](https://docs.rheon.io/integration/ai/integration/config.md), the provider
verifies the user from the KYC you already did, so the user can pay without a verification
step. The provider takes the share token only during the user's payment, so Rheon
keeps it on the customer and passes it on during the quote. The steps of the payment above do
not change.

1. **Send the share token on the customer**, as in
   [Share your KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md#share-your-kyc): `identity` with the route's
   `kyc.shareToken.target` and `identity.termsAccepted` `true` (the user accepted the provider's
   terms in your UI), and the user's `contact` with `contact.firstName` and `contact.lastName`:
   the provider needs both names for a user it does not know yet. For an existing customer,
   send it with `POST /v1/customers/{id}/identity`, with `termsAccepted` `true`, as in
   [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md).
2. **Send it close to the payment.** A share token lives 20 minutes by default and works once.
   Rheon sends it only within 18 minutes of receiving it. An older token is not sent: the user
   then verifies on the provider's page during the payment, as below. So generate the token
   when the user starts the payment, and when the user comes back later, send a fresh token
   without `contact` with `POST /v1/customers/{id}/identity` before the quote. A fresh token
   replaces a token that was never sent.
3. **Use the same email everywhere.** The token's email in your identity verification service
   must be the customer's `contact.email`. Send that same email on the quote and on the
   transaction. A quote with another email is priced as usual, and the token is not sent (on a
   route with KYC before the payment it is refused instead, see
   [below](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment)). A
   transaction with another email than its quote answers `400 invalid_request` with
   `details.reason` `email_mismatch`, and nothing is stored.
4. **Quote, create the transaction and send the Apple Pay token** as in
   [Pay with Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md#pay-with-apple-pay). When the provider says the
   payment needs full verification, Rheon passes the share token on during the quote, then
   reads the user's verification status. When the provider confirms the user is verified, the
   payment goes through without a verification step. The provider receiving the token is not
   enough by itself: until the status says verified, the payment can still ask the user to
   verify.

**When the token was already used.** A share token works once. When the provider answers that
it already used this token, Rheon reads the user's verification status at the provider once,
and that status decides:

- The user is already verified: the payment goes through without a verification step,
  `shareToken.status` reads `accepted` and the identity entry's `state` reads `verified`.
- The user's verification failed: the quote is refused, as below, `shareToken.status` reads
  `failed` and the identity entry's `state` reads `rejected`.
- The user's verification is not finished: the payment asks the user to verify on the
  provider's page, and `shareToken.status` reads `not_usable`.
- The status could not be read: the quote is priced as usual, and `shareToken.status` stays
  `sent`. The payment asks the user to verify on the provider's page when the provider still
  needs it, and the next quote for this customer reads the status again. Do not send the same
  token again.

**While the provider has not decided.** Once the token was sent, while `shareToken.status` reads
`sent`, `under_review` or `not_finished`, every Apple Pay quote for this customer reads the
user's verification status at the provider once more, at any amount, also below the provider's
full verification amount: the provider can stop asking for full verification once it verified
the user. When the provider verified the user, `shareToken.status` turns `accepted` on that
quote. When the user's verification failed, the quote is refused with `400 no_route`,
`details.reason` `not_available_for_user` and `partnerCode` `provider_kyc_failed`, and
`shareToken.status` reads `failed`. When the status cannot be read, the quote goes on as before
and `shareToken.status` stays as it was.

Where the share stands is on the customer: `shareToken.status` on the identity entry, see
[Identity status](https://docs.rheon.io/integration/ai/integration/identity-status.md#the-share-token-on-native-apple-pay). The entry's
`state` follows the provider's answer: `verified` (`nextAction` `none`) once the share is
`accepted`, and `rejected` (`nextAction` `contact_support`) once it is `failed`. Every other
answer leaves the `state` as it was.

What can still happen:

- The provider has its own extra questions for the user, its review is not finished, or it
  could not use the share: the payment asks the user to verify on the provider's page, as in
  [When the user has to verify their identity](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-the-user-has-to-verify-their-identity).
  The user answers the extra questions there.
- The provider's verification of the user failed: the quote is refused with `400 no_route` and
  `details.reason` `not_available_for_user`. No quote and no transaction are created, and
  nothing is charged. The customer's `shareToken.status` reads `failed` and the identity entry's
  `state` reads `rejected` with `nextAction` `contact_support`: that is how you tell this case
  apart. Every later quote for this user answers `422 identity_required` with `nextAction`
  `contact_support`, before any call to the provider. The user cannot pay on this route. Offer
  another route.
- The provider rejected the user after the transaction was created, for example when another
  quote for the same customer read the failed verification: the Apple Pay token is refused with
  `422 identity_required`, and the identity entry in `details` reads `state` `rejected` with
  `nextAction` `contact_support`. Nothing is sent to the provider and nothing is charged. The transaction ends `failed` with a `failureReason` that
  starts with `contact_support`. Offer another route.
- Users in the EEA, the UK or whose country is not known get no native Apple Pay quote, so their
  token is neither kept nor sent.

## Routes with KYC before the payment

This part is for a route whose `kyc.mode` is `partner_kyc`. With KYC before the payment, a
native Apple Pay quote asks the provider about the user's KYC before it is priced. It is a
setting of one route: it is off by default and Rheon turns it on per route.
Every other route works as before, as described above. Your config does not
show this setting: ask Rheon which of your routes have it.

**Contact-only customers.** If this route advertises `kyc.onboarding` as `contact_only`,
follow [Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding).
The quote registers or signs in the user without a share token, obtains their own rate and
verification requirements, and checks current verification status on every quote, even
without a token or below the full verification amount. An unreadable status cannot produce
a price. The provider may allow an eligible non-US user to pay without full verification,
or require questionnaires or a first share token. Eligibility and cumulative usage belong to
the provider, not a guaranteed per-payment allowance. Existing route limits, country blocks
and payment stops still apply. Proceed only from a priced quote; the provider can still
refuse payment later. A recorded rejection stops later quotes, new tokens and payment from
an earlier quote or transaction, even if the earlier share was accepted.

On such a route the quote asks the provider about the user's KYC before it prices anything. Send
the quote as in [Pay with Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md#pay-with-apple-pay), with `email`,
`destination.walletAddress`, `userIp` and `country`. Rheon asks the provider for this user's own
price. For token-first customers, it reads the user's verification status at the provider when
the provider needs full verification or when a token sent earlier is not decided yet (at any
amount); contact-only customers always get that read as described above. Rheon passes the
kept share token on at most once, only after that read. The quote
is priced only when the provider asks the user no questionnaire (or no longer asks one the user
answered), and either it needs no full verification for this user (outside the US) or its status read in this
quote says the user's verification is complete. A priced quote says `checks.kyc` `not_required`.

Otherwise the answer is `422 identity_required` with one next step, in the same shape as for a
customer that is not ready (see
[When the customer is not ready](https://docs.rheon.io/integration/ai/products/quote.md#when-the-customer-is-not-ready)): `status`,
`checks.kyc`, `missing`, `nextAction` and `identity` in `details`. Nothing is priced or stored.

| `nextAction.type` | `status` | What it means, and what you do |
| --- | --- | --- |
| `provide_data` | `action_required` | The provider asks the user a questionnaire. Answer the data requests in `dataRequestIds` and submit them with the user's `email` and `userIp`, as below, then quote again. Always use the `dataRequestIds` of the latest quote. |
| `provide_share_token` | `action_required` | Full verification is needed for a contact-only customer, the kept token passed its time, was not kept because `termsAccepted` was not `true`, or the provider needs the user's names for a new user. Send the first or a fresh token with `POST /v1/customers/{id}/identity` and the fields in `missing`, as in [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md#native-apple-pay-send-it-close-to-the-payment), then quote again. |
| `provide_ssn` | `action_required` | A user in the US, on a US IP address, below the provider's light verification limit, on a route with SSN light KYC. Send the user's SSN once, as in [US users: SSN light KYC](https://docs.rheon.io/integration/ai/products/apple-pay.md#us-users-ssn-light-kyc), then quote again. |
| `wait_for_review` | `pending` | The provider is still checking the user, or Rheon is delivering the user's answers to a questionnaire (the data request is `submitting`). Quote again every 5 seconds for up to 2 minutes: each quote reads the provider again. |
| `contact_support` | `unavailable` | The user cannot pay with Apple Pay on this route now. Show that and offer another route. |

`provide_data`, `provide_ssn` and `wait_for_review` come with no `partnerCode`. `provide_share_token`
comes with one only when the provider refused the token because the user's identity document or
proof of address is no longer current: `share_token_documents_outdated`. Verify the user again on
your side, send a fresh share token, then quote again. With `contact_support`,
`error.partnerCode` usually says why:

- `provider_kyc_failed`: the provider's verification of this user failed, learned on an earlier
  quote, before or after the token was sent.
- `provider_kyc_not_possible`: the provider's verification is not finished after the token was
  sent, and a new token would be refused. Also a user the provider opened at `POST /v1/customers`
  with the token, when a card route shares the connection, and the provider's sign-in now asks a
  name for that user that Rheon cannot send. And a user whose token already went out on a card
  quote: the provider can hold a separate user for Apple Pay, not verified yet even when the card
  one is, see [Identity status](https://docs.rheon.io/integration/ai/integration/identity-status.md#the-share-token-on-native-apple-pay).
- `provider_kyc_status_unknown`: the provider's status could not be read for 30 minutes after
  the token was sent.
- `share_token_not_possible`: no token was kept for this user and none can be, for example no
  share, or an email longer than the provider takes.
- `provider_light_kyc_not_supported`: a user in the US, by declared country or IP, without full
  verification, on a route without SSN light KYC.
- `provider_questionnaire_repeated`: the provider asked the same questionnaire again after the
  user answered it. Every quote for this user answers this for 24 hours, then the next quote asks
  the provider again.
- `provider_questionnaire_not_supported`: the provider asks a question Rheon cannot show. This
  does not end with time.
- `provider_questionnaire_required`: a fallback, when the provider asks a questionnaire Rheon
  cannot pass on to you on this route.

`contact_support` can also come without `error.partnerCode`, for example when this customer's
KYC cannot go through a share token. Handle it the same way: offer another route, or contact
Rheon with the `customerId`.

**When the provider asks a questionnaire.** The quote answers `provide_data` with the customer's
data request in `nextAction.dataRequestIds`, and the customer's identity entry in `details`
lists it too. Read it with `GET /v1/data-requests/{id}`, collect the answers in your UI, send
them with `POST /v1/data-requests/{id}/responses` and submit with
`POST /v1/data-requests/{id}/submit`, with the same `email` as the quote and the user's
`userIp`. The questions, the answers and the refusals are in
[Data requests](https://docs.rheon.io/integration/ai/integration/data-requests.md#native-apple-pay-questionnaires). Then quote again:

- While Rheon delivers the answers, the quote answers `wait_for_review`.
- Once the provider no longer asks, the quote goes on and the request is `closed`.
- When the provider refused an answer, or asks again for an answer it never got, the quote
  answers `provide_data` again with the same request, back to `action_required`.
- When the provider gave no answer to the delivery, the request stays `in_review` and Rheon does
  not send it again: the next quote asks the provider whether it still needs it.
- When the provider asks the same questionnaire again after it got the answers, the request is
  `blocked` and the quote answers `contact_support` with `provider_questionnaire_repeated` for 24
  hours. A questionnaire Rheon cannot show answers `contact_support` with
  `provider_questionnaire_not_supported` and its request is `blocked` for good. Offer another
  route.

**When the provider's verification fails, that is final for this user.** The quote that learns
it answers `400 no_route` with `details.reason` `not_available_for_user` and `partnerCode`
`provider_kyc_failed`. Every later quote for this user then answers `422 identity_required` with
`contact_support` and `provider_kyc_failed`, at any amount, also below the provider's full
verification amount, before any provider call. The customer's identity entry reads `state`
`rejected` with `nextAction` `contact_support`, whether the provider said so before or after a
token was sent; after a token was sent, its `shareToken.status` also reads `failed`. Do not send
a new token: offer another route.

Other answers on such a route:

- `400 invalid_request` with `details.reason` `email_mismatch`, before any provider call: the
  quote's `email` is not the email the customer's share token came with. Send that email. For a
  customer with no share token nothing is compared.
- `400 invalid_request` with `retry.action` `fix_request`: the provider's limits for this user
  refuse the amount. Quote a smaller amount; the same amount is refused again.
- `502 upstream_error` with `retry.safe` `true`: the provider did not answer one of these steps,
  or the token was sent and the provider's answer cannot be read yet (at most 30 minutes after
  the send). Quote again.
- In the sandbox, a route set to Rheon's test price refuses every quote while this check is on,
  with `400 no_route` and `partnerCode` `flow_not_available`: the test price never asks the
  provider, so it cannot run the KYC step.

`GET /v1/routes/{id}/readiness` on such a route answers from what Rheon last knew, without
calling the provider: `contact_support` for a user whose verification failed or a blocked data
request, `provide_data` for an open data request, `wait_for_review` while a data request is
`submitting` or `in_review` or the token is in review, `provide_share_token` with `missing` for a token that passed its time or was
not kept because `termsAccepted` was not `true`, and otherwise `unknown` with no next step. Only
a quote reads the provider, so `pending` there means: quote again.

### US users: SSN light KYC

In the sandbox only for now, Rheon can switch SSN light KYC on for a route with KYC before the
payment. Your config does not show it: ask Rheon. On such a route a user in the US, on a US IP
address and below the provider's light verification limit, verifies with their Social Security
number instead of full verification. Every other user, and every other route, works as above.

**Step 1. The quote asks for the SSN**

The quote answers `422 identity_required` with `status` `action_required`, `checks.kyc`
`required` and `nextAction`
`{"type": "provide_ssn", "target": "...", "endpoint": "POST /v1/customers/{id}/identity/ssn"}`.

**Step 2. Send the SSN once**

`POST /v1/customers/{id}/identity/ssn` with `target` (the quote's `nextAction.target`),
`routeId`, the same `email` as the quote, the user's real `userIp`, `country` `US`,
`firstName`, `lastName`, `dateOfBirth` (YYYY-MM-DD), `ssn` (9 digits, dashes allowed) and
`address` with `line1`, optional `line2`, `city`, `state` (such as `US-TX`) and `postalCode`.
The answer is `200` with the customer; its identity entry's `ssnCheck.status` says where the
check stands. The SSN, birth date, address and names are sent to the provider once and never
stored, logged or returned.

**Step 3. Quote again**

While `ssnCheck.status` is `under_review` the quote answers `wait_for_review`. Once it is
`passed`, the quote is priced. When it is `failed` or `not_finished`, the next quote asks for
full verification with `provide_share_token`.

| `ssnCheck.status` | What it means |
| --- | --- |
| `submitted` | Sent, the provider's answer not read yet. Quote again. |
| `under_review` | The provider is reviewing it. Quote again later. |
| `passed` | Accepted. The next quote is priced. |
| `not_needed` | The provider needs no SSN check for this user. |
| `failed` | Refused (`reason` `rejected` or `failed`). It is never sent again: full verification is next. |
| `not_finished` | Not finished at the provider. Full verification is next. |
| `kyc_failed` | The user's full verification failed too. This user cannot pay on this route. |
| `needs_support` | The provider's answer stayed unreadable or in review too long. Contact Rheon with the `customerId`. |

The check is sent once per customer. Refused before anything is sent:

- `400 invalid_request` with `details.reason` `ssn_check_not_applicable`: the route has no SSN
  light KYC, or the user is not in the US or not on a US IP address.
- `400 invalid_request` with `email_mismatch` (not the email the customer's identity is bound
  to) or `user_ip_invalid` (not a public IP address), and `400` naming the field for a value in
  the wrong form. No query string is accepted.
- `409 invalid_state` with `ssn_check_in_progress`: a check for this customer is still open.
  Quote to follow it.
- `409 invalid_state` with `provider_ssn_status_unknown`: the SSN may have reached the provider
  and its answer could not be read. Never send it again: read `GET /v1/customers/{id}` later.

In the sandbox, the test SSN `000000000` goes to `under_review`, and to `passed` only when the
provider approves the test user by hand.

**When the provider still asks for KYC at payment.** Rarely, the provider changes its answer
between the quote and the payment, and asks for the user's verification when the Apple Pay
payment is sent. On a quote made on such a route, Rheon then shows no verification page:
`POST /v1/transactions/{id}/apple-pay` and `GET /v1/transactions/{id}` answer `status`
`expired`, `instructions` null and a `failureReason` that starts with `provider_kyc_required`.
The user does not pay on this transaction: take a new quote, which says the step the user needs,
if any, and pay with a new transaction.

- The transaction stays `expired`: later reports from the provider that the payment is in
  progress, held, failed or cancelled do not move it.
- If the provider takes that payment after all, the transaction moves on as any paid payment
  does, to `processing` and then `completed`, and its `failureReason` then starts with
  `late_payment_accepted`. Do not ask the user to pay again while such a transaction moves on:
  read it again before you offer a new payment for the same order.

## When the user has to verify their identity

This is the fallback, on routes without KYC before the payment (on such a route the payment
ends `expired` instead, see
[Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment)).
Some payments need the user to verify their identity with the payment provider first: on a `provider_kyc` route, or on a `partner_kyc` route when there is no share
token, the token was too old to send, the provider could not use the share, has extra questions
or has not finished its review. Then the transaction reads `action_required` with
`instructions.type` `open_url` and `purpose` `provider_kyc`:

- Open `url` for the user before `expiresAt`, for example in a new browser window on your
  website or in a browser view in your app. The user verifies on that page.
- With `paymentHold.status` `held_until` (users outside the US), the Apple Pay payment is held
  until `paymentHold.until`, and it continues after the user verifies on that page in time.
  Then the transaction moves on as above, to `completed` when the crypto is sent. When the user
  does not verify in time, the payment is cancelled and the transaction reads `expired`.
- With `paymentHold.status` `cancelled` (users in the US), the provider did not take the Apple
  Pay payment. The user verifies and then pays again on that page, under the same transaction.
  When that new payment matches the quote exactly, Rheon links it to the transaction on its own:
  the transaction moves to `processing`, then to `completed` when the crypto is sent. This also
  holds when the transaction already reads `expired`. Otherwise the transaction reads
  `manual_review` until Rheon resolves it: tell the user the payment is being checked, and do
  not ask the user to pay again.
- Either way, the result lands on the same transaction. Keep polling it, and do not show the
  Apple Pay sheet again for it.

## Who can pay with native Apple Pay

These are the payment provider's rules:

- The user pays with a Visa or Mastercard in their Apple Wallet.
- Not for users in the UK or the EEA. The user's IP address decides where they are.
- A Visa or Mastercard issued in the UK is refused, wherever the user is.
- Limits per user, counted over all their payments with the provider, converted to EUR:
  outside the US, a user without full identity verification can pay up to 700 EUR in total,
  and above that needs full verification.
- Users in the US: on a route with KYC before the payment, a user in the US without full
  verification cannot pay with native Apple Pay (`contact_support` with
  `provider_light_kyc_not_supported`, see
  [Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment)),
  unless the route has SSN light KYC (sandbox only for now), see
  [US users: SSN light KYC](https://docs.rheon.io/integration/ai/products/apple-pay.md#us-users-ssn-light-kyc).
  On other routes, when the provider asks a user in the US to verify, the payment goes as in
  [When the user has to verify their identity](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-the-user-has-to-verify-their-identity).

When the provider needs a verification for a payment, the transaction asks for it as in
[When the user has to verify their identity](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-the-user-has-to-verify-their-identity).

Rheon checks first, for each user, from the `country` and `userIp` you send with the quote.
Users whose country of residence or IP location is in the EEA or the UK, or cannot be told, get
no native Apple Pay quote: the answer is `400 no_route` with `details.reason`
`not_available_for_user`, and nothing is stored. Offer such a user another route from your
config. When the reason is the user's country and your card route can serve that user,
`details.alternativeProduct` is `card_onramp`: card checkout, which you can offer that user, see
[Pay by card](https://docs.rheon.io/integration/ai/products/card-checkout.md). A card route on the card API serves no user in the EEA
or the UK, so no alternative is named on it for those users.

A route can also refuse the users of some countries: the ISO 3166-1 alpha-2 codes in its
`blockedCountries` in [your config](https://docs.rheon.io/integration/ai/products/routes.md), empty when none. Rheon sets the list for
your route on your request. A user whose `country` is in the list gets `400 no_route` with
`details.reason` `not_available_for_user` and `partnerCode` `country_not_supported_for_route`,
before any provider call, and nothing is stored. A user whose IP location, as the provider reads
it from `userIp`, is in the list gets the same answer with `partnerCode`
`ip_country_not_supported_for_route`. For these answers there is no
`details.alternativeProduct`: no other product is offered.

A billing address in the EEA or the UK is refused at payment, before anything is sent to the
provider.

## Errors of the payment

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | On the quote: `exactMode` `exact_out` (send `exact_in`), or `details.reason` `wallet_address_invalid` (a `destination.walletAddress` that is not an address on the route's chain) or `user_ip_invalid` (a `userIp` that is not a public IP address). On the token, refused before anything is sent to the provider: `details.reason` is `billing_country_not_supported` (a billing country in the EEA or the UK), `payment_token_invalid` (a token Rheon cannot read), `payment_token_not_payment_data` (the whole token instead of the base64 of `paymentData` alone), `email_mismatch` (another email than the transaction's `email`), `user_ip_invalid` (an IP address that is not public) or `user_ip_mismatch` (another address than the quote's `userIp`). `retry.action` is `create_new_quote`, and the transaction ends `failed`. Take a new quote: every new Apple Pay authorization needs a new quote. |
| 400 `no_route` | On the quote: the route is not offered to this user (`details.reason` `not_available_for_user`). This includes a user whose verification at the provider failed, and a user whose country or IP location is in the route's `blockedCountries` (`partnerCode` `country_not_supported_for_route` or `ip_country_not_supported_for_route`). Offer another route. |
| 400 `quote_expired` | The token came after `expiresAt`. The transaction expires. `retry.action` is `create_new_quote`: take a new quote. |
| 409 `invalid_state` | With `details.reason` `not_awaiting_apple_pay` and `retry.action` `create_new_quote`: the token came after Rheon already expired the transaction. Nothing was sent to the provider. Take a new quote. |
| 409 `invalid_state` | With `details.reason` `payment_already_submitted`: a payment was already submitted for this transaction. When two submits for the same transaction arrive at the same time, the one that loses gets this answer. With `details.reason` `apple_payment_already_used`: this Apple Pay payment was submitted for another transaction. A repeat submit is refused even while the first payment's outcome is still open, and this request sent nothing to the provider. Do not send it again: read the transaction's status. |
| 422 `identity_required` | On the token: the provider rejected this customer's identity after the transaction was created. `details` carries the identity entry with `state` `rejected` and `nextAction` `contact_support`. Nothing was sent to the provider, and the transaction ends `failed` with a `failureReason` that starts with `contact_support`. Offer another route. |
| 502 `upstream_error` | On creating the transaction, for a user in the US: the US terms could not be read. Nothing was created. Send the same request with the same `Idempotency-Key` after `retry.afterMs`, while the quote is valid. |

One payment per transaction, and one transaction per Apple Pay payment. The other codes are on
[Payment errors](https://docs.rheon.io/integration/ai/concepts/payment-errors.md).
