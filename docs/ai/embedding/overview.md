# Embed the widget

> Open Rheon's hosted widget for one user visit: create the session on your server, then show it inline, as an overlay, in a popup, in a new tab or as a plain link.

The widget is Rheon's hosted payment page. Your user buys or sells crypto, opens a virtual
account or moves crypto between chains in it, on the routes your [config](https://docs.rheon.io/integration/ai/integration/config.md)
lists. You do not build the screens: your server opens one session per visit with your secret
key, and your page shows the widget.

> **Note:** **Before the first session,** send Rheon the exact HTTPS addresses of the pages that will show
> the widget (your allowed websites), such as `https://app.example.com`, including your test pages.
> A page that is not on the list cannot frame or launch the widget. In the sandbox, `http://localhost`
> pages are allowed for local testing.

## The flow at a glance

**Step 1. Your server opens a session**

`POST /v1/widget/sessions` with your secret key. The answer has `widgetUrl`.

**Step 2. Your page opens the widget**

With `embed.js` (`Rheon.open`), an `iframe` or a plain link to `widgetUrl`.

**Step 3. Your page hears events**

With `embed.js`, `onEvent` gets the steps, the transaction id and its status changes.

**Step 4. Your server reads the result**

`GET /v1/transactions/{id}` or your [webhooks](https://docs.rheon.io/integration/ai/integration/webhooks.md). Events in the page
are hints; only your server's read is the result.

## Create the session (server)

Call it from your server only, on `https://api.sandbox.rheon.io` with your sandbox key. The
request must carry no `Origin` and no `Sec-Fetch-*` header: such a request is refused with
`403 permission_denied` and `details.reason` `secret_key_in_browser`. Node's built-in `fetch()`
adds `Sec-Fetch-Mode: cors` and is refused even from your server; use a client that sends
neither, such as `https.request` or curl. Every field is optional and only narrows what your
routes allow:

```http
POST /v1/widget/sessions
Authorization: Bearer rk_sbx_...
Idempotency-Key: 0c9e7a52-6d1f-4b0e-9f3a-2e8c5d7b1a64
Content-Type: application/json

{
  "journeys": ["buy"],
  "asset": { "symbol": "USDC", "chain": "base-sepolia" },
  "fiatCurrency": "EUR",
  "amount": "50.00",
  "externalUserId": "user-1842",
  "externalOrderId": "order-7731",
  "embedOrigin": "https://app.example.com",
  "returnUrl": "https://app.example.com/checkout/done"
}
```

The answer is `201`:

```json
{
  "sessionId": "wss_01m8x3b2c4d5e6f7g8h9j0k1m2",
  "widgetUrl": "https://buy.sandbox.rheon.io/w/wss_01m8x3b2c4d5e6f7g8h9j0k1m2#lt=rwl_EXAMPLE0example0EXAMPLE0example0EXAMPLE0e",
  "launchToken": "rwl_EXAMPLE0example0EXAMPLE0example0EXAMPLE0e",
  "launchBy": "2026-12-03T12:15:00.000Z"
}
```

- `widgetUrl` opens once, before `launchBy` (15 minutes). Open a new session for every visit.
  The launch token sits after `#`, so it never reaches a server log; do not log it yourself.
- A retry with the same `Idempotency-Key` before the launch answers a new token (the earlier one
  stops working). After the launch it answers `launchable` false and no `widgetUrl`.
- The visit ends 2 hours after the launch, or after 30 minutes without activity.

### Session fields

| Field | What it does |
|---|---|
| `journeys` | The journeys this visit offers: `buy`, `sell`, `va_deposit` (a virtual account), `bridge` (crypto between chains). Default: `buy`, `sell` and `va_deposit` as your routes allow; `bridge` only when you name it. |
| `enabledMethods` | The payment methods offered: `bank`, `card`, `apple_pay`, `google_pay`, `apple_pay_hosted`, as your routes allow. |
| `asset`, `assetLocked` | The token shown first; locked, the user cannot change it. |
| `fiatCurrency`, `fiatCurrencyLocked` | The currency shown first; locked, the user cannot change it. |
| `amount`, `amountLocked` | What the user pays: the currency on a buy, the token on a sell. Locking it needs exactly one of `buy` or `sell` in `journeys`. |
| `destination` | `mode` `user_entered` (default: the user types their wallet) or `partner_fixed` with `walletAddress`, `chain` and `assets`: the wallet that receives a buy, or sends a sell and gets its refund. |
| `externalUserId` | Your own id for this user. A provider that verifies the user needs it, and `features.transactions` `history` uses it. |
| `email`, `user` | The user's email and details (`firstName`, `lastName`, `country`, `employmentStatus`, optional `phone`, `nationality`) for a route whose provider verifies the user on its own pages (only some providers do). Kept encrypted for at most 2 hours, never returned. Without them the widget asks the user. |
| `features.transactions` | `session` (default): the widget shows this visit's transactions; `history`: also this user's earlier ones. |
| `externalOrderId` | Your order id, kept with each transaction of the visit: `GET /v1/widget/orders` finds the transaction by it (`GET /v1/transactions/{id}` does not return it). |
| `metadata` | Your own labels, up to 20 strings. They are echoed to the widget page in the browser and used for nothing else. Put no personal data in them. |
| `returnUrl` | Where a card or Apple Pay checkout on the payment page sends the user after paying: HTTPS, on your allowed websites, no `#`. |
| `cancelUrl` | Kept with the visit: HTTPS, on your allowed websites, no `#`. |
| `locale` | A BCP 47 tag such as `en` or `pl-PL`, kept with the visit; the widget shows English. |
| `embedOrigin` | The one page origin that will show this visit, on your allowed websites. |
| `launchAuthorization` | `direct_link` (default) or `partner_origin`: see [Launch only from your page](#launch-only-from-your-page). Needs `embedOrigin`. |

### Refusals

- A key Rheon does not know or a value of the wrong type is `400 invalid_request` with
  `details.issues` naming each path.
- A field Rheon cannot serve is `400 invalid_request` with `details.field`, such as an `asset`
  no route of the visit offers. A website not on your list answers `details.reason`
  `origin_not_allowed`.
- `403 permission_denied` with `details.reason` `not_enabled` means the widget is not switched
  on for your account: ask Rheon. `details.reason` `temporarily_unavailable`: try again later.
- A refused request answers the same refusal for 24 hours under the same `Idempotency-Key`:
  send the corrected request with a new key.

## Show it with embed.js

Load `embed.js` from the same host as the `widgetUrl` your server receives (in the sandbox,
`https://buy.sandbox.rheon.io/embed.js`). It sets `window.Rheon`:

```html
<div id="rheon"></div>
<script src="https://buy.sandbox.rheon.io/embed.js"></script>
<script>
  const rheon = window.Rheon.open({
    url: widgetUrl,            // from your server
    mode: "inline",
    container: document.getElementById("rheon"),
    height: 640,
    onEvent: (e) => console.log(e.type, e.payload),
  });
</script>
```

| Option | What it does |
|---|---|
| `url` | Required: the `widgetUrl` your server got. Must be `https`. |
| `mode` | Required: `inline` (a frame in your element), `overlay` (a modal frame with a close button; Escape closes it), `popup` (a small window), `tab` (a new tab, no widget events). |
| `container` | Required for `inline`: the element the frame goes into. |
| `height` | `inline` only: the height to reserve, in CSS pixels (default 600). The frame grows with the widget's content and never shrinks below it. |
| `onEvent` | Called with every event (below). |
| `launchAuthorization` | The session answer's `launchAuthorization`, passed unchanged. |
| `onSendCrypto`, `onSolanaWallet` | Your page's wallet, see [wallet hooks](https://docs.rheon.io/integration/ai/embedding/wallet-hooks.md). |

`Rheon.open` answers a handle: `close()` closes the widget, and `on(type, callback)` adds a
listener for one event type. `overlay` and `popup` close themselves when the user closes the
widget; `inline` does not, so call `close()` on `rheon:close_requested`. Open `popup` and `tab`
inside your click handler: browsers block a window opened later, and you get
`rheon:popup_blocked`. A frame gets the permissions the widget needs (`allow="payment; camera;
microphone; geolocation; clipboard-write; publickey-credentials-get"`): payment sheets, a camera
for identity checks, copy buttons, passkeys.

## Events

Each event has `type` and `eventId`, and the widget's events also `sessionId` and `payload`. The
same fact (a transaction created, a status, a virtual account) keeps its `eventId` across reloads,
so you can drop repeats. Events carry no personal data and are hints: your server's read of the
transaction is the result.

| Event | Payload |
|---|---|
| `rheon:ready` | The widget loaded. |
| `rheon:resize` | `height`: the content height. `inline` follows it. |
| `rheon:step` | `step` (`amount`, `method`, `destination`, `review`, `verification`, `payment`, `status`, `done`, `help`, `other`) and `journey`. |
| `rheon:transaction_created` | `transactionId` and `journey`. |
| `rheon:transaction_updated` | `transactionId` and `status`: `pending` while the payment runs, then `completed`, `failed`, `expired` or `refunded`; `unknown` while Rheon checks it. `GET /v1/transactions/{id}` tells the steps inside `pending`. |
| `rheon:virtual_account_ready` | `virtualAccountId`. |
| `rheon:kyc_required` | The user must verify before paying. |
| `rheon:external_opened` | A provider page opened, `kind` `iframe`, `popup`, `redirect` or `link`. |
| `rheon:close_requested` | The user closed the widget. |
| `rheon:session_expired` | The visit ended: open a new session. |
| `rheon:error` | `code`: an error code. |
| `rheon:closed` | From `embed.js`: the `overlay` or `popup` is gone, `surface` and `by` (`close_button`, `escape`, `window`, `widget`, `partner`, `launch_failed`). |
| `rheon:popup_blocked` | From `embed.js`: the browser blocked the `popup` or `tab`. |
| `rheon:launch_failed` | From `embed.js`: the `partner_origin` launch was refused. |

New event types and values can appear: skip what you do not know. `tab` gets only the
`embed.js` events, and a page without `embed.js` gets none; follow the transaction from your
server.

On a `bridge` visit, `transactionId` is the cross-chain transfer's id: read it as on
[Cross-chain transfers](https://docs.rheon.io/integration/ai/products/bridge.md), not with `GET /v1/transactions/{id}`. The event says
`failed` for a `refunded` transfer and `unknown` for a `partial` one.

On a `bridge` visit the widget tells the user the transfer is done as soon as the money is in the
destination wallet. Your page gets `completed` a little later, once Rheon has confirmed the
delivery, or `unknown` when that check fails.

## Without embed.js

- **A frame:** put `widgetUrl` in an `iframe` with the `allow` list above, on a page on your
  allowed websites (on `embedOrigin` when you sent it). It works without events.
- **A link:** send the user to `widgetUrl` (a redirect or a new tab).

Both need `launchAuthorization` `direct_link`.

## Launch only from your page

With `launchAuthorization` `partner_origin` and `embedOrigin`, the visit opens only from that
page, also as a top-level window, so a copied `widgetUrl` opens nothing elsewhere. The session
answer then carries `launchAuthorization` `{mode, url}`: pass it to `Rheon.open` unchanged.
Before showing the widget, `embed.js` asks `POST /v1/widget/launch-authorizations` from your page
for a one-use grant (60 seconds). When it is refused (a page off the list), the widget does not
open and you get `rheon:launch_failed`. This mode needs `embed.js`.

## After the visit

- `GET /v1/transactions/{id}` with the id from `rheon:transaction_created`, or your webhooks,
  gives the status you rely on.
- `GET /v1/widget/orders` with `externalOrderId` (your key, from your server) finds the
  transaction a visit made for your order id: `404` while there is none, and `400
  invalid_request` with `details.reason` `ambiguous_order` when more than one payment carries it
  (a failed try included). It does not find a `bridge` transfer.
