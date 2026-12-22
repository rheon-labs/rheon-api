# Payment errors

> The codes of transactions and virtual accounts.

These codes come on top of the [errors every call can answer](https://docs.rheon.io/integration/ai/concepts/errors.md).

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | The same code answers a `provider` that is not the route's, a route or body that does not fit the call (such as an on-ramp body for an off-ramp quote), an off-ramp IBAN with wrong check digits, and a deposit page cursor from another list. |
| 400 `quote_expired` | The quote expired or was already used. Take a new quote. |
| 400 `no_route` | On a transaction, the quote's route changed after the quote: take a new quote. |
| 403 `permission_denied` | Payments on a route are not available for your key; `details` names the stage `payments`, the reason and the `routeId`. Nothing is created. Check `GET /v1/config`, then ask Rheon. |
| 422 `identity_required` | A transaction or virtual account for a customer that is not `verified`; `details.identity` shows its identity. Finish onboarding first. |

## Bank off-ramp failure reasons

A bank off-ramp can also be created with `201` and then read `failed`, with the reason in
`failureReason`. It is plain text for your logs and support, not a code. Take a new quote
before you try again: the quote of a failed transaction is used.

| `failureReason` | What it means, and what you do |
| --- | --- |
| Provider reports the bank account as existing but does not list it | The provider says this bank account is already saved, but Rheon could not find that bank account at the provider for this customer with this exact IBAN, `firstName` and `lastName`. No crypto was asked for and nothing moved. Send the IBAN with the same `firstName` and `lastName` as before, or use another IBAN of the user. In the sandbox, use a valid test IBAN of your own, never one copied from the docs. |

## Native Apple Pay: KYC asked at payment

On a native Apple Pay route with KYC before the payment, a transaction can read `expired` with
`instructions` null and a `failureReason` that starts with `provider_kyc_required`: the provider
still asked for the user's verification when the payment was sent, and no verification page is
shown. The user does not pay on this transaction: take a new quote and pay with a new
transaction. If the provider takes that payment after all, the transaction moves on to
`processing` and `completed`, and its `failureReason` then starts with `late_payment_accepted`.
See [Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment).
