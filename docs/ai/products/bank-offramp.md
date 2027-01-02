# Bank off-ramp

> Crypto to the user's bank account.

The user sells a fixed amount of the route's crypto (its `from` asset), and the fiat is paid out to their own bank account.

**1. Quote.** Price the off-ramp route with `exact_in` only: the crypto amount is fixed, and the
payout follows from it. `exact_out` answers `422 exact_mode_not_supported`, and nothing is
priced. An estimate works the same way.

```http
POST /v1/quote
Idempotency-Key: 4b9d1f7a-3e6c-4a2b-8d5f-0a1c2e3b4d65
Content-Type: application/json

{
  "provider": "provider_from_config",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

In the examples, "provider_from_config" stands for the route's `provider` from
`GET /v1/config`: send it exactly as your config gives it.

In the answer, `sourceAmount` and `totalFee` are in the route's crypto, `expectedDeliveredAmount`
is in the route's fiat currency (its `to` asset, EUR in the example below), and `fxRate` is
that crypto per one unit of it. Crypto amounts come back with the decimals of
their asset: USDC, as in the sandbox, has 6, so `"25.00"` reads `"25.000000"`. Compare amounts as numbers, not as strings.

**2. Create the transaction** with the wallet the user sends from and the user's own bank
account:

```http
POST /v1/transactions
Idempotency-Key: 0f5a8c2d-6e1b-4d7a-9c3e-2b4d6f8a0c17
Content-Type: application/json

