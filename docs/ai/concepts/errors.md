# Errors

> One error envelope, and the codes every call can answer.

Every error has the same envelope:

```json
{
  "error": {
    "code": "customer_exists",
    "message": "A customer with this externalId already exists",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
      "externalId": "partner-user-42"
    },
    "retry": { "safe": false, "afterMs": null, "action": "use_existing" }
  }
}
```

Branch on `code`, and on `details.reason` where the table names one; `message` is for your
logs. `details` and `retry` appear when they help: `retry.safe` says whether the same request
with the same key is safe to send again, `retry.afterMs` how long to wait first, and
`retry.action` what to do next. A provider's own error code, when there is one, is in
`partnerCode`, for support.

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | A field is missing or malformed; `details` names it when it can. Fix it and send it with a new key. |
| 401 `unauthorized` | The key is missing, unknown or revoked. Check the key. |
| 403 `permission_denied` | A stage or identity target is not available for your key; `details` names the stage, the reason and the target. Nothing is created. A `details.reason` of `not_enabled` means it is not switched on for your account yet: ask Rheon. Check `GET /v1/config` for the current status. |
| 404 `not_found` | Unknown id, or an id of another partner or environment. Use the ids from your own answers and your config. |
| 409 `idempotency_conflict` | The key was used for a different request, or a request is still running. Different request: new key. Still running (`"safe": true` in `retry`): send the same request with the same key after `retry.afterMs`. On a share token request it can also mean a share for that customer is still running, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md). |
| 429 `rate_limited` | Over your key's per-minute budget. Also answered before the key is checked, when there were too many failed API key checks in a minute (in total, or from one client where Rheon can tell clients apart), for any key that has not worked recently; a key that worked in the last 15 minutes is not held back. Wait `retry-after` seconds. |
| 500 `internal` | An error on Rheon's side. Send the same request with the same key after a short wait. |
