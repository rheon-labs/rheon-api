# Follow the identity

> Poll the customer until the provider decides, and act on the next action.

On a `partner_kyc` route, the provider verifies the user from the KYC you shared, and you follow
its decision here. Poll `GET /v1/customers/{id}` until the state changes. `identity` is a list with one entry per
identity target, the provider that verifies the user, named in `target`. `dataRequests` lists
the data requests of that target that are not `closed`, each with its `status`. A customer
created with `externalId` alone reads `identity: []` until you send a share token.

Act on `nextAction.type`:

| `nextAction.type` | `state`, and what you do |
| --- | --- |
| `wait_for_review` | `pending`. Keep polling. |
| `none` | `verified`. The provider accepted the user, and onboarding is done. |
| `provide_data` | `needs_more_data`. The provider asks for more data: answer each data request listed in `dataRequestIds`, see [Data requests](https://docs.rheon.io/integration/ai/integration/data-requests.md). |
| `provide_share_token` | `needs_more_data`. Generate a new share token for the same user and send it for the `target` named in `nextAction`, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md). |
| `contact_support` | `needs_more_data` or `rejected`. Stop that user's journey and contact Rheon with the `customerId` before you send anything else. `rejected` is final: do not retry with the same data. |

A `verified` customer means that the provider accepted the user. It grants nothing by itself:
what your key may use is always what `GET /v1/config` reports.

For [Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding), the new
entry is `pending` with `nextAction.type` `none`: quote on the selected route to learn the
provider's next step. This is not `verified`, and polling the customer alone does not perform
the provider's quote-time eligibility check.

When the identity has to be `verified` depends on the product, not on the route's `kyc.mode`:

- The bank on-ramp, virtual accounts and the bank off-ramp need the identity to be `verified`
  first: until then a quote, or a new virtual account, answers `422 identity_required`.
- Native Apple Pay quotes a customer the provider has not verified yet, whatever the route's
  `kyc.mode`, unless the provider rejected them: the provider checks the user inside the
  payment when it needs to.