{
  "quoteId": "qte_01m3282zehrspkkjakv9k20paz",
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "destination": {
    "bankAccount": {
      "iban": "DE89370400440532013000",
      "firstName": "Alex",
      "lastName": "Taylor"
    }
  }
}
```

- `source.walletAddress` is the only wallet the crypto may come from.
- `destination.bankAccount` must be the customer's own account, held in their name.
  Accounts of other people are not supported, except a verified company's SEPA payout to a supplier,
  see "A company's SEPA payout to a supplier" below. Rheon passes `firstName` and `lastName` to the
  provider as you send them, and the provider runs its own checks. A customer that is a verified company
  sends `companyName` instead of `firstName` and `lastName`, see "A company's own account" below.
- `iban` may have spaces and any case. An IBAN whose check digits are wrong answers
  `400 invalid_request`, and the quote stays unused.
- The IBAN above only shows the format: do not copy it. In the sandbox, use a valid test IBAN
  of your own (correct check digits), and send an IBAN with the same `firstName` and
  `lastName` every time. A copied IBAN can fail the transaction with the `failureReason`
  "Provider reports the bank account as existing but does not list it", see
  [Payment errors](https://docs.rheon.io/integration/ai/concepts/payment-errors.md#bank-off-ramp-failure-reasons).
- An on-ramp body for an off-ramp quote, or the other way round, answers
  `400 invalid_request`.
- Rheon's answers never repeat the IBAN or the names: `destination.bankAccount.ibanLast4`, the
  last 4 characters of the IBAN, is all they show of it. Keep your own record if you need more.

**Other currencies.** In the sandbox, an off-ramp route can also pay out GBP, MXN, BRL, USD, AED, CNY, INR, HKD, PKR, THB, MYR, IDR, DKK, NOK, SAR, EGP, BDT, DOP, GTQ or PHP. Its
`paymentMethod` in `GET /v1/config` says which account it takes. A route other than
`sepa_payout` takes `destination.payoutAccount` instead of `destination.bankAccount`, with a
`type` the method fixes:

Each off-ramp route in `GET /v1/config` also lists the account it takes, so your app can build
its form from the API instead of hard-coding it. `payoutAccount.type` is the `type` to send (`null` on `sepa_payout`, which takes
`destination.bankAccount`). `payoutAccount.requiredFields.person` lists the fields, as request
paths, that a person's account must include, and `.company` those of a company customer's own
account; `null` when the route pays no such account. `payoutAccount.purpose` says whether
`destination.purpose` is required and which values it takes, or is `null` when the route takes
none. Fields not listed are optional or refused on that route. The formats are below.

```json
{
  "payoutAccount": {
    "type": "uk_bank",
    "requiredFields": {
      "person": [
        "destination.payoutAccount.sortCode",
        "destination.payoutAccount.accountNumber",
        "destination.payoutAccount.firstName",
        "destination.payoutAccount.lastName"
      ],
      "company": [
        "destination.payoutAccount.sortCode",
        "destination.payoutAccount.accountNumber",
        "destination.payoutAccount.companyName"
      ]
    },
    "purpose": null
  }
}
```

- `faster_payments_payout` (GBP, UK Faster Payments): `type` `uk_bank`, `sortCode` (6 digits),
  `accountNumber` (8 digits), `firstName`, `lastName`.
- `spei_payout` (MXN, SPEI): `type` `mx_clabe`, `clabe` (18 digits, with a valid check digit),
  `firstName`, `lastName`.
- `pix_payout` (BRL, Pix): `type` `pix`, `pixKey`, the customer's own Pix key: an email, a phone
  number with "+55", a CPF or CNPJ with valid check digits (the punctuation may stay), or a
  random key. Send a phone number with "+55": without it, its digits are read as a CPF. Anything else
  answers `400 invalid_request` with `details.reason` "invalid_pix_key". It needs the customer's
  [BRL access](https://docs.rheon.io/integration/ai/products/currency-access.md) first, as the BRL buy does.
- `breb_payout` (COP, Bre-B): `type` `breb`, `key`, the customer's own Bre-B key: an alias
  starting with "@", an email, or a mobile or ID number of 5 to 15 digits (spaces and dashes may
  stay), plus `firstName` and `lastName`. Anything else answers `400 invalid_request` with
  `details.reason` "invalid_breb_key".
- `ach_payout` and `wire_payout` (USD, a US bank account by ACH or by wire): `type` `us_bank`,
  `routingNumber` (9 digits, with a valid check digit), `accountNumber` (4 to 17 digits),
  `firstName`, `lastName`, `address`.
- `swift_payout` (USD to a bank account abroad): `type` `swift`, `bic` (8 or 11 characters),
  `accountNumber`, `firstName`, `lastName`, `address`.
- `uae_bank_payout` (AED, UAE bank account): `type` `ae_iban`, `iban` (a UAE IBAN with valid
  check digits), `firstName`, `lastName`, `address` with only `line1`.
- `alipay_payout` and `wechat_pay_payout` (CNY, Alipay or WeChat Pay): `type` `alipay` or
  `wechat_pay`, `phoneNumber` (international format, such as "+8613800138000"), `firstName`,
  `lastName`.
- `upi_payout` (INR, UPI): `type` `upi`, `vpa` (the UPI id, such as "name@bank"), `firstName`,
  `lastName`.
- `hk_fps_payout` (HKD, FPS), `pk_raast_payout` (PKR, Raast), `th_bank_payout` (THB),
  `my_bank_payout` (MYR) and `id_bank_payout` (IDR, whole rupiah): `type` `local_bank`, `bankId`,
  `accountNumber` (4 to 34 letters or digits), `firstName`, `lastName`, and `address` (required on
  `my_bank_payout`, optional on the others).
- `dk_bank_payout` (DKK), `no_bank_payout` (NOK), `sa_bank_payout` (SAR) and `eg_bank_payout`
  (EGP): `type` `local_iban`, `iban` (an IBAN of that country, with valid check digits),
  `firstName`, `lastName`. `sa_bank_payout` and `eg_bank_payout` also take `bankId`, and
  `eg_bank_payout` an `address`; the Danish and Norwegian routes take no `bankId`. An IBAN of
  another country answers `400 invalid_request` with `details.reason` "invalid_iban".
- `cr_bank_payout` (CRC): `type` `local_iban`, a Costa Rican `iban`, `bankId`, and also
  `phoneNumber` (international format, such as "+50622123456") and `taxId` (the company's
  cédula jurídica). A company's own account only: a person's answers `400 invalid_request` with
  `details.reason` "person_account_not_supported". A missing phone or tax id answers
  "phone_number_required" or "tax_id_required"; the other `local_iban` routes take neither
  ("phone_number_not_supported", "tax_id_not_supported").
- `au_bank_payout` (AUD): `type` `au_bank`, `bsb` (the 6-digit BSB, spaces and dashes may stay,
  else "invalid_bsb"), `accountNumber` (4 to 10 digits), the holder and `address` (required). No
  bank list.
- `bd_wallet_payout` (BDT), `do_wallet_payout` (DOP), `gt_wallet_payout` (GTQ),
  `id_wallet_payout` (IDR), `ph_wallet_payout` (PHP) and `pk_wallet_payout` (PKR), a mobile
  wallet: `type` `mobile_wallet`, `bankId` (the wallet provider), `phoneNumber` (international
  format, such as "+8801712345678"), `firstName`, `lastName`. A person's wallet only.
- `ng_bank_payout` (NGN): `type` `local_bank`, `bankId` (a Nigerian bank), `accountNumber`,
  `firstName`, `lastName`. A person's account only.
- `bo_bank_payout` (BOB): `type` `local_bank`, `bankId` (a Bolivian bank), `accountNumber`,
  `firstName`, `lastName`, and `idDocument`, the holder's own ID document: `type`
  "national_id" or "resident_card" and its `number` (4 to 20 letters or digits; dots, dashes and
  spaces may stay). Without it the transaction answers `400 invalid_request` with
  `details.reason` "id_document_required", and an `idDocument` on any other route
  "id_document_not_supported". A person's account only.
- `kr_bank_payout` (KRW, whole won), `ca_bank_payout` (CAD, by EFT) and `jp_bank_payout` (JPY,
  whole yen): `type` `local_bank`, `bankId`, `accountNumber`, the holder, and the fields each rail
  asks. KRW: `phoneNumber` (international format, such as "+821012345678") on a person's account;
  a company's account takes none. CAD: `routingNumber`, "0" with the 3-digit institution and the
  5-digit transit number, or the 5-digit transit number alone (spaces and dashes may stay), else
  `400 invalid_request` with `details.reason` "invalid_routing_number", and `address`. JPY:
  `branchNumber` (3 digits, else "invalid_branch_number"), `phoneNumber`, `address`, and on a
  person's account `nationality` (two letters, such as "JP"). A missing one answers
  `400 invalid_request` with `details.reason` "phone_number_required", "routing_number_required",
  "branch_number_required" or "nationality_required"; one the route or holder does not take
  "phone_number_not_supported" (and so on for each field).
- `cl_bank_payout` (CLP), `do_bank_payout` (DOP), `gt_bank_payout` (GTQ), `jm_bank_payout` (JMD),
  `bd_bank_payout` (BDT), `ph_bank_payout` (PHP) and `co_bank_payout` (COP): `type` `local_bank`,
  `bankId`, `accountNumber`, the holder, and the fields each rail asks. `bankAccountType`
  ("checking", "savings", "deposit" or "other") on CLP, DOP, GTQ, JMD and COP (not "other" on
  COP). CLP also `city`; CLP, DOP and COP a person's `idDocument` (CLP and DOP: "national_id",
  "resident_card", "passport" or "driving_license"; COP: the first three) or a company's `taxId`
  (RUT, RNC or NIT; a Colombian NIT with its check digit, else "invalid_tax_id"). GTQ and JMD
  `phoneNumber`; JMD also `branchNumber` and `address`; BDT `branchNumber`, a person's account only.
  PHP takes nothing more. A COP `accountNumber` has digits only. A missing field answers
  `400 invalid_request` with `details.reason` "bank_account_type_required", "tax_id_required",
  "city_required" and so on; one the route or holder does not take "..._not_supported"; an ID
  type or account kind the route does not take "id_document_type_not_supported" or
  "bank_account_type_not_supported".
- Mobile money: `ug_wallet_payout` (UGX), `tz_wallet_payout` (TZS), `zm_wallet_payout` (ZMW),
  `sl_wallet_payout` (SLE), and `sn_wallet_payout`, `ci_wallet_payout`, `bj_wallet_payout` and
  `bf_wallet_payout` (XOF in Senegal, Ivory Coast, Benin and Burkina Faso): `type`
  `mobile_wallet`, `bankId` (the provider, from that route's own list), `phoneNumber`
  (international format, such as "+256712345678"), `firstName`, `lastName`. A person's wallet only.

**The bank of a local bank payout.** `bankId` names the user's bank, or on a mobile wallet route
the wallet provider. Read the route's list with
`GET /v1/routes/{id}/payout-banks` and the `provider` from `GET /v1/config` (it needs the payments
grant): each has a `bankId`, such as "bnk_hk_qZTX5sVLEuiP4Yq9" (a wallet provider's starts
"ewl_"), and a `name` to show the user.
The list comes from the provider and can change; read it again rather than storing it for days.
A route of another method answers `400 invalid_request` with `details.reason` "no_bank_list", and a
list the provider did not answer `502 upstream_error`, safe to retry. On the transaction, a bank of
another route (or a bank on a wallet route) answers `400 invalid_request` with `details.reason`
"invalid_bank_id", and a MYR, EGP, CAD, JPY or JMD payout without an address "address_required".

**A company's own account.** On `sepa_payout` (in `destination.bankAccount`),
`faster_payments_payout`, `ach_payout`, `wire_payout`, `swift_payout`, the five local bank methods, `kr_bank_payout`,
`ca_bank_payout`, `jp_bank_payout`, `cl_`, `do_`, `gt_`, `jm_`, `ph_`, `co_bank_payout`, `au_bank_payout` and the four `local_iban` methods, the holder is
either a person, `firstName` and `lastName`, or a company, `companyName`; send exactly one, else
`400 invalid_request` with `details.reason` "invalid_holder". `companyName` is only for a customer
that is a verified company, paying out to its own account: it must be the company's legal name as
verified (letters and digits are compared, in any case), else "company_account_not_own". A
company that sends a person's names on `sepa_payout`, `faster_payments_payout`, `ach_payout` or
`wire_payout` gets "company_account_not_own" too: that account would be someone else's.
`pk_raast_payout` pays individuals only: a company there answers "company_account_not_supported".
Payouts to another person's or company's account are not offered, except a company's SEPA payout
to a supplier below.

**A company's SEPA payout to a supplier (sandbox and production).** A customer that is a verified company may
pay out by `sepa_payout` to someone else's account, such as a supplier's: add `"thirdParty": true`
to `destination.bankAccount`, with the payee's `iban` and its `firstName` and `lastName`, or its
`companyName`, as the payee's bank holds it. The payee's name is not checked against the
customer's. Send nothing else about the payee. Rheon passes the payee to the provider as someone
else's account and keeps only that you declared it: the transaction shows
`destination.bankAccount.thirdParty: true` next to `ibanLast4`.

```json
{
  "destination": {
    "bankAccount": {
      "iban": "DE02120300000000202051",
      "companyName": "Example Supplies GmbH",
      "thirdParty": true
    }
  }
}
```

- A person customer's `thirdParty` answers `400 invalid_request` with `details.reason`
  "third_party_not_supported".
- In production it is available on the company SEPA payout routes Rheon switched on for your key
  (`GET /v1/config` lists them).
- The payee's name must be written without accents or special characters. A name that doesn't
  match the IBAN may be rejected or returned by the payee's bank.
- The payee's `iban` must be from a country in the SEPA area.
- The payee does not see the company's name as the sender, and the request has no field for a
  payment reference. Tell the payee which payment to expect.
- When a payout funded with USDC is returned, the provider sends USDC back to the wallet that funded
  it, usually within a few business days.
- Without `thirdParty`, the account must still be the company's own, by its legal name.

The `address` of `us_bank`, `swift`, `local_bank` and `local_iban` is `line1`, `line2` (optional), `city`, `postalCode`,
`country` (two letters, such as "US") and `state` (the ISO 3166-2 code of that country's state or
region, such as "US-TX").

Some of these methods also need `destination.purpose`, next to `payoutAccount`: why the customer
is paid out, "family_support", "personal_transfer" or "salary". It is required on
`ach_payout`, `wire_payout`, `alipay_payout`, `wechat_pay_payout`, `upi_payout`, the five local
bank methods, `bo_bank_payout`, `kr_bank_payout`, `ca_bank_payout`, `jp_bank_payout`, `cl_`, `do_`,
`gt_`, `jm_`, `bd_bank_payout`, `au_bank_payout`, `cr_bank_payout`, the four `local_iban` methods and the mobile wallet methods except
`ph_wallet_payout` and the mobile money methods (any of the three), and missing
answers `400 invalid_request` with `details.reason` "purpose_required". Alipay and WeChat Pay
take "family_support" and "salary", UPI "family_support" and "personal_transfer",
`bo_bank_payout` "family_support" and "salary". On
`uae_bank_payout` it is optional. Any other method takes none, `swift_payout`, `ng_bank_payout`, `breb_payout`, `ph_bank_payout`, `co_bank_payout` and the
mobile money methods included: a purpose
there, or one the method does not take, answers `400 invalid_request` with `details.reason`
"purpose_not_supported". Each route's minimum is in `GET /v1/config`; wire and SWIFT price
nothing under 50 USDC. In the sandbox, a USD, CNY, INR or HKD cash-out can stay `processing` after the
crypto arrives, because the provider's sandbox does not settle those rails; AED reaches
`completed`.

```json
{
  "quoteId": "qte_01m3282zehrspkkjakv9k20paz",
  "source": { "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72" },
  "destination": {
    "payoutAccount": {
      "type": "uk_bank",
      "sortCode": "60-16-13",
      "accountNumber": "31926819",
      "firstName": "Alex",
      "lastName": "Taylor"
    }
  }
}
```

Spaces and dashes in the numbers are allowed. An account that does not fit the route's method
answers `400 invalid_request` with `details.reason` "payout_account_mismatch". A wrong sort code,
account number or CLABE answers `400 invalid_request` with `details.reason` "invalid_sort_code",
"invalid_account_number" or "invalid_clabe", and the field in `details.field`. The other account
types answer the same way with "invalid_routing_number", "invalid_bic", "invalid_iban",
"invalid_phone_number", "invalid_vpa", "invalid_bank_id", "invalid_address", "invalid_country" or "invalid_state". In
each case the quote stays unused. The transaction answers show only
`destination.payoutAccount.last4`, the last 4 characters of the account number, CLABE, IBAN,
phone number or UPI id (letters and digits only).

The answer is `201` with the status `preparing` and `instructions` null, as for the
[on-ramp](https://docs.rheon.io/integration/ai/products/bank-onramp.md). Every transaction answer also carries `destination` (here
`bankAccount.ibanLast4`), `source` (the sending wallet, `walletAddress` and its `chain`) and
`deliveryProof` (null until `completed`).

**3. Send the crypto.** Poll `GET /v1/transactions/{id}`. Once the provider accepts the transfer, the
status is `action_required` with a `send_crypto` step. The status can read `action_required`
before the step is there: while `instructions` is null, show nothing to send and keep
polling. Show the send step only while `status` is `action_required` and `instructions.type`
is `send_crypto`. In every other status `instructions` is null, so a payment that is in
progress, done or ended never shows its send step again, and your user is never asked to send
twice. Shortened:

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby7a",
  "product": "bank_offramp",
  "status": "action_required",
  "instructions": {
    "type": "send_crypto",
    "address": "0x229Ef6089390e6C21D72265041e285249a541526",
    "chain": "base-sepolia",
    "asset": "USDC",
    "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F",
    "amount": "25",
    "fromAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "expiresAt": "2026-09-30T13:59:58.261Z",
    "rules": ["exact_amount", "single_transaction", "from_address_only"]
  },
  "expectedDeliveredAmount": { "amount": "20.93", "asset": { "code": "EUR" } },
  "deliveredAmount": null,
  "destination": { "bankAccount": { "ibanLast4": "3000" } },
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "deliveryProof": null,
  "failureReason": null
}
```

