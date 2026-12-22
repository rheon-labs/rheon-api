# Wallets

> Create or reopen a user-controlled wallet, prove ownership, then buy crypto into it.

Your app authenticates the user and opens the wallet provider's client SDK. The SDK creates
or reopens their wallet and asks them to sign an ownership message. Your backend sends that
proof to Rheon and receives a durable `walletId` to use as a bank-buy destination. Rheon does
not create wallets, sign for users, hold their private keys or send funds from their wallets.
Creating a wallet is separate from creating a Rheon customer and completing payment KYC.

> **Warning:** **Sandbox only, switched on per partner.** This flow supports `provider: "para"`, environment
> `beta`, chain `base-sepolia`. The bound-wallet destination is available only for the EUR to
> USDC bank on-ramp described below, not other payment products. Other chains
> and connected external-wallet claims are not supported by this ownership-proof flow.

## Ask Rheon to enable your websites

Send Rheon the exact HTTPS page addresses where your wallet UI will run, including your test
website. Rheon confirms and enables the corresponding origins for your partner. An origin is
scheme and host plus a non-default port if used, **without a path, trailing slash, query or
fragment**. Up to 20 exact origins may be assigned. Wildcards and HTTP localhost origins are
not accepted. Never substitute another partner's website or an internal test website.

For example, the page `https://app.example.com/buy` has origin `https://app.example.com`.
This example is not automatically enabled. Use only your confirmed origin as `clientOrigin`.
Sending it in the JSON body does not mean forwarding the browser's Origin header.

Read `GET /v1/config` from your backend. With access assigned, `wallets` lists provider `para`,
environment `beta`, chains containing `base-sepolia`, and `availability.enabled`. Without an
assignment, `wallets` is omitted and session creation answers `403 permission_denied` with
`details.reason` `not_enabled`. Assigned but disabled access is listed with `enabled: false`.
An origin not matching your assignment answers `403 permission_denied` with
`details.reason` `wallet_proof_unavailable`. Neither the API reference nor a wallet login
enables access or grants pricing/payment permission.

## Keep the partner key on your backend

All five wallet operations require these server-to-server headers:

```http
Authorization: Bearer rk_sbx_...
Customer-External-Id: partner-user-42
```

Derive `Customer-External-Id` from your authenticated user, not a browser-supplied owner or
resource ID. Use the same stable reference as the customer's `externalId`. Session creation
also takes `externalId` in its body and requires it to match the header. Every POST needs
`Content-Type: application/json` and its own stable `Idempotency-Key`, 1 to 200 characters.
Persist the key and resource-to-user mapping across reloads. Never expose the Rheon partner
key in a browser or mobile app, SDK configuration, logs or analytics.

Do not forward `Origin` or any `Sec-Fetch-*` headers. Even a backend HTTP client that adds them
is refused with `403 permission_denied`, `details.reason` `secret_key_in_browser`.
**Node's default fetch adds Sec-Fetch-Mode: cors.** Use Node https.request, curl or a verified
server transport that sends none of those headers. The API reference describes these calls,
but its browser Test Request cannot execute wallet operations.

For example, with values supplied by your server configuration and authenticated session:

```js
import https from "node:https";

const body = JSON.stringify({
  provider: "para",
  externalId: authenticatedUserId,
  chain: "base-sepolia",
  clientOrigin: assignedClientOrigin,
});
const request = https.request("https://api.sandbox.rheon.io/v1/wallets/sessions", {
  method: "POST",
  headers: {
    Authorization: `Bearer ${partnerKey}`,
    "Customer-External-Id": authenticatedUserId,
    "Idempotency-Key": persistedStartKey,
    "Content-Type": "application/json",
    "Content-Length": Buffer.byteLength(body),
  },
}, handleJsonResponse);
request.on("error", recoverUncertainOutcome);
request.end(body);
```

Collect and validate the response status and JSON in your response handler. On a lost
response, keep the original key and body; do not create a second intent under another key.

## Create or reopen the wallet

### 1. Start a session

```http
POST /v1/wallets/sessions
Customer-External-Id: partner-user-42
Idempotency-Key: b93590a4-8f1a-405e-98b4-097b357ce901
Content-Type: application/json

{
  "provider": "para",
  "externalId": "partner-user-42",
  "chain": "base-sepolia",
  "clientOrigin": "https://app.example.com"
}
```

Replace the example origin with your assigned one. The answer is `201` with
`sessionId`, `status`, `expiresAt`, `wallet` and `nextAction`. Store `sessionId` on your backend
with this user. Start creates no customer, wallet at the provider, KYC check or payment.

While `status` is `action_required`, follow `nextAction.type`:

| Action | What your app does |
| --- | --- |
| `para_authenticate` | Initialize the provider's client SDK from `client`, then log in and create or select the provisioned wallet. |
| `para_sign_message` | Ask the user to approve the exact returned ownership message in that wallet. |

