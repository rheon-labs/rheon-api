# Bank on-ramp

> One bank payment: your user pays fiat, the route's crypto arrives in their wallet.

> **Note:** **In the sandbox,** you send your user's bank transfer yourself with
> `POST /v1/transactions/{id}/simulate-bank-transfer`, see [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md).

Create the transaction from the [quote](https://docs.rheon.io/integration/ai/products/quote.md), with the user's wallet on the route's chain:

```http
POST /v1/transactions
Idempotency-Key: 6d0b9f3e-2a5c-4e7d-8b1f-9c3a4e5d6f70
Content-Type: application/json

{
  "quoteId": "qte_01m3282zehrspkkjakv9k20pay",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  }
}
```

`destination.walletAddress` is the user's wallet that receives the route's crypto, on the route's
chain.
For a separately enabled sandbox bound wallet, send `destination.walletId` instead, never
both selectors. See [Wallets](https://docs.rheon.io/integration/ai/integration/wallets.md#buy-into-the-bound-wallet) for the supported
route, ownership proof and authenticated-customer requirements.
The body has no amount: the quote decides the route, the amounts and the fee. The answer is
`201` with the status `preparing` and `instructions` null: there is nothing for your user to do
yet.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "status": "preparing",
  "instructions": null,
  "deliveredAmount": null,
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "source": null,
  "deliveryProof": null,
  "statusUrl": "/v1/transactions/txn_01m3282zg0baezckbjjcdaby6z"
}
```

Store `transactionId`, then poll `GET /v1/transactions/{id}`. Once the provider accepts the transfer,
the status is `awaiting_user` and `instructions` holds the bank details for your user.
Shortened:

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "product": "bank_onramp",
  "status": "awaiting_user",
  "instructions": {
    "type": "bank_transfer",
    "reference": "118815",
    "details": {
      "iban": "NL15CLRB0091798053",
      "bic": "CLRBNL2A031",
      "accountHolder": "Example Payments SL",
      "schema": "bank_sepa"
    }
  },
  "sourceAmount": { "amount": "25.00", "asset": { "code": "EUR" } },
  "deliveredAmount": null,
  "failureReason": null
}
```

Show your user `instructions.details`, `instructions.reference` and the amount in
`sourceAmount`, so they can make the SEPA transfer from their bank. Then keep polling.

The details follow the route's `paymentMethod` in `GET /v1/config`. In the sandbox, a route can
also take GBP, MXN, BRL, COP, BOB, NGN or PHP:

- `sepa_bank_transfer` (EUR): `iban`, `bic` and `accountHolder`, as above.
- `faster_payments_transfer` (GBP, UK Faster Payments): `sortCode`, `accountNumber` and
  `accountHolder`.
- `spei_transfer` (MXN, SPEI): `clabe` and `accountHolder`.
- `pix_transfer` (BRL, Pix): "pixCode", `pixKey` and `accountHolder`. "pixCode" is the Pix "copy
  and paste" code: show it as text your user can copy and as a QR code made from the same text.
  `instructions.reference` is the payment id inside that code, so your user types no reference.
  A BRL route needs the customer's [BRL access](https://docs.rheon.io/integration/ai/products/currency-access.md) first; until it is
  `approved`, the quote answers `400 no_route` with `details.reason` "currency_access_required".
- `breb_transfer` (COP, Bre-B): "brebKey" and, when the provider names one, `accountHolder`. Your
  user pays to the Bre-B key "brebKey" from their bank app. `instructions.reference` is the same
  key, so your user types no reference.
- `bo_qr_transfer` (BOB): no bank details. `instructions` are `type` "open_url", `url`, `purpose`
  "bank_payment_page" and `expiresAt`. Open `url` for your user, or show it in a frame: it is the
  provider's payment page, with a QR code your user scans from their Bolivian bank app, for the
  amount in `sourceAmount`. There is nothing to copy and no QR for you to draw. The page ends at
  `expiresAt`, two hours after the transaction is created; after that, quote again.
- `ng_bank_transfer` (NGN, bank transfer): `accountNumber`, `accountHolder` and "bankName", a
  Nigerian account opened for this transaction only. The account itself identifies the payment,
  so `instructions.reference` is the account number and your user types no reference. Your user
  pays the amount in `sourceAmount` to it once and never reuses it for another payment.
- `ph_qr_transfer` (PHP, QR Ph): "qrCode", the QR Ph code for this transaction and its amount.
  Draw "qrCode" as a QR code; your user scans it from any Philippine bank or e-wallet app and types
  nothing. `instructions.reference` is the code's own id, for support only.

**Mobile money (UGX, ZMW, SLE, XOF).** The routes with `paymentMethod` `ug_wallet_transfer`
(Uganda), `zm_wallet_transfer` (Zambia), `sl_wallet_transfer` (Sierra Leone), and
`sn_wallet_transfer`, `ci_wallet_transfer`, `bj_wallet_transfer` and `bf_wallet_transfer` (XOF in
Senegal, Côte d'Ivoire, Benin and Burkina Faso) are paid from your user's own mobile money
wallet. There are no bank details: name the wallet when you create the transaction.

List the wallet providers of the route with `GET /v1/routes/{id}/payout-banks` with the route's
`provider`, and let your user pick theirs. Then create the transaction with `payer`:

```json
{
  "quoteId": "qte_...",
  "payer": {
    "phoneNumber": "+256772123456",
    "bankId": "ewl_ug_..."
  },
  "destination": { "walletAddress": "0x..." }
}
```

`payer.phoneNumber` is the wallet's phone number in E.164, with the route's country code;
`payer.bankId` is the provider your user picked. A mobile money route without `payer` answers
`400 invalid_request` with `details.reason` "payer_required"; a phone of another country
"invalid_phone_number"; a provider of another route "invalid_bank_id". Any other route refuses
`payer` with "payer_not_supported". Nothing is stored or sent before these checks pass, and the
quote stays usable.

While `status` is `awaiting_user`, `instructions` is `type` "confirm_on_phone" with `expiresAt`:
the provider has sent a payment request to that phone. Tell your user to approve it in their
mobile money app or on the prompt on their phone, before `expiresAt`. Then keep polling: the
payment moves on by itself once they approve.

In the sandbox the provider approves and pays these requests by itself within about a minute, so
`simulate-bank-transfer` refuses them: there is nothing to simulate.

`schema` names the form of the details. Show the fields that are present, and skip a route whose
`paymentMethod` you do not know.

Tell your user to send exactly the amount in `sourceAmount`, with `instructions.reference` as
the payment reference. A payment of another amount, without the reference or with a wrong one,
sent twice or sent late is not credited and nothing is delivered. The money is held until it is
claimed. It only goes back to the sender's bank account by itself if nobody claims it within 30
days, and not in every case. If your user paid like that, contact Rheon with the `transactionId`,
the amount, the date and the sender's bank account, so the money can be claimed.

`instructions` holds a step only while your user has to act: on the on-ramp, the bank details
while `status` is `awaiting_user`. In every other status it is null, so a payment that is in
progress, done or ended never shows its bank details again, and your user is never asked to pay
twice. Decide what to show from `product`, `status` and `instructions.type` together, never
from `status` alone: the same status means different things on different products.

- `processing`: the provider received the money and the crypto is on its way.
- `completed`: the crypto arrived in the wallet. `deliveredAmount` is what arrived, and
  `deliveryProof` shows the transfer to the wallet, see below. Only `completed` means the crypto
  was delivered.
- `action_required`: on the on-ramp, the provider holds the transfer after your user paid. Wait, and
  do not pay again. Contact Rheon with the `transactionId` if it stays there.
- `manual_review`: the transfer is on hold at the provider. Wait, and do not pay again.
- `unknown`: Rheon is checking the transfer with the provider. Keep polling, and do not pay again.
- `expired`: the money did not arrive in time, and the transaction will not complete. A
  transfer that arrives after this is not credited. If your user says they paid, a payment that
  was late, of another amount or without the right reference is held, not credited, and may be
  returned to their bank account if nobody claims it within 30 days, but not in every case.
  Contact Rheon with the `transactionId`, the amount, the date and the sender's bank account so
  the money can be claimed. To pay, your user needs a new quote and transaction.
- `failed`, `refunding`, `refunded`: the payment did not go through. `failed` can still move
  to `refunding` and `refunded`. `failureReason` says why when it is known. A `failureReason`
  starting with `different_amount_not_accepted` means your user paid another amount than the
  quote: it was not accepted and is held. Contact Rheon with the `transactionId` so it can be
  claimed. If nobody claims it within 30 days it may go back to the sender's bank account, but
  not in every case. Do not show the bank
  details again: to pay, your user needs a new quote and transaction.

**Where the money goes, and the proof.** Every transaction answer carries `destination`,
`source` and `deliveryProof`:

- `destination` is where the crypto goes: the user's `walletAddress` and its `chain`.
- `source` is null on the on-ramp. It names a wallet only on the [bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md).
- `deliveryProof` is null until the status is `completed`. Then it has `type` `onchain`, the
  `chain` and the `transactionHash` of the transfer to the wallet. It stays null when the
  payment completed without a proof Rheon can show. Shortened:

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "product": "bank_onramp",
  "status": "completed",
  "instructions": null,
  "deliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "source": null,
  "deliveryProof": {
    "type": "onchain",
    "chain": "base-sepolia",
    "transactionHash": "0x4f1c2b7e9a3d5c8f0b6e2a4d7c9f1e3b5a8d0c2f4e6a9b1d3c5e7f9a2b4c6d8e"
  },
  "failureReason": null
}
```

**Money after the end (`fundsNotice`).** Every transaction answer also carries `fundsNotice`.
`fundsNotice` is null when there is nothing to tell about the money. Otherwise its `code` says
what Rheon found:

- `funds_received_after_end`: money arrived for the transaction after it ended, and the
  transaction is still `expired` or `failed`. For example the user paid after the deadline. The
  money was not credited and it is not returned automatically right away: it is held until it
  is claimed, and it may go back to the sender's bank account if nobody claims it within 30 days,
  but not in every case. Rheon's team follows it up. Do not ask your user to pay again for it. The `status` does not change because of it.
- `different_amount_not_accepted`: your user paid another amount than the quote. It was not
  accepted for the transaction and nothing is delivered: the money is held until it is claimed.
  It only goes back to the sender's bank account by itself if nobody claims it within 30 days,
  and not in every case. Contact Rheon with the `transactionId` so the money can be claimed. The
  transaction is `failed` (then `refunding` and `refunded` when the refund is reported), or stays `expired` if it had already expired. Do not show the bank details again:
  to pay, your user needs a new quote and transaction, and must send exactly its amount with its
  reference. If a delivery is reported for it afterwards, `message` says so and that Rheon is
  checking it: do not ask your user to pay again until the notice is `resolved`.
- `received_amount_differs_from_quote`: deprecated and never given for a new transaction; it
  appears only on older transactions that went on with the amount received, and
  `deliveredAmount` shows the result.

`receivedAmount` is what arrived and `expectedAmount` what was asked, both in the route's fiat
currency (EUR in this example). `message` says the same in plain words. The notice's own
`status` is `open` while Rheon's team follows it up and `resolved` once Rheon dealt with the
money: the notice stays, its `message` says so, and `resolvedAt` says when. Money that arrives after that opens it again. A null `fundsNotice` does
not prove that nothing arrived: if your user says they paid, contact Rheon with the
`transactionId`.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "product": "bank_onramp",
  "status": "expired",
  "instructions": null,
  "fundsNotice": {
    "code": "funds_received_after_end",
    "receivedAmount": { "amount": "30.00", "asset": { "code": "EUR" } },
    "expectedAmount": { "amount": "30.00", "asset": { "code": "EUR" } },
    "message": "Money arrived for this transaction after it ended. The money is not credited and does not go back on its own: the payment provider holds it until it is claimed, and may refund it to the sender after 30 days if nobody claims it. Rheon is following it up and asks the payment provider to send it back to the sender. Do not ask the user to pay again for it.",
    "status": "open",
    "resolvedAt": null
  }
}
```

**`sync`.** Every transaction also carries `sync`, Rheon's own record of how it keeps the
transaction up to date with the provider. Rheon checks the provider on its own; your polling never triggers a
check. Act on `status`, never on `sync`, and keep polling. If `sync.state` stays `stale` or
`error`, contact Rheon with the `transactionId`. `lastKnownStatus` is the last status Rheon
established, for example the status before `unknown`.