Your user sends the token in `contract` on `chain` to `address`, and follows every rule:

- `exact_amount`: exactly `amount`, as written. Not more, not less.
- `single_transaction`: in one transaction, not split.
- `from_address_only`: from `fromAddress`, the wallet you sent as `source.walletAddress`.
- Before `expiresAt`, the end of the provider's funding window (about 2 hours). If the step has no
  `expiresAt`, do not send: keep polling, and contact Rheon if it stays without one.

Crypto that arrives late, split into parts, with a different amount, a different token or
from another wallet is never credited, and it is not returned automatically. In the sandbox it
is lost. In production a return is arranged on request: contact Rheon support with the
`transactionId`.

**Testing in the sandbox.** See also the walkthrough on [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md). The sandbox recognises only the provider's test USDC, the token in
`contract`. Other USDC on Base Sepolia, for example from a public faucet, is not credited. To
test an off-ramp, first put test USDC in your sender wallet, the one you send as
`source.walletAddress`. On `base-sepolia`:

- Get test USDC from
  the provider's sandbox mint tool (ask Rheon for the link). Choose the network Base Sepolia
  and the token USDC, and put your sender wallet in **Account**. Do not mint to the funding
  `address`. **Amount** is in the token's smallest
  unit: USDC has 6 decimals, so enter `30000000` for 30 USDC (`30` mints 0.00003 USDC).