The authentication action's `client` supplies public `sdkPublicKey`, separate `jwtAudience`,
`configVersion`, `storageNamespace`, provider `para` and environment `beta`. The SDK public key
has a lowercase `beta_` prefix; it is not the JWT audience UUID or your Rheon secret key. Use
the returned configuration, not hard-coded credentials. Use only the SDK's supported storage
mechanism for this user and context; `storageNamespace` alone does not isolate SDK storage.
See the [client SDK documentation](https://docs.getpara.com/) for the SDK's login and wallet
creation methods. Rheon's wallet API is not a replacement for that client integration.

For a new binding, `expectedWallet` is null. To reopen, start a new session for the same user:
`expectedWallet` gives their bound address and chain. Log in to that same identity and prove
ownership again. Reopening does not replace the existing wallet or its durable ID.

### 2. Request an ownership challenge

Call `POST /v1/wallets/sessions/{id}/challenge`, substituting the session ID and using a new
stable key. Send these JSON fields from the logged-in client's provisioned wallet:

| Field | Value |
| --- | --- |
| `jwt` | Fresh provider login JWT for the assigned audience. |
| `providerWalletId` | The provider's provisioned wallet ID, not Rheon's `walletId`. |
| `walletAddress` | Its address on Base Sepolia. |

The answer is `200` with `nextAction.type` `para_sign_message`, including `challengeId`,
`message`, `walletAddress`, `chain` and `expiresAt`. The session pins the origin, user,
configuration, audience and chain; the challenge body cannot change them.

### 3. Sign the exact message and bind

Ask the user to approve EIP-191 personal-message signing of the exact UTF-8 `message` returned
by Rheon. It proves ownership only and never authorizes a transfer, transaction or payment.
Do not reconstruct it, change address case, append a newline or sign typed data instead.
Addresses in responses and the message are lowercase; the SDK can display checksum case for
the same address. Compare normalized addresses, not case-sensitive strings.

Call `POST /v1/wallets/sessions/{id}/bind` with its own stable key and JSON fields
`challengeId` from that action and `signature` from the SDK, a 65-byte hex signature.
The answer is `200`, `status` `ready`, `nextAction` null and `wallet` containing
`walletId`, `provider`, `walletAddress` and `chain`. Store that durable Rheon `walletId` with
your authenticated user. The provider's `providerWalletId` is a different identifier.

`GET /v1/wallets/{id}` with that wallet ID and the same authenticated-user header returns
`200`, `status` `bound` and the wallet fields. This confirms the binding, not a live SDK login.
A resource belonging to another user or partner answers `404 not_found`.

## Recover without repeating a signature or payment

Read `GET /v1/wallets/sessions/{id}` after a reload or uncertain challenge/bind response.
GET and successful POST replay return the **current** session state/action, not a stale copy
of the first answer. Start replay keeps HTTP `201`; challenge and bind replay keep `200`.
This is an exception to the first-answer replay rule in [Requests and retries](https://docs.rheon.io/integration/ai/concepts/requests.md).

- If the original body is still in memory, retry it unchanged under its original key. Never
  reuse a key with another JWT, signature, owner or request: that is `409 idempotency_conflict`.
- If you discarded the JWT, GET first. Use the current signing action or ready result when
  present. If the action is still `para_authenticate`, obtain a fresh JWT and submit a new
  challenge with a new key on the same active session. Do not persist JWTs to recover later.
- A new successful challenge replaces the old one. After `wallet_proof_conflict`, GET again
  and follow only the current action. Do not repeatedly ask the user to sign an old message.
- Sessions last 30 minutes; challenges last at most 5 minutes and never beyond the session.
  An expired challenge returns to `para_authenticate`. An unfinished expired session reads
  `expired` with no next action: start a new session and key. A completed binding remains
  `ready`; it does not need a second challenge. GET never extends expiry.
- Disabled access stops unfinished proofs. Existing bound-wallet reads remain available.

Keep JWTs and signatures in memory only; never log them or store recovery secrets, private
keys or exported SDK sessions in your backend. A proof refusal never authorizes replacement
of a user's wallet. Follow the error's `retry` guidance, with bounded backoff and request
budgets; all requests, including refusals and replays, count toward the key's rate limit.

| HTTP/code | What to do |
| --- | --- |
| `400 invalid_request` | Check headers and strict body fields. A `text/plain` body is parsed as text and then rejected with 400. Send JSON. |
| `401 unauthorized` | Correct the key and sandbox host. Never retry as a different user. |
| `403 permission_denied` | Inspect `details.reason`: `not_enabled` needs access; `secret_key_in_browser` needs server-only transport; `wallet_proof_unavailable` covers invalid proof, signer, origin or incompatible configuration. Check the assigned context and JWT freshness before asking for another signature. |
| `404 not_found` | Missing or foreign-user/partner resource, or start body/header user mismatch. |
| `409 idempotency_conflict` | Recover the original operation. A changed body needs a genuinely new action/key. |
| `409 invalid_state` | `wallet_identity_conflict` means another binding conflicts; contact support. `wallet_session_expired` needs a new session. `wallet_challenge_expired` needs fresh authentication/challenge. `wallet_proof_conflict` means a missing, unknown, replaced or consumed challenge, or an already-bound session: GET and follow its current result. |
| `415 unsupported_media_type` | Unsupported parser type, such as `application/octet-stream`. Send JSON; this is different from the 400 for `text/plain`. |
| `429 rate_limited` | Respect `Retry-After` and `retry.afterMs`. |

Treat `error.code` and `error.details.reason` as stable, not the prose message. If a fresh
proof in the assigned context still fails, stop and contact Rheon with `requestId` and
non-secret context. Never send the JWT, signature, recovery secret or partner key to support.
Local helper outcomes in an example app are not additional API error codes.

## Buy into the bound wallet

Read your actual routes from `GET /v1/config`. Choose an enabled bank on-ramp with pricing
and payments available, EUR source, USDC destination on `base-sepolia`, and
`sepa_bank_transfer`. Wallet access alone grants no access to that route. The supported
destination token is `0xd25F95273291F9108A500844050A43bc5f42d74F`, 6 decimals, chain ID 84532.
It is the payment provider's sandbox USDC, not faucet USDC: the symbol alone is not enough.

Create a customer for the same `externalId`, complete the route's KYC and follow
[readiness and quoting](https://docs.rheon.io/integration/ai/products/quote.md). For example, a bank on-ramp with `provider_kyc`
uses [hosted verification](https://docs.rheon.io/integration/ai/integration/provider-kyc.md#hosted-verification-before-payment).
An empty `identityTargets` is normal in that mode; it lists share-token targets, not hosted
verification. Use the selected route's provider as the hosted start/simulation target.

Finish verification before taking the quote, which lasts about two minutes; always obey its
returned `expiresAt`. Create it for this same authenticated customer, using either
`customerId` or `externalId`, never both. Then submit:

```http
POST /v1/transactions
Idempotency-Key: 7518e2d5-e60c-44bc-b792-3940cf6bd794
Content-Type: application/json

{
  "quoteId": "qte_01m3282zehrspkkjakv9k20pay",
  "destination": {
    "walletId": "wal_your_bound_wallet"
  }
}
```

Send `walletId` **instead of** `walletAddress`, never both. Your backend must ensure the quote
belongs to its authenticated user. The quote's stored customer authorizes this destination;
`Customer-External-Id` is not required or used to authorize transaction creation. A foreign
wallet is refused, not substituted. The response resolves the destination to its address and chain.
Only this bank buy accepts `walletId`; a virtual account takes the address, see below.

Creation returns `201`, status `preparing`, with `instructions` null. Poll
`GET /v1/transactions/{id}` until `awaiting_user`, then show its bank details, reference and
exact source amount, as in [Bank on-ramp](https://docs.rheon.io/integration/ai/products/bank-onramp.md). A same-key retry returns
the same transaction. Reusing its consumed quote under a new key answers `400 quote_expired`
with `details.reason` `consumed`; take a new quote for a genuinely new payment.

For the sandbox transfer, use [Sandbox bank on-ramp](https://docs.rheon.io/integration/ai/sandbox.md#bank-on-ramp). Continue polling
the original transaction: only `completed`, with matching destination `deliveryProof` and
`deliveredAmount`, means delivery. A wallet binding, accepted simulation or funding instruction
does not mean crypto arrived. Amounts are decimal strings, never JavaScript floating-point money.

## Open a virtual account for the bound wallet

`POST /v1/virtual-accounts` takes the bound wallet's address, not its `walletId`. Read the
wallet with `GET /v1/wallets/{id}` and the same `Customer-External-Id` header, then send its
`walletAddress` as `destination.walletAddress`, as in [Virtual account](https://docs.rheon.io/integration/ai/products/virtual-account.md).
Every deposit to that account is delivered to the bound wallet.

A `walletId` destination answers `400 invalid_request` and creates nothing:

```json
{
  "error": {
    "code": "invalid_request",
    "message": "Request validation failed",
    "requestId": "req_01m3282zehrspkkjakv9k20req",
    "details": {
      "issues": [
        {
          "path": "destination.walletAddress",
          "message": "Invalid input: expected string, received undefined"
        },
        {
          "path": "destination",
          "message": "Unrecognized key: \"walletId\""
        }
      ]
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Send the request again with `walletAddress` and a new `Idempotency-Key`.
