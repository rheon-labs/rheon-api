# Onboarding errors

> The codes of customer creation, a share token and data requests.

These codes come on top of the [errors every call can answer](https://docs.rheon.io/integration/ai/concepts/errors.md).

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | A `contact` without `contact.firstName`, `contact.lastName`, `contact.email` or `contact.country` (every target needs them) is refused by the request check: `details.issues` names the field. A `contact` without `contact.employmentStatus` where the target lists it in `requiredContactFields` (see [your config](https://docs.rheon.io/integration/ai/integration/config.md); only some providers use it): `details.missingFields` names it. Either way nothing is stored. Send the request again with the missing field and a new `Idempotency-Key`. For a share token, also `details.reason` `contact_required` or `contact_not_accepted`, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md). A share token Rheon cannot use is refused here too, and nothing is sent or stored: `details.reason` `share_token_already_used` (Rheon already sent this same token for this customer and target: a share token works only once, so send a new one) or `share_token_not_accepted` (the target's provider takes a share token only when it opens the customer's account, which is already open, or the token kept for native Apple Pay was already sent or answered: send no other token for this target). |
| 409 `customer_exists` | That `externalId` already has a customer, and `details` carries its id. Use that customer. |
| 422 `identity_required` | For a share token, the customer is `rejected`: contact Rheon with the `customerId`. |
| 422 `identity_token_invalid` | In the API's list of codes, but no call answers it today. A share token the provider refuses does not fail your request: it is accepted (`201` for a new customer, `202` for a new share token), and the customer's identity then shows the outcome. A share token the provider finds invalid (for example expired) gives `needs_more_data` with `nextAction.type` `provide_share_token`, see [Send a share token](https://docs.rheon.io/integration/ai/integration/share-token.md). Rheon refuses some tokens itself before the provider sees them, with `400 invalid_request`: the same token sent twice (`share_token_already_used`) and a token the target takes no more (`share_token_not_accepted`), see the row above. A final refusal gives `rejected`. Other refusals can lead to a different outcome. Always follow the customer's `state` and `nextAction`, see [Follow the identity](https://docs.rheon.io/integration/ai/integration/identity-status.md). If you get this code anyway, contact Rheon with the request id. |

Data request writes can also answer `400 invalid_request` with `details.reason` `invalid_data`
(the data does not fit the request, `details.issues` says where) or `requirements_unsatisfied`
(submit before every requirement is met, `details.requirementIds` lists what is missing),
`409 revision_conflict` (the request changed: read it again), `409 invalid_state` (it takes no
data now), `413 payload_too_large` and `415 unsupported_media_type`.

The submit of a native Apple Pay questionnaire request also answers `400 invalid_request` with
`details.reason` `user_session_required` (send the user's `email` and `userIp`;
`details.missingFields` names what is missing), `email_mismatch` (send the email of the quote
that opened the request) or `user_ip_invalid` (send the user's public IP), and
`403 permission_denied` with `details.reason` `not_enabled` when the route's KYC before the
payment is switched off. Nothing is stored. See
[Native Apple Pay questionnaires](https://docs.rheon.io/integration/ai/integration/data-requests.md#native-apple-pay-questionnaires).
