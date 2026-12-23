# Cash out crypto to a card

> Card cash-out: quote, transaction, the provider's cash-out page, the crypto send and the payout to the user's card.

With card cash-out, your user sells crypto and the money is paid out to their own card. The
user enters the card on the payment provider's own page, which then shows where to send the
crypto. Rheon gives you the link to that page, watches the crypto arrive and keeps the status.

A card cash-out route has `product` `card_offramp` and `paymentMethod` `card_payout` in
[your config](https://docs.rheon.io/integration/ai/integration/config.md), with the crypto in `from` and the payout currency in `to`.
Rheon switches it on for each partner: until then its `availability` reads `enabled` false with
`reason` `not_enabled`. Ask Rheon. Use its `routeId` and `provider` exactly as the config gives
them.

Card cash-out serves sellers outside the EEA, the UK and the US. A quote for a seller whose
`country` is there answers `400 no_route` with `details.reason` `not_available_for_user`, and
nothing is stored.

## The flow at a glance

```text
 You                       Rheon                 Provider
 |-1 quote (email) ---------->|-- sell price ------->|
 |<-- quote, indicative ------|                      |
 |-2 transaction ------------>|-- sign the user in ->|
 |<-- action_required --------|                      |
 |   open_url, card_payout_setup                     |
 |-3 open the url; the user enters the card -------->|
 |-4 poll: action_required, send_crypto              |
 |-5 the user sends exactly amount to address ------>|
 |-6 poll: processing, completed (paid to the card)  |
```

## The customer

Card cash-out needs a customer, as in [Create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md), with
an account at the route's provider. The route's `kyc.mode` in your config says how the user is
verified, as for [card checkout](https://docs.rheon.io/integration/ai/products/card-checkout.md#the-customer). A customer without an
account at the provider is not quoted: the quote answers `422 identity_required` with the next
step.

## Price it

Every POST needs an `Idempotency-Key`, as in [Requests, retries and polling](https://docs.rheon.io/integration/ai/concepts/requests.md).

```http
POST /v1/quote
Idempotency-Key: 6c1d8e2f-3a4b-4c5d-9e6f-7a8b9c0d1e2f
```

```json
{
  "provider": "<provider from your config>",
  "routeId": "<routeId from your config>",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "exactMode": "exact_in",
  "amount": "50.000000",
  "email": "user-8842@example.com"
}
```

- `amount` is the crypto your user sells, in the route's `from` token.
- `email` is the user's email: the provider signs the user in with it. Rheon uses it for this
  request only and keeps it nowhere.
- The quote answers `indicative: true`: the provider prices the cash-out on its own page, so
  `expectedDeliveredAmount` (the net payout to the card) and `totalFee` are its estimate for
  this user now. What was paid out comes from the transaction.

## Create the transaction

```http
POST /v1/transactions
Idempotency-Key: 0d2e4f6a-8b1c-4d3e-9f5a-6b7c8d9e0f1a
```

```json
{
  "quoteId": "qte_01m3283n2p3q4r5s6t7u8v9w0x",
  "source": { "walletAddress": "<the wallet the user sends the crypto from>" },
  "email": "user-8842@example.com"
}
```

- `source.walletAddress` is the wallet the user sends the crypto from. If the cash-out fails on
  the provider's side, the provider returns the crypto there.
- `email` must be the customer's email.
- Nothing moves here. The answer is `action_required` with `instructions` `open_url`, purpose
  `card_payout_setup`: open its `url` for your user before its `expiresAt` (at most one hour).
  The page takes the card the money goes to.

## Send the crypto

Once the provider accepted the user's cash-out, the transaction shows the next step, still in
`action_required`: `instructions` of type `send_crypto` with an `address`, an `amount` and an
`expiresAt`. Your user sends exactly `amount` to `address` in one transfer from the source
wallet, before `expiresAt`.

Each step is shown only before its own `expiresAt`, never after, even while `status` is still
`action_required`. In every other status `instructions` is null, so the user is never asked to
send twice. `receivedAmount` shows the crypto that reached the deposit address, as Rheon read it
on chain.

## Statuses

| `status` | Meaning |
| --- | --- |
| `action_required` | The user opens the provider's page, then sends the crypto. |
| `processing` | The crypto arrived; the provider is paying out to the card. |
| `completed` | Paid to the card: `deliveredAmount` is the net amount paid, and `deliveryProof` has `type` `card_payout` with the provider's `reference`. |
| `failed` | `failureReason` `payout_failed`: the crypto was received and the provider reported the cash-out as failed, so nothing was paid out. Rheon's team follows it up; do not ask the user to send again. |
| `expired` | `failureReason` `user_did_not_start` (no cash-out started in time) or `no_crypto_received` (no crypto arrived within 6 hours). |
| `refunding`, `refunded` | The crypto is on its way back, or came back, to the source wallet: see `returned`. |
| `manual_review` | `failureReason` `provider_outcome_disputed`: the provider's records disagree about this money. Rheon paid nothing out. |

`completed` is the only certain end of a card cash-out. `failed`, `expired` and `refunded` can
still move to `manual_review` later, when the provider reports that it paid the card or a send
made inside the window is found later. Keep showing the latest status, and read the transaction
again whenever you show it.

`totalFee` is the quoted fee; the fee on the actual payout can differ, for example when the user
sent another amount.

## When the money does not match

`fundsNotice` tells you when crypto arrived that the cash-out could not pay out:

- `funds_after_cash_out_window`: crypto reached the deposit address after the cash-out ended.
  It was not paid out; the provider added it to the user's account with the provider, and the
  user can withdraw it from there.
- `extra_crypto_received`: more crypto arrived than the one transfer the cash-out paid out. The
  extra was not paid out and is not returned automatically.
- `crypto_return_unconfirmed` and `crypto_partly_returned`: a return to the user is not
  confirmed yet, or only part came back.
- `provider_records_disagree`: the provider's records contradict each other.

Rheon's team follows up each of these until its notice is `resolved`. Never ask the user to send
again.

## Errors of the payment

| Answer | Why | What to do |
| --- | --- | --- |
| `422 identity_required` on the quote | The customer has no account at the provider yet, or must verify. | Follow `details.nextAction`. |
| `400 invalid_request` on the create | The email does not sign in the customer's own account at the provider. Nothing was stored. | Send the customer's own email. |
| `400 quote_expired` | The quote ran out or made a transaction already. | Take a new quote. |
| `502 upstream_error` | The provider did not answer the sign-in. Nothing was stored; the quote stays usable. | Retry with the same `Idempotency-Key`. |

See [Payment errors](https://docs.rheon.io/integration/ai/concepts/payment-errors.md) for the errors every payment shares.
