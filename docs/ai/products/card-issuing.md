# Issue cards that spend from your user's wallet

> Card issuing: the cardholder, the ID check, the wallet and its spending approval, the card, its limits and its payments.

With card issuing, your user gets a personal debit card that spends stablecoins straight from
their own wallet. There is no top-up and no balance at Rheon: the wallet approves the card
provider to spend from it, and each card payment is taken from the wallet when it happens. Rheon
holds no money, no card number and no contact details.

A card issuing route has `product` `card_issuing` in [your config](https://docs.rheon.io/integration/ai/integration/config.md), with
the stablecoin the card spends in `from` and the card's currency in `to`. There is one route per
card currency. Rheon switches it on for each partner: until then every card call answers
`403` `permission_denied` and nothing is stored. Ask Rheon. Use its `routeId` exactly as the
config gives it.

## The flow at a glance

```text
 You                                Rheon                 Provider
 |-1 open the cardholder (email, phone) ->|-- open ------------>|
 |-2 verification session --------------->|                     |
 |<-- token for the verification SDK -----|                     |
 |   the user passes the ID check in your app ----------------->|
 |-3 link the user's wallet ------------->|-- link ------------>|
 |-4 spending approval: spender, token -->|                     |
 |   the wallet signs approve(spender, amount) on-chain ------->|
 |-5 issue the card --------------------->|-- issue ----------->|
 |<-- card issuing, then active ----------|                     |
 |-6 payments, limits, freeze, details -->|                     |
```

Each step is the cardholder's `nextStep`: read it with
`GET /v1/customers/{id}/cardholder?routeId=...` and make that one call. Rheon reads the provider
back about every minute, and the webhooks `customer.cardholder.updated`, `card.updated` and
`card.payment.updated` tell you when something changed (see [Webhooks](https://docs.rheon.io/integration/ai/integration/webhooks.md)).

## 1. Open the cardholder

`POST /v1/customers/{id}/cardholder` with the `routeId` and the user's `contact`: their email and
phone number in E.164 form. The contact goes to the provider once and Rheon does not keep it. The provider
takes each email and phone only once per partner, and the email can never change. The cardholder
starts in `state` `opening`.

| `state` | Meaning |
| - | - |
| `opening` | Rheon is opening the cardholder at the provider |
| `not_started` | the user has not sent their ID check yet, or the provider asks for it again |
| `in_review` | the provider is checking it |
| `verified` | a card can be issued |
| `retry` | the check was refused and a new attempt is allowed |
| `rejected` | refused for good, no card can be issued |
| `failed` | the cardholder could not be opened (`failureReason`); contact Rheon |

## 2. The ID check

Every card needs a passed ID check. When `nextStep` is `start_verification`, call
`POST /v1/customers/{id}/cardholder/verification-session`: it returns a short-lived `token` for
the verification SDK named in `sdk`. Show the SDK in your app with that token; the user sends
their ID document, a selfie and a proof of address there. Rheon never keeps the token: ask again
for a new one. If the user already passed the same check elsewhere, send its one-use
`shareToken` with `POST /v1/customers/{id}/cardholder/share` instead.

The user's country of residence comes from the check, in `country`. The card currencies a user
can get depend on that country.

## 3. Link the wallet and approve spending

When `nextStep` is `link_wallet`, link the user's wallet address (`0x` and 40 hex digits) with
`POST /v1/customers/{id}/cardholder/wallets` (`routeId`, `address`).

When `nextStep` is `approve_spending`, read `GET /v1/card-routes/{id}/spending-approval`. It
returns the `chainId`, the stablecoin's `tokenContract` and the `spender`. The user's wallet
signs `approve(spender, amount)` on that token: `amount` is how much the card may spend from the
wallet until the user changes it. The provider reads the approval from finalized blocks, several
minutes late, and the cardholder's `wallets[].approvedAmount` then shows it. A new approval
replaces the old one; an approval of `0` stops the card from spending. The user pays the network
fee of the approval in the chain's native coin.

## 4. Issue the card

When `nextStep` is `issue_card`, call `POST /v1/cards` with the `customerId` and the `routeId`.
The card's currency is the route's `to`. The card starts `issuing` and becomes `active` within
seconds; `GET /v1/cards/{id}` and the `card.updated` webhook show it, with the card's `scheme`
(`visa` or `mastercard`), `last4` and expiry.

| `state` | Meaning |
| - | - |
| `issuing` | the provider is issuing it |
| `active` | it can pay |
| `frozen` | you froze it (unfreeze to use it again) |
| `blocked` | blocked by Rheon or by the provider's risk rules (`blockedBy`) |
| `closed` | closed for good |
| `failed` | it could not be issued |

`GET /v1/cards?customerId=...` lists a customer's cards on every card route, newest first. Each
card names its `routeId`.

## 5. Manage the card

- **Card details.** `POST /v1/cards/{id}/details-page` returns the `url` of the provider's own
  page with the full card number. The card number never passes through Rheon or your backend.
  - Each link opens the page once and expires after 10 minutes if unused. A new link does not
    cancel an earlier one. Request one each time you show the details, and never store it.
  - Before the details show, the cardholder confirms with a passkey or a six-digit security code.
    The first time, they pass a face check on the page and set one up. On a new device without
    their passkey, they pass the face check again or use their code.
  - In a mobile app, the page opens in a web view. Allow camera access, since the face check
    needs it.
  - Details hide after 1 minute without activity, and the cardholder confirms again after 15
    minutes.
- **Freeze and unfreeze.** `POST /v1/cards/{id}/freeze` and `/unfreeze`.
- **Replace.** `POST /v1/cards/{id}/replace` closes the card and issues a new one: `keepNumber`
  `true` keeps the card number, `false` issues a new one.
- **Close.** `POST /v1/cards/{id}/close` closes it for good.
- **Limits.** `GET /v1/cards/{id}/limits` shows your limits and the ones in effect (the
  strictest of yours and any the cardholder set). `PATCH /v1/cards/{id}/limits` sets yours per
  `scope` (`all`, `purchases`, `cash_withdrawals`) and `period` (`per_payment`, `day`, `month`), in
  the card's currency; `amount` `0` forbids it and `null` removes your limit. `per_payment` is
  available for `all` only; `purchases` or `cash_withdrawals` with `per_payment` is refused.
  `provider` is an empty list: the card provider reports no limits of its own.

## 6. Card payments

`GET /v1/cards/{id}/payments` lists the card's payments, newest first. Each has a `kind`
(`purchase`, `atm_withdrawal`, `refund`, `adjustment`, `other`), a `state` (`pending`,
`completed`, `declined`, `reversed`), a signed `amount` in the card's currency (a debit is
negative), the original amount and currency when the user paid in another currency, the
merchant's name and country, and a `declineReason` for a declined payment. The
`card.payment.updated` webhook tells you when one is added or changes.

## In the sandbox

- The sandbox cards spend test USDC on Arbitrum Sepolia (chain `421614`):
  `GET /v1/card-routes/{id}/spending-approval` names its contract. Use that one: the sandbox token
  differs from the Arbitrum Sepolia USDC that `GET /v1/config` names for the route. Anyone can
  mint it to a test wallet with the token's `mint(address, amount)`. The wallet also needs a little Arbitrum
  Sepolia ETH for the approval's network fee.
- The sandbox ID check passes only with the provider's test documents, uploaded with their file
  names unchanged, and a selfie taken on a phone. A renamed file is refused. Ask Rheon for the
  test documents.

### Test card payments

Make a test payment on an `active` card yourself:

```http
POST /v1/cards/crd_01m3283a1b2c3d4e5f6g7h8j9k/simulate-payment
Idempotency-Key: 5b0c1f0e-2f5e-4b7e-9a55-6d1d2f7a9c10
Content-Type: application/json

{
  "outcome": "declined",
  "amount": "60.00"
}
```

- `outcome` is `completed` or `declined`. `amount` is positive, in the card's currency.
- For a purchase in another currency, also send `originalAmount` and `originalCurrency`. Rheon
  converts nothing.
- The answer is `201` with the payment. `GET /v1/cards/{id}/payments` lists it at once, marked
  `simulated` `true`, and `card.payment.updated` is sent.
- You choose the outcome: the wallet's balance, its spending approval and the card's limits are not
  checked, and no test USDC moves. A declined payment has `declineReason` `insufficient_funds`.