- Your sender wallet also needs a little Base Sepolia ETH to pay the network fee of the send.
  Get it from a Base Sepolia faucet (most ask you to sign in first): any Base Sepolia ETH pays
  the fee.

On `solana-sandbox` (USDC `8iSmddYA2Nw55qeZoFdztWnoqMKAyrL4mx7jk6yhbSGR` on the provider's own
sandbox Solana network, not Solana devnet):

- Get test USDC with a sandbox bank on-ramp to `solana-sandbox`, with your sender wallet as its
  `destination.walletAddress`: send its transfer with
  `POST /v1/transactions/{id}/simulate-bank-transfer`, see [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#bank-on-ramp). Once it
  is `completed`, the test USDC is in that wallet.
- Your sender wallet also needs a little SOL for the network fee: get it from the airdrop of
  [the sandbox Solana network](https://solana.due.dev/rpc) (copy the link address, do not open it:
  it is the network's JSON-RPC endpoint, and the airdrop is its method requestAirdrop). Point your
  wallet or script at that network to send. The network has no websocket, so a client that waits
  for the confirmation over a websocket (such as the default confirm of `@solana/web3.js`) times out
  even when the send landed. Check the signature with getSignatureStatuses over HTTP and pass
  `searchTransactionHistory: true`: without it, a send that landed a few minutes ago reads null. The
  network keeps only about 45 minutes of history, so the status of the Rheon transaction is what
  counts: keep polling `GET /v1/transactions/{id}`. Treat a send as failed only when its blockhash
  has expired (the current block height is past the lastValidBlockHeight you got with that
  blockhash), its status is still null and the Rheon transaction is still `action_required`: once
  Rheon shows `processing` or `completed`, the send landed, whatever the network says. A check later than that history window reads null even for a send that landed, so a null status counts only when checked within that history window. Never send
  again only because the confirm timed out or one check returned null.
- The funding `address` is a Solana wallet address that usually has no USDC token account yet:
  your send creates that token account in the same transaction as the transfer, as a Solana wallet
  does for a new address. It costs your wallet about 0.002 SOL.

Then, on either chain:

- Create the off-ramp transaction as above, with a valid test IBAN of your own.
- When the send step appears, send exactly `amount` from that wallet to `address`, in one
  transaction, before `expiresAt`.

Once the provider confirms the deposit, the transaction moves to `processing` and then `completed` on
its own. In the sandbox `processing` can last under a second, so your poll may see
`action_required` go straight to `completed`.

**4. Follow the payout.** Keep polling:

- `processing`: the provider received the crypto and the payout is under way.
- `completed`: the provider reports the payout done. `deliveredAmount` is the fiat amount paid out.
  A SEPA payout has no on-chain hash: `deliveryProof` has `type` `bank_payout` and the provider's
  `reference` for the payout. Give that reference when your user asks their bank or support about
  the payment. `deliveryProof` is null when the payout completed without a proof Rheon can show.
- `manual_review`: the transfer is on hold at the provider. Wait, and never send the crypto again.
- `unknown`: Rheon is checking the transfer with the provider. Keep polling, and never send the crypto
  again.
- `failed`, `refunding`, `refunded`: the payout did not go through. `failed` can still move to
  `refunding` and `refunded`. `failureReason` says why when it is known.

`completed` is not final for a bank payout. The receiving bank can return the payout later, with no
time limit. The transaction then moves from `completed` to `refunding`, then `refunded`: the
provider refunds the sender, `deliveredAmount` becomes null and `failureReason` says the receiving
bank returned the payout. Each change sends a `transaction.updated` webhook. While the provider
reviews a return, the transaction still reads `completed`, so read it again whenever you show it.

A completed off-ramp, shortened:

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby7a",
  "product": "bank_offramp",
  "status": "completed",
  "instructions": null,
  "deliveredAmount": { "amount": "20.93", "asset": { "code": "EUR" } },
  "destination": { "bankAccount": { "ibanLast4": "3000" } },
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "deliveryProof": { "type": "bank_payout", "reference": "tf_2hL0exampleRef" },
  "failureReason": null
}
```

**When the funding window passes.** If `expiresAt` passes before the provider receives the crypto, the
transaction becomes `expired`. Do not send to that `address` after `expiresAt`: crypto that
arrives late is never credited, and it is not returned automatically. To sell again, take a
new quote and create a new transaction. If your user sent the crypto and the transaction still
reads `expired`, contact Rheon support with the `transactionId`. In production a return is
arranged on request; in the sandbox the funds are lost.

**Money after the end (`fundsNotice`).** Every transaction answer also carries `fundsNotice`.
`fundsNotice` is null when there is nothing to tell about the money. When Rheon sees crypto that
arrived for the transaction after it ended, while the transaction is still `expired` or `failed`
(late, split into parts, with another amount, or from another wallet), its `code` is
`funds_received_after_end`. That crypto was not credited and it is not returned automatically:
Rheon's team follows it up. Do not ask your user to send again for it, and never send to that
`address` again. The `status` does not change because of it. `receivedAmount` is what arrived
and `expectedAmount` what was asked, in the route's token. The notice's own `status` is `open`
while Rheon's team follows it up and `resolved` once Rheon dealt with the crypto: the notice
stays, its `message` says so, and `resolvedAt` says when. A null `fundsNotice` does not prove
that nothing arrived: if your user says they sent, contact Rheon with the `transactionId`.
