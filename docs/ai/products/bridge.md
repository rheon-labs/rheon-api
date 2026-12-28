# Move crypto between chains

> Bridge routes: compare the providers, pick one, sign in the user's own wallet and follow the transfer to delivery.

A cross-chain transfer moves a token from your user's wallet on one chain to a wallet on another
chain, such as USDC on one network to USDC on another. Rheon asks every provider of your bridge
route for a price in parallel, picks one by your policy or by your user's choice, and answers one
plan of unsigned wallet steps. Your user's wallet signs and sends; Rheon never signs and never
holds the money. There is no customer and no KYC.

Bridge routes are switched on per partner. Once Rheon sets one up for you, it is in
[your config](https://docs.rheon.io/integration/ai/integration/config.md) under `bridgeRoutes` (one source token to one destination
token) or `bridgeCatalogues` (an open route: any token on any chain it offers). Until then
neither list holds one: ask Rheon. A route's `availability.payments` says whether it takes
transfers now, and `limits` holds its `minSourceAmount` and `maxSourceAmount` (in USD on an open
route).

> **Note:** **In the sandbox,** bridge routes move testnet tokens between testnets, such as USDC between
> `base-sepolia` and `ethereum-sepolia`. Use testnet tokens from a public faucet; nothing a
> sandbox transfer moves has value.

## The flow at a glance

```text
 You                                      Rheon                   Providers
 |-1 GET /v1/config (bridgeRoutes) ------->|                          |
 |-2 GET .../routes/{id}/quotes ---------->|-- ask each, in parallel->|
 |<-- every price, cheapest and fastest ---|                          |
 |-3 POST /v1/bridge/transfers (option) -->|-- executable quote ----->|
 |<-- awaiting_signature, steps -----------|                          |
 |-4 POST .../refresh, right before signing|                          |
 |-5 the user's wallet signs and sends the steps                      |
 |-6 POST .../submission (txHash) -------->|-- hand over ------------->|
 |-7 GET /v1/bridge/transfers/{id} ------->|  reads both chains       |
 |<-- in_flight, completed ----------------|                          |
```

