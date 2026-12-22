# Prefilled links

> Open the widget with the journey, payment method, currency, amount, token, network and wallet already chosen, so the user only confirms.

A prefilled link opens the widget with everything already chosen. The user lands on the review
and only confirms. You set the choices from your server when you create the widget session, so
nobody can change the wallet or a locked amount by editing the link.

## Set the choices on the session

From your server, with your secret key and an `Idempotency-Key`:

```http
POST /v1/widget/sessions
Authorization: Bearer rk_sbx_...
Idempotency-Key: 6b1f0c2e-4a7d-4f3b-9e58-1d2c3b4a5f60
Content-Type: application/json

{
  "journeys": ["buy"],
  "fiatCurrency": "EUR",
  "fiatCurrencyLocked": true,
  "amount": "50.00",
  "amountLocked": true,
  "asset": { "symbol": "USDC", "chain": "base-sepolia" },
  "assetLocked": true,
  "destination": {
    "mode": "partner_fixed",
    "walletAddress": "0x1111111111111111111111111111111111111111",
    "chain": "base-sepolia",
    "assets": ["USDC"]
  },
  "open": { "journey": "buy", "method": "bank", "step": "review" }
}
```

Send the user to the answer's `widgetUrl`. It works once and only for about 15 minutes, so
create it when the user clicks, not ahead of time.

| Field | What it does |
|---|---|
| `open.journey` | The journey the widget opens on: `buy`, `sell`, `va_deposit` or `bridge`. Must be one of the session's `journeys`. |
| `open.method` | The payment method picked on that journey: `bank`, `card`, `apple_pay_hosted`, `apple_pay` or `google_pay`. |
| `open.bridge` | The bridge's two tokens, `{ "from": {symbol, chain}, "to": {symbol, chain} }`. On one chain it is a swap. |
| `open.step` | `home` (default) or `review`: go past the home screen once everything is filled. |
| `fiatCurrency`, `amount`, `asset` | The currency, the amount the user pays (fiat for a buy, the token for a sell) and the token with its network. |
| `fiatCurrencyLocked`, `amountLocked`, `assetLocked` | `true`: the user cannot change that value. Without a lock it is only preselected. |
| `destination` | `partner_fixed` fixes the wallet. The user cannot change it. Without it the user gives a wallet in the widget. |

## What the user sees

- With `step: "review"` and everything filled, the widget opens on the review. The user checks
  it and confirms. Nothing is created or paid before that.
- If something is still missing, such as a wallet when you did not fix one, the widget stops on
  that step. Then it goes on to the review.
- If a route goes off between creating the session and opening it, the widget opens on its home
  screen. The user can pick another method there.

## Values the session does not offer

Session create refuses a value your routes do not offer with `400 invalid_request`. The
answer's `details.field` names the field, for example `open.method`. Create the session again
without that field. Nothing is stored for a refused request.

## Link parameters on Rheon's own page

Rheon's own widget page also takes the choices in its address. This is useful for testing and
sharing:

```text
https://buy.sandbox.rheon.io/bridge/?journey=buy&method=card&fiat=EUR&amount=50&token=USDT&network=ethereum-sepolia&step=review
```

| Parameter | Example |
|---|---|
| journey | buy, sell, swap, bridge, account |
| method | bank, card, apple_pay_hosted, apple_pay, google_pay |
| fiat | EUR |
| amount | 50 |
| token, network | USDC, base-sepolia |
| from_token, from_network, to_token, to_network | the swap or bridge pair |
| step | review |

These parameters only preselect. The user can still change each one. **A wallet is never taken
from the address**: anyone could edit it. The user gives the wallet in the widget. To fix a
wallet, create the session from your server as shown above.

An unknown or malformed value is left out. If the page cannot offer the choices together, the
widget opens on its home screen with nothing preselected. A link never breaks the page.

The address follows the user's choices on Rheon's own page and on the widget opened on its own:
the journey, method, currency, amount, token and network, and for a swap or bridge the two tokens
and networks. A refresh keeps what the user chose, and a copied link opens a new visit with the
same values filled in. The address never holds a wallet, bank details, a name or an email. When
the widget runs inside your site, your page's address is never changed.
