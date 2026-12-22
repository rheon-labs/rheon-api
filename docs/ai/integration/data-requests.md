# Data requests

> When the provider needs more data than the shared KYC gave it.

On a `partner_kyc` route, when the provider needs more from a user than the shared KYC gave it (some fields, a questionnaire,
photos of a document), the identity shows `needs_more_data` with `"type": "provide_data"`.
Each id in `nextAction.dataRequestIds` is a data request (`drq_...`).

- `GET /v1/data-requests/{id}` shows what the request asks for (`requirements`), its
  `revision` and its `status`. Collect the data in your own UI, then send it with the current
  `revision`: answers and questionnaires with `POST /v1/data-requests/{id}/responses`, each
  file with `POST /v1/data-requests/{id}/documents` (the file's bytes are the body, the
  country that issued the document goes in the `Document-Issuing-Country` header, never in the
  URL, since it says something about the user). When every
  requirement is met, send `POST /v1/data-requests/{id}/submit` with the same `revision`; Rheon
  then delivers the data to the provider in the background. The fields of each call are in the
  API reference.
- A submitted request is `submitting` while Rheon delivers it and `in_review` while the
  provider reviews it. When no request of that target is `action_required` or `blocked`, the
  identity reads `pending`, and the provider's decision shows on the identity as in
  [Follow the identity](https://docs.rheon.io/integration/ai/integration/identity-status.md).
- A request with the status `blocked` needs something the API cannot answer, and the identity
  shows `contact_support`. Contact Rheon with the `dataRequestId`.
- A `closed` request needs nothing more: the provider decided without it, or replaced it with
  a new one.

## Field types

Each `field` node has a `type`, the format of its value:

- `text`: any text.
- `date`: a date as YYYY-MM-DD.
- `phone`: an E.164 number, such as `+14155550123`.
- `country`: an ISO 3166-1 alpha-2 code, such as `US`.
- `subdivision`: an ISO 3166-2 code, the country, a hyphen and 1 to 3 letters or digits, such as
  `US-CA`.

Field types may gain values over time, without a new `schemaVersion`. Show a field of a type you
do not know as a plain text input; Rheon checks the value when you send it.

## Address and SSN

A request asks for the user's home address as a `group` of fields: `address.country` (a
`country`), and `address.postCode`, `address.town` and `address.street` (each a `text`). For a
user in the United States the address has a fifth part, `address.state`, a `subdivision`: the
state's ISO 3166-2 code, such as `US-CA`. Send the parts with
`POST /v1/data-requests/{id}/responses` like any other field. Rheon passes them to the provider
as one address.

The address is always required, and no document can replace it. Send every part: with a part
missing, the submit answers `400 invalid_request` with `details.reason`
`requirements_unsatisfied`, and `details.requirementIds` names the id of each missing part. An
`address.state` in another format, such as `CA` or `California`, is refused when you send it: `400 invalid_request` with `details.reason` `invalid_data`, and
`details.issues` names the key with the problem `invalid_format`.

A request for a user in the United States can also ask for the user's Social Security number,
a `text` field with the key `ssn`. Always build your form from `requirements`.

## Native Apple Pay questionnaires

On a native Apple Pay route with KYC before the payment, the provider can ask the user a
compliance questionnaire before the payment. The quote then opens a data request for
the customer and answers with its id, see
[Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment).
KYC before the payment is off by default and Rheon turns it on per route.
On a route without it, no quote opens such a request. It works like the requests above, with these
differences:

- `requirements` is one `group` with one `questionnaire` node per questionnaire the provider
  asks. Its `templateId` is `<TYPE>.v<n>`. Every question is `single_choice` and required: answer
  each with one choice `id` in `values`, with `POST /v1/data-requests/{id}/responses` and the
  node's `templateId` in `questionnaires`. The country question lists all 249 ISO 3166-1 alpha-2
  countries: each choice's `id` is the upper-case code and its `label` the country's English
  name.
- A questionnaire Rheon cannot show (for example a question without choices) opens the request
  `blocked`, with a `blockers` entry for it, such as `question_type`. It stays `blocked`: the user
  cannot pay with Apple Pay on that route, so offer another route.
- `POST /v1/data-requests/{id}/submit` also needs the user's `email`, the same as on the quote
  that opened the request, and `userIp`, the user's public IP. Rheon keeps both encrypted for
  that delivery only, at most 1 hour, and never shows them back. Without them the answer is
  `400 invalid_request` with `details.reason` `user_session_required` and
  `details.missingFields` naming what is missing. Another email answers `email_mismatch`, an IP
  that is not public `user_ip_invalid`. The submit answers `403 permission_denied` with
  `details.reason` `not_enabled` when the route's KYC before the payment is switched off.
  Nothing is stored when a submit is refused.
- Rheon sends each questionnaire to the provider on its own. When the provider takes them, the
  request is `in_review`. When the provider refuses one, the request is `action_required`
  with `lastDelivery.outcome` `refused`, and `refusedRequirementIds` names that questionnaire:
  fix its answers, then submit again. When the delivery could not start (for example the hour
  passed before it ran), it is `action_required` with `lastDelivery.outcome` `failed`: submit
  again. When the provider gives no answer, the request stays `in_review` and Rheon never sends
  it again on its own: quote again.
- The provider has no review to follow here: the next quote asks the provider whether it still
  needs the questionnaire. When it no longer asks, that quote goes on and the request is
  `closed`. When it asks again for an answer it never got, the request is back to
  `action_required` with `lastDelivery.outcome` `failed`: answer and submit it again. When it asks
  the same questionnaire again after it got the answers, the request is `blocked` and the quote
  stops for 24 hours, see
  [Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment).
- A new or changed questionnaire comes as a new `revision` of the same request, or as a new
  request once the old one is `closed`. Always answer the ids of the latest quote.

The errors of the data request calls are in [Onboarding errors](https://docs.rheon.io/integration/ai/concepts/onboarding-errors.md).
