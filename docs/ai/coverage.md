# Coverage

> Every route Rheon offers: what it moves, where, and whether it runs in the sandbox only or in production too.

Each route moves one fiat currency and one token on one chain, by one payment method, or one
token to another chain. This page lists every route Rheon offers. Rheon switches routes on per
partner, so what your key may use is always what `GET /v1/config` reports, under `routes`,
`bridgeRoutes` and `bridgeCatalogues`.

> **Note:** **In production:** native Apple Pay (USD to USDC on `solana`), Apple Pay on Rheon's hosted
> payment page (EUR to USDC on `solana`), cross-chain transfers and the
> [bank routes in production](#bank-routes-in-production) (to and from USDC on `solana`). Every
> other route on this page, which is every other bank route, card checkout, card cash-out and native
> Google Pay, runs in the sandbox only.

How to read the tables:

- **Buy** takes fiat from the user and sends crypto to their wallet. **Sell** takes crypto from
  the user's wallet and pays fiat out.
- **Countries** names, for a bank route, the country of the bank account or wallet that pays or
  is paid. Who can verify with the provider follows the provider's own rules: the customer's
  identity step tells you.
- **Runs in** says Sandbox for a route that runs in the sandbox only, and Production for one that
  is on in production.
- **Provider**: every bank route runs with Rheon's bank provider and every card, Apple Pay and
  Google Pay route with Rheon's card provider. Your config names it in each route's `provider`.

## Bank transfers and payouts

Every bank route runs in the sandbox on both sandbox chains: USDC on
`base-sepolia` and USDC on `solana-sandbox`. USDC on `solana-sandbox` is the provider's test token
`8iSmddYA2Nw55qeZoFdztWnoqMKAyrL4mx7jk6yhbSGR` on the provider's own sandbox Solana network, not
Solana devnet: its wallet addresses are Solana addresses. A Pix route needs BRL access on the
customer first, see [Currency access](https://docs.rheon.io/integration/ai/products/currency-access.md). How each one works:
[Bank on-ramp](https://docs.rheon.io/integration/ai/products/bank-onramp.md), [Virtual accounts](https://docs.rheon.io/integration/ai/products/virtual-account.md) and
[Bank off-ramp](https://docs.rheon.io/integration/ai/products/bank-offramp.md).

| `product` | Buy or sell | Fiat | Crypto, on both chains | `paymentMethod` | Countries |
| --- | --- | --- | --- | --- | --- |
| `bank_onramp` | Buy | EUR | USDC | `sepa_bank_transfer` | SEPA countries |
| `virtual_account` | Buy | EUR | USDC | `sepa_bank_transfer` | SEPA countries |
| `bank_offramp` | Sell | EUR | USDC | `sepa_payout` | SEPA countries |
| `bank_onramp` | Buy | GBP | USDC | `faster_payments_transfer` | United Kingdom |
| `virtual_account` | Buy | GBP | USDC | `faster_payments_transfer` | United Kingdom, a company's own account |
| `bank_offramp` | Sell | GBP | USDC | `faster_payments_payout` | United Kingdom |
| `bank_onramp` | Buy | MXN | USDC | `spei_transfer` | Mexico |
| `virtual_account` | Buy | MXN | USDC | `spei_transfer` | Mexico |
| `bank_offramp` | Sell | MXN | USDC | `spei_payout` | Mexico |
| `bank_onramp` | Buy | BRL | USDC | `pix_transfer` | Brazil |
| `bank_offramp` | Sell | BRL | USDC | `pix_payout` | Brazil |
| `bank_onramp` | Buy | COP | USDC | `breb_transfer` | Colombia |
| `virtual_account` | Buy | COP | USDC | `breb_transfer` | Colombia |
| `bank_offramp` | Sell | COP | USDC | `breb_payout` | Colombia |
| `bank_onramp` | Buy | BOB | USDC | `bo_qr_transfer` | Bolivia, on the provider's payment page |
| `bank_offramp` | Sell | BOB | USDC | `bo_bank_payout` | Bolivia |
| `bank_onramp` | Buy | NGN | USDC | `ng_bank_transfer` | Nigeria |
| `bank_onramp` | Buy | PHP | USDC | `ph_qr_transfer` | Philippines, by QR Ph |
| `bank_onramp` | Buy | UGX | USDC | `ug_wallet_transfer` | Uganda, from the user's mobile money wallet |
| `bank_onramp` | Buy | ZMW | USDC | `zm_wallet_transfer` | Zambia, from the user's mobile money wallet |
| `bank_onramp` | Buy | SLE | USDC | `sl_wallet_transfer` | Sierra Leone, from the user's mobile money wallet |
| `bank_onramp` | Buy | XOF | USDC | `sn_wallet_transfer` | Senegal, from the user's mobile money wallet |
| `bank_onramp` | Buy | XOF | USDC | `ci_wallet_transfer` | Côte d'Ivoire, from the user's mobile money wallet |
| `bank_onramp` | Buy | XOF | USDC | `bj_wallet_transfer` | Benin, from the user's mobile money wallet |
| `bank_onramp` | Buy | XOF | USDC | `bf_wallet_transfer` | Burkina Faso, from the user's mobile money wallet |
| `virtual_account` | Buy | USD | USDC | `us_bank_transfer` | United States, a company's own account (ACH and wire) |
| `bank_offramp` | Sell | USD | USDC | `ach_payout` | United States |
| `bank_offramp` | Sell | USD | USDC | `wire_payout` | United States |
| `bank_offramp` | Sell | USD | USDC | `swift_payout` | Any country, to a bank reached by SWIFT |
| `bank_offramp` | Sell | AED | USDC | `uae_bank_payout` | United Arab Emirates |
| `bank_offramp` | Sell | CNY | USDC | `alipay_payout` | China, to an Alipay wallet |
| `bank_offramp` | Sell | CNY | USDC | `wechat_pay_payout` | China, to a WeChat Pay wallet |
| `bank_offramp` | Sell | INR | USDC | `upi_payout` | India |
| `bank_offramp` | Sell | HKD | USDC | `hk_fps_payout` | Hong Kong |
| `bank_offramp` | Sell | PKR | USDC | `pk_raast_payout` | Pakistan |
| `bank_offramp` | Sell | THB | USDC | `th_bank_payout` | Thailand |
| `bank_offramp` | Sell | MYR | USDC | `my_bank_payout` | Malaysia |
| `bank_offramp` | Sell | IDR | USDC | `id_bank_payout` | Indonesia |
| `bank_offramp` | Sell | DKK | USDC | `dk_bank_payout` | Denmark, to a local IBAN |
| `bank_offramp` | Sell | NOK | USDC | `no_bank_payout` | Norway, to a local IBAN |
| `bank_offramp` | Sell | SAR | USDC | `sa_bank_payout` | Saudi Arabia, to a local IBAN |
| `bank_offramp` | Sell | EGP | USDC | `eg_bank_payout` | Egypt, to a local IBAN |
| `bank_offramp` | Sell | BDT | USDC | `bd_wallet_payout` | Bangladesh, to a mobile wallet |
| `bank_offramp` | Sell | DOP | USDC | `do_wallet_payout` | Dominican Republic, to a mobile wallet |
| `bank_offramp` | Sell | GTQ | USDC | `gt_wallet_payout` | Guatemala, to a mobile wallet |
| `bank_offramp` | Sell | IDR | USDC | `id_wallet_payout` | Indonesia, to a mobile wallet |
| `bank_offramp` | Sell | PHP | USDC | `ph_wallet_payout` | Philippines, to a mobile wallet |
| `bank_offramp` | Sell | PKR | USDC | `pk_wallet_payout` | Pakistan, to a mobile wallet |
| `bank_offramp` | Sell | NGN | USDC | `ng_bank_payout` | Nigeria |
| `bank_offramp` | Sell | KRW | USDC | `kr_bank_payout` | South Korea |
| `bank_offramp` | Sell | CAD | USDC | `ca_bank_payout` | Canada, by EFT |
| `bank_offramp` | Sell | JPY | USDC | `jp_bank_payout` | Japan |
| `bank_offramp` | Sell | CLP | USDC | `cl_bank_payout` | Chile |
| `bank_offramp` | Sell | DOP | USDC | `do_bank_payout` | Dominican Republic, to a bank account |
| `bank_offramp` | Sell | GTQ | USDC | `gt_bank_payout` | Guatemala, to a bank account |
| `bank_offramp` | Sell | JMD | USDC | `jm_bank_payout` | Jamaica |
| `bank_offramp` | Sell | BDT | USDC | `bd_bank_payout` | Bangladesh, to a bank account |
| `bank_offramp` | Sell | PHP | USDC | `ph_bank_payout` | Philippines, to a bank account |
| `bank_offramp` | Sell | COP | USDC | `co_bank_payout` | Colombia, to a bank account |
| `bank_offramp` | Sell | AUD | USDC | `au_bank_payout` | Australia, to a BSB account |
| `bank_offramp` | Sell | CRC | USDC | `cr_bank_payout` | Costa Rica, to a company's account |
| `bank_offramp` | Sell | UGX | USDC | `ug_wallet_payout` | Uganda, to a mobile money wallet |
| `bank_offramp` | Sell | TZS | USDC | `tz_wallet_payout` | Tanzania, to a mobile money wallet |
| `bank_offramp` | Sell | ZMW | USDC | `zm_wallet_payout` | Zambia, to a mobile money wallet |
| `bank_offramp` | Sell | SLE | USDC | `sl_wallet_payout` | Sierra Leone, to a mobile money wallet |
| `bank_offramp` | Sell | XOF | USDC | `sn_wallet_payout` | Senegal, to a mobile money wallet |
| `bank_offramp` | Sell | XOF | USDC | `ci_wallet_payout` | Ivory Coast, to a mobile money wallet |
| `bank_offramp` | Sell | XOF | USDC | `bj_wallet_payout` | Benin, to a mobile money wallet |
| `bank_offramp` | Sell | XOF | USDC | `bf_wallet_payout` | Burkina Faso, to a mobile money wallet |

## Bank routes in production

These bank routes also run in production, with USDC on `solana`. Every other bank route runs in
the sandbox only.

| `product` | Buy or sell | Fiat | Crypto | `paymentMethod` | Countries |
| --- | --- | --- | --- | --- | --- |
| `bank_onramp` | Buy | EUR | USDC on `solana` | `sepa_bank_transfer` | SEPA countries |
| `virtual_account` | Buy | EUR | USDC on `solana` | `sepa_bank_transfer` | SEPA countries |
| `bank_offramp` | Sell | EUR | USDC on `solana` | `sepa_payout` | SEPA countries |
| `bank_onramp` | Buy | GBP | USDC on `solana` | `faster_payments_transfer` | United Kingdom |
| `bank_offramp` | Sell | GBP | USDC on `solana` | `faster_payments_payout` | United Kingdom |
| `virtual_account` | Buy | USD | USDC on `solana` | `us_bank_transfer` | United States, a company's own account (ACH and wire) |
| `bank_offramp` | Sell | USD | USDC on `solana` | `ach_payout` | United States |
| `bank_offramp` | Sell | USD | USDC on `solana` | `wire_payout` | United States |
| `bank_offramp` | Sell | USD | USDC on `solana` | `swift_payout` | Any country, to a bank reached by SWIFT |
| `bank_offramp` | Sell | MXN | USDC on `solana` | `spei_payout` | Mexico |
| `bank_offramp` | Sell | BRL | USDC on `solana` | `pix_payout` | Brazil |
| `bank_offramp` | Sell | AED | USDC on `solana` | `uae_bank_payout` | United Arab Emirates |
| `bank_offramp` | Sell | DKK | USDC on `solana` | `dk_bank_payout` | Denmark, to a local IBAN |
| `bank_offramp` | Sell | NOK | USDC on `solana` | `no_bank_payout` | Norway, to a local IBAN |
| `bank_offramp` | Sell | PHP | USDC on `solana` | `ph_bank_payout` | Philippines, to a bank account |

## Cards, Apple Pay and Google Pay

A native Apple Pay route in the sandbox, once Rheon switches it on for you, can use Rheon's test
price in USD, with USDT on `ethereum-sepolia` as its `to` asset, see
[Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#native-apple-pay). A card checkout route, once Rheon switches it on for you, is
listed with its own `from` and `to`, see [Sandbox](https://docs.rheon.io/integration/ai/sandbox.md#card-checkout). A card checkout quote
refuses a user the provider does not take cards from, and a route can also refuse the users of more
countries, listed in its `blockedCountries`. Hosted page means Apple Pay on Rheon's hosted payment
page. How each one works: [Native Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md),
[Native Google Pay](https://docs.rheon.io/integration/ai/products/google-pay.md), [Card checkout](https://docs.rheon.io/integration/ai/products/card-checkout.md) and
[Card cash-out](https://docs.rheon.io/integration/ai/products/card-cash-out.md).

| `product`, `paymentMethod`, buy or sell | From | To | Countries | Runs in |
| --- | --- | --- | --- | --- |
| `apple_pay_onramp`, `apple_pay`, buy | The currency your config names in `from` (USD with Rheon's test price) | USDT on `ethereum-sepolia` | Outside the EEA and UK | Sandbox |
| `apple_pay_onramp`, `apple_pay`, buy | USD | USDC on `solana` | Outside the EEA and UK | Production |
| Apple Pay, hosted page, buy | EUR or USD | USDT on `ethereum-sepolia` | Where the provider takes it | Sandbox |
| Apple Pay, hosted page, buy | EUR | USDC on `solana` | Where the provider takes it | Production |
| `google_pay_onramp`, `google_pay`, buy | USD | USDT on `ethereum-sepolia` | Outside the EEA, UK and US | Sandbox |
| `card_onramp`, `card`, buy | EUR | USDT on `ethereum-sepolia` | Where the provider takes cards; on the card API outside the EEA, UK and US | Sandbox |
| `card_offramp`, `card_payout`, sell | USDT on `ethereum-sepolia` | EUR, to a Visa or Mastercard | Outside the EEA, UK and US | Sandbox |

## Cross-chain transfers

A cross-chain transfer has no fiat, no customer and no KYC, so it has no country rule: any user
with a wallet on the source chain. A fixed route moves one token to one token; an open route takes
any token on the chains it lists. Rheon asks every provider of the route for a price, see
[Move crypto between chains](https://docs.rheon.io/integration/ai/products/bridge.md), which also shows how to read an open route's
chains and tokens.

| Route | From | To | Provider | Runs in |
| --- | --- | --- | --- | --- |
| Fixed, in `bridgeRoutes` | USDC on `base-sepolia` | USDC on `ethereum-sepolia` | One provider, fast and standard | Sandbox |
| Fixed, in `bridgeRoutes` | USDC on `ethereum-sepolia` | USDC on `base-sepolia` | One provider, fast and standard | Sandbox |
| Open, in `bridgeCatalogues` | Any token on the EVM testnets the route lists | Any token on the EVM testnets the route lists | Three providers, compared per transfer | Sandbox |
| Fixed, in `bridgeRoutes` | USDT on `solana` | USDT on `tron` | One provider | Production |
| Fixed, in `bridgeRoutes` | USDT on `solana` | TRX on `tron` | One provider | Production |
| Open, in `bridgeCatalogues` | Any token on the mainnet chains the route lists, such as EVM chains, `solana` and `tron` | Any token on the chains the route lists | Each provider of the route, compared per transfer | Production |
