# Virtual account

> A reusable IBAN: every bank deposit arrives as the route's crypto in the wallet you name.

> **Note:** **In the sandbox,** you send a test deposit to an `active` account yourself with
> `POST /v1/virtual-accounts/{id}/simulate-deposit`, see [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md).

A virtual account gives a verified customer their own IBAN. Every bank deposit to it becomes
the route's crypto in the wallet you name. It uses a `virtual_account` route, and there is no quote:

```http
POST /v1/virtual-accounts
Idempotency-Key: 1e7c3a9d-5b2f-4d8e-a6c0-7f1b2d3e4a59
Content-Type: application/json

{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "reference": "user-42-main"
}
```

In the examples, "provider_from_config" stands for the route's `provider` from
`GET /v1/config`: send it exactly as your config gives it.

Estimates, quotes and readiness reads do not apply to a virtual account route: each answers
`400 invalid_request` with `details.reason` `product_mismatch`. Check the customer's identity
with `GET /v1/customers/{id}` instead. `POST /v1/virtual-accounts` for a customer that is not
`verified` answers `422 identity_required`, and nothing is created.

`reference` is optional, up to 100 characters. The answer is `201` with the state
`provisioning` and `receivingDetails` null. Poll `GET /v1/virtual-accounts/{id}` until the
state is `active`. Shortened:

```json
{
  "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "state": "active",
  "receivingDetails": {
    "iban": "IE73MODR99035504018387",
    "bic": "MODRIE22XXX",
    "accountHolder": "Example Payments EOOD",
    "schema": "bank_sepa"
  }
}
```

Show your user `receivingDetails`: they send money there from their bank, in the
route's fiat currency (its `from` asset), as often as they want. The IBAN shows only while the account is `active`. `inactive` is final.

**MXN.** In the sandbox, a route with `paymentMethod` `spei_transfer` gives a person a reusable
CLABE in Mexican pesos instead of an IBAN: every SPEI deposit to it becomes the route's crypto.
It is created the same way. Its `receivingDetails` are `schema` "bank_mexico", `clabe` (18
digits), "bankName" and `accountHolder`, the beneficiary name the payer enters. A test deposit
takes `currency` "MXN". A company gets the CLABE on the same terms.

**COP.** In the sandbox, a route with `paymentMethod` `breb_transfer` gives a person a reusable
Bre-B key in Colombian pesos: every Bre-B payment to it becomes the route's crypto. Its
`receivingDetails` are `schema` "bank_co_breb", "brebKey" and, when the provider names one,
`accountHolder`. The key arrives a few seconds after the account is created, so the account stays
`provisioning` until then. A test deposit takes `currency` "COP". A company gets the key on the
same terms.

**GBP and USD, for a company.** In the sandbox, a verified company can also have its own account
in pounds or dollars, in the company's own name:

- A route with `paymentMethod` `faster_payments_transfer` (GBP) gives a UK account:
  `receivingDetails` are `schema` "bank_uk", `sortCode`, `accountNumber` and `accountHolder`. It
  takes deposits from the company's own accounts only.
- A route with `paymentMethod` `us_bank_transfer` (USD) gives a US account for ACH and wire:
  `receivingDetails` are `schema` "bank_us", `accountNumber`, `routingNumber`,
  "routingNumberAch", "routingNumberWire", "bankName", "bankAddress" and, when the provider names
  one, `accountHolder`.

Each needs the company's approved access to that currency first, see
[Currency access](https://docs.rheon.io/integration/ai/products/currency-access.md). Without it, `POST /v1/virtual-accounts` answers
`403 permission_denied` with `details.reason` `currency_access_required` and the `currency`, and
nothing is created. A test deposit takes `currency` "GBP" or "USD".

**NGN and AUD, for a person.** In the sandbox, a verified person can also have their own
reusable account in naira or Australian dollars:

- A route with `paymentMethod` `ng_bank_transfer` (NGN) gives a Nigerian account:
  `receivingDetails` are `schema` "bank_africa", `accountNumber`, "bankName" and, when the
  provider names one, `accountHolder`. It is only for a person resident in Nigeria whose identity
  check at the provider carried their BVN (the provider asks for it when the person's country is
  Nigeria). For anyone else the provider refuses it and the account ends `inactive`.
- A route with `paymentMethod` `au_bank_transfer` (AUD) gives an Australian account:
  `receivingDetails` are `schema` "bank_au", "bsb", `accountNumber`, "bankName" and
  `accountHolder`. It needs the person's approved `AUD` access first, see
  [Currency access](https://docs.rheon.io/integration/ai/products/currency-access.md); without it, `POST /v1/virtual-accounts` answers
  `403 permission_denied` with `details.reason` `currency_access_required`.

A company gets neither. A test deposit takes `currency` "NGN" or "AUD".

AUD accounts end on 7 January 2027: from then on none can be opened, open ones close, and
later payments to them are returned. AUD bank payouts keep working.

**USD, for a person.** In the sandbox, a verified person can also have their own US account for
ACH and wire, US residents included: a route with `paymentMethod` `us_bank_transfer` gives
`receivingDetails` with `schema` "bank_us", `accountNumber`, "routingNumberAch",
"routingNumberWire", "bankName" and "bankAddress". It needs the person's approved `USD` access
first, see [Currency access](https://docs.rheon.io/integration/ai/products/currency-access.md); without it, `POST /v1/virtual-accounts`
answers `403 permission_denied` with `details.reason` `currency_access_required`. A test deposit
takes `currency` "USD".

Each deposit shows in `GET /v1/virtual-accounts/{id}/transactions`, newest first:

```json
{
  "items": [
    {
      "depositId": "txn_01m32b8c5d7e9f1g3h5j7k9m1n",
      "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
      "status": "funded",
      "receivedAmount": { "amount": "20.00", "asset": { "code": "EUR" } },
      "deliveredAmount": {
        "amount": "21.750049",
        "asset": {
          "code": "USDC",
          "chain": "base-sepolia",
          "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
        }
      },
      "totalFee": { "amount": "1.00", "asset": { "code": "EUR" } },
      "senderReference": "INV 2041",
      "failureReason": null
    }
  ],
  "nextCursor": null,
  "hasMore": false
}
```

- Only `funded` means the crypto reached the wallet. A deposit goes `detected`, `processing`,
  then `funded`; it can also read `manual_review`, `unknown`, `failed`, `refunding` or
  `refunded`.
- `senderReference` is the payment reference the payer typed in the bank transfer, as the
  provider passes it on: use it to match a deposit to an invoice. It is null until a read
  carries one, or when the transfer had none.
- Pages hold up to 100 deposits (`limit`, 50 by default). Follow `nextCursor` until
  `hasMore` is false.
- The status of a deposit you already read can still change: read pending ones again. New
  deposits appear on the first page.

A company opens its account with a signed wallet proof, see
[Onboard a company](https://docs.rheon.io/integration/ai/products/company-onboarding.md). A company's account can be closed in the
sandbox: see [Close a company's virtual account](https://docs.rheon.io/integration/ai/products/close-virtual-account.md).
