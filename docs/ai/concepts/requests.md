# Requests, retries and polling

> Idempotency keys, safe retries, polling, rate limits and request ids.

## Idempotency

Every POST needs an `Idempotency-Key` header, 1 to 200 characters; a UUID works.

- The same key with the same request returns the first answer again, for 24 hours, with the
  header `idempotent-replayed: true`. After 24 hours a finished key is forgotten; a key whose
  first request stopped without any answer is kept until we resolve it.
  Wallet session POSTs are an exception: successful replay projects the current session
  action/state, not the initial answer. See [Wallet recovery](https://docs.rheon.io/integration/ai/integration/wallets.md#recover-without-repeating-a-signature-or-payment).
- The same key with a different body answers `409 idempotency_conflict`.
- Use a new key for every new action. If a call times out or you get no answer, send the
  exact same request with the same key; never send it again under a new key.
- An answer below 500 from the endpoint is stored and replayed for that key, errors included:
  after you fix a rejected request, send it with a new key. Answers that never reach the
  endpoint (`401`, `429`, a missing or too long `Idempotency-Key`, a body that is not JSON)
  are not stored. A 5xx answer is not stored either, and neither is any answer with
  `"safe": true` in `retry`: the same request with the same key is safe to send again, after
  `retry.afterMs`.
- While the first request with a key is still running, a second one with the same key waits
  and can answer `409 idempotency_conflict` with `"safe": true` in `retry`. Send it again later
  with the same key. On a share token request, a `409` can also mean that a share for that customer is still
  running, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md).
- If the first request with a key stopped without any answer, a retry with the same key 10
  minutes or more later answers `409 idempotency_conflict` with `details.reason`
  `unresolved_after_crash` and `"safe": false` in `retry`. The first request may have run. Do
  not send it again under a new key: check whether what you asked for exists (read it with its
  GET; for a customer, create it again with the same `externalId`: if it exists, the answer
  is `409 customer_exists` with its id and nothing on it changes), or contact support with the
  key. This answer is not stored, so once we resolve the key, the same retry gets the real
  result.

## Store every id

There is no list of customers, so keep each `customerId` Rheon returns with your own records.

## Polling and webhooks

Reading a customer returns the state Rheon stores and never calls the provider; Rheon keeps
that state current from the provider's events and its own checks. Poll customers until they reach the state you wait for.
[Webhooks](https://docs.rheon.io/integration/ai/integration/webhooks.md) can tell your server when to read again; the
read stays the answer you rely on.

## Rate limit

Each key has a per-minute budget. `x-ratelimit-remaining` shows what is left; over the budget
you get `429 rate_limited` with a `retry-after` header in seconds.

Too many failed API key checks in a minute (in total, or from one client where Rheon can tell
clients apart) also answer `429 rate_limited` with a `retry-after` header, before the key is
checked, for any key that has not worked recently. A key that worked in the last 15 minutes is
not held back. Under that limit a missing, unknown or revoked key answers `401 unauthorized`.

## Request id

Every answer carries an `x-request-id` header and every error an `error.requestId`. Quote it
when you contact Rheon, see [Support](https://docs.rheon.io/integration/ai/integration/support.md).
