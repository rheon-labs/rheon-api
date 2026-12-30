# What is Rheon

> One API to onboard your users and move money for them between bank accounts and their own crypto wallets.

Rheon connects your product to payment providers through one API. You onboard your users once,
then move money for them between fiat in a bank account and stablecoins in their own wallet.
Rheon prices each payment with the route's provider, creates it there and keeps its status
current. You build every screen your user sees.

> **Note:** **You start in the sandbox.** The first key you get is a sandbox key: `GET /v1/config` answers
> `"environment": "sandbox"`, and every user you share is verified on the provider's sandbox. Some
> routes also run in production today, such as Apple Pay and cross-chain transfers:
> [Coverage](https://docs.rheon.io/integration/ai/coverage.md) says for each route where it runs.

> **Tip:** **Using an AI assistant?** Paste this line into it.
> It then reads these docs and the API reference by itself.
>
> ```text
> Read the Rheon partner docs at https://docs.rheon.io/integration/ai/llms.txt and follow its links.
> ```

## What you can build

Each route in your config is one product, run by one provider. Your key can use the routes
`GET /v1/config` lists for it. A route's `from` and `to` say what it moves: fiat money (a local
currency) on one side, and a crypto asset (a stablecoin) on one chain on the other. The products
below are not tied to one asset: read the routes in your config for what your key can use, and
[Coverage](https://docs.rheon.io/integration/ai/coverage.md) for what each route moves and whether it runs in the sandbox only or in
production too.

**Buy crypto (on-ramp)**

- **With a bank transfer:** your user pays fiat by bank transfer, and the route's crypto
  arrives in their wallet. One transaction per payment. See [Bank on-ramp](https://docs.rheon.io/integration/ai/products/bank-onramp.md).
- **With a virtual account:** your user gets their own reusable IBAN. Every bank deposit to it
  arrives as the route's crypto in their wallet. See [Virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md).
- **With Apple Pay:** your user pays with Apple Pay on your website or in your iOS app, and the
  route's crypto arrives in their wallet. Rheon switches it on for each partner. See
  [Prepare Apple Pay](https://docs.rheon.io/integration/ai/products/prepare-apple-pay.md) and [Pay with Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md).
- **With Google Pay:** your user pays with Google Pay in your Android app or on your website,
  and the route's crypto arrives in their wallet. Rheon switches it on for each partner. See
  [Pay with Google Pay](https://docs.rheon.io/integration/ai/products/google-pay.md).
- **By card:** your user pays by card on the payment provider's own page, and the route's
  crypto arrives in their wallet. Rheon switches it on for each partner. See
  [Pay by card](https://docs.rheon.io/integration/ai/products/card-checkout.md).

**Sell crypto (off-ramp)**

- **To a bank account:** your user sends the route's crypto from their wallet, and fiat is
  paid out to their own bank account. See [Bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md).
- **To a card:** your user enters their card on the payment provider's own page and sends the
  crypto, and fiat is paid out to the card. Rheon switches it on for each partner. See
  [Card cash-out](https://docs.rheon.io/integration/ai/products/card-cash-out.md).

**Move crypto between chains**

- **Cross-chain transfers:** your user moves a token from their wallet on one chain to a wallet
  on another. Rheon compares the route's providers, your user picks or Rheon picks by your
  policy, and the user's own wallet signs. No customer and no KYC. Rheon switches it on for each
  partner. See [Move crypto between chains](https://docs.rheon.io/integration/ai/products/bridge.md).

## How each product starts

- **Bank on-ramp and bank off-ramp:** price the payment first. An
  [estimate](https://docs.rheon.io/integration/ai/products/estimate.md) is optional, then take a [quote](https://docs.rheon.io/integration/ai/products/quote.md) and create
  the transaction from it. The off-ramp takes `exact_in` quotes only.
- **Apple Pay and Google Pay:** an [estimate](https://docs.rheon.io/integration/ai/products/estimate.md) is optional and shows the price before you
  know the user, then take a quote, with `exact_in`. Then create the transaction from the quote
  and show the Apple Pay or Google Pay sheet.
- **Card checkout:** an [estimate](https://docs.rheon.io/integration/ai/products/estimate.md) is optional and shows the price before
  you know the user, then take a quote, with `exact_in`. Then create the transaction from the
  quote and open the provider's page for the user.
- **Card cash-out:** a quote only, with `exact_in`: there is no estimate. Then create the
  transaction from the quote and open the provider's page for the user.
- **Cross-chain transfer:** no customer and no quote: compare the providers, create the
  transfer and let the user's wallet sign its steps.
- **Virtual account:** no estimate and no quote. You open it once for a customer with
  `POST /v1/virtual-accounts` (the route, the customer and the wallet), and from then on every
  deposit to its IBAN converts and arrives in the wallet by itself.

[Routes](https://docs.rheon.io/integration/ai/products/routes.md) explains the routes in your config.

## Identity under every product

Who verifies your users is set per route. Each route in `GET /v1/config` has `kyc.mode`, and
the mode tells you what to do (see
[How your users are verified](https://docs.rheon.io/integration/ai/integration/verification.md)). Two routes can have different modes,
so read it for each route you use:

- **`partner_kyc`: you share your own KYC.** You verify the user in your own identity verification service and
  send a share token from it with the user's contact data when you create the customer. The provider
  verifies the user from the shared KYC, and when it needs more, the customer shows a data
  request that you answer from your own UI. You set up KYC sharing with each provider once, in
  your own identity verification service; Rheon introduces you. You can also create the customer with your
  user id alone and share their KYC later.
- **`provider_kyc`: the provider verifies the user.** You do not handle KYC: you create the
  customer with your user id alone, with no share token and no contact data. When the provider
  needs to verify the user during a payment, it does it on its own page, and the transaction
  tells you to open that page for your user.

Create the customer before anything that moves money: only the estimate needs no customer.
Each customer has two ids:

| Id | What it is |
| --- | --- |
| `customerId` | Rheon's id for the customer, such as `cus_01m3282x4v7c0m8h3n9k2q7f5e`. Rheon makes it when you create the customer. |
| `externalId` | Your own id for the user, the one in your own system. You choose it when you create the customer. |

See [Create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md) for where each one goes.

Whether the customer's identity must also be `verified` first depends on the product, not on
the mode:

- The bank on-ramp, virtual accounts and the bank off-ramp need the identity to be `verified`
  first.
- Native Apple Pay quotes a customer the provider has not verified yet, unless the provider
  rejected them: the provider checks the user inside the payment when it needs to. Card checkout
  does the same.

[Check a customer before you quote](https://docs.rheon.io/integration/ai/products/quote.md#check-a-customer-before-you-quote) tells
you for each route and customer.

## Who does what

| | You (partner) | Rheon |
| --- | --- | --- |
| Screens | Every screen your user sees in your product. | None |
| Users | Your user records, and a stable user id sent as `externalId`. You store the ids Rheon returns. | Keeps one customer per `externalId` |
| KYC | On `partner_kyc` routes: verify the user in your own identity verification service, generate the token with the user's consent, and collect what a data request asks for. On `provider_kyc` routes: nothing to verify; when a payment asks the user to verify with the provider, open the provider's page for them | On `partner_kyc` routes: passes the user and the token to the provider, and delivers your answers and documents to it. When a payment needs the provider to verify the user: gives you the provider's page |
| Payments | Show the price, the payment instructions and the status. Your user pays by bank transfer, with Apple Pay or by card, or sends the crypto from their own wallet. | Prices with the route's provider, creates the transfer there and keeps its status current |
| Provider | Nothing: you only hold a Rheon API key | Owns the connection to each provider and its credentials |

## The flow at a glance

Onboarding with a shared KYC (`partner_kyc`), then a payment:

```text
 You                            Rheon                          Provider
 |  GET /v1/config -------------->|                             |
 |  POST /v1/customers ---------->|  user + share token ------->|  reads the shared KYC
 |  GET /v1/customers/{id} ------>|<----------------- decision  |
 |  POST /v1/quote -------------->|  price -------------------->|
 |  POST /v1/transactions ------->|  transfer ----------------->|
 |  GET /v1/transactions/{id} --->|<------------------- status  |
```

On a `provider_kyc` route, `POST /v1/customers` takes your user id alone and nothing is shared.
When a payment needs the provider to verify the user, the transaction gives you the provider's
page: see [The payment provider verifies users](https://docs.rheon.io/integration/ai/integration/provider-kyc.md).

A virtual account has no quote and no transaction to create: you open it once and read it.

```text
 You                                             Rheon                    Provider
 |  POST /v1/virtual-accounts -------------------->|  open the account ----->|
 |  GET /v1/virtual-accounts/{id} ---------------->|<-------- IBAN, state --|
 |  GET /v1/virtual-accounts/{id}/transactions --->|<------- each deposit --|
```

If the provider asks for more data before it decides, the customer shows a
[data request](https://docs.rheon.io/integration/ai/integration/data-requests.md). If the share does not reach the provider, you
[send a new share token](https://docs.rheon.io/integration/ai/integration/share-token.md) for the same customer.

## Retries, ids and polling for money

- Every POST needs an `Idempotency-Key`, as in [Requests, retries and polling](https://docs.rheon.io/integration/ai/concepts/requests.md).
  This matters most for money. If `POST /v1/transactions` or `POST /v1/virtual-accounts`
  times out, send the exact same request with the same key: you get the first answer, not
  a second transfer or account. A quote makes one transaction, so a used quote answers
  `400 quote_expired` under a new key.
- There is no list of transactions, so keep each `transactionId` and `virtualAccountId`
  Rheon returns with your own records.
- Poll customers, transactions and virtual accounts until they reach the state you wait for.
- When you contact Rheon, give the `requestId` of the call and the id of the customer,
  transaction or virtual account concerned.

## Good to know

- `GET /v1/config` can list routes, products or payment methods that these docs do not
  describe, and answers can carry values that are not documented here. Build your client to
  skip a route or value it does not know, never to fail on it.
- Base URL: `https://api.sandbox.rheon.io`, the sandbox. Production is a separate host.
- [API reference](https://docs.rheon.io/integration/ai/api-reference.md): the tab at the top of these docs. It lists every
  operation these docs cover, with the full schemas and examples.

## Start here

- [Get access](https://docs.rheon.io/integration/ai/integration/access.md): Your API key and how to send it.
- [What your key can do](https://docs.rheon.io/integration/ai/integration/config.md): Your config, and which KYC each route needs.
- [Create a customer](https://docs.rheon.io/integration/ai/integration/create-customer.md): The body each route asks for.
- [Follow the identity](https://docs.rheon.io/integration/ai/integration/identity-status.md): The provider's decision and your next step.
- [Buy crypto with a bank transfer](https://docs.rheon.io/integration/ai/products/bank-onramp.md): Price, pay and follow a bank on-ramp.
- [Prepare Apple Pay](https://docs.rheon.io/integration/ai/products/prepare-apple-pay.md): The Apple side of Apple Pay, on a website or in an iOS app.
