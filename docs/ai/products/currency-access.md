# Currency access

> A verified customer asks the provider for another currency (USD for a person or a company, GBP for a company, BRL for both, AUD for a person). A person answers the provider's questions through the API, a company on the provider's own page.

> **Warning:** **Sandbox first.** On production the call answers `403 permission_denied` with `details.reason`
> `currency_access_sandbox_only` for a currency Rheon has not switched on in production yet.

> **Note:** **What an approval opens.** An approved `USD` access lets a person or a company open their own
> [virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md) in dollars, and a company's `GBP` access one in
> pounds. EUR virtual accounts need no such
> request.

A verified customer, a person or a company (a customer whose `GET /v1/customers/{id}` shows
`customerType` `business`, see [Onboard a company](https://docs.rheon.io/integration/ai/products/company-onboarding.md)), can ask its
identity target's provider to allow it another currency. Four currencies can be asked:

- `USD`, for a verified person or company. It opens the customer's own USD virtual account (ACH
  and wire). For a person, the provider asks for a phone number and an address.
- `GBP`, for a company only. It opens the company's GBP virtual account (sort code, Faster
  Payments).
- `BRL`, for a verified person or company. It opens the BRL routes of the
  [bank on-ramp](https://docs.rheon.io/integration/ai/products/bank-onramp.md) and the [bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md) (Pix) for
  that customer. The provider asks for an ID document, a phone number and an address.
- `AUD`, for a verified person. The provider asks for the address's state; it approves only
  when the person's identity check holds an ID document. AUD virtual accounts are no longer
  offered (the provider ends them on 7 January 2027), so approval opens no account, see
  [Virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md).

The provider may ask for more information first. A person gives it through the API, as
[data requests](#a-persons-questions-data-requests); a company's representative gives it on the
provider's own pages.

## Ask for USD

```http
POST /v1/customers/cus_01m7x9a2b3c4d5e6f7g8h9j0k1/currency-access
Idempotency-Key: 9c4e2a7b-1d5f-4b8e-a3c6-0f7d2e9b4a18
Content-Type: application/json

{
  "target": "target_from_config",
  "currency": "USD"
}
```

"target_from_config" stands for the `target` of the company's identity, as `GET /v1/config` and
the customer's `identity` give it. The answer is `202` with the customer and its new
`currencyAccess` entry. Shortened:

```json
{
  "customerId": "cus_01m7x9a2b3c4d5e6f7g8h9j0k1",
  "customerType": "business",
  "currencyAccess": [
    {
      "target": "target_from_config",
      "currency": "USD",
      "state": "requesting",
      "updatedAt": "2026-11-21T09:14:02.000Z"
    }
  ]
}
```

Rheon asks the provider in the background, once. A second request answers the same entry and
asks nothing again.

Refused before anything is stored or asked:

| Answer | `details.reason` | When |
| --- | --- | --- |
| `400 invalid_request` | `customer_type_not_business` | `GBP` for a customer that is not a company. |
| `422 identity_required` | `identity_not_verified` | The customer's identity at `target` is not `verified` yet. Finish its verification first. |
| `403 permission_denied` | `currency_not_offered` | The target's provider does not offer this currency. |
| `403 permission_denied` | `currency_access_sandbox_only` | Production, for a currency Rheon has not switched on there yet. |

An id your key cannot see answers `404 not_found`.

## Follow the request

Read `GET /v1/customers/{id}`. Its `currencyAccess` holds one entry per target and currency:

| `state` | What it means | What you do |
| --- | --- | --- |
| `requesting` | Rheon is asking the provider. | Wait. |
| `action_required` | The provider needs more information about the customer. | A person: answer its open data requests. A company: send whoever gives it to each `providerPages[].url`. |
| `in_review` | The provider reviews it. | Wait. |
| `approved` | The provider allows the currency. | Open the [virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md) (`USD`, `GBP`), or use the BRL routes (`BRL`). Approval opens no account by itself. |
| `not_approved` | The provider declined. It is final. | Nothing. |
| `needs_support` | The provider could not process it. | Contact [support](https://docs.rheon.io/integration/ai/integration/support.md). |

With a [webhook](https://docs.rheon.io/integration/ai/integration/webhooks.md) endpoint registered, each change of state is a
`customer.currency_access.updated` event with `target` and `currency`.

## A person's questions: data requests

A person's entry never carries a provider page. While it is `action_required`, each thing the
provider asks (for `USD`, the person's phone number and address) is a
[data request](https://docs.rheon.io/integration/ai/integration/data-requests.md) with `purpose` `currency_access`:

- List them with `GET /v1/customers/{id}/data-requests`. With a webhook endpoint registered, each
  one that opens, changes or closes is also a `data_request.updated` event.
- Answer them like any other data request: `POST /v1/data-requests/{id}/responses`, then
  `POST /v1/data-requests/{id}/submit`.
- Each open request closes once the provider decides the access.

## A company's questions: the provider's pages

While a company's entry is `action_required`, it carries `providerPages`, only in
`GET /v1/customers/{id}`. The provider may ask on more than one page at once, for example one for
the company's own documents and one for a director's details:

```json
{
  "target": "target_from_config",
  "currency": "USD",
  "state": "action_required",
  "providerPage": {
    "url": "https://provider.example/forms/f_01m7x9c2",
    "expiresAt": null
  },
  "providerPages": [
    {
      "url": "https://provider.example/forms/f_01m7x9c2",
      "expiresAt": null,
      "applicant": "company"
    },
    {
      "url": "https://provider.example/forms/f_01m7x9d7",
      "expiresAt": null,
      "applicant": "person"
    }
  ],
  "updatedAt": "2026-11-21T09:20:41.000Z"
}
```

- `applicant` says whose information a page asks: `company` (the company's own) or `person` (one
  of its directors or owners). It is null when the provider does not say.
- Every page has to be finished: the state stays `action_required` until all of them are, and a
  finished page leaves the list.
- `providerPage` repeats the first page of `providerPages`, for integrations written before it.
  Read `providerPages`, or a second page is missed.
- Show each page only to whoever gives that information, in a new browser tab, never in a frame.
- They are one-person links: never log or share them. Read them again from
  `GET /v1/customers/{id}` each time you need them, since Rheon renews them.
- Once every page is sent, the state moves on and `providerPages` is gone.

## Good to know

- Sandbox first: `USD` (a verified person or company), `GBP` (a verified company), `BRL` (a
  verified person or company) or `AUD` (a verified person).
- Ask again only for a new target or currency: the same one answers its existing entry.
