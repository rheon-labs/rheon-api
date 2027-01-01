# Sandbox

> Test each product with your sandbox key: the sandbox-only calls and Rheon's test price for Apple Pay.

> **Warning:** **Sandbox only.** Your key is a sandbox key: `GET /v1/config` answers
> `"environment": "sandbox"`, and every user you share is verified on the provider's sandbox.

- Sandbox keys start with `rk_sbx_`. The host decides the environment, not the key: the sandbox
  is `https://api.sandbox.rheon.io`. A key works only on the host of its own environment; on
  another host it answers `401 unauthorized`, the same as an unknown key. Every id you get
  belongs to your partner in that environment.
- You can try requests in the [API reference](https://docs.rheon.io/integration/ai/api-reference.md): paste your sandbox key and
  press Test Request. The request goes straight from your browser to `https://api.sandbox.rheon.io`
  with the key you pasted, so it works on your sandbox data like any other call. It takes
  sandbox keys only. The sandbox answers a production key with `401 unauthorized`, the same as an
  unknown key, and nothing runs. On production, a production key sent from the API reference
  answers `403 permission_denied` with `details.reason` `sandbox_only`; the same production key
  works from your own server.

Wallet operations are server-only even with a sandbox key: the browser playground cannot
execute them. See [Wallets](https://docs.rheon.io/integration/ai/integration/wallets.md) for the headers, assigned HTTPS origins and
client SDK flow. After a simulated bank transfer, delivery can complete in about 20 seconds
on the deployed sandbox; this is an observation, not an SLA. Poll the transaction and verify
its destination delivery evidence rather than using a timer as the result.

## Sandbox calls

Five calls exist only in the sandbox. Each does what someone outside your app would do in
production: the provider's reviewer, the user's bank, or the provider reporting a payment. Native
Apple Pay in the sandbox can use Rheon's test price, see [Native Apple Pay](https://docs.rheon.io/integration/ai/sandbox.md#native-apple-pay).
For card checkout, see [Card checkout](https://docs.rheon.io/integration/ai/sandbox.md#card-checkout).

| Call | What it does |
| --- | --- |
| `POST /v1/customers/{id}/simulate-verification` | Approves a customer's verification, as the provider's reviewer would. |
| `POST /v1/transactions/{id}/simulate-bank-transfer` | Sends the user's bank transfer for a bank on-ramp, as the user's bank would. |
| `POST /v1/virtual-accounts/{id}/simulate-deposit` | Sends a test bank deposit to a virtual account. |
| `POST /v1/transactions/{id}/simulate-checkout` | Plays the outcome of a card checkout or native Apple Pay payment (paid, failed or delivered), as the provider would report it. |
| `POST /v1/cards/{id}/simulate-payment` | Makes a test payment on a card you issued, completed or declined, see [Card issuing](https://docs.rheon.io/integration/ai/products/card-issuing.md). |

The same rules hold for all five:

- They work with a sandbox key only. The sandbox answers a production key with
  `401 unauthorized`, the same as an unknown key. On production these calls answer
  `403 permission_denied` with `details.reason` `sandbox_only`. Either way nothing is sent or
  changed.
- They need the same access as the flow they belong to. Without it the answer is
  `403 permission_denied`, as for the flow itself.
- Every call needs an `Idempotency-Key`. The same key always gives the first answer and never
  sends twice.
- Each key may send 10 at once, refilled at 10 per minute. Beyond that the answer is
  `429 rate_limited` with `retry.afterMs`. The checkout call and the card payment call each count on their own, with the
  same numbers.

The first three go through the provider's sandbox:

- The answer `202` only says the provider's sandbox accepted the request. The call never moves
  the customer, the transaction or the deposit itself: they move once the provider reports it,
  exactly like in production. Keep polling.
- One at a time for each customer, transaction or account: while one is still with the
  provider, the answer is `409 invalid_state` with `details.reason` `simulation_in_progress`.
  Try again a bit later.
- `502 upstream_error` with `details.reason` `provider_rejected` means nothing happened. With
  `outcome_unknown` it may still arrive: read the customer, transaction or deposits before you
  send another one with a new key.

The Apple Pay call never reaches the provider, and neither does the same call on a card checkout:
it answers `200` and moves the transaction right away, see
[Native Apple Pay](https://docs.rheon.io/integration/ai/sandbox.md#native-apple-pay) and [Card checkout](https://docs.rheon.io/integration/ai/sandbox.md#card-checkout).

## Verify a customer

Create the customer as in [Create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md). To approve the
verification without waiting for a review, send:

```http
POST /v1/customers/cus_01m3282x4v7c0m8h3n9k2q7f5e/simulate-verification
Idempotency-Key: 2c8e4a6f-1b3d-4f5a-9e7c-0d2b4f6a8c13
Content-Type: application/json

{
  "target": "target_from_config"
}
```

- `target` is one of the `identityTargets[].target` values in `GET /v1/config`, exactly as the
  config gives it.
- The customer must already have an account at that target, from `POST /v1/customers` or
  `POST /v1/customers/{id}/identity`. Otherwise the answer is `409 invalid_state` with
  `details.reason` `no_provider_account`. A customer that is already `verified` answers `409`
  with `already_verified`.
- Only approval can be simulated. A rejection cannot.

The answer is `202`. The bank on-ramp, virtual accounts and the bank off-ramp need the identity
to be `verified`: poll `GET /v1/customers/{id}` until it reads `verified` with `nextAction.type`
`none`, as in [Follow the identity](https://docs.rheon.io/integration/ai/integration/identity-status.md).

## Bank on-ramp

**1. Create the transaction.** Take a quote and create the transaction, as in
[Bank on-ramp](https://docs.rheon.io/integration/ai/products/bank-onramp.md). Poll `GET /v1/transactions/{id}` until the status is
`awaiting_user` with the `bank_transfer` step.

**2. Send the user's bank transfer:**

```http
POST /v1/transactions/txn_01m3282zg0baezckbjjcdaby6z/simulate-bank-transfer
Idempotency-Key: 7a1c3e5b-9d2f-4b6a-8c0e-1f3a5c7e9b24
Content-Type: application/json

{}
```

**3. Follow the status.** Keep polling. The status moves to `processing` once the provider
reports the money, then to `completed` when the crypto arrives in the wallet: `deliveredAmount`
is what arrived, and `deliveryProof` holds the `chain` and the `transactionHash` of the transfer
to the wallet.

Good to know:

- The transfer uses the transaction's own amount, reference and bank details. There is nothing
  to choose, so the test payment always matches what the transaction asks for. A payment of
  another amount cannot be sent in the sandbox.
- Only a transaction in `awaiting_user` can get one. Another status answers
  `409 invalid_state` with `details.reason` `not_awaiting_bank_transfer`. Bank details that
  expired answer `409` with `expired`: take a new quote and create a new transaction.
- Send one transfer per transaction. A new key after a transfer that was accepted or got no
  clear answer answers `409` with `already_sent`, because a second one may fund the transaction
  twice. Read the transaction first. To send one more anyway, send `sendAgain` true
  (`{ "sendAgain": true }`) with a new key.

## Virtual account

**1. Create the account,** as in [Virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md), and poll
`GET /v1/virtual-accounts/{id}` until the state is `active`.

**2. Send a test deposit** in the account's own currency (EUR for a SEPA account):

```http
POST /v1/virtual-accounts/vac_01m32b7q3k9d2x8w4r6t1y5z0a/simulate-deposit
Idempotency-Key: 5e9b1d3f-7a2c-4e8b-a6d0-3c5e7a9b1d42
Content-Type: application/json

{
  "amount": "25.00",
  "currency": "EUR"
}
```

**3. Follow the deposit.** It shows in `GET /v1/virtual-accounts/{id}/transactions` once the
provider reports it. It goes `detected`, `processing`, then `funded`: only `funded` means the
crypto reached the wallet.

Good to know:

- `amount` is a positive decimal string with at most the currency's decimals, up to 100000.
  Another currency than the account's answers `400 invalid_request` with `details.reason`
  `currency_mismatch`.
- An account that is not `active` answers `409 invalid_state` with `details.reason` `not_active`.
- A new key is a new test deposit.

## Bank off-ramp

There is no sandbox call here: your test wallet sends test crypto on the test network, as a
user's wallet would.

First put test USDC for the route's chain in the wallet you will send from:

- On `base-sepolia`: get the provider's test USDC from
  its sandbox mint tool (ask Rheon for the link). The sandbox
  recognises only this token, see [Bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md) for the details. Your
  sender wallet also needs a little Base Sepolia ETH for the network fee, from a Base Sepolia
  faucet. Most faucets ask you to sign in first.
- On `solana-sandbox`: run a sandbox bank on-ramp to `solana-sandbox` first, with the sender wallet
  as its `destination.walletAddress`, and send its transfer with
  `POST /v1/transactions/{id}/simulate-bank-transfer`, as in [Bank on-ramp](https://docs.rheon.io/integration/ai/sandbox.md#bank-on-ramp).
  Once it is `completed`, the test USDC is in that wallet. For the network fee, get a little SOL
  from the airdrop of [the sandbox Solana network](https://solana.due.dev/rpc) (copy the link address,
  do not open it: it is the network's JSON-RPC endpoint, and the airdrop is its method
  requestAirdrop). It is the provider's own network, not Solana devnet, so point your wallet or
  script at it. The network has no websocket, so a client that waits for the confirmation over a
  websocket (such as the default confirm of `@solana/web3.js`) times out even when the send landed.
  Check the signature with getSignatureStatuses over HTTP and pass `searchTransactionHistory: true`:
  without it, a send that landed a few minutes ago reads null. The network keeps only about 45
  minutes of history, so the status of the Rheon transaction is what counts: keep polling
  `GET /v1/transactions/{id}`. Treat a send as failed only when its blockhash has expired (the
  current block height is past the lastValidBlockHeight you got with that blockhash), its status is still null and the Rheon transaction is still `action_required`: once Rheon shows `processing` or
  `completed`, the send landed, whatever the network says. A check later than that history window reads null even for a send that landed, so a null status counts only when checked within that history window. Never send again only because the confirm
  timed out or one check returned null.

Then, on either chain:

1. Take a quote and create the off-ramp with a valid test IBAN of your own. Poll until the status
   is `action_required` with the `send_crypto` step.
2. Send exactly `amount` from that wallet to `address`, in one transaction, before `expiresAt`.
3. Keep polling. The status moves to `processing` once the provider confirms the crypto, then to
   `completed` when the payout is done: `deliveryProof` has `type` `bank_payout` and the payout's
   `reference`. In the sandbox `processing` can last under a second, so your poll may see
   `action_required` go straight to `completed`.

## Native Apple Pay

Rheon switches native Apple Pay on for each partner. In the sandbox, a native Apple Pay route can
use Rheon's test price. If your sandbox quote returns `simulated: true`, Rheon priced it itself:
1.00 USD for one unit of the route's crypto, after one test fee of 3% of the amount, in USD only
(another currency answers `400 no_route`). Follow the steps below only for that quote. Nothing of
such a payment ever reaches the provider: you send Rheon's test token instead of a real Apple Pay
token, and you finish the payment with `POST /v1/transactions/{id}/simulate-checkout`, so you can
build and test your payment screens without an Apple Pay device. Without `simulated` in the quote,
the provider's sandbox priced it: never send Rheon's test token for it (it is refused and the
transaction ends), and its rules are under Good to know below.

**1. Quote and create the transaction.** Take a quote in USD and create the transaction, as in
[Pay with Apple Pay through Rheon](https://docs.rheon.io/integration/ai/products/apple-pay.md). The quote answers `simulated` `true`.
The transaction answers `action_required` with `instructions.type` `present_apple_pay`. The
answer to creating it has no `simulated` field: read the transaction with
`GET /v1/transactions/{id}` to see `simulated` `true` on it.

**2. Send Rheon's test token** before `expiresAt` in `instructions`, with the same fields as a
real payment. `paymentToken` is the base64 of this test `paymentData`, with a new hex
`transactionId` in `header` for every payment:

```text
{"version":"EC_v1","data":"UkhFT05fU0FOREJPWF9URVNUX1RPS0VO","signature":"UkhFT05fU0FOREJPWF9URVNUX1NJR05BVFVSRQ==","header":{"ephemeralPublicKey":"UkhFT05fU0FOREJPWF9URVNUX0tFWQ==","publicKeyHash":"UkhFT05fU0FOREJPWF9URVNUX0hBU0g=","transactionId":"5a4db0c1e2f3"}}
```

```http
POST /v1/transactions/txn_01m3283c7d8e9f0g1h2j3k4m5n/apple-pay
Idempotency-Key: 6d0f2b4a-8c1e-4f3a-b5d7-9e1c3a5f7b26
Content-Type: application/json

{
  "paymentToken": "eyJ2ZXJzaW9uIjoiRUNfdjEiLCJkYXRhIjoiVWtoRlQwNWZVMEZPUkVKUFdGOVVSVk5VWDFSUFMwVk8iLCJzaWduYXR1cmUiOiJVa2hGVDA1ZlUwRk9SRUpQV0Y5VVJWTlVYMU5KUjA1QlZGVlNSUT09IiwiaGVhZGVyIjp7ImVwaGVtZXJhbFB1YmxpY0tleSI6IlVraEZUMDVmVTBGT1JFSlBXRjlVUlZOVVgwdEZXUT09IiwicHVibGljS2V5SGFzaCI6IlVraEZUMDVmVTBGT1JFSlBXRjlVUlZOVVgwaEJVMGc9IiwidHJhbnNhY3Rpb25JZCI6IjVhNGRiMGMxZTJmMyJ9fQ==",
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

The answer is `processing` with `simulated` `true`, and the transaction stays `processing` until
you play the outcome. Rheon checks the token's shape only and never decrypts it. The test token
works only on a transaction whose quote said `simulated` `true`: on any other transaction, and
always in production, it is refused before any charge with `400 invalid_request` and
`details.reason` `payment_token_test_only`, and the transaction ends. The same `transactionId`
twice answers `409 invalid_state`.

**3. Play the payment.** With Rheon's test price, you play it after the token was sent, while the
transaction is `processing`. You can also play it right away, without sending the token. A token
sent after that answers `409 invalid_state` with `details.reason` `not_awaiting_apple_pay`, and
while the transaction is still moving `retry.action` is `none`: read the transaction, do not
take a new quote. Send:

```http
POST /v1/transactions/txn_01m3283c7d8e9f0g1h2j3k4m5n/simulate-checkout
Idempotency-Key: 3b7d9f1a-5c2e-4a8b-9d6f-1e3a5c7b9d20
Content-Type: application/json

{
  "outcome": "paid"
}
```

`outcome` is one of three:

- `paid` moves the transaction to `processing`: the user paid the transaction's own amount.
- `failed` moves the transaction to `failed`: the payment failed.
- `delivered` moves the transaction to `completed`, as if the crypto reached the user's wallet:
  nothing is sent on chain, and `deliveredAmount` is exactly the quote's `expectedDeliveredAmount`.

The answer is `200` with the transaction's `status` right after it and `simulated` `true`.

**4. Finish it.** After `paid`, send `delivered` with a new `Idempotency-Key`:

```http
POST /v1/transactions/txn_01m3283c7d8e9f0g1h2j3k4m5n/simulate-checkout
Idempotency-Key: 8c2e4a6b-0d1f-4e7a-b3c5-9f1d3e5a7c48
Content-Type: application/json

{
  "outcome": "delivered"
}
```

`GET /v1/transactions/{id}` then reads `completed`. To test a refused payment, send `failed`
instead of `paid`.

Good to know:

- A simulated payment is marked: `GET /v1/transactions/{id}` answers `simulated` `true` on it,
  every time.
- Nothing was sent on chain, so a simulated payment never has delivery proof: `deliveryProof`
  stays null, in `completed` too.
- The amounts are always the transaction's own. There is nothing to choose.
- `delivered` before `paid` (the transaction was never `paid`, or `failed` without `paid`) answers
  `409 invalid_state` with `details.reason` `simulate_paid_first`, and nothing changes: send
  `paid` first, then `delivered`.
- The same rules as a real payment hold: `failed` after `paid` moves the transaction to
  `manual_review`. The same outcome twice changes nothing, and `completed` and `failed` never
  change again.
- If your sandbox quote returns `simulated: true` (Rheon's test price), the provider never sees
  the payment, so you can play it before or after you send the test token. A quote priced by the
  provider's sandbox is different: only a
  transaction the provider has reported nothing about can be played (`action_required` with
  `present_apple_pay`, the token not sent). After you sent the token there, or once the provider
  reported anything on it, the answer is `409 invalid_state` with `details.reason`
  `provider_activity`, and nothing changes: only the provider's reports move that transaction.
  Once played, the provider's reports never move it.
- Rheon's test price never shows the provider's verification step, and it does not check the
  user's IP against the provider's location data. With Rheon's test price on a route with
  `blockedCountries`, only the `country` you send with the quote is checked against the list. In production a user the provider has not
  verified yet can get `action_required` with `open_url` purpose `provider_kyc` after paying, or,
  on a route with KYC before the payment, `expired` with a `failureReason` that starts with
  `provider_kyc_required`: handle both anyway, see [Pay with Apple Pay through Rheon](https://docs.rheon.io/integration/ai/products/apple-pay.md).
- Rheon's test price has no amount limits: any amount above zero is priced, 0.01 USD and
  1000000.00 USD alike. In production the provider prices the amount and its own limits apply,
  such as the limits per user in
  [Who can pay with native Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md#who-can-pay-with-native-apple-pay).
- With Rheon's test price, the terms in `termsLinks` follow the `country` you sent with the
  quote, not the user's IP address: `US` gets the US terms, any other country the general terms.
  In production they follow where the provider places the user, see
  [Pay with Apple Pay through Rheon](https://docs.rheon.io/integration/ai/products/apple-pay.md).
- A quote priced by the provider's sandbox ends differently from production. After you send a
  real token, the provider's sandbox authorizes the payment and the transaction reads
  `processing`. Then the provider's sandbox ends the payment without taking any money: the
  transaction reads `failed`, with a `failureReason` that starts with
  `provider_sandbox_not_settled`. That is the expected end of a good sandbox test, and no crypto
  is sent. This holds only when the provider did not ask the user to verify on that payment.
- After `expiresAt`, a transaction not played yet answers `409 invalid_state` with
  `details.reason` `expired`: take a new quote and create a new transaction.

## Card checkout

Rheon switches card checkout on for each partner. You can finish a sandbox card checkout without
a card: create the transaction as in [Pay by card](https://docs.rheon.io/integration/ai/products/card-checkout.md), then play its outcome
with `POST /v1/transactions/{id}/simulate-checkout` instead of paying on the provider's page.

1. Take a quote and create the transaction. It answers `action_required` with
   `instructions.type` `open_url` and `purpose` `card_checkout`. Do not use the page.
2. Send `paid`, then `delivered`, each with a new `Idempotency-Key`, with the same body as in
   [Native Apple Pay](https://docs.rheon.io/integration/ai/sandbox.md#native-apple-pay). `paid` moves the transaction to `processing`,
   `delivered` to `completed`, with `deliveredAmount` exactly the quote's
   `expectedDeliveredAmount`. To test a refused payment, send `failed` instead of `paid`.

The same rules hold as there: `GET /v1/transactions/{id}` answers `simulated` `true`,
`deliveryProof` stays null, `delivered` before `paid` answers `409 invalid_state` with
`details.reason` `simulate_paid_first`, and `failed` after `paid` moves the transaction to
`manual_review`. Only a transaction the provider has reported nothing about can be played: once
the user used the page, the answer is `409 invalid_state` with `details.reason`
`provider_activity`. After the page's `expiresAt`, a transaction not played yet answers
`409 invalid_state` with `details.reason` `expired`: take a new quote and create a new
transaction. Once you sent `paid`, the next outcome is still taken after `expiresAt`.