Every POST needs an `Idempotency-Key`, as in [Requests, retries and polling](https://docs.rheon.io/integration/ai/concepts/requests.md).

## Which tokens an open route takes

A fixed route in `bridgeRoutes` names its `from` and `to` tokens. An open route in
`bridgeCatalogues` offers any token on the chains it lists, and you read them first:

```http
GET /v1/bridge/routes/{routeId}/chains
GET /v1/bridge/routes/{routeId}/tokens?chain=base-sepolia&side=source&search=USDC
```

- Each chain says whether it can be a transfer's `source`, its `destination`, or both. Its
  `chain` is what `from.chain` and `to.chain` take.
- Each token has its `symbol`, `contract` (`native` for the chain's own coin) and `decimals`.
  Name a token in a transfer by `chain` and `contract`, with its `symbol` as `code`.
- A source token always has `priceUsd`: the route's USD limits are counted with it. A
  destination is never a chain's native coin or its wrapped coin.
- A chain the route does not offer on that side, or a provider that cannot answer now, gives an
  empty list. The lists never promise a transfer: the create still asks the providers.

A fixed route answers these two reads with `404 not_found`, like an id your key cannot see.

## Compare the routes

To let your user pick the fastest or the cheapest way, read every provider's price first:

```http
GET /v1/bridge/routes/{routeId}/quotes?fromCode=USDC&fromChain=base-sepolia&fromContract=0x036CbD53842c5426634e7929541eC2318f3dCF7e&toCode=USDC&toChain=ethereum-sepolia&toContract=0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238&sourceAmount=25.00
Source-Address: <the user's wallet that sends>
Destination-Address: <the wallet that receives>
```

The two wallets go in the `Source-Address` and `Destination-Address` headers, never in the URL
(a wallet in the URL answers `400 invalid_request` with `details.reason` `address_in_url`). Send
`fromContract` and `toContract` too, on every route: on a fixed route, the `contract` of its `from`
and `to` exactly as your config gives them. A test network can carry two tokens with the same
symbol, so without the contract the read can name another token than the route's and answer
`400 invalid_request` with `asset_mismatch`.

The answer lists the providers that priced the transfer, best first by `preference` (absent: the
route's `defaultPolicy`), in `routes`, with `recommended` the first. `routes` holds at most 11
options: the best and 10 more. Each option has:

- `option`: what you send back to have only this provider plan the transfer.
- `minDeliveredAmount`: the least the destination wallet receives, after every fee.
  `expectedDeliveredAmount` is what it should receive.
- `fees` and `totalFee`, `eta` (`seconds`, and its `basis`: `provider_stated`, `measured` or
  `unknown`) and `expiresAt`.
- `extraCost`, when the provider charges a cost on top of `sourceAmount` in another asset, such
  as a fee in the source chain's coin: `paid` as charged, `value` its worth in the destination
  token.
- `cheapest` marks the highest guaranteed minimum (after `extraCost`), `fastest` the shortest
  known time (none when no provider states one). Both ignore the policy.

This is a read: nothing is stored or reserved, and the prices are indicative, since the create
asks again. When no provider prices it, the answer is `200` with an empty `routes`.

## Create the transfer

```http
POST /v1/bridge/transfers
Idempotency-Key: 3f6a2c1e-8b7d-4e2a-9c5f-1a2b3c4d5e6f
```

```json
{
  "routeId": "rte_01m8bridge0000000000000000",
  "from": { "code": "USDC", "chain": "base-sepolia", "contract": "0x036CbD53842c5426634e7929541eC2318f3dCF7e" },
  "to": { "code": "USDC", "chain": "ethereum-sepolia", "contract": "0x1c7D4B196Cb0C7B01d743Fbc6116a902379C7238" },
  "sourceAmount": "25.00",
  "sourceAddress": "<the user's wallet that sends>",
  "destinationAddress": "<the wallet that receives>",
  "option": "<an option from the quotes read>"
}
```

- Name the route, never a provider. Without `option`, Rheon asks every provider of the route,
  ranks them by `preference` (`best_rate`: the highest guaranteed minimum delivered; `fastest`:
  the shortest stated time) and asks the first for an executable quote, moving to the next only
  before a plan is returned.
- With `option`, only that provider plans the transfer. When it no longer quotes, the transfer
  ends `expired` with `endReason` `no_quote`, never with another provider.
- `replaces`: when your user reviewed one plan and then picks another route, send the earlier
  transfer's id (`brt_...`) here. That transfer ends `expired` (`plan_expired`) if it still waits
  for a signature with nothing submitted, on the same route and for the same `sourceAddress`;
  otherwise it is left as it is.
- The route's daily limit counts a transfer only once it is signed: a plan your user reviews and
  never signs uses none of it.

The answer is the transfer with `status` `awaiting_signature`, `nextAction` `sign_and_submit`,
the frozen `quote` and its `steps`. The plan holds until `quote.expiresAt`.

## Sign in the user's wallet

`steps` are typed wallet actions, in order. Run each one in your user's wallet:

| `kind` | What the wallet does |
| --- | --- |
| `switch_chain` | Switches to `chain` (`chainId` on EVM). |
| `approve_token` | Approves `spender` for `amount` of the token; `resetFirst` true means set it to 0 first. |
| `sign_transaction` | Signs and sends an EVM transaction (`to`, `data`, `value`, optional `gasLimit`). |
| `sign_typed_data` | Signs typed data (EIP-712); the signature goes in the submission. |
| `sign_solana_transactions` | Signs and sends the Solana transactions in order (`atomic` true: all or none). |
| `sign_solana_message` | Signs a Solana message. |
| `sign_tron_transaction` | Signs and sends a Tron transaction (`rawDataHex`, `txId`). |
| `sign_bitcoin_psbt` | Signs and sends a Bitcoin PSBT. |
| `poll` | Waits `intervalMs`, then reads the transfer again. |

- A step with `purpose` `rheon_fee` sends Rheon's fee as its own transaction. Send it with the
  others and give its hash as `feeTxHash` in the submission.
- A Solana transaction can already carry another signature, such as a one-time key the plan
  needs. Your user's wallet signs only its own slot and changes nothing else in the transaction.
- Check the source wallet before it signs. `funding.enough` false means the send would fail on
  chain: `short` `token` (less of the source token than `sourceAmount`) or `gas` (not enough of
  the chain's coin for the network fee or a fee the provider takes in it). Stop and tell your
  user. `funding.enough` null means it could not be read now.
- Right before the wallet signs, call `POST /v1/bridge/transfers/{id}/refresh` with no body and a
  new `Idempotency-Key`. It answers the same plan with its `steps` issued for signing now and
  reads the source wallet again. A Solana transaction lands only within about a minute of being
  issued, so never sign an old copy; amounts, addresses and fees never change, and at most one
  copy can ever move money. A `502 upstream_error` means no fresh copy can be made now: retry.

## Submit what the wallet produced

Once the wallet sent the source transaction, or signed an order, tell Rheon:

```http
POST /v1/bridge/transfers/{transferId}/submission
Idempotency-Key: 9b1c3d5e-7f8a-4b2c-8d1e-2f3a4b5c6d7e
```

```json
{
  "kind": "source_transaction",
  "chain": "base-sepolia",
  "sender": "<the user's wallet that sent>",
  "txHash": "<the source transaction hash>"
}
```

- `kind` `source_transaction` with `txHash` when the wallet broadcast a transaction; `kind`
  `signature` with `signature` when the plan ended on a signed order, which Rheon hands to the
  provider once.
- `chain` and `sender` must be the plan's source chain and source address. Add `feeTxHash` when
  the plan has a `rheon_fee` step, and only then.
- One submission per transfer and per source transaction. A plan whose time ran out takes none:
  `409 invalid_state` with `plan_expired`. Create a new transfer.

## Follow the transfer

Read `GET /v1/bridge/transfers/{id}` until it ends. Rheon reads the provider and both chains
itself, about every minute, so the read never calls a provider.

| `status` | Meaning |
| --- | --- |
| `preparing` | Rheon is asking the providers. |
| `awaiting_signature` | The plan is ready: sign and submit before `quote.expiresAt`. |
| `source_submitted`, `source_confirmed` | Rheon has the submission; the source chain is confirming it. |
| `in_flight` | The money left the source chain and is on its way. |
| `completed` | Delivered: `delivery` holds the destination `txHash` and `deliveredAmount`. |
| `partial` | Part was delivered. |
| `refunding`, `refunded` | The provider is sending, or sent, the money back to the source wallet. |
| `failed` | The transfer failed. |
| `unknown` | A provider answer was lost; Rheon looks it up and moves it on. It is never created twice. |
| `expired` | It ended without a delivery; `endReason` says why. |

- Only matching evidence on the destination chain makes a transfer `completed`.
- `arrival` shows the money already in the destination wallet before Rheon calls the transfer
  `completed`: the destination chain shows the delivering transaction, while Rheon still waits for
  its own confirmations. It holds `txHash`, `deliveredAmount` and `arrivedAt` (when Rheon first saw
  it). The status stays `in_flight` until `completed`, so this is not success yet, but you can tell
  the user the money arrived. `arrivedAt` minus `submission.submittedAt` is how long the user
  waited. It is null until seen.
- `endReason`: `no_quote` (no provider priced it), `selection_failed` (no provider confirmed an
  executable quote), `not_recovered`, `abandoned`, `plan_expired` (no submission before the
  plan's time ran out), `submission_rejected` (the provider refused the signed order),
  `source_failed` (the source transaction failed on its chain: nothing left the wallet) or
  `price_changed` (the provider's executable price fell below its estimate: show your user the
  new price). `nextAction` `create_new_transfer` tells you to start again.
- With `endReason` `no_quote`, `amountBelowProviderMinimum` is true when the amount itself was
  the reason: every provider that refused it said it is below its own minimum. Tell your user the
  amount is too small for this route. `providerMinSourceAmount` then holds the smallest source
  amount those providers named (null when not every one named it). Show it as the route's minimum,
  but the providers' minimums move with network fees, so a new transfer at that amount may still
  be refused. Answers before 25 December 2026 leave both fields out.
- `submission.blockTime` and `delivery.blockTime` are the two transactions' times as their
  chains date them, set once the transfer completes. Show a duration only when both are set.
- Some destinations credit the money in a separate ledger after the chain transaction, such as
  a trading account's balance. There the transfer completes only once that ledger shows the
  credit.

## Errors

| Answer | Why | What to do |
| --- | --- | --- |
| `400 invalid_request`, `pair_not_offered` | Not two tokens on two of the route's chains. | Pick another token or chain. |
| `400 invalid_request`, `asset_mismatch` | `from` or `to` is not the fixed route's token, often a missing `contract`. | Send the route's own tokens, with their `contract` from your config. |
| `400 invalid_request`, `invalid_address` | A wallet is not an address on its chain. | Send an address of that chain. |
| `400 invalid_request`, `address_in_url` | A wallet was sent in the URL of the quotes read. | Send it in the headers. |
| `403 execution_capped`, `amount_outside_limits` or `daily_limit_reached` | Outside the route's limits, or its daily limit is used up. | Change the amount, or wait for `resetsAt`. |
| `403 permission_denied` | The route is not switched on for you (`not_enabled`) or paused (`temporarily_unavailable`). | Ask Rheon, or try later. |
| `404 not_found`, `unknown_route` | Not one of your routes. | Use a `routeId` from `GET /v1/config`. |
| `409 invalid_state`, `plan_expired` or `not_awaiting_signature` | The plan's time ran out, or it was already submitted. | Read the transfer; create a new one when it ended. |
| `502 upstream_error` | A provider did not answer. | Retry with the same `Idempotency-Key`. |