[Check a customer before you quote](https://docs.rheon.io/integration/ai/products/quote.md#check-a-customer-before-you-quote) tells you
for each route and customer.

## When an entry has a failureReason

An identity entry can also carry `failureReason`, only while its `state` is `needs_more_data`
and Rheon knows why the provider has no account or no share for the user. It is a code, a
colon, then plain words for your logs and support. Act on the code before the colon, together
with `nextAction`:

| Code | What happened, and what you do |
| --- | --- |
| `provider_account_not_created` | The provider did not open an account for this customer. When `nextAction` is `provide_share_token`, try again with `POST /v1/customers/{id}/identity`, with a new share token and the user's `contact`, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md). Otherwise contact Rheon with the `customerId`. |
| `provider_account_unconfirmed` | Rheon could not confirm whether the provider opened an account for this customer. Contact Rheon with the `customerId`. Nothing else is needed from you. |
| `identity_share_not_seen` | Rheon could not confirm that the provider received your earlier share. You can send a new share token with `POST /v1/customers/{id}/identity`. Rheon keeps checking for 24 hours: if the earlier share shows up first, Rheon uses it and does not send your new share token. |
| `identity_share_unconfirmed` | Rheon could not confirm whether the provider received the identity. Contact Rheon with the `customerId`, and do not send a new share token. |

`failureReason` is left out when there is nothing to tell, and it goes away once you send the
identity again.

For example, a customer that the provider asked for more data reads ("target_from_config" stands
for a `target` from `identityTargets` in `GET /v1/config`):

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "target_from_config",
      "providerEnvironment": "sandbox",
      "state": "needs_more_data",
      "nextAction": {
        "type": "provide_data",
        "dataRequestIds": ["drq_01m34ex7k2c9w5d8f3h6j1n4q0"]
      },
      "dataRequests": [
        {
          "status": "action_required",
          "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0"
        }
      ],
      "updatedAt": "2026-09-24T12:05:00.000Z"
    }
  ],
  "createdAt": "2026-09-24T12:00:00.000Z"
}
```

## The share token on native Apple Pay

This part is for a route whose `kyc.mode` is `partner_kyc`. On native Apple Pay, the provider
takes the share token only during the user's payment, so Rheon keeps it and passes it on during the user's Apple Pay quote (see
[When you verify users](https://docs.rheon.io/integration/ai/products/apple-pay.md#when-you-verify-users-share-their-kyc)). The
identity entry of such a customer also carries `shareToken`, with `status`, `updatedAt` and
sometimes `reason`. The token itself is never returned.

The provider's answer to the share also sets the entry's `state`. When `shareToken.status` turns
`accepted`, the entry reads `state` `verified` with `nextAction` `none`. When it turns `failed`,
the entry reads `rejected` with `nextAction` `contact_support`, the same as when the provider
said the user's verification failed before any token was sent. Every other `shareToken.status`
leaves the entry as it was. A decided entry does not change again: a later answer never turns a
`verified` entry `rejected`, or a `rejected` entry `verified`.

Contact-only customers have an additional stop: if a later quote observes the provider's
verification failure, public identity stays `rejected` with `contact_support`, even if an
earlier share was accepted or could not be used. The earlier share outcome is kept as history,
not permission to pay. This is the exception to the decided-entry rule above. A new token,
an earlier priced quote or an already-created transaction
does not clear this rejection.

| `shareToken.status` | What it means, and what you do |
| --- | --- |
| `kept_for_payment` | Kept until the user's Apple Pay quote (or a card quote, where Rheon switched that on: see [Card checkout](https://docs.rheon.io/integration/ai/products/card-checkout.md#a-share-token-kept-for-apple-pay-on-request)). Nothing to do. |
| `sent` | Passed to the provider, no answer read yet. Nothing to do. |
| `under_review` | The provider is reviewing it. Nothing to do: the payment may still ask the user to verify. |
| `accepted` | The provider verified the user, and the entry's `state` is `verified`. The payment goes through without a verification step on the product this answer was read for, Apple Pay or cards (see below the table). |
| `not_finished` | The provider's verification is not finished. The provider asks the user during the payment. |
| `not_usable` | The provider cannot use a share for this user. It verifies the user itself during the payment. |
| `failed` | The provider's verification failed, and the entry's `state` is `rejected` with `nextAction` `contact_support`. This user cannot pay on this route. |
| `documents_outdated` | The provider refused the token because the user's identity document or proof of address behind it is no longer current. The entry reads `needs_more_data` with `nextAction` `provide_share_token`, and `failureReason` starts with `share_token_documents_outdated`. Verify the user again on your side, then send a fresh share token: the entry turns `pending` again and the next quote passes the new token on once. |
| `expired` | The token waited too long (18 minutes after Rheon received it) and was never sent. The provider verifies the user during the payment, or send a fresh share token without `contact` shortly before the payment. |
| `not_kept` | The token was not kept and never sent; the provider verifies the user during the payment. `reason` says why: `terms_not_accepted` (`termsAccepted` was not `true`) or `email_too_long` (the email is longer than the provider takes, 64 characters). |

While `shareToken.status` reads `sent`, `under_review` or `not_finished`, every native Apple Pay
quote for this customer reads the user's verification status at the provider again, at any
amount: it turns `accepted` once the provider verified the user, or `failed`, and the quote is
refused with `provider_kyc_failed`, when the verification failed. A card quote does the same on a card route
where Rheon switched the share token on, when its `email` is the one the token came with. Nothing
reads the status between quotes.

Rheon keeps one share and one `shareToken.status` per customer for native Apple Pay and card
checkout, and it holds the last answer read for either. The provider can hold a separate user for
each, even with the same email, and each has its own verification: one completed for cards does not
automatically count for Apple Pay, or the other way round. So `accepted` after a card quote does
not prove that the user is verified for Apple Pay: the Apple Pay quote decides.

After a failed verification, every later quote for this
customer stops at the `rejected` entry, before any call to the provider:
`422 identity_required` with `nextAction` `contact_support`.

A fresh share token replaces a token that was never sent. Once the provider took one, or
answered it, another token answers `400 invalid_request` with `details.reason`
`share_token_not_accepted`, and nothing is stored. The one exception is a token the provider
refused as `documents_outdated`: a fresh token for it is taken.

## Verify again, revoke a share, delete a customer

- **Verify again:** the provider asks for it through the same entry. It returns to
  `needs_more_data` with `provide_share_token` (send a new token for the same user) or
  `provide_data` (answer the data requests). You cannot start it yourself: a token sent while
  the entry asks for nothing is not passed on, and a new token does not reset a `rejected`
  user. To ask for it, contact Rheon with the `customerId`. On the bank routes (bank on-ramp,
  virtual accounts, bank off-ramp), the provider then opens a new check that reaches you the
  same way.
- **Revoke a share:** the API has no call for it. Rheon passes each share token on at most
  once and never sends it again. The sharing itself is set up and ended in your identity
  verification service. Ending it stops further shares, but on the bank routes the provider
  keeps the data it already received, under the retention rules below.
- **Delete a customer:** the API has no call for it. Rheon keeps no store of identity
  documents: a file you send for a data request is deleted once the provider confirms it got
  it, and expires after one day. To have a customer deleted, contact Rheon with the
  `customerId`. On the bank routes, the provider then closes the user's account; it keeps the
  user's KYC and transaction records for its regulatory retention period, so they are not
  erased at once.
