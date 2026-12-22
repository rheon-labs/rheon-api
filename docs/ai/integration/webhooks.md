# Webhooks

> Rheon tells your server when a transaction, deposit, virtual account or customer identity changes.

> **Note:** **Sandbox and production keys.** Webhooks work the same with both. Register one endpoint
> for each environment, with that environment's key.

A webhook tells your server that one of your resources changed, so you do not have to poll. An
event carries ids and a version only, never customer, bank or wallet data: read the resource
with its GET for the facts. That GET stays the answer you rely on.

## Register your endpoint

You have one endpoint per environment. Register it with `POST /v1/webhook-endpoints`:

```http
POST /v1/webhook-endpoints
Idempotency-Key: 6b1d0f3e-2a9c-4e7b-8d5f-1c3a7e9b2d40
Content-Type: application/json

{
  "url": "https://hooks.partner.example/rheon"
}
```

The answer is `201` with `endpointId`, `keyId` and, this once, `signingKey.secret`. Keep the
secret on your server. A retry with the same `Idempotency-Key` shows it again; no other call does.

- `url` must be `https://` on port 443, with a host name (no IP address, no user or password),
  and every address of the host must be public. Otherwise the answer is `400 invalid_request`
  with `details.reason` `webhook_url_invalid`.
- A second endpoint answers `409 invalid_state` with `details.reason` `webhook_endpoint_exists`.
  To change the address, delete the endpoint and register a new one.
- `GET /v1/webhook-endpoints` shows your endpoint, without its secret.
- Events are written only while an endpoint exists: changes before you register, or after you
  delete it, send nothing.

## Events

Rheon POSTs one JSON event per change:

```json
{
  "eventId": "wev_3f6c0b9e1d3a4c559f0e6a1b2c3d4e5f",
  "type": "deposit.updated",
  "environment": "sandbox",
  "createdAt": "2026-11-20T12:03:10.000Z",
  "data": {
    "resourceType": "deposit",
    "resourceId": "txn_01m3282x4v7c0m8h3n9k2q7f5e",
    "version": 3,
    "virtualAccountId": "vac_01m3282x4v7c0m8h3n9k2q7f5f"
  }
}
```

| `type` | What changed | Read it with |
| --- | --- | --- |
| `transaction.updated` | A transaction | `GET /v1/transactions/{id}` |
| `deposit.updated` | A deposit into a virtual account (`virtualAccountId` names the account) | `GET /v1/virtual-accounts/{id}/transactions` |
| `virtual_account.updated` | A virtual account | `GET /v1/virtual-accounts/{id}` |
| `customer.identity.updated` | A customer's identity (`target` names the identity target) | `GET /v1/customers/{id}` |
| `customer.currency_access.updated` | A customer's [currency access](https://docs.rheon.io/integration/ai/products/currency-access.md) (`target` and `currency` name the entry) | `GET /v1/customers/{id}` |
| `data_request.updated` | A [data request](https://docs.rheon.io/integration/ai/integration/data-requests.md) opened, changed or closed (`target` names the identity target). | `GET /v1/data-requests/{id}` |

- `version` grows with every change of the resource. For `customer.identity.updated` it counts
  per identity target: compare it per customer and `target`, never across targets. For
  `customer.currency_access.updated` it counts per customer, `target` and `currency`.
- Events can arrive more than once and out of order. Deduplicate on `eventId` (a redelivery
  sends the same id) and keep the highest `version` per resource (per customer and `target` for
  an identity): an event older than what you already read changes nothing.

## Answer and retries

Answer any `2xx` within 10 seconds, then do your work. Anything else, or no answer, is tried again
after 1 minute, 5 minutes, 30 minutes, 2 hours, 6 hours, 12 hours and 24 hours; after that the
delivery is `failed`. Rheon checks your host's addresses again before every delivery, connects
only to a public address and never follows a redirect, so a redirect counts as a failure.

`GET /v1/webhook-events` lists the last 100 events of the past 7 days, newest first, each with
its `delivery`: `state` (`pending`, `delivered`, `failed` or `dropped`), `attempts`,
`lastStatus` (your endpoint's last HTTP status, null when it gave none) and `lastAttemptAt`. Add
`?state=failed` to see only those. Events are kept 7 days.

`POST /v1/webhook-events/{id}/redeliver` (with an `Idempotency-Key`) queues an event again,
signed with the current key. If its endpoint was deleted, the answer is `409 invalid_state` with
`details.reason` `webhook_endpoint_deleted`.

## Check the signature

Every delivery has three headers:

- `Rheon-Event-Id`: the event's `eventId`.
- `Rheon-Key-Id`: the key that signed it.
- `Rheon-Signature`: `t=<unix seconds>,v1=<hex>`, where `v1` is the HMAC-SHA256 of
  `<t>.<raw body>`, keyed with your secret's text.

Compute it over the body exactly as you received it, before parsing the JSON, compare it in
constant time, and refuse an old `t` (the examples allow 5 minutes). Only then trust the body.

Node:

```js
import { createHmac, timingSafeEqual } from "node:crypto";

// rawBody: the request body as received (a Buffer or string), before JSON parsing
export function verifyRheonSignature(rawBody, header, secret, toleranceSeconds = 300) {
  const parts = Object.fromEntries(
    String(header).split(",").map((part) => part.trim().split("=", 2)),
  );
  if (!/^\d+$/.test(parts.t ?? "") || !parts.v1) return false;
  if (Math.abs(Date.now() / 1000 - Number(parts.t)) > toleranceSeconds) return false;
  const expected = createHmac("sha256", secret).update(`${parts.t}.`).update(rawBody).digest("hex");
  const a = Buffer.from(expected);
  const b = Buffer.from(parts.v1);
  return a.length === b.length && timingSafeEqual(a, b);
}
```

Python:

```python
import hashlib, hmac, time

def verify_rheon_signature(raw_body: bytes, header: str, secret: str, tolerance_seconds: int = 300) -> bool:
    parts = dict(p.strip().split("=", 1) for p in header.split(",") if "=" in p)
    t, v1 = parts.get("t", ""), parts.get("v1", "")
    if not t.isdigit() or not v1:
        return False
    if abs(time.time() - int(t)) > tolerance_seconds:
        return False
    expected = hmac.new(secret.encode(), t.encode() + b"." + raw_body, hashlib.sha256).hexdigest()
    return hmac.compare_digest(expected, v1)
```

With Express, read the body with `express.raw({ type: "application/json" })` so it reaches the
check unchanged.

## Rotate the key or delete the endpoint

- `POST /v1/webhook-endpoints/{id}/rotate-key` answers a new `keyId` and its secret, shown once.
  Every delivery from then on, retries included, is signed with the new key, so switch your
  server to it right away. A delivery that failed meanwhile is retried, or redeliver it.
- `POST /v1/webhook-endpoints/{id}/delete` stops new events and drops the undelivered ones.
  Register a new endpoint to start again.

Both need an `Idempotency-Key`. All webhook calls are in the [API reference](https://docs.rheon.io/integration/ai/api-reference.md).
