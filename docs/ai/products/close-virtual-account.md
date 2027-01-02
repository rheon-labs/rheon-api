# Close a company's virtual account

> Close a company's virtual account, so its IBAN is no longer handed out and the company can open a new one.

> **Warning:** **Sandbox only, and only for a company's account.** On production the call answers
> `403 permission_denied` with `details.reason` `virtual_account_close_sandbox_only`. For an
> account of a customer without `customerType` `business` it answers `403 permission_denied` with
> `details.reason` `virtual_account_close_not_offered`. A person's virtual account cannot be closed
> through the API.

A company (a customer whose `GET /v1/customers/{id}` shows `customerType` `business`) can hold
several live [virtual accounts](https://docs.rheon.io/integration/ai/products/virtual-account.md), one per proven wallet. Close an
account when the company stops using it. To receive into another wallet, open another account with `POST /v1/virtual-accounts` and a new
[wallet proof](https://docs.rheon.io/integration/ai/products/company-onboarding.md#prove-the-companys-wallet).

## Ask for the close

The call has no body:

```http
POST /v1/virtual-accounts/vac_01m32b7q3k9d2x8w4r6t1y5z0a/close
Idempotency-Key: 4f2b8d1c-7a3e-4c9b-b5d0-2e6f1a8c3d97
```

The answer is `202` with the account. It is still `active`, `close.state` is `requested` and
`receivingDetails` is null. Shortened:

```json
{
  "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "state": "active",
  "receivingDetails": null,
  "reference": "company-7-eur",
  "close": {
    "state": "requested",
    "requestedAt": "2026-11-21T07:10:00.000Z",
    "reason": null
  }
}
```

- From this answer on, the IBAN is no longer shown: stop showing it to the company.
- Rheon asks the provider in the background. Nothing more is needed from you.
- A second request answers the same account and asks the provider nothing.
- An account that is not open at the provider yet (still `provisioning`) answers
  `409 invalid_state` with `details.reason` `virtual_account_not_ready`.
- An id your key cannot see answers `404 not_found`.

## Follow it to the end

Read `GET /v1/virtual-accounts/{id}` until one of these:

| What you read | What it means |
| --- | --- |
| `state` `inactive` | The provider shows the account closed. `inactive` is final. The company can now open a new account. |
| `state` `active`, `close.state` `refused` | The provider does not close this account. It stays active, its `receivingDetails` show again, and `close.reason` says why. |

With a [webhook](https://docs.rheon.io/integration/ai/integration/webhooks.md) endpoint registered, the account turning `inactive` is a
`virtual_account.updated` event.

## Money after the close

A bank can still send money to a closed IBAN, for example from a payer who still has the old
details. Rheon records it and delivers it to the account's wallet like any deposit: it shows in
`GET /v1/virtual-accounts/{id}/transactions`, and Rheon reviews it.

## Good to know

- Only a company's account can be closed, and only in the sandbox.
- Closing is the only change to an open account: its wallet and currency cannot be changed.
  Close it and open a new one instead.
- A virtual account only receives money. To pay the company's crypto out to its own bank account,
  use the [bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md) ("A company's own account").
