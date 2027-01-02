# Onboard a company

> Verify a company on the provider's own pages, prove its wallet with a signed challenge, then open its EUR virtual account.

> **Warning:** **Sandbox only.** Companies are onboarded only on an identity target that Rheon set up for
> companies on your sandbox key. On any other target, people are onboarded as before, and a
> `company` body answers `400 invalid_request` with `details.reason` `customer_type_mismatch`.

A company is a customer whose identity is the company's own verification. It accepts the
provider's terms and passes the provider's business verification on the provider's hosted
pages. Rheon stores no company documents and never accepts the terms for the company. Once the
company is verified, it proves it controls a wallet and gets an EUR
[virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md) for it.

## Create the customer

Send your own id for the company, `externalId`, and nothing else, as for a person on the
[provider's own check](https://docs.rheon.io/integration/ai/integration/provider-kyc.md#create-the-customer):

```http
POST /v1/customers
Idempotency-Key: 5d8a2c4e-1b7f-4e9a-b3c6-8f0d2a6e4b19
Content-Type: application/json

{
  "externalId": "company-7"
}
```

The answer is `201` with `identity: []`. Store the `customerId` with the company.

## Start the company's verification

Send the company body to `POST /v1/customers/{id}/identity`. `target` is the provider of the
company's identity, as `GET /v1/config` gives it, and `routeId` is one of your routes of that
provider that is available for payments, such as your `virtual_account` route. One verification
serves all your routes of that provider.

```http
POST /v1/customers/cus_01m3282x4v7c0m8h3n9k2q7f5e/identity
Idempotency-Key: 2a6f9c1e-8d4b-4c7a-a5e3-1f9b7d2c6e80
Content-Type: application/json

{
  "target": "target_from_config",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "company": {
    "legalName": "Example Logistics Sp. z o.o.",
    "email": "finance@company.example",
    "country": "PL",
    "businessCategory": "information_technology"
  },
  "returnUrl": "https://your-app.example/company-verification-return"
}
```

| Field | What to send |
| --- | --- |
| `company.legalName` | The registered legal name, as on the company's registration documents, up to 200 characters. The provider opens the account in this name. |
| `company.email` | A contact email of the company. |
| `company.country` | The country of registration (ISO 3166-1 alpha-2). |
| `company.businessCategory` | One of the codes in [Business categories](https://docs.rheon.io/integration/ai/products/company-onboarding.md#business-categories). |
| `returnUrl` | Optional: an HTTPS address of your app, at most 2000 characters, passed to the provider for its pages. |

Send no `contact`, `provider`, `shareToken` or `termsAccepted`. The answer is `202` with the
customer, `customerType` `business` and its identity entry `pending` with `nextAction.type`
`wait_for_review`. From then on `GET /v1/customers/{id}` shows `customerType` `business`; a
person's customer has no `customerType`.

- A second start for the same customer and target answers its existing entry and opens nothing.
- A `contact` body on this target, or a `company` body on a target for people, answers
  `400 invalid_request` with `details.reason` `customer_type_mismatch`, and nothing is stored.
- A `company.businessCategory` that is not one of the [listed codes](https://docs.rheon.io/integration/ai/products/company-onboarding.md#business-categories)
  answers `400 invalid_request` with `details.reason` `business_category_invalid` and
  `details.field` `company.businessCategory`, and nothing is stored. Send it again with a listed
  code and a new Idempotency-Key.

## Follow the company's pages

Read `GET /v1/customers/{id}` and follow the entry whose `target` matches your start, one step
at a time, as on the [provider's own check](https://docs.rheon.io/integration/ai/integration/provider-kyc.md#open-the-current-page-and-poll-the-customer):

| Identity entry | What to do |
| --- | --- |
| `pending`, `wait_for_review` | Keep polling while the account opens or the provider reviews the company. |
| `needs_more_data`, `open_provider_page`, purpose `provider_terms` | Send the company's representative to the provider's terms page. |
| `needs_more_data`, `open_provider_page`, purpose `provider_kyc` | Send the representative to the provider's business verification page. |
| `verified`, `none` | The company passed and accepted the terms. |
| `rejected`, `contact_support` | Stop and contact [support](https://docs.rheon.io/integration/ai/integration/support.md) with the `customerId`. |

The link is `identity[].providerPage.url`, only in `GET /v1/customers/{id}`. Open it in a new
browser tab, never in a frame. It is a one-person link: never log or share it, and read it again
each time you need it. A return to your `returnUrl` is not a result: the identity entry is.

For its virtual account, a company counts as `verified` only while the provider says so now.
Rheon reads verified companies again regularly and right before a virtual account opens, so an
entry can leave `verified`, for example when the provider asks for the verification again. Follow the entry's `nextAction` whenever it
changes. With a [webhook](https://docs.rheon.io/integration/ai/integration/webhooks.md) endpoint registered, each change is a
`customer.identity.updated` event.

### In the sandbox

After the representative accepted the terms page, you can approve the company with
`POST /v1/customers/{id}/simulate-verification`, as in [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#verify-a-customer).
Its `202` means accepted, not verified: keep polling until the entry is `verified` before you
open the virtual account. This approval marks the company passed without a real business review.

## Prove the company's wallet

A company's virtual account delivers only to a wallet the company proved it controls. Ask for
a challenge for the wallet:

```http
POST /v1/virtual-accounts/wallet-challenges
Idempotency-Key: 7b3e1d9a-4c2f-4a8e-9d6b-0e5a1c7f3b24
Content-Type: application/json

{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  }
}
```

"provider_from_config" stands for the `virtual_account` route's `provider` from
`GET /v1/config`. The answer is `201`:

```json
{
  "challengeId": "bwc_01m3282z0a1b2c3d4e5f6g7h8j",
  "message": "Rheon company wallet proof\nThis signature only proves that you control this wallet. It authorizes no payment or transfer.\nPartner: ptn_01m3282t0a1b2c3d4e5f6g7h8j\nEnvironment: sandbox\nCustomer: cus_01m3282x4v7c0m8h3n9k2q7f5e\nChain: base-sepolia\nWallet: 0x8ba1f109551bd432803012645ac136ddd64dba72\nNonce: 3f6c0b9e1d3a4c559f0e6a1b2c3d4e5f\nExpires: 2026-11-20T12:05:00.000Z\nChallenge: bwc_01m3282z0a1b2c3d4e5f6g7h8j",
  "expiresAt": "2026-11-20T12:05:00.000Z"
}
```

- The company's wallet signs `message` exactly as returned, with `personal_sign` (EIP-191), before
  `expiresAt` (5 minutes). The text names your partner, the environment, the customer, the chain
  and the wallet, and authorizes no payment or transfer.
- Only on EVM chains, and only with a key that signs messages itself: a contract wallet cannot.
  Another chain answers `403 permission_denied` with `details.reason` `wallet_proof_unavailable`.
- A person answers `400 invalid_request` with `details.reason` `customer_type_mismatch`, and a
  company that is not `verified` answers `422 identity_required`.

## Open the company's virtual account

Send the signed challenge as `walletProof` with the same route, customer and wallet:

```http
POST /v1/virtual-accounts
Idempotency-Key: 3c9e7a1b-6d2f-4b8a-a4e0-9f1d5b3c7e62
Content-Type: application/json

{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "walletProof": {
    "challengeId": "bwc_01m3282z0a1b2c3d4e5f6g7h8j",
    "signature": "0x5d99b6f7f6d1f73d1a26497f2b1c7d6f0a3c8f8e4c2e5a6b7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f61b"
  },
  "reference": "company-7-eur"
}
```

The answer and what follows are those of any [virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md):
`201` with `provisioning`, then `active` with `receivingDetails`. Rheon reads the company at the
provider again right before the account opens; a company that is no longer verified gets no
account.

| Answer | `details.reason` | When |
| --- | --- | --- |
| `400 invalid_request` | `wallet_proof_required` | No `walletProof`. |
| `409 invalid_state` | `wallet_challenge_expired` | The challenge is unknown, already used, expired, or for another wallet or chain. Ask for a new one. |
| `403 permission_denied` | `wallet_proof_unavailable` | The signature is not the wallet's. |
| `409 invalid_state` | `wallet_bound_to_other_customer` | The wallet is already proven for another customer. |

A challenge works once. A company can hold any number of live accounts, one per proven wallet:
to receive into another wallet, prove it and open another account. The company's payment links
pay into the first account it opened that is still live.

The IBAN is the provider's non-named account: `accountHolder` is the provider's entity, not the
company. Rheon shows the details only once they are complete and are the account it asked for;
until then the account stays `provisioning` with no details.

## Business categories

`company.businessCategory` takes one of these codes:

```text
academia_education, accounting_bookkeeping, adult_entertainment, advertising_marketing,
aerospace_aeronautical, agriculture_farming, ar_vr, architecture_interior_design,
arms_defence_weapons, artificial_intelligence, arts, automotive, beauty_cosmetics,
biotechnology, cargo_logistics, charity_npo_ngo, chemicals, construction_civil_infrastructure,
consulting, consumer_goods_services, cryptocurrency_blockchain, cybersecurity, dating, design,
ecommerce, energy_alternative_renewable, energy_oil_gas, entertainment_games_sports,
environmental_services, fashion_non_luxury, film_cinematography_photography,
financial_services, fintech, fmcg, food_beverage_tobacco, freelance_self_employed, gambling,
hardware_technology, health_fitness, health_tech, healthcare, hospitality_travel,
import_export, information_technology, insurance, international_relations_affairs,
investment_ib_pe_hf_vc, legal_services, luxury_goods_fashion_jewellery,
machinery_industrial_engineering, manufacturing, marijuana_recreational_drugs, maritime,
marketplace_sharing_economy, media, medicine_pharmaceutical, mining, precious_metals_stones,
professional_services, public_government_services, publishing, railroads,
raw_materials_livestock, real_estate, research_think_tanks, retail_wholesale, sciences,
shipping_warehousing, social_work, software_technology_app_development, telecommunications,
textiles, transportation, utilities, waste_management
```

A code on this list is accepted for the account to open; the provider's review decides whether
the company is verified.

## Not offered

- Company onboarding in production.
- An EUR account in the company's own name: the IBAN is the provider's non-named account. Its
  GBP and USD [virtual accounts](https://docs.rheon.io/integration/ai/products/virtual-account.md) are in its own name, after its
  [currency access](https://docs.rheon.io/integration/ai/products/currency-access.md).
- Payouts to any account other than the company's own, except a SEPA payout to a supplier, and
  currency exchange. Its own EUR, GBP and USD accounts, and SEPA payouts to suppliers, are paid out
  in the sandbox: see [Bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md) ("A company's own account" and "A
  company's SEPA payout to a supplier"). In production, SEPA payouts to its own EUR account and to
  suppliers are available on the routes Rheon switched on for your key; GBP and USD are not offered there yet.
- Signed challenges on chains other than EVM, and from contract wallets.
- Any change to an open account other than closing it.
