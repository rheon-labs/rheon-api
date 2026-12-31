# Send a share token

> The first share token for a customer created without identity, or a new one when the provider asks.

On a `partner_kyc` route, `POST /v1/customers/{id}/identity` shares the user's KYC with
one identity target. Send
it in two cases only:

- the customer has no identity entry for that target yet, such as `identity: []` after you
  created it with `externalId` alone: the first share;
- `nextAction.type` is `provide_share_token`: a new share for the `target` it names.

Generate each token in your own identity verification service for the provider named in `target`. KYC sharing
with that provider is set up once between your account there and the provider's: Rheon
introduces you, and does not give you a recipient id. See
[Share your KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md#share-your-kyc).

In the examples, "target_from_config" stands for a `target` from `identityTargets` in
`GET /v1/config`: send the one your config lists.

## Which tokens

Send an applicant share token: a token your identity verification service makes for one of
your verified applicants, with the provider as its recipient. In the sandbox these start
`_act-sbx-`. Rheon passes `shareToken` to the provider exactly as you send it and does not check
its format, so the provider decides whether it accepts a token.

On native Apple Pay and Google Pay, a share verifies the user fully only when the applicant has
an approved identity document check and an approved liveness check, and the applicant's email is
the customer's `contact.email`. A share without them leaves the provider to verify the user
during the payment.

A token made from your user's own reusable identity account, which starts `_act-snsId-`, is not
confirmed with any provider yet. Do not build on one before Rheon confirms it for your target.

## The first share

For a customer created through
[Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding), wait for the
quote's `provide_share_token` step. Names, consent and email are already kept: send `provider`,
`target` and `shareToken`, without `contact`, as in the body under A new share token below,
then quote again. Send additional fields only when the response's `missing` asks for them;
any supplied contact must keep the bound email. A new token cannot reset a rejected user.

Otherwise, the provider has no account for the user yet, so send the same `contact` as when you
[create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md#share-your-kyc) with the token, with the
fields the target lists in `requiredContactFields`. Only some providers use
`contact.employmentStatus`: send it when the target lists it, and sending it anyway is fine.

```http
POST /v1/customers/{id}/identity
Idempotency-Key: 3f8b1c2d-6e4a-4b9f-8c7d-1a2e3f4b5c6d
Content-Type: application/json

{
  "provider": "sumsub",
  "shareToken": "_act-sbx-...",
  "target": "target_from_config",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com",
    "country": "GB",
    "employmentStatus": "employed"
  }
}
```

## A new share token

When `nextAction.type` is `provide_share_token`, generate a new token for the same user and
send it without `contact`:

```http
POST /v1/customers/{id}/identity
Idempotency-Key: 9d2e7a40-1b3c-4f6e-8a5d-2c7b9e0f1a36
Content-Type: application/json

{
  "provider": "sumsub",
  "shareToken": "_act-sbx-...",
  "target": "target_from_config"
}
```

## Which body: with or without `contact`

`target` is required. Leave out `contact` when the customer already has an account at the
provider: a `contact` then answers `400 invalid_request` with `details.reason`
`contact_not_accepted`. If the answer is `400 invalid_request` with `details.reason`
`contact_required`, the account does not exist yet (for example, Rheon could not open it the
first time): send the request again with a new key and a complete `contact` object, the same
fields as when you [create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md#share-your-kyc).
`details.missingFields` lists the contact fields that target needs, the same as its
`requiredContactFields` in your config. A first share whose `contact` lacks
`contact.firstName`, `contact.lastName`, `contact.email` or `contact.country` is refused by the
request check: `400 invalid_request`, with the field in `details.issues`. Only some providers
use `contact.employmentStatus`: a `contact` without it, where the target lists it, answers
`400 invalid_request` with it in `details.missingFields`. Either way nothing is stored.

## The answer

The answer is `202` with the customer, the same body as `GET /v1/customers/{id}`. Its identity
usually reads `pending`; until the new share settles it can still read `needs_more_data` with
`provide_share_token`. Do not send another token for that: keep polling, and use a new
`Idempotency-Key` only for a token the customer asks for after this one is settled. Other
answers:

- `409 idempotency_conflict` with `"safe": true` in `retry`: a share for this customer is still
  running, and nothing was sent. This answer is not kept for the key: poll the customer, and
  if it then still asks for a token, send the same request again with the same key.
- `400 invalid_request`: the provider is still reviewing the last share. Wait for the decision.
- `400 invalid_request` with `details.reason` `share_token_already_used`: Rheon already sent this
  same token to the provider for this customer and target. A share token works only once:
  generate a new one for the same user and send it with a new `Idempotency-Key`. Nothing was
  sent or stored.
- `400 invalid_request` with `details.reason` `share_token_not_accepted`: the target's provider
  takes a share token only when it opens the customer's account, and that account is already
  open, or the token kept for native Apple Pay was already sent or answered. Do not send another
  token for this target: follow the customer with `GET /v1/customers/{id}`. Nothing was sent
  or stored.
- `403 permission_denied` with `details.stage` `onboarding`: your key cannot use that target,
  see [your config](https://docs.rheon.io/integration/ai/integration/config.md). Nothing is stored.
- `422 identity_required`: the customer is `rejected`.
- A customer that is already `verified` answers `202` with its current state when you send the
  token without `contact`, and nothing is sent.

In the sandbox, a placeholder token such as `_act-sbx-...` is still accepted with `202`: the
provider refuses the share, and shortly after the identity shows `needs_more_data` with
`provide_share_token`. Use it to test your resubmission path.

## Native Apple Pay: send it close to the payment

This part is for a route whose `kyc.mode` is `partner_kyc`. On native Apple Pay, the provider
takes the share token only during the user's payment. A share token lives 20 minutes by default
and works once, and Rheon passes it on only within 18 minutes of receiving it. So send the token
shortly before the user pays, with `termsAccepted` `true` and, for the first share, the user's
`contact`. When a token was kept earlier, send a fresh one without `contact`: it replaces a
token that was never sent. The token's email in your identity verification service must be the
customer's `contact.email`. See
[When you verify users](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-you-verify-users-share-their-kyc) for the whole
flow, and [Identity status](https://docs.rheon.io/integration/ai/integration/identity-status.md#the-share-token-on-native-apple-pay) for
where the share stands.

Once the token was sent, while `shareToken.status` reads `sent`, `under_review` or
`not_finished`, every Apple Pay quote for this customer reads the user's verification status at
the provider again, at any amount: it turns `accepted` once the provider verified the user, or
`failed`, and the quote is refused with `provider_kyc_failed`, when the verification failed. A card
quote with the token's email does the same on a card route where Rheon switched the share token on
(see [Card checkout](https://docs.rheon.io/integration/ai/products/card-checkout.md#a-share-token-kept-for-apple-pay-on-request)). Do
not send another token meanwhile.

If the provider refuses the token because the user's identity document or proof of address
behind it is no longer current, `shareToken.status` reads `documents_outdated` and the quote
answers `422 identity_required` with `nextAction` `provide_share_token` and `error.partnerCode`
`share_token_documents_outdated`. Verify the user again on your side, send a fresh share token
without `contact`, then quote again: the next quote passes it on once.

On a native Apple Pay route with KYC before the payment (see
[Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment)),
two things differ, and only for a partner with such a route at that provider:

- A fresh token for a token that was never sent (`shareToken.status` `kept_for_payment` or `expired`) may
  come with the user's `contact`, so the provider gets the names of a new user. Its
  `contact.email` must be the email of the kept token, else `400 invalid_request` with
  `details.reason` `email_mismatch`.
- A token that was `not_kept` with `reason` `terms_not_accepted` can be sent again once, with
  `termsAccepted` `true` and the full `contact` with the same email, while the route still
  takes share tokens and serves the user's country (else the same refusals as a first token).
  Rheon keeps it, and the next quote passes it on.

Everywhere else these answer as above: a `contact` with a kept token answers `400 invalid_request`
with `details.reason` `contact_not_accepted`.
