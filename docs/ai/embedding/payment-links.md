# Payment links

> A reusable link that opens the widget for a fixed amount: create it from your server, share its address, follow its payments.

A payment link is a stored, reusable widget visit with its own public address. You create it
once from your server; anyone who opens its `url` gets a fresh widget visit that buys a token
for one fixed amount, paid on your routes. You can share the address by email, chat or a QR
code, with no page of your own.

> **Note:** **Payment links work with sandbox keys.** A production key's create answers
> `403 permission_denied` with `details.reason` `payment_links_not_enabled`.

## Create a link

From your server, with your secret key and an `Idempotency-Key`:

```http
POST /v1/widget/links
Authorization: Bearer rk_sbx_...
Idempotency-Key: 3f7b2c90-8e41-4d6a-b5c2-7a1e9d0f4b38
Content-Type: application/json

{
  "title": "Annual membership",
  "description": "One year of the members' area",
  "merchantName": "Example Shop",
  "amount": "49.00",
  "fiatCurrency": "EUR",
  "asset": { "symbol": "USDC", "chain": "base-sepolia" },
  "enabledMethods": ["bank", "card"],
  "maxUses": 1,
  "expiresAt": "2026-12-31T23:59:59Z",
  "externalReference": "order-1042"
}
```

| Field | What it does |
|---|---|
| `title`, `description` | What the buyer sees on the link's first screen (up to 120 and 500 characters). |
| `merchantName` | The name shown as who is paid (up to 80 characters). A label only, never where the money goes. |
| `amount`, `fiatCurrency` | The fixed amount the buyer pays. The buyer cannot change it. |
| `asset` | Optional: the token the buyer receives. Without it the buyer picks one your routes offer. |
| `enabledMethods` | Optional: the payment methods offered, as for a widget session. |
| `maxUses` | Optional: how many completed payments the link takes (1 for a one-time link). Absent: no limit. |
| `expiresAt` | Optional: when the link stops opening, at most a year ahead. |
| `externalReference` | Optional: your own reference. Each payment of the link carries it as its order id. |
| `metadata`, `locale` | Optional: your string keys (echoed, never read) and the widget's language. |

The answer is `201` with the link:

```json
{
  "linkId": "wlk_01jcx3k9mz8f2q7w5n6r4t3y2h",
  "url": "https://buy.sandbox.rheon.io/l/rpl_EXAMPLE0example0EXAMPLE0example0",
  "journey": "buy",
  "maxUses": 1,
  "uses": { "completed": 0, "pending": 0 },
  "expiresAt": "2026-12-31T23:59:59.000Z",
  "active": true,
  "createdAt": "2026-11-29T21:00:00.000Z"
}
```

Rheon checks the link as the session it would open, with the same rules as
`POST /v1/widget/sessions`: a link that would open nothing (no route for its currency, token or
methods) is refused now, with the same `400 invalid_request` and `details.field`.

The buyer gives their own wallet in the widget and receives the token there. Each buyer's
browser keeps a private visitor id, so a buyer who comes back stays the same customer.

### Pay into a company's account

With `merchantCustomerId` instead of `asset` and `enabledMethods`, the buyers pay one of your
company customers. The company must be verified and have an active company
[virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md) in `fiatCurrency`; otherwise the create answers
`400 invalid_request` with `details.reason` `merchant_account_unavailable`. A merchant link in
GBP or AUD is refused (`400 invalid_request`, `details.reason` `first_party_pay_ins_only`): those
accounts take pay-ins from the account holder only.

A company with several live accounts in `fiatCurrency` can name the one buyers pay with
`merchantVirtualAccountId` (`vac_...`). Without it, buyers pay the company's first-opened live
account in that currency. To change it later, send
`POST /v1/widget/links/{id}/merchant-account` with your secret key, an `Idempotency-Key` and
`merchantVirtualAccountId` (`null` goes back to the first-opened one). Visits that start paying
from then get that account's details; a payment reference already issued keeps its account. An
account that is not the company's, or does not take money now, answers `400 invalid_request`
with `details.reason` `merchant_account_unavailable`; a link without `merchantCustomerId`
answers `400` `not_a_merchant_link`.

The buyer gives no wallet and no identity details: the widget shows the account's bank details,
the exact amount and a payment reference of 10 letters and digits, valid for 72 hours or until
the link expires. A bank transfer pays the visit only when its text holds that reference, with
exactly the amount and currency, before the reference expires. The token goes to the company's
proven wallet, as for any deposit to its account. Any other deposit to the account settles to
the company as an ordinary deposit.

## Share it

Send the buyer the `url`. Opening it starts a new widget visit with the amount and currency
locked. When the link cannot open, the buyer sees a short page saying why: not found, closed,
expired, already paid or being paid.

## Follow its payments

- `GET /v1/widget/links/{id}` answers the link with `uses` and its newest 20 payments in
  `transactions` (`transactionId`, `status`, `createdAt`). Read each payment with
  `GET /v1/transactions/{id}`, or follow your [webhooks](https://docs.rheon.io/integration/ai/integration/webhooks.md).
- `GET /v1/widget/links` lists your links, newest first (`limit` up to 100, `cursor` for the
  next page).
- Read link payments from the link's `transactions`. `GET /v1/widget/orders` by the link's
  `externalReference` finds a one-time link's payment only while it is the link's one payment
  (a failed try makes it answer `400 invalid_request` `ambiguous_order`), and never a payment
  into a company's account.

A use is a completed payment. Failed, expired and refunded payments use nothing. `uses.pending`
counts payments still running: while they would fill `maxUses`, the link does not open for a new
buyer.

## Close a link

`POST /v1/widget/links/{id}/deactivate`, with your secret key and an `Idempotency-Key`, closes
it: from then it opens nothing for a new buyer. `active` turns false.

## When a link does not open

Opening a link that cannot be paid answers `409 invalid_state` with one of these
`details.reason` values. On a link without `merchantCustomerId`, a payment started in a visit
already open from it is refused the same way:

| `details.reason` | Meaning |
|---|---|
| `link_inactive` | You deactivated it. |
| `link_expired` | Past its `expiresAt`. |
| `link_used_up` | Its completed payments reached `maxUses`. |
| `link_in_use` | Completed and running payments together reach `maxUses`: try again later. |

A link opened too often in a short time answers `429` with `Retry-After`.
