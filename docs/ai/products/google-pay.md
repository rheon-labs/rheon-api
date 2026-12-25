# Pay with Google Pay through Rheon

> The native Google Pay flow with the Rheon API, in an Android app or on a website on any device: quote, transaction, Google Pay sheet, token and status.

With native Google Pay, your user pays with the Google Pay sheet in your Android app or on your
website, on Android phones, Apple devices and computers, and the route's crypto arrives in their
wallet. You show the sheet. Rheon prices the payment, sends it to the payment provider and keeps
its status. The API steps are the same as for [native Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md): only the
sheet and the token differ.

A native Google Pay route has `product` `google_pay_onramp` and `paymentMethod` `google_pay` in
[your config](https://docs.rheon.io/integration/ai/integration/config.md). Rheon switches it on for each partner: until then its
`availability` reads `enabled` false with `reason` `not_enabled`. Ask Rheon.
Rheon switches it on in the sandbox first, and in production once Rheon has finished its own
production setup. Use its `routeId` and `provider` exactly as the config gives them.

## The flow at a glance

```text
 You                     Rheon              Provider
 |                          |                     |
 |-1 quote (email) -------->|-- price for user -->|
 |<-- quote ----------------|                     |
 |-2 transaction ---------->|                     |
 |<-- present_google_pay ---|                     |
 |-3 Google Pay sheet       |                     |
 |-4 Google Pay token ----->|-- payment --------->|
 |-5 poll the status ------>|                     |
 |<-- processing, completed |                     |
```

The customer is created as for any route of the same `kyc.mode`, see
[Verification](https://docs.rheon.io/integration/ai/integration/verification.md). The provider verifies the user at payment when it
needs to, see [When the user has to verify](#when-the-user-has-to-verify).

## Pay with Google Pay

Every POST needs an `Idempotency-Key`, as in [Requests, retries and polling](https://docs.rheon.io/integration/ai/concepts/requests.md).

**1. Quote.** An [estimate](https://docs.rheon.io/integration/ai/products/estimate.md#native-google-pay) is optional: it shows the
provider's price with no user, before you know who pays, and does not tell whether this user gets
native Google Pay. The quote decides that. Send `POST /v1/quote` with the route's `provider` and
`routeId`, the customer
(`customerId` or your `externalId`), `exactMode` `exact_in` and `amount`, as in
[Quote](https://docs.rheon.io/integration/ai/products/quote.md). `amount` is what the user pays, in the route's `from` currency. A
native Google Pay route needs the same four fields as native Apple Pay:

| Field | What you send |
| --- | --- |
| `email` | The user's email. Send the same email on the transaction. |
| `destination.walletAddress` | The user's wallet that receives the route's crypto, on the route's chain. |
| `userIp` | The user's own public IP address, as your backend saw it. A private or other non-public address answers `400`. |
| `country` | The user's country of residence, as an ISO 3166-1 alpha-2 code. |

The provider prices for exactly that wallet and location. The quote is valid for a few minutes
only, until its `expiresAt`: show the sheet right after it. Keep the `userIp` you sent: the token
must come with the same address.

**2. Create the transaction** from the quote, with the user's email again. There is no amount
and no wallet: the quote fixed them.

```http
POST /v1/transactions
Idempotency-Key: 3a7c1e9f-5b2d-4f8a-a6c0-1d3e5f7b9c24
Content-Type: application/json

{
  "quoteId": "qte_01m3283b5c6d7e8f9g0h1j2k3m",
  "email": "user-8842@example.com"
}
```

Nothing is charged yet. The answer is `201` with the status `action_required` and
`instructions.type` `present_google_pay`: everything you need for the sheet, the same on every
platform.

**3. Show the Google Pay sheet.** Build Google Pay's `PaymentDataRequest` from `instructions`,
with exactly these values. It is the same JSON in an Android app (the Google Pay API for Android,
`PaymentsClient.loadPaymentData`) and on a website on any device (the Google Pay API for web,
`PaymentsClient.loadPaymentData` of Google's pay.js library).

| In `instructions` | In Google Pay's `PaymentDataRequest` |
| --- | --- |
| `environment` | The environment of the `PaymentsClient`: `TEST` in the sandbox, `PRODUCTION` in production |
| `merchantId` and `merchantName` | `PaymentDataRequest.merchantInfo.merchantId` and `PaymentDataRequest.merchantInfo.merchantName` |
| `amount` and `currency` | `PaymentDataRequest.transactionInfo.totalPrice` and `PaymentDataRequest.transactionInfo.currencyCode`, with `TransactionInfo.totalPriceStatus` `FINAL` |
| `merchantCountryCode` | `PaymentDataRequest.transactionInfo.countryCode` |
| `allowedAuthMethods` and `allowedCardNetworks` | The one `PaymentDataRequest.allowedPaymentMethods` entry of type `CARD`: its `PaymentMethod.parameters.allowedAuthMethods` and `PaymentMethod.parameters.allowedCardNetworks` |
| `protocolVersion` and `publicKey` | That entry's `PaymentMethod.tokenizationSpecification`: type `DIRECT`, with `TokenizationSpecification.parameters.protocolVersion` and `TokenizationSpecification.parameters.publicKey` |
| `termsLinks` | Show each link with its `name`. The user must see and accept these terms before paying. |
| `expiresAt` | Send the token before this time. A late token answers `400 quote_expired`: take a new quote. |
| `submit` | Where to send the token: `POST` to `submit.path`. |

- Also set `PaymentDataRequest.emailRequired` to true, and on the `CARD` method
  `CardParameters.billingAddressRequired` to true with `BillingAddressParameters.format` `FULL`: the payment needs the user's email, name and billing
  address.
- Google shows the user the cards these values allow.
- Show the sheet only while the transaction is `action_required` with `present_google_pay`.

**4. Send the token.** When the user authorizes the payment, send what the sheet returned, the
`PaymentData`, mapped as in the table below:

```http
POST /v1/transactions/txn_01m3283c7d8e9f0g1h2j3k4m5p/google-pay
Idempotency-Key: 7d2b4f6a-8c1e-4a3b-9d5f-0e2c4a6b8d31
Content-Type: application/json

{
  "paymentToken": "{\"signature\":\"MEQCIH6Q...\",\"intermediateSigningKey\":{...},\"protocolVersion\":\"ECv2\",\"signedMessage\":\"...\"}",
  "email": "user-8842@example.com",
  "firstName": "Alex",
  "lastName": "Taylor",
  "billingAddress": {
    "countryCode": "CA",
    "streetLine1": "1 Main St",
    "streetLine2": "Unit 4",
    "stateCode": "ON",
    "city": "Toronto",
    "zipCode": "M5V 2T6"
  },
  "userIp": "24.48.0.1"
}
```

| Rheon field | From Google Pay's `PaymentData` |
| --- | --- |
| `paymentToken` | `PaymentData.paymentMethodData.tokenizationData.token`, exactly the string Google returned. Do not parse, re-encode or base64 encode it. |
| `email` | `PaymentData.email` |
| `firstName` and `lastName` | `Address.name` of the billing address (`PaymentData.paymentMethodData.info.billingAddress`), split at its last space |
| `billingAddress.countryCode` | `Address.countryCode` |
| `billingAddress.streetLine1` | `Address.address1` |
| `billingAddress.streetLine2` | `Address.address2` and `Address.address3`, joined with a space (optional) |
| `billingAddress.stateCode` | `Address.administrativeArea` (optional) |
| `billingAddress.city` | `Address.locality` |
| `billingAddress.zipCode` | `Address.postalCode` |

The token above only shows the shape: a real one comes from the sheet and cannot be made by hand.

- `userIp` must be the same address you sent with the quote. Another address is refused
  (`user_ip_mismatch`).
- `email` must be the same address you sent with the transaction (letter case and spaces around
  it aside). Another email is refused (`email_mismatch`) before anything is sent to the provider.
- No amount, currency or wallet: the quote fixed them, and any such key is refused.

Rheon submits the payment to the provider at most once, under its transaction id. When the
outcome is not known, it looks the payment up by its id and never sends it again. Rheon keeps the
token, the payer's data and the email for this payment only.

**5. Follow the status** in the answer, then poll `GET /v1/transactions/{id}` until it is
`completed`, `failed` or `manual_review`. The statuses and what you do in each are the same as
for native Apple Pay, see [Pay with Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md#pay-with-apple-pay), step 5.
When the answer is `unknown`, the payment may have been taken: show a waiting screen and keep
polling, and never start a new payment or quote for this user while it reads `unknown`.

## When the user has to verify

When the provider needs the user to verify their identity for this payment, the transaction reads
`action_required` with `instructions.type` `open_url` and `purpose` `provider_kyc`. Open `url`
for the user before `expiresAt`, as in
[When the user has to verify their identity](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-the-user-has-to-verify-their-identity).
The result lands on the same transaction: keep polling it, and do not show the Google Pay sheet
again for it.

## Who can pay with native Google Pay

Rheon checks first, for each user, from the `country` and `userIp` you send with the quote.
Users whose country of residence or IP location is in the EEA, the UK or the US, or cannot be
told, get no native Google Pay quote: the answer is `400 no_route` with `details.reason`
`not_available_for_user`, and nothing is stored. Offer such a user another route from your
config. When the reason is the user's country and your card route can serve that user,
`details.alternativeProduct` is `card_onramp`: card checkout, see
[Pay by card](https://docs.rheon.io/integration/ai/products/card-checkout.md). Rheon offers no card route on the card API to users in the
EEA, the UK or the US, so no alternative is named on it for those users. A route's own `blockedCountries` apply
as for native Apple Pay.

A billing address in the EEA or the UK is refused at payment, before anything is sent to the
provider.

## Errors of the payment

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | On the token, refused before anything is sent to the provider: `details.reason` is `billing_country_not_supported`, `payment_token_invalid` (not a Google Pay `DIRECT` token as Google returned it), `email_mismatch`, `user_ip_invalid` or `user_ip_mismatch`. `retry.action` is `create_new_quote`, and the transaction ends `failed`. Take a new quote. With `details.reason` `product_mismatch`: a Google Pay transaction sent to `POST /v1/transactions/{id}/apple-pay`, or an Apple Pay one sent here. Nothing was sent; use the transaction's `submit.path`. |
| 400 `no_route` | On the quote: the route is not offered to this user (`details.reason` `not_available_for_user`). Offer another route. |
| 400 `quote_expired` | The token came after `expiresAt`. The transaction expires. Take a new quote. |
| 409 `invalid_state` | A payment was already submitted for this transaction, or the transaction no longer waits for a payment. Do not send it again: read the transaction's status. |

One payment per transaction, and one transaction per Google Pay token. The other codes are on
[Payment errors](https://docs.rheon.io/integration/ai/concepts/payment-errors.md).
