# API reference

> The Rheon partner API. Authenticate every request with your Rheon API key as a Bearer token and start with GET /v1/config. Examples in this reference are illustrative: the ids in them are not stored records.

Base URL: `https://api.sandbox.rheon.io` (Rheon Core API. The host decides the environment, not the key: the sandbox is https://api.sandbox.rheon.io. A key works only on the host of its own environment; on another host it gets 401 unauthorized, the same as an unknown key.)

Authentication: send the header `Authorization: Bearer <your Rheon API key>` on every request (Partner API key (rk_...). A missing, unknown or revoked key answers `401 unauthorized`. Too many failed key checks in a minute (in total, or from one client where the deployment can tell clients apart) answer `429 rate_limited` with a `Retry-After` header and `retry.afterMs` before the key is checked, for any key that has not worked recently; a key that worked in the last 15 minutes is not held back.).

The same spec as JSON (OpenAPI 3.0.3): https://docs.rheon.io/integration/openapi.json

Responses can contain fields that are not documented here; ignore them.
GET /v1/config can list routes, products or payment methods that these docs do not describe, and answers can carry values not documented here: skip a route or value you do not know, never fail on it.

## Errors

Every error answers one JSON envelope, `{"error": {...}}` (schema `ErrorEnvelope` below).
Error codes (`error.code`): `invalid_request`, `quote_expired`, `no_route`, `unauthorized`, `permission_denied`, `execution_capped`, `not_found`, `customer_exists`, `idempotency_conflict`, `identity_required`, `identity_token_invalid`, `exact_mode_not_supported`, `revision_conflict`, `invalid_state`, `payload_too_large`, `unsupported_media_type`, `rate_limited`, `internal`, `upstream_error`.
Retry actions (`error.retry.action`): `replay`, `create_new_quote`, `fix_request`, `use_existing`, `backoff`, `none`.

## Operations

Group: **Access**: Start here: what your API key may do right now.

### GET /v1/config

**Your access and routes**

Operation id: `getConfig`

Start here. Shows what your key can do right now in this environment: the onboarding and pricing stages, each identity target, and each route you can name in pricing and payment calls, with its `routeId`, `provider`, `from` and `to` assets, payment method, limits and availability per stage. A stage, identity target or route that is not available to you is still listed, with `enabled` false and a `reason`: `not_enabled` (not switched on for your account yet; ask Rheon), `temporarily_unavailable` (paused for now; try again later) or `not_supported` (the route does not offer that stage, such as pricing on a virtual account route). Each route also has `kyc`: which KYC the route needs. `kyc.mode` is `partner_kyc` (you verify the user in your own identity verification service and share it: `kyc.shareToken.target` is the provider the share token is for, and what you send as `identity.target`. You set up KYC sharing with that provider in your own identity verification service; Rheon introduces you), `provider_kyc` (the provider verifies the user itself; you create the customer with `externalId` alone and send no share token. A provider that verifies the user on its own pages before payment answers `start_provider_kyc` in readiness or a quote; another verifies the user inside the payment) or `not_available` (no way to verify users is set up for this route yet, ask Rheon). `kyc` is null on a route that acts for no customer. Each identity target lists `requiredContactFields`: the `contact` fields a body that opens the user's account at that target must include. What to send to each endpoint is in that endpoint's request schema and field descriptions. Nothing is created.

#### Responses

**HTTP 200**: Your access. Your key's real stages and routes are what GET /v1/config returns.

Content type `application/json`.

Type: ConfigResponse (see Schemas)

Example "Example: your access": Illustrative data. A stage that is not switched on for your account shows `enabled` false with `reason` `not_enabled`, and its routes are still listed. Your own routes and their ids are in your own response.

```json
{
  "environment": "sandbox",
  "access": {
    "onboarding": {
      "enabled": true,
      "reason": null
    },
    "pricing": {
      "enabled": true,
      "reason": null
    }
  },
  "identityTargets": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "availability": {
        "enabled": true,
        "reason": null
      },
      "requiredContactFields": [
        "contact.firstName",
        "contact.lastName",
        "contact.email",
        "contact.country",
        "contact.employmentStatus"
      ]
    }
  ],
  "routes": [
    {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
      "product": "bank_onramp",
      "provider": "due",
      "providerEnvironment": "sandbox",
      "from": {
        "code": "EUR"
      },
      "to": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      },
      "paymentMethod": "sepa_bank_transfer",
      "limits": {
        "minSourceAmount": "5.00",
        "maxSourceAmount": "5000.00"
      },
      "availability": {
        "pricing": {
          "enabled": true,
          "reason": null
        },
        "payments": {
          "enabled": true,
          "reason": null
        }
      },
      "kyc": {
        "mode": "partner_kyc",
        "shareToken": {
          "type": "sumsub_share_token",
          "target": "due"
        }
      },
      "payoutAccount": null,
      "blockedCountries": []
    },
    {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k7r",
      "product": "bank_offramp",
      "provider": "due",
      "providerEnvironment": "sandbox",
      "from": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      },
      "to": {
        "code": "USD"
      },
      "paymentMethod": "ach_payout",
      "limits": {
        "minSourceAmount": "5.000000",
        "maxSourceAmount": "5000.000000"
      },
      "availability": {
        "pricing": {
          "enabled": true,
          "reason": null
        },
        "payments": {
          "enabled": true,
          "reason": null
        }
      },
      "kyc": {
        "mode": "partner_kyc",
        "shareToken": {
          "type": "sumsub_share_token",
          "target": "due"
        }
      },
      "payoutAccount": {
        "type": "us_bank",
        "requiredFields": {
          "person": [
            "destination.payoutAccount.routingNumber",
            "destination.payoutAccount.accountNumber",
            "destination.payoutAccount.address.line1",
            "destination.payoutAccount.address.city",
            "destination.payoutAccount.address.postalCode",
            "destination.payoutAccount.address.country",
            "destination.payoutAccount.address.state",
            "destination.payoutAccount.firstName",
            "destination.payoutAccount.lastName"
          ],
          "company": [
            "destination.payoutAccount.routingNumber",
            "destination.payoutAccount.accountNumber",
            "destination.payoutAccount.address.line1",
            "destination.payoutAccount.address.city",
            "destination.payoutAccount.address.postalCode",
            "destination.payoutAccount.address.country",
            "destination.payoutAccount.address.state",
            "destination.payoutAccount.companyName"
          ]
        },
        "purpose": {
          "required": true,
          "allowed": [
            "family_support",
            "personal_transfer",
            "salary"
          ]
        }
      },
      "blockedCountries": []
    },
    {
      "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
      "product": "virtual_account",
      "provider": "due",
      "providerEnvironment": "sandbox",
      "from": {
        "code": "EUR"
      },
      "to": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      },
      "paymentMethod": "sepa_bank_transfer",
      "limits": {},
      "availability": {
        "pricing": {
          "enabled": false,
          "reason": "not_supported"
        },
        "payments": {
          "enabled": true,
          "reason": null
        }
      },
      "kyc": {
        "mode": "partner_kyc",
        "shareToken": {
          "type": "sumsub_share_token",
          "target": "due"
        }
      },
      "payoutAccount": null,
      "blockedCountries": []
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Wallets**: Opt-in sandbox wallet ownership proof for partner-owned UI. Your server authenticates the user; their client authenticates with the wallet provider and explicitly signs only the ownership message. No wallet creation or transfer is performed by this API.

### POST /v1/wallets/sessions

**Start or reopen a wallet proof session**

Operation id: `startWalletSession`

Media-type detail: text/plain is parsed then refused with 400 invalid_request; unsupported application/octet-stream returns 415. Bad HTTP/trailing-slash origins return 403 wallet_proof_unavailable. wallet_proof_conflict means a missing, replaced, consumed or unknown challenge, or an already-bound session: GET current state. After discarding a JWT, GET first; if para_authenticate remains, fresh login/JWT uses a new challenge key on the same active session. Never change a JWT under the old key. Sandbox wallet access is switched on per partner. Use https://api.sandbox.rheon.io and your assigned HTTPS client origin. Server to server only: no browser Origin or Sec-Fetch headers and no browser-held partner keys. Node default fetch synthesizes Sec-Fetch-Mode: cors and receives 403 permission_denied/secret_key_in_browser; use a verified server-only transport such as Node https.request. Explicit sandbox access and exact assigned HTTPS clientOrigin required, without path or trailing slash; example partner.example is not automatically allowlisted. Development SDK public keys have lowercase beta_ prefix, distinct from JWT audience UUID. No signing authority, recovery secret or raw JWT/signature is retained. Reopen requires fresh proof against the existing binding. Each POST needs a distinct stable Idempotency-Key; retry the same body/key on unknown outcome. Successful start replay returns 201, challenge/bind replay 200; GET and replay project the current action. Session expires after 30 minutes; challenge after at most 5 minutes. Expired challenge projects para_authenticate, expired unfinished session projects expired/null; completed session remains ready. Disabled unfinished flows return 403; bound reads remain available. Invalid proof/config/origin share 403 permission_denied/wallet_proof_unavailable: check assigned context, freshness and signer, then contact Rheon with request ID, never secrets. A refused proof does not consume a challenge; no session attempt counter, but all calls spend the per-key rate budget (429 with Retry-After). 415 unsupported_media_type: send JSON. 409 invalid_state reasons: wallet_identity_conflict, wallet_session_expired, wallet_challenge_expired, wallet_proof_conflict. Changed body/owner under a used key: 409 idempotency_conflict. Sign the exact returned EIP-191 message unchanged; addresses are normalized to lowercase.

#### Parameters

- `Customer-External-Id` (header, string, required, min length 1, max length 200): Derive from your authenticated user on your server, never accept a browser-supplied owner. Same stable externalId used for customers and quotes. A foreign session or wallet answers 404.
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: PartnerWalletSessionRequest (see Schemas)

Example "Example: synthetic standalone wallet start": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "provider": "para",
  "externalId": "synthetic-user-a",
  "chain": "base-sepolia",
  "clientOrigin": "https://partner.example"
}
```

#### Responses

**HTTP 201**: Authenticate or create through the account-eligible wallet client SDK

Content type `application/json`.

Type: PartnerWalletSessionResponse (see Schemas)

Example "Example: synthetic SDK action": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "action_required",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": null,
  "nextAction": {
    "type": "para_authenticate",
    "chain": "base-sepolia",
    "client": {
      "provider": "para",
      "environment": "beta",
      "sdkPublicKey": "beta_synthetic-public-sdk-key",
      "jwtAudience": "3bf7bea7-fb58-4f22-b215-aa324ff3ef32",
      "configVersion": "synthetic-beta-v1",
      "storageNamespace": "rheon:synthetic-user-config-scope"
    },
    "expectedWallet": null
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/wallets/sessions/{id}

**Resume the current wallet action**

Operation id: `getWalletSession`

Media-type detail: text/plain is parsed then refused with 400 invalid_request; unsupported application/octet-stream returns 415. Bad HTTP/trailing-slash origins return 403 wallet_proof_unavailable. wallet_proof_conflict means a missing, replaced, consumed or unknown challenge, or an already-bound session: GET current state. After discarding a JWT, GET first; if para_authenticate remains, fresh login/JWT uses a new challenge key on the same active session. Never change a JWT under the old key. Sandbox wallet access is switched on per partner. Use https://api.sandbox.rheon.io and your assigned HTTPS client origin. Server to server only: no browser Origin or Sec-Fetch headers and no browser-held partner keys. Node default fetch synthesizes Sec-Fetch-Mode: cors and receives 403 permission_denied/secret_key_in_browser; use a verified server-only transport such as Node https.request. Explicit sandbox access and exact assigned HTTPS clientOrigin required, without path or trailing slash; example partner.example is not automatically allowlisted. Development SDK public keys have lowercase beta_ prefix, distinct from JWT audience UUID. No signing authority, recovery secret or raw JWT/signature is retained. Reopen requires fresh proof against the existing binding. Each POST needs a distinct stable Idempotency-Key; retry the same body/key on unknown outcome. Successful start replay returns 201, challenge/bind replay 200; GET and replay project the current action. Session expires after 30 minutes; challenge after at most 5 minutes. Expired challenge projects para_authenticate, expired unfinished session projects expired/null; completed session remains ready. Disabled unfinished flows return 403; bound reads remain available. Invalid proof/config/origin share 403 permission_denied/wallet_proof_unavailable: check assigned context, freshness and signer, then contact Rheon with request ID, never secrets. A refused proof does not consume a challenge; no session attempt counter, but all calls spend the per-key rate budget (429 with Retry-After). 415 unsupported_media_type: send JSON. 409 invalid_state reasons: wallet_identity_conflict, wallet_session_expired, wallet_challenge_expired, wallet_proof_conflict. Changed body/owner under a used key: 409 idempotency_conflict. Sign the exact returned EIP-191 message unchanged; addresses are normalized to lowercase.

#### Parameters

- `id` (path, string, required): Standalone wallet session id (wls_...).
- `Customer-External-Id` (header, string, required, min length 1, max length 200): Derive from your authenticated user on your server, never accept a browser-supplied owner. Same stable externalId used for customers and quotes. A foreign session or wallet answers 404.

#### Responses

**HTTP 200**: Current action, ready binding or deterministic expiry

Content type `application/json`.

Type: PartnerWalletSessionResponse (see Schemas)

Example "Example: authenticate action": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "action_required",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": null,
  "nextAction": {
    "type": "para_authenticate",
    "chain": "base-sepolia",
    "client": {
      "provider": "para",
      "environment": "beta",
      "sdkPublicKey": "beta_synthetic-public-sdk-key",
      "jwtAudience": "3bf7bea7-fb58-4f22-b215-aa324ff3ef32",
      "configVersion": "synthetic-beta-v1",
      "storageNamespace": "rheon:synthetic-user-config-scope"
    },
    "expectedWallet": null
  }
}
```

Example "Example: recover a lost challenge response": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "action_required",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": null,
  "nextAction": {
    "type": "para_sign_message",
    "challengeId": "11111111-1111-4111-8111-111111111111",
    "message": "Rheon Standalone wallet ownership proof v1\nThis does not authorize a transfer or a payment.\nSession: wls_synthetic\nPartner: ptn_synthetic\nEnvironment: sandbox\nOrigin: https://partner.example\nUser reference: 0000000000000000000000000000000000000000000000000000000000000000\nPara application: 3bf7bea7-fb58-4f22-b215-aa324ff3ef32\nConfig version: synthetic-beta-v1\nPara subject: synthetic-para-user\nWallet: synthetic-para-wallet\nAddress: 0x1111111111111111111111111111111111111111\nChain: base-sepolia\nNonce: 11111111-1111-4111-8111-111111111111\nExpires: 2026-11-18T14:05:00.000Z",
    "expiresAt": "2026-11-18T14:05:00.000Z",
    "walletAddress": "0x1111111111111111111111111111111111111111",
    "chain": "base-sepolia"
  }
}
```

Example "Example: completed proof": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "ready",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": {
    "walletId": "wal_synthetic",
    "provider": "para",
    "walletAddress": "0x1111111111111111111111111111111111111111",
    "chain": "base-sepolia"
  },
  "nextAction": null
}
```

Example "Example: expired unfinished session": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "expired",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": null,
  "nextAction": null
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (wallet session)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/wallets/sessions/{id}/challenge

**Verify a wallet assertion and issue the ownership message**

Operation id: `challengeWalletSession`

Media-type detail: text/plain is parsed then refused with 400 invalid_request; unsupported application/octet-stream returns 415. Bad HTTP/trailing-slash origins return 403 wallet_proof_unavailable. wallet_proof_conflict means a missing, replaced, consumed or unknown challenge, or an already-bound session: GET current state. After discarding a JWT, GET first; if para_authenticate remains, fresh login/JWT uses a new challenge key on the same active session. Never change a JWT under the old key. Sandbox wallet access is switched on per partner. Use https://api.sandbox.rheon.io and your assigned HTTPS client origin. Server to server only: no browser Origin or Sec-Fetch headers and no browser-held partner keys. Node default fetch synthesizes Sec-Fetch-Mode: cors and receives 403 permission_denied/secret_key_in_browser; use a verified server-only transport such as Node https.request. Explicit sandbox access and exact assigned HTTPS clientOrigin required, without path or trailing slash; example partner.example is not automatically allowlisted. Development SDK public keys have lowercase beta_ prefix, distinct from JWT audience UUID. No signing authority, recovery secret or raw JWT/signature is retained. Reopen requires fresh proof against the existing binding. Each POST needs a distinct stable Idempotency-Key; retry the same body/key on unknown outcome. Successful start replay returns 201, challenge/bind replay 200; GET and replay project the current action. Session expires after 30 minutes; challenge after at most 5 minutes. Expired challenge projects para_authenticate, expired unfinished session projects expired/null; completed session remains ready. Disabled unfinished flows return 403; bound reads remain available. Invalid proof/config/origin share 403 permission_denied/wallet_proof_unavailable: check assigned context, freshness and signer, then contact Rheon with request ID, never secrets. A refused proof does not consume a challenge; no session attempt counter, but all calls spend the per-key rate budget (429 with Retry-After). 415 unsupported_media_type: send JSON. 409 invalid_state reasons: wallet_identity_conflict, wallet_session_expired, wallet_challenge_expired, wallet_proof_conflict. Changed body/owner under a used key: 409 idempotency_conflict. Sign the exact returned EIP-191 message unchanged; addresses are normalized to lowercase.

#### Parameters

- `id` (path, string, required): Standalone wallet session id (wls_...).
- `Customer-External-Id` (header, string, required, min length 1, max length 200): Derive from your authenticated user on your server, never accept a browser-supplied owner. Same stable externalId used for customers and quotes. A foreign session or wallet answers 404.
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: PartnerWalletChallengeRequest (see Schemas)

Example "Example: synthetic assertion, not a working JWT": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "jwt": "synthetic-not-a-working-jwt",
  "providerWalletId": "synthetic-para-wallet",
  "walletAddress": "0x1111111111111111111111111111111111111111"
}
```

#### Responses

**HTTP 200**: The exact message to sign with the asserted wallet

Content type `application/json`.

Type: PartnerWalletSessionResponse (see Schemas)

Example "Example: explicit ownership-only sign action": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "action_required",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": null,
  "nextAction": {
    "type": "para_sign_message",
    "challengeId": "11111111-1111-4111-8111-111111111111",
    "message": "Rheon Standalone wallet ownership proof v1\nThis does not authorize a transfer or a payment.\nSession: wls_synthetic\nPartner: ptn_synthetic\nEnvironment: sandbox\nOrigin: https://partner.example\nUser reference: 0000000000000000000000000000000000000000000000000000000000000000\nPara application: 3bf7bea7-fb58-4f22-b215-aa324ff3ef32\nConfig version: synthetic-beta-v1\nPara subject: synthetic-para-user\nWallet: synthetic-para-wallet\nAddress: 0x1111111111111111111111111111111111111111\nChain: base-sepolia\nNonce: 11111111-1111-4111-8111-111111111111\nExpires: 2026-11-18T14:05:00.000Z",
    "expiresAt": "2026-11-18T14:05:00.000Z",
    "walletAddress": "0x1111111111111111111111111111111111111111",
    "chain": "base-sepolia"
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (wallet session)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/wallets/sessions/{id}/bind

**Verify the explicit signature and bind the wallet**

Operation id: `bindWalletSession`

Media-type detail: text/plain is parsed then refused with 400 invalid_request; unsupported application/octet-stream returns 415. Bad HTTP/trailing-slash origins return 403 wallet_proof_unavailable. wallet_proof_conflict means a missing, replaced, consumed or unknown challenge, or an already-bound session: GET current state. After discarding a JWT, GET first; if para_authenticate remains, fresh login/JWT uses a new challenge key on the same active session. Never change a JWT under the old key. Sandbox wallet access is switched on per partner. Use https://api.sandbox.rheon.io and your assigned HTTPS client origin. Server to server only: no browser Origin or Sec-Fetch headers and no browser-held partner keys. Node default fetch synthesizes Sec-Fetch-Mode: cors and receives 403 permission_denied/secret_key_in_browser; use a verified server-only transport such as Node https.request. Explicit sandbox access and exact assigned HTTPS clientOrigin required, without path or trailing slash; example partner.example is not automatically allowlisted. Development SDK public keys have lowercase beta_ prefix, distinct from JWT audience UUID. No signing authority, recovery secret or raw JWT/signature is retained. Reopen requires fresh proof against the existing binding. Each POST needs a distinct stable Idempotency-Key; retry the same body/key on unknown outcome. Successful start replay returns 201, challenge/bind replay 200; GET and replay project the current action. Session expires after 30 minutes; challenge after at most 5 minutes. Expired challenge projects para_authenticate, expired unfinished session projects expired/null; completed session remains ready. Disabled unfinished flows return 403; bound reads remain available. Invalid proof/config/origin share 403 permission_denied/wallet_proof_unavailable: check assigned context, freshness and signer, then contact Rheon with request ID, never secrets. A refused proof does not consume a challenge; no session attempt counter, but all calls spend the per-key rate budget (429 with Retry-After). 415 unsupported_media_type: send JSON. 409 invalid_state reasons: wallet_identity_conflict, wallet_session_expired, wallet_challenge_expired, wallet_proof_conflict. Changed body/owner under a used key: 409 idempotency_conflict. Sign the exact returned EIP-191 message unchanged; addresses are normalized to lowercase.

#### Parameters

- `id` (path, string, required): Standalone wallet session id (wls_...).
- `Customer-External-Id` (header, string, required, min length 1, max length 200): Derive from your authenticated user on your server, never accept a browser-supplied owner. Same stable externalId used for customers and quotes. A foreign session or wallet answers 404.
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: PartnerWalletBindRequest (see Schemas)

Example "Example: synthetic signature, never a transfer": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "challengeId": "11111111-1111-4111-8111-111111111111",
  "signature": "0x1111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111"
}
```

#### Responses

**HTTP 200**: Durable tenant/user binding

Content type `application/json`.

Type: PartnerWalletSessionResponse (see Schemas)

Example "Example: Rheon walletId, not the providerWalletId": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sessionId": "wls_synthetic",
  "status": "ready",
  "expiresAt": "2026-11-18T14:30:00.000Z",
  "wallet": {
    "walletId": "wal_synthetic",
    "provider": "para",
    "walletAddress": "0x1111111111111111111111111111111111111111",
    "chain": "base-sepolia"
  },
  "nextAction": null
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (wallet session)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/wallets/{id}

**Read your user's bound receiving wallet**

Operation id: `getWallet`

Media-type detail: text/plain is parsed then refused with 400 invalid_request; unsupported application/octet-stream returns 415. Bad HTTP/trailing-slash origins return 403 wallet_proof_unavailable. wallet_proof_conflict means a missing, replaced, consumed or unknown challenge, or an already-bound session: GET current state. After discarding a JWT, GET first; if para_authenticate remains, fresh login/JWT uses a new challenge key on the same active session. Never change a JWT under the old key. Sandbox wallet access is switched on per partner. Use https://api.sandbox.rheon.io and your assigned HTTPS client origin. Server to server only: no browser Origin or Sec-Fetch headers and no browser-held partner keys. Node default fetch synthesizes Sec-Fetch-Mode: cors and receives 403 permission_denied/secret_key_in_browser; use a verified server-only transport such as Node https.request. Explicit sandbox access and exact assigned HTTPS clientOrigin required, without path or trailing slash; example partner.example is not automatically allowlisted. Development SDK public keys have lowercase beta_ prefix, distinct from JWT audience UUID. No signing authority, recovery secret or raw JWT/signature is retained. Reopen requires fresh proof against the existing binding. Each POST needs a distinct stable Idempotency-Key; retry the same body/key on unknown outcome. Successful start replay returns 201, challenge/bind replay 200; GET and replay project the current action. Session expires after 30 minutes; challenge after at most 5 minutes. Expired challenge projects para_authenticate, expired unfinished session projects expired/null; completed session remains ready. Disabled unfinished flows return 403; bound reads remain available. Invalid proof/config/origin share 403 permission_denied/wallet_proof_unavailable: check assigned context, freshness and signer, then contact Rheon with request ID, never secrets. A refused proof does not consume a challenge; no session attempt counter, but all calls spend the per-key rate budget (429 with Retry-After). 415 unsupported_media_type: send JSON. 409 invalid_state reasons: wallet_identity_conflict, wallet_session_expired, wallet_challenge_expired, wallet_proof_conflict. Changed body/owner under a used key: 409 idempotency_conflict. Sign the exact returned EIP-191 message unchanged; addresses are normalized to lowercase.

#### Parameters

- `id` (path, string, required): Rheon's durable bound wallet id (wal_...), never the provider's providerWalletId
- `Customer-External-Id` (header, string, required, min length 1, max length 200): Derive from your authenticated user on your server, never accept a browser-supplied owner. Same stable externalId used for customers and quotes. A foreign session or wallet answers 404.

#### Responses

**HTTP 200**: Historical binding, including when new proofs are disabled

Content type `application/json`.

Type: PartnerWalletResponse (see Schemas)

Example "Example: synthetic binding": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "walletId": "wal_synthetic",
  "provider": "para",
  "walletAddress": "0x1111111111111111111111111111111111111111",
  "chain": "base-sepolia",
  "status": "bound"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (wallet)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Customers**: Onboard your users: create a customer with a share token and follow the identity check.

### POST /v1/customers

**Create a customer, with or without their identity**

Operation id: `createCustomer`

For a native Apple Pay route advertising `kyc.onboarding: contact_only`, use CreateCustomerContactRequest: `externalId`, `target`, `routeId`, `contact` with email/firstName/lastName, real `userIp` and `termsAccepted: true`. Where Rheon has switched email-only contact on, the names are optional, both or neither (CreateCustomerContactWithoutNamesRequest; GET /v1/routes/{id}/readiness lists only `contact.email` in `missing` then). No share token or country is sent at creation. This opt-in pilot is off by default; absence of the config marker means use the existing bodies below. Creation records pending identity, not verification, and contacts no provider. Quote with the same email, real IP, country and wallet: Rheon registers/signs in with the provider and reads the user's rate/kyc_limits. Eligible non-US users get a price after questionnaires. If full KYC is needed, follow `provide_share_token`, submit the first token to POST /v1/customers/{id}/identity, then quote again. No local EUR700 guarantee; the provider's cumulative limits and extra checks apply. KYC-first, partner_kyc, route caps and country blocks remain enforced. All creation bodies need the onboarding grant. The existing bodies below are unchanged. Send `externalId` alone, or `externalId` with both `contact` and `identity`. Outside the contact-only pilot above, the route's `kyc.mode` in GET /v1/config selects the body: `partner_kyc` takes `contact` and `identity` with a share token for `kyc.shareToken`; `provider_kyc` takes `externalId` alone (the provider verifies the user itself, and a share token for that target answers `403 permission_denied`). A target that opens an account for the user and asks for their consent also needs `identity.termsAccepted: true`. With `externalId` alone the customer is created without identity: the answer is `201` with `identity: []`, no identity has been started and no provider is contacted. Start it later with POST /v1/customers/{id}/identity, which takes the `contact` with the first share token. With `contact` and `identity`, the customer is created at the identity target you name (`identity.target`, one of `identityTargets` in GET /v1/config; nothing defaults to a provider) and the user's identity starts being shared with that provider using a share token. `contact.employmentStatus` is the person's own situation (`employed`, `self_employed`, `unemployed`, `retired` or `student`), asked by you: required where the target's `requiredContactFields` in GET /v1/config lists it (without it the request answers `400 invalid_request` with `details.missingFields` and creates nothing), optional for other targets, and checked against these values whenever you send it. `contact.country` is the country of residence; `phone` (E.164, e.g. +447700900123) and `nationality` are optional and, when given, spare the user some questions. The answer is then `201` with the identity `pending`: the share runs in the background and is not a verification yet. Outside the complete contact-only pilot body above, a body with only one of `contact` and `identity`, or with another field next to a lone `externalId`, answers `400 invalid_request` and creates nothing. Virtual accounts and routes without the native quote-time KYC check need a `verified` identity at the provider; until then they answer `422 identity_required`. On a KYC-first native Apple Pay route, quote again to get the provider's live eligibility decision, even while stored identity is pending. Copy `customerId` from the Server response and follow the identity with GET /v1/customers/{id}. The same `externalId` again answers `409 customer_exists` with the existing id and changes nothing on that customer.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateCustomerDocumentedBody (see Schemas)

Example "Example request (replace the placeholders)": Replace `externalId` with your own user id, the contact with your user's details and `shareToken` with a real share token for that user and target. With the placeholder token the customer is still created, but the share is refused and the identity ends in `needs_more_data`.

```json
{
  "externalId": "partner-user-42",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com",
    "phone": "+447700900123",
    "country": "GB",
    "nationality": "GB",
    "employmentStatus": "employed"
  },
  "identity": {
    "provider": "sumsub",
    "shareToken": "_act-sbx-...",
    "target": "due"
  }
}
```

Example "Example request: a customer without identity": Replace `externalId` with your own user id. The customer answers with `identity: []`; send the contact and the first share token later with POST /v1/customers/{id}/identity.

```json
{
  "externalId": "partner-user-42"
}
```

#### Responses

**HTTP 201**: Created. The response is your new customer: copy its `customerId` for the next calls. A customer created with `externalId` alone answers `identity: []`. The example below is illustrative and is not a stored customer.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

Example "Example: created, identity pending": Illustrative data, not a stored customer. A create with `contact` and `identity` always answers `pending` with `wait_for_review`; the result of the identity share appears later on GET /v1/customers/{id}.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "pending",
      "nextAction": {
        "type": "wait_for_review"
      },
      "dataRequests": [],
      "updatedAt": "2026-09-21T15:06:53.467Z"
    }
  ],
  "createdAt": "2026-09-21T15:06:53.467Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 409 customer_exists": The `externalId` already has a customer in this environment; `details.customerId` is that customer.

```json
{
  "error": {
    "code": "customer_exists",
    "message": "A customer with this externalId already exists",
    "requestId": "req_...",
    "details": {
      "customerId": "cus_...",
      "externalId": "your-user-id"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "use_existing"
    }
  }
}
```

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/customers/{id}

**Customer identity state**

Operation id: `getCustomer`

Reads the stored identity state per identity target; it never calls the provider. Use the `customerId` from the Server response of your own POST /v1/customers. `identity` is empty (`[]`) for a customer created without identity: nothing has been shared yet, so it is not pending; start it with POST /v1/customers/{id}/identity. Each entry names its `target` and `providerEnvironment`. `state` is `pending` (wait), `needs_more_data` (see `nextAction`), `verified` (quotes and payments are possible) or `rejected` (terminal). `nextAction` is `wait_for_review`, `provide_share_token` (a fresh token for that target), `provide_data` (answer the listed data requests), `open_provider_page` (the user opens the provider's own page: `provider_terms`, then `provider_kyc`; its link is in `providerPage`), `start_provider_kyc` (the provider did not open the user's account: start its check again with POST /v1/customers/{id}/identity and the start body), `contact_support` or `none`; `dataRequests` lists the provider's open requests for more data that belong to this identity check (its KYC) only: a later request of the provider about the customer's account or a payment is never listed here and never changes `state` or `nextAction`, so a `verified` entry stays `verified` while one is open; read every request of the customer with GET /v1/customers/{id}/data-requests. `providerPage` is in this answer only (never in another one): a one-person link, open it in a new tab or a popup, never in a frame, and read it again here each time you need it. An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers

#### Responses

**HTTP 200**: The customer as Rheon stores it now.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

Example "Example: pending, waiting for the decision": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "pending",
      "nextAction": {
        "type": "wait_for_review"
      },
      "dataRequests": [],
      "updatedAt": "2026-09-21T15:17:12.000Z"
    }
  ],
  "createdAt": "2026-09-21T15:17:10.000Z"
}
```

Example "Example: needs_more_data, send a new share token": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "needs_more_data",
      "nextAction": {
        "type": "provide_share_token",
        "target": "due"
      },
      "dataRequests": [],
      "updatedAt": "2026-09-21T15:17:12.000Z"
    }
  ],
  "createdAt": "2026-09-21T15:17:10.000Z"
}
```

Example "Example: needs_more_data, answer the provider's data request": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "example-user",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "needs_more_data",
      "nextAction": {
        "type": "provide_data",
        "dataRequestIds": [
          "drq_01m34ex7k2c9w5d8f3h6j1n4q0"
        ]
      },
      "dataRequests": [
        {
          "status": "action_required",
          "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0"
        }
      ],
      "updatedAt": "2026-09-24T12:00:00.000Z"
    }
  ],
  "createdAt": "2026-09-24T12:00:05.000Z"
}
```

Example "Example: verified": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "verified",
      "nextAction": {
        "type": "none"
      },
      "dataRequests": [],
      "updatedAt": "2026-09-21T15:17:20.000Z"
    }
  ],
  "createdAt": "2026-09-21T15:17:10.000Z"
}
```

Example "Example: created without identity, nothing shared yet": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [],
  "createdAt": "2026-09-21T15:06:53.467Z"
}
```

Example "Example: a company asked for USD, the provider asks for more information": After POST /v1/customers/{id}/currency-access: `currencyAccess[].state` is `action_required`. The provider asks on two pages here: the company's own documents (`applicant` `company`) and a director's details (`applicant` `person`). Open each `providerPages[].url` in a new tab or a popup for whoever gives that information; the state moves on once every page is finished. `providerPage` repeats the first page for integrations written before `providerPages`. Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m7x9a2b3c4d5e6f7g8h9j0k1",
  "externalId": "acme-treasury",
  "customerType": "business",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "verified",
      "nextAction": {
        "type": "none"
      },
      "dataRequests": [],
      "updatedAt": "2026-11-21T09:12:40.000Z"
    }
  ],
  "currencyAccess": [
    {
      "target": "due",
      "currency": "USD",
      "state": "action_required",
      "providerPage": {
        "url": "https://provider.example/requirements/sub_example_company?token=one-person-token",
        "expiresAt": null
      },
      "providerPages": [
        {
          "url": "https://provider.example/requirements/sub_example_company?token=one-person-token",
          "expiresAt": null,
          "applicant": "company"
        },
        {
          "url": "https://provider.example/requirements/sub_example_director?token=one-person-token",
          "expiresAt": null,
          "applicant": "person"
        }
      ],
      "updatedAt": "2026-11-21T09:14:09.000Z"
    }
  ],
  "createdAt": "2026-11-21T09:05:11.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/identity

**Send a new identity share token, start the provider's own check, or hand over Rheon's**

Operation id: `submitCustomerIdentity`

Three bodies. The Rheon body (`provider: "rheon"`, `target`, and the first time `contact` and the provider's terms consent where it asks; fourth example, sandbox only) is for a target whose route `kyc.mode` in GET /v1/config is `rheon_kyc`, when readiness or a quote answers `share_rheon_kyc`: Rheon verified the person itself (POST /v1/customers/{id}/kyc, `kyc.state` `verified`) and hands that verification to the provider with a one-use share token it makes itself; you send none. It answers `202` like the share-token body and follows the same rules (`contact_required`, `409` while a submission runs, nothing again once the provider verified the user). Refused before anything is sent: Rheon has not verified the person (`422 identity_required`, `kyc_not_verified`), the provider does not take Rheon's verification yet (`403 permission_denied`, `kyc_sharing_not_available`), the provider would verify this user on its own page instead (`400 invalid_request`, `rheon_kyc_not_available`), a target that is not in `rheon_kyc` (`403 permission_denied`); a share token on a `rheon_kyc` target answers `403 permission_denied` too. The start body (`target`, `routeId`, `contact`, optional `returnUrl`; third example) is for a customer whose route `kyc.mode` in GET /v1/config is `provider_kyc` and whose provider verifies the user on its own pages before payment, when readiness or a quote answers `start_provider_kyc`: Rheon opens the user's account at the provider for that route (it must be one of your routes of that provider, available for payments) and answers `202` with the identity `pending`; then GET /v1/customers/{id} names the page the user opens (`open_provider_page`, link in `providerPage`): the provider's terms first, then its identity check. No share token and no `termsAccepted`: the user accepts the provider's terms on its page. A second valid start answers the existing identity and opens nothing. On a target that onboards companies the start body takes `company` (`legalName`, `email`, `country`, `businessCategory`) instead of `contact` (the other one answers `400 invalid_request` with `details.reason: customer_type_mismatch`); a `businessCategory` that is not one of the provider's business category codes listed in the integration docs answers `400 invalid_request` with `details.reason: business_category_invalid`. Both are refused before any identity is stored or anything is sent to the provider. On a target that takes share tokens the start body answers `403 permission_denied`, and a share token on a `provider_kyc` target answers the same. The share-token body: send a share token for one identity target (`target` is required). Whether to include `contact` depends on whether the customer already has an account at that target. Include it when there is no account yet, which is the case when GET /v1/customers/{id} shows no identity entry for the target, for example `identity: []` after POST /v1/customers with `externalId` alone: the account is created from `contact` (the fields in the target's `requiredContactFields` in GET /v1/config are required: `firstName`, `lastName`, `email` and `country` for every target, `employmentStatus` where listed; `phone` and `nationality` are optional) and the token is shared into it (first example). Leave `contact` out when the account exists, for example when the identity is `needs_more_data` with the next action `provide_share_token` (second example); a `contact` there answers `400 contact_not_accepted`. After a failed attempt the account may or may not exist yet: `400 contact_required` means it does not, and `details.missingFields` lists the contact fields to send. The share needs a real share token minted for this user and target; a placeholder token is refused and the identity ends in `needs_more_data`. Answers `202` with the identity `pending` while the share runs. While a submission for that target is still starting or sharing, another one answers `409 idempotency_conflict` and changes nothing: follow the first with GET /v1/customers/{id} instead of sending another token. A token Rheon cannot use answers `400 invalid_request`, and nothing is sent or stored: `details.reason` `share_token_already_used` when Rheon already sent this same token to the provider for this customer and target (a share token works only once: send a new one), or `share_token_not_accepted` when the target's provider takes a share token only when it opens the customer's account and that account is already open, or when the token kept for the user's first native Apple Pay payment was already sent to the provider or the provider already answered it (except an answer that a document behind it is no longer current: the identity's `failureReason` is then `share_token_documents_outdated`, and a fresh token is taken).

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SubmitIdentityBody (see Schemas)

Example "First identity submission (example)": For a customer with no account at this target yet, for example `identity: []` right after POST /v1/customers with `externalId` alone. Replace `shareToken` with a real share token minted for this user and target, and the contact with your user's details; `phone` (E.164) and `nationality` are optional. The account is created from the contact, then the token is shared into it.

```json
{
  "provider": "sumsub",
  "shareToken": "_act-sbx-<fresh share token>",
  "target": "due",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com",
    "country": "GB",
    "employmentStatus": "employed"
  }
}
```

Example "New token for an existing provider account (example)": For a customer whose account at this target exists, for example when the identity is `needs_more_data` with the next action `provide_share_token`. Replace `shareToken` with a fresh share token for the same user and target. Without an account at the target this body answers `400 contact_required`: send the first identity submission instead.

```json
{
  "provider": "sumsub",
  "shareToken": "_act-sbx-<share token>",
  "target": "due"
}
```

Example "Start the provider's own check (example)": For a customer of a `provider_kyc` target whose provider verifies the user on its own pages before payment, when readiness or a quote answers `start_provider_kyc`. `routeId` is one of your routes of that provider, available for payments; one verification serves all your routes of that provider. `returnUrl` (optional, https) is passed to the provider as the return address. Do not wait for a redirect; keep polling GET /v1/customers/{id}, including in the sandbox simulator.

```json
{
  "target": "due",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "contact": {
    "firstName": "Alex",
    "lastName": "Taylor",
    "email": "alex.taylor@example.com",
    "country": "DE",
    "employmentStatus": "employed"
  },
  "returnUrl": "https://app.partner.example/kyc/done"
}
```

Example "Hand Rheon's verification to the provider (example)": For a customer of a `rheon_kyc` target whose `kyc.state` is `verified`, when readiness or a quote answers `share_rheon_kyc`. Include `contact` the first time at this target (the account is opened from it); afterwards `provider` and `target` alone.

```json
{
  "provider": "rheon",
  "target": "due",
  "contact": {
    "firstName": "Ada",
    "lastName": "Example",
    "email": "person@example.com",
    "country": "DE",
    "employmentStatus": "employed"
  }
}
```

#### Responses

**HTTP 202**: Accepted. The share runs in the background; follow it with GET /v1/customers/{id}.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

Example "Example: share accepted, identity pending": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "pending",
      "nextAction": {
        "type": "wait_for_review"
      },
      "dataRequests": [],
      "updatedAt": "2026-09-21T15:19:02.000Z"
    }
  ],
  "createdAt": "2026-09-21T15:17:10.000Z"
}
```

Example "Example: the provider's check started, Rheon is opening the account": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "externalId": "partner-user-42",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "pending",
      "nextAction": {
        "type": "wait_for_review"
      },
      "dataRequests": [],
      "updatedAt": "2026-11-09T15:17:12.000Z"
    }
  ],
  "createdAt": "2026-11-09T15:17:10.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 400 contact_required": The customer has no account at this target yet: send `contact` with the token. `details.missingFields` lists the contact fields a first submission at this target needs, the same as the target's `requiredContactFields` in GET /v1/config. The opposite case, a `contact` for a target where the account exists, answers `contact_not_accepted`. Nothing was stored.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "Contact details are required to start identity verification with this provider. Include contact.firstName, contact.lastName, contact.email, contact.country and contact.employmentStatus.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "contact_required",
      "target": "due",
      "missingFields": [
        "contact.firstName",
        "contact.lastName",
        "contact.email",
        "contact.country",
        "contact.employmentStatus"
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

Example "Example: 400 invalid_request (share_token_already_used)": Rheon already sent this same token to the provider for this customer and target. A share token works only once: mint a new one for the same user and send it with a new `Idempotency-Key`. Nothing was sent or stored.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "Rheon already shared this token with the provider for this customer. A share token works only once: send a new share token",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "share_token_already_used",
      "target": "due"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 400 invalid_request (share_token_not_accepted)": The target's provider takes no more share tokens for this customer: it takes one only when it opens the customer's account, which is already open, or the token kept for the user's first native Apple Pay payment was already sent or answered. Do not send another token for this target; follow the customer with GET /v1/customers/{id}. Nothing was sent or stored.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "This provider takes a share token only when it opens the customer's account, which is already open",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "share_token_not_accepted",
      "target": "acme"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 400 invalid_request (business_category_invalid)": A company start whose `company.businessCategory` is not one of the provider's business category codes listed in the integration docs. Send a listed code; no identity was stored and nothing was sent to the provider.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "company.businessCategory is not one of due's business category codes listed in the integration docs.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6c",
    "details": {
      "reason": "business_category_invalid",
      "field": "company.businessCategory"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/identity/ssn

**Send a US user's SSN light KYC check (native Apple Pay, sandbox)**

Operation id: `submitSsnCheck`

Sandbox only for now: Rheon switches SSN light KYC on per native Apple Pay route (no production route has it). When a quote on such a route answers `422 identity_required` with `nextAction.type` `provide_ssn`, the user is in the US, on a US IP address and under the provider's light KYC limit: send the user's SSN, name, birth date and US address here once, then quote again. Rheon signs the user in at the provider and sends the check once; the SSN, birth date, address and names are never stored, logged or returned. Answers `200` with the customer: the identity entry's `ssnCheck` says where the check stands (`under_review`: quote again later, the quote answers `wait_for_review`; `passed`: the next quote prices; `failed` or `not_finished`: the next quote asks for full KYC with `provide_share_token`). A check is sent once per customer and provider: a second request while one is open answers `409 invalid_state` (`ssn_check_in_progress`), and one for a check already decided answers from its state without sending anything. Refused before anything is sent: a route without SSN light KYC, a user who is not in the US or not on a US IP address (`400 invalid_request`, `ssn_check_not_applicable`), an `email` other than the one the customer's identity is bound to (`400 invalid_request`, `email_mismatch`), an IP that is not a public address (`user_ip_invalid`). If the SSN may have left Rheon but the answer could not be read, the answer is `409 invalid_state` (`provider_ssn_status_unknown`): never send it again, read GET /v1/customers/{id} later. Sandbox: the provider's test SSN `000000000` goes to `under_review` and passes only when the provider approves the test user by hand. No query string is accepted.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SubmitSsnCheckRequest (see Schemas)

#### Responses

**HTTP 200**: Sent. The identity entry's `ssnCheck` says where the check stands; quote again to follow it.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/contact

**Upgrade a customer created with externalId alone to contact-only**

Operation id: `upgradeCustomerToContactOnly`

Only where Rheon has switched it on for you; otherwise it answers `400 invalid_request` with `details.reason` `contact_upgrade_not_available` and changes nothing. For a customer you created with `externalId` alone (`identity: []`) that has no identity, provider account, quote or payment yet, on a native Apple Pay route whose `kyc.onboarding` in GET /v1/config is `contact_only`: the customer gets the same contact-only onboarding as a POST /v1/customers with CreateCustomerContactRequest, under its existing `customerId` and `externalId`. The body is that request without `externalId`: `target`, `routeId`, `contact` with email, firstName and lastName (optional, both or neither, where Rheon has switched email-only contact on: UpgradeCustomerContactWithoutNamesRequest), the user's real `userIp` and `termsAccepted: true`. Answers `200` with the identity `pending` and the next action `none`; no provider is contacted and no share token is needed. Then quote with the same email, real IP, country and wallet, exactly as after a contact-only create. A customer that already has anything besides its externalId (an identity, a quote, a payment) answers `400 invalid_request` with `details.reason` `customer_not_upgradable` and changes nothing; so does a second upgrade of the same customer with a new `Idempotency-Key` (the same key replays the first answer). A route that is not contact-only answers `400 invalid_request` with `contact_only_not_available`. An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: UpgradeCustomerContactDocumentedBody (see Schemas)

Example "Upgrade to contact-only (example)": Replace `routeId` with your contact-only route from GET /v1/config, the contact with your user's details and `userIp` with the user's public IP address.

```json
{
  "target": "acme",
  "routeId": "rte_01m6p5eszs4whyexdaavjz0aaa",
  "contact": {
    "firstName": "Jane",
    "lastName": "Doe",
    "email": "jane.doe@example.com"
  },
  "userIp": "81.2.69.160",
  "termsAccepted": true
}
```

#### Responses

**HTTP 200**: Upgraded: the customer as Rheon stores it now, under its existing id.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

Example "Example: upgraded, identity pending, quote next": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m7x9a2b3c4d5e6f7g8h9j0aa",
  "externalId": "user-1234",
  "identity": [
    {
      "target": "acme",
      "providerEnvironment": "sandbox",
      "state": "pending",
      "nextAction": {
        "type": "none"
      },
      "dataRequests": [],
      "updatedAt": "2026-11-22T10:05:12.000Z"
    }
  ],
  "createdAt": "2026-11-20T18:01:44.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 400 invalid_request (customer_not_upgradable)": The customer already has an identity, a quote or a payment, or was already upgraded. Nothing changed; follow it with GET /v1/customers/{id}.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "Only a customer created with externalId alone, with no identity or payment yet, can be upgraded",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6c",
    "details": {
      "reason": "customer_not_upgradable",
      "customerId": "cus_01m7x9a2b3c4d5e6f7g8h9j0aa"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 400 invalid_request (contact_upgrade_not_available)": The upgrade is not switched on for you. Nothing changed and no provider was called.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "Contact-only upgrade is not available",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6d",
    "details": {
      "reason": "contact_upgrade_not_available"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/currency-access

**Ask for a customer's access to another currency**

Operation id: `requestCurrencyAccess`

Some accounts need the customer's access to their currency first: a virtual account create without it answers `403 permission_denied`, `details.reason` `currency_access_required`. A person may ask `USD`, `BRL` or `AUD`; a company `USD`, `GBP` or `BRL`. Production keys answer `403 permission_denied`, `details.reason` `currency_access_sandbox_only`, for a currency Rheon has not switched on in production yet. For a customer whose identity at `target` is `verified`: Rheon asks the target's provider to allow the customer that currency. Answers `202` with the customer and its `currencyAccess` entry `requesting`; the provider is asked in the background, once: a second request answers the same entry and asks nothing. Follow it with GET /v1/customers/{id}: `action_required` means the provider needs more information about the customer. A person gives it through the API: each thing the provider asks is a data request with `purpose` `currency_access` (GET /v1/customers/{id}/data-requests), never a page. A company gives it on the provider's own pages (`providerPages`, in that answer only: one per thing the provider asks, such as the company's documents and a director's details; finish every one); then `in_review`, and `approved` or `not_approved`; `needs_support` means the provider could not process it. With a webhook endpoint registered, each change is a `customer.currency_access.updated` event. Approval opens no account in that currency yet. Refused before anything is stored or asked: a person asking a company-only currency (`400 invalid_request`, `customer_type_not_business`), a customer not verified at the target yet (`422 identity_required`, `identity_not_verified`), a currency the target does not offer (`403 permission_denied`, `currency_not_offered`). An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CurrencyAccessRequest (see Schemas)

Example "Ask for USD (example)": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "target": "due",
  "currency": "USD"
}
```

#### Responses

**HTTP 202**: Accepted. The provider is asked in the background; follow it with GET /v1/customers/{id}.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

Example "Example: asked, the provider is being contacted": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m7x9a2b3c4d5e6f7g8h9j0k1",
  "externalId": "acme-treasury",
  "customerType": "business",
  "identity": [
    {
      "target": "due",
      "providerEnvironment": "sandbox",
      "state": "verified",
      "nextAction": {
        "type": "none"
      },
      "dataRequests": [],
      "updatedAt": "2026-11-21T09:12:40.000Z"
    }
  ],
  "currencyAccess": [
    {
      "target": "due",
      "currency": "USD",
      "state": "requesting",
      "updatedAt": "2026-11-21T09:14:02.000Z"
    }
  ],
  "createdAt": "2026-11-21T09:05:11.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 422 identity_required (identity_not_verified)": The company is not verified at this target yet: finish its verification first. Nothing was stored and no provider was called.

```json
{
  "error": {
    "code": "identity_required",
    "message": "The company must be verified at this target before it asks for another currency",
    "requestId": "req_01m7x9b4c5d6e7f8g9h0j1k2m3",
    "details": {
      "reason": "identity_not_verified",
      "target": "due"
    },
    "retry": {
      "safe": true,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/kyb

**Start Rheon's own verification of a company (KYB, sandbox)**

Operation id: `startCompanyKyb`

Sandbox keys only (production answers `403 permission_denied`, `details.reason` `kyb_sandbox_only`). Rheon verifies the company itself, independent of any payment provider. Answers `202` with the customer (`customerType` `business`) and its `kyb` entry `starting`; the verification is opened in the background, once: a second request answers the same entry and sends nothing. Follow it with GET /v1/customers/{id}: `action_required` comes with `kyb.page` (in that answer only), the hosted page where the company gives its details, documents, directors and owners; then `in_review`, and `verified` or `rejected`; `needs_support` means it could not be processed. With a webhook endpoint registered, each change is a `customer.kyb.updated` event. Refused before anything is stored: a customer with a person's identity (`400 invalid_request`, `customer_type_not_business`), no onboarding access (`403 permission_denied`). An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CompanyKybRequest (see Schemas)

Example "Start a company's KYB (example)": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "company": {
    "legalName": "Acme Treasury Sp. z o.o.",
    "country": "PL",
    "registrationNumber": "0000123456"
  }
}
```

#### Responses

**HTTP 202**: Accepted. The verification opens in the background; follow it with GET /v1/customers/{id}.

Content type `application/json`.

Type: CustomerResponse (see Schemas)

Example "Example: started, being opened": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m7x9a2b3c4d5e6f7g8h9j0k1",
  "externalId": "acme-treasury",
  "customerType": "business",
  "identity": [],
  "kyb": {
    "state": "starting",
    "updatedAt": "2026-12-07T19:02:11.000Z"
  },
  "createdAt": "2026-12-07T19:01:40.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/terms

**The provider's terms links to show a user before they accept**

Operation id: `getProviderTerms`

Needs the pricing grant. Where a route's provider asks for the user's acceptance of its terms (`termsAccepted: true` on POST /v1/customers, POST /v1/customers/{id}/contact, POST /v1/customers/{id}/identity and POST /v1/customers/{id}/identity/ssn), read the links for this user here and show them before the user accepts: the provider's terms depend on where the user is. Send the user's public IP as `userIp`, or their two-letter `country` when you have no IP; with both, the provider decides by the IP. The answer lists every link to show, in order, and `termsVersion`, which names this set of links: send it as `termsVersion` next to `termsAccepted: true` and Rheon keeps it with the user's acceptance and its time. `termsVersion` stays optional. Rheon never signs a user in at the provider, and so returns no provider KYC answer on a quote, before their acceptance is on file. Nothing about the user is stored. A route whose provider asks for no terms acceptance from Rheon answers `400 invalid_request` with `details.reason` `terms_not_served`; links the provider cannot give now answer `502 upstream_error` with `details.reason` `provider_terms_unavailable` (retry safe).

#### Parameters

- `target` (query, string, required): The identity target whose terms the user accepts, from GET /v1/config.
- `routeId` (query, string, required, min length 1): One of your routes of that target from GET /v1/config.
- `userIp` (query, string, optional, min length 1): The user's public IP address. Send it, `country`, or both.
- `country` (query, string, optional, pattern `^[A-Za-z]{2}$`): The user's country, ISO 3166-1 alpha-2, when you have no IP.

#### Responses

**HTTP 200**: The links to show the user, and their version.

Content type `application/json`.

Type: ProviderTermsResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/simulate-verification

**Sandbox only: approve your customer's verification**

Operation id: `simulateCustomerVerification`

Sandbox keys only; on production this call answers `403 permission_denied` with `details.reason: sandbox_only` and nothing is sent. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key. Asks the provider's sandbox to approve the verification of one of your own customers at an identity target (`target`, one of `identityTargets[].target` in GET /v1/config), as the provider's reviewer would, so you can test onboarding without waiting for anyone. Needs what POST /v1/customers/{id}/identity needs for that target (the onboarding grant and a ready identity setup): otherwise the same `403 permission_denied` with `details.stage: onboarding`. A target whose provider has no sandbox approval answers `403 permission_denied` with `reason: not_supported`. The customer must already have an account at the target (sent with POST /v1/customers or POST /v1/customers/{id}/identity): otherwise `409 invalid_state` with `reason: no_provider_account`; an identity already `verified` answers `409` with `reason: already_verified`. The answer `202` only says the provider's sandbox accepted the approval. This call never verifies anything itself: the identity turns `verified` in GET /v1/customers/{id} once the provider reports it, exactly like a real review. Only approval can be simulated; a rejection cannot. The same Idempotency-Key always answers from the first attempt and never asks again; a new key asks again. One simulation per customer at a time: while one is still with the provider the answer is `409 invalid_state` with `reason: simulation_in_progress` and `retry.safe: true`. Each key may send 10 at once, refilled at 10 per minute (`429 rate_limited` with `retry.afterMs` beyond that); refused requests do not count. When the provider's sandbox refuses the approval the answer is `502 upstream_error` with `reason: provider_rejected` (the verification did not change); when it gives no clear answer, `502` with `reason: outcome_unknown` (read the customer before sending another one with a new key).

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SimulateVerificationRequest (see Schemas)

Example "Example request": Approve the customer's verification at the `due` identity target.

```json
{
  "target": "due"
}
```

#### Responses

**HTTP 202**: The provider's sandbox accepted the approval. Follow the customer with GET /v1/customers/{id}.

Content type `application/json`.

Type: SimulateVerificationResponse (see Schemas)

Example "Example: sent": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "simulationId": "sba_01m4c3n8y0d4f6g9h2j5k7m1p3",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "target": "due",
  "outcome": "approved",
  "status": "sent",
  "customerUrl": "/v1/customers/cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "createdAt": "2026-10-12T12:30:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (no identity setup for this target)": The same refusal as POST /v1/customers/{id}/identity. Nothing was sent.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 403 permission_denied (no sandbox approval at this target)": Nothing was sent.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Verification cannot be simulated at this identity target. Nothing was sent.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "not_supported"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Data requests**: When the provider needs more data about a customer: read what it needs, send answers and documents, then submit.

### GET /v1/customers/{id}/data-requests

**The provider's requests for more data**

Operation id: `listCustomerDataRequests`

Every data request of this customer, newest first, closed ones included, one page at a time. The customer's identity entry lists the open ones in `dataRequests` and asks for them with the next action `provide_data`. Follow `nextCursor` until it is null. Reads what Rheon stores; it never calls the provider. An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `limit` (query, integer, optional, min 1, max 100, default `50`): Data requests per page, 1 to 100; 50 when omitted.
- `cursor` (query, string, optional): `nextCursor` of the previous page of this same list. A cursor of another list, customer or key answers 400 invalid_request with `reason` invalid_cursor.

#### Responses

**HTTP 200**: One page of data requests, newest first.

Content type `application/json`.

Type: DataRequestPage (see Schemas)

Example "Example: one request waiting for data": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "items": [
    {
      "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0",
      "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
      "target": "due",
      "purpose": "identity_verification",
      "status": "action_required",
      "revision": 1,
      "nextAction": {
        "type": "provide_data",
        "party": "partner"
      },
      "createdAt": "2026-09-24T12:00:00.000Z",
      "updatedAt": "2026-09-24T12:00:00.000Z"
    }
  ],
  "nextCursor": null,
  "hasMore": false
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/data-requests/{id}

**What the provider needs, and your progress**

Operation id: `getDataRequest`

The request in Rheon's words. `requirements` is a tree: `group` (every item), `one_of` (one option), `field` (a value of `type` `text`, `date` YYYY-MM-DD, `phone` E.164 or `country` ISO 3166-1 alpha-2), `document` (one of the listed document types, every side of it), `questionnaire` (every question it asks; `requiredWhen` names the answer that makes a question asked: answer it only then and leave it out otherwise; send every asked question of a questionnaire in one call; a `boolean` question takes one answer, `true` or `false` (as strings); a `files` question takes the `fileIndex` of each file uploaded for it, `min` to `max` of them) and `unsupported` (something the API cannot take: the request is `blocked`, with `blockers`). Progress (`provided`, `received`, `answered`) counts what the provider already holds and what Rheon holds for delivery, never values. `status` and `nextAction`: `action_required` and `provide_data` (send the data, then submit), `submitting` and `wait` (Rheon is delivering), `in_review` and `wait_for_review` (the provider reviews; the decision appears on the customer's identity), `blocked` and `contact_support`, `closed` and `none`. `lastDelivery` says how the last submit ended. Reads what Rheon stores; it never calls the provider. An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Data request id (drq_...) from the customer's identity entry (`dataRequests`) or GET /v1/customers/{id}/data-requests

#### Responses

**HTTP 200**: The data request as Rheon stores it now.

Content type `application/json`.

Type: DataRequestResponse (see Schemas)

Example "Example: the provider needs more data": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "target": "due",
  "purpose": "identity_verification",
  "status": "action_required",
  "revision": 1,
  "nextAction": {
    "type": "provide_data",
    "party": "partner"
  },
  "createdAt": "2026-09-24T12:00:00.000Z",
  "updatedAt": "2026-09-24T12:00:00.000Z",
  "subject": {
    "type": "customer",
    "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e"
  },
  "schemaVersion": 1,
  "requirements": [
    {
      "id": "rq_1",
      "kind": "group",
      "items": [
        {
          "id": "rq_2",
          "key": "firstName",
          "kind": "field",
          "type": "text",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_3",
          "key": "lastName",
          "kind": "field",
          "type": "text",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_4",
          "key": "dob",
          "kind": "field",
          "type": "date",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_5",
          "key": "phone",
          "kind": "field",
          "type": "phone",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_6",
          "key": "residenceCountry",
          "kind": "field",
          "type": "country",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_7",
          "key": "nationality",
          "kind": "field",
          "type": "country",
          "required": true,
          "provided": true
        }
      ]
    },
    {
      "id": "rq_8",
      "kind": "group",
      "items": [
        {
          "id": "rq_9",
          "kind": "document",
          "options": [
            {
              "sides": [
                "front",
                "back"
              ],
              "documentType": "id_card"
            },
            {
              "sides": [
                "front",
                "back"
              ],
              "documentType": "residence_permit"
            },
            {
              "sides": [
                "single"
              ],
              "documentType": "passport"
            }
          ],
          "category": "identity_document",
          "received": [
            {
              "documentType": "passport",
              "side": "single"
            }
          ]
        },
        {
          "id": "rq_10",
          "kind": "document",
          "options": [
            {
              "sides": [
                "single"
              ],
              "documentType": "selfie"
            }
          ],
          "category": "selfie",
          "received": []
        }
      ]
    },
    {
      "id": "rq_11",
      "kind": "document",
      "options": [
        {
          "sides": [
            "single"
          ],
          "documentType": "utility_bill"
        }
      ],
      "category": "proof_of_address",
      "received": []
    },
    {
      "id": "rq_12",
      "kind": "one_of",
      "options": [
        {
          "id": "rq_13",
          "kind": "questionnaire",
          "questions": [
            {
              "max": null,
              "min": 1,
              "type": "multiple_choice",
              "title": "How do you plan to use your account?",
              "choices": [
                {
                  "id": "trade",
                  "label": "Buy / sell crypto-assets"
                },
                {
                  "id": "payroll",
                  "label": "Receive salary / payroll"
                },
                {
                  "id": "invest",
                  "label": "Capital / investments"
                },
                {
                  "id": "remit",
                  "label": "Send money to family / friends"
                },
                {
                  "id": "spend",
                  "label": "Everyday spending / purchases"
                },
                {
                  "id": "business",
                  "label": "Business operations / payments"
                }
              ],
              "questionId": "purpose",
              "requiredWhen": null
            },
            {
              "type": "single_choice",
              "title": "How much do you plan to transact per month?",
              "choices": [
                {
                  "id": "min",
                  "label": "Less than $1,000"
                },
                {
                  "id": "10k",
                  "label": "$1,000 ~ 10,000"
                },
                {
                  "id": "50k",
                  "label": "$10,000 ~ 50,000"
                },
                {
                  "id": "max",
                  "label": "$50,000 or more"
                }
              ],
              "questionId": "volumes",
              "requiredWhen": null
            },
            {
              "type": "single_choice",
              "title": "What is your occupation?",
              "choices": [
                {
                  "id": "accountant_tax_advisor_auditor",
                  "label": "Accountant / Tax advisor / Auditor"
                },
                {
                  "id": "administrative_office_worker",
                  "label": "Administrative / Office worker"
                },
                {
                  "id": "agriculture_farming",
                  "label": "Agriculture / Farming"
                },
                {
                  "id": "arms_defense_trade",
                  "label": "Arms / Defense trade professional"
                },
                {
                  "id": "art_antiques_dealer",
                  "label": "Art / Antiques dealer"
                },
                {
                  "id": "casino_gambling",
                  "label": "Casino / Gambling industry worker"
                },
                {
                  "id": "charity_ngo_nonprofit",
                  "label": "Charity / NGO / Non-profit worker"
                },
                {
                  "id": "civil_servant_public_sector",
                  "label": "Civil servant / Public sector employee"
                },
                {
                  "id": "construction_contractor",
                  "label": "Construction / Contractor"
                },
                {
                  "id": "crypto_digital_asset_professional",
                  "label": "Crypto / Digital asset professional"
                },
                {
                  "id": "engineer",
                  "label": "Engineer (civil, mechanical, electrical, etc.)"
                },
                {
                  "id": "entertainment_sports_media",
                  "label": "Entertainment / Sports / Media professional"
                },
                {
                  "id": "financial_services_professional",
                  "label": "Financial services professional"
                },
                {
                  "id": "freelancer_independent_consultant",
                  "label": "Freelancer / Independent consultant"
                },
                {
                  "id": "healthcare_medical",
                  "label": "Healthcare / Medical professional"
                },
                {
                  "id": "homemaker",
                  "label": "Homemaker"
                },
                {
                  "id": "import_export_trader",
                  "label": "Import / Export trader"
                },
                {
                  "id": "influencer_content_creator",
                  "label": "Influencer / Content creator"
                },
                {
                  "id": "investment_professional_fund_manager",
                  "label": "Investment professional / Fund manager"
                },
                {
                  "id": "it_software_technology",
                  "label": "IT / Software / Technology professional"
                },
                {
                  "id": "jewelry_precious_metals_stones",
                  "label": "Jewelry / Precious metals / Stones dealer"
                },
                {
                  "id": "lawyer_notary_legal",
                  "label": "Lawyer / Notary / Legal professional"
                },
                {
                  "id": "manufacturing_factory_worker",
                  "label": "Manufacturing / Factory worker"
                },
                {
                  "id": "marketing_communications_design",
                  "label": "Marketing / Communications / Design"
                },
                {
                  "id": "mining_extractive_industries",
                  "label": "Mining / Extractive industries worker"
                },
                {
                  "id": "money_service_currency_exchange",
                  "label": "Money service / Currency exchange operator"
                },
                {
                  "id": "politician_senior_government",
                  "label": "Politician / Senior government official"
                },
                {
                  "id": "professional_poker_player_gambler",
                  "label": "Professional poker player / Gambler"
                },
                {
                  "id": "real_estate_property_dealer",
                  "label": "Real estate agent / Property dealer"
                },
                {
                  "id": "restaurant_hospitality_hotel",
                  "label": "Restaurant / Hospitality / Hotel owner"
                },
                {
                  "id": "retail_wholesale_trade",
                  "label": "Retail / Wholesale trade"
                },
                {
                  "id": "retired",
                  "label": "Retired"
                },
                {
                  "id": "scientist_researcher",
                  "label": "Scientist / Researcher"
                },
                {
                  "id": "student",
                  "label": "Student"
                },
                {
                  "id": "teacher_academic_educator",
                  "label": "Teacher / Academic / Educator"
                },
                {
                  "id": "trader_investor_self_directed",
                  "label": "Trader / Investor (self-directed)"
                },
                {
                  "id": "transportation_logistics",
                  "label": "Transportation / Logistics worker"
                },
                {
                  "id": "trust_company_service_provider",
                  "label": "Trust or company service provider"
                },
                {
                  "id": "unemployed_not_working",
                  "label": "Unemployed / Not working"
                }
              ],
              "questionId": "occupation",
              "requiredWhen": null
            },
            {
              "type": "single_choice",
              "title": "What is your primary source of wealth?",
              "choices": [
                {
                  "id": "employment",
                  "label": "Employment"
                },
                {
                  "id": "investments",
                  "label": "Investments"
                },
                {
                  "id": "savings",
                  "label": "Savings"
                },
                {
                  "id": "inheritance",
                  "label": "Inheritance"
                },
                {
                  "id": "loans",
                  "label": "Loans / Credit"
                },
                {
                  "id": "family",
                  "label": "Family Support"
                },
                {
                  "id": "other",
                  "label": "Other"
                }
              ],
              "questionId": "sow",
              "requiredWhen": null
            },
            {
              "type": "text",
              "title": "If 'Other', please specify.",
              "questionId": "sow_other",
              "requiredWhen": {
                "value": "other",
                "questionId": "sow"
              }
            }
          ],
          "templateId": "kycQuestionnaireV1",
          "answered": true
        },
        {
          "id": "rq_14",
          "kind": "group",
          "items": []
        }
      ]
    }
  ],
  "blockers": [],
  "lastDelivery": null,
  "sync": {
    "state": "fresh",
    "lastSyncedAt": "2026-09-24T12:00:00.000Z"
  }
}
```

Example "Example: delivered, the provider reviews": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "target": "due",
  "purpose": "identity_verification",
  "status": "in_review",
  "revision": 1,
  "nextAction": {
    "type": "wait_for_review",
    "party": "provider"
  },
  "createdAt": "2026-09-24T12:00:00.000Z",
  "updatedAt": "2026-09-24T12:00:05.000Z",
  "subject": {
    "type": "customer",
    "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e"
  },
  "schemaVersion": 1,
  "requirements": [
    {
      "id": "rq_1",
      "kind": "group",
      "items": [
        {
          "id": "rq_2",
          "key": "firstName",
          "kind": "field",
          "type": "text",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_3",
          "key": "lastName",
          "kind": "field",
          "type": "text",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_4",
          "key": "dob",
          "kind": "field",
          "type": "date",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_5",
          "key": "phone",
          "kind": "field",
          "type": "phone",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_6",
          "key": "residenceCountry",
          "kind": "field",
          "type": "country",
          "required": true,
          "provided": true
        },
        {
          "id": "rq_7",
          "key": "nationality",
          "kind": "field",
          "type": "country",
          "required": true,
          "provided": true
        }
      ]
    },
    {
      "id": "rq_8",
      "kind": "group",
      "items": [
        {
          "id": "rq_9",
          "kind": "document",
          "options": [
            {
              "sides": [
                "front",
                "back"
              ],
              "documentType": "id_card"
            },
            {
              "sides": [
                "front",
                "back"
              ],
              "documentType": "residence_permit"
            },
            {
              "sides": [
                "single"
              ],
              "documentType": "passport"
            }
          ],
          "category": "identity_document",
          "received": [
            {
              "side": "single",
              "documentType": "passport"
            }
          ]
        },
        {
          "id": "rq_10",
          "kind": "document",
          "options": [
            {
              "sides": [
                "single"
              ],
              "documentType": "selfie"
            }
          ],
          "category": "selfie",
          "received": [
            {
              "side": "single",
              "documentType": "selfie"
            }
          ]
        }
      ]
    },
    {
      "id": "rq_11",
      "kind": "document",
      "options": [
        {
          "sides": [
            "single"
          ],
          "documentType": "utility_bill"
        }
      ],
      "category": "proof_of_address",
      "received": [
        {
          "side": "single",
          "documentType": "utility_bill"
        }
      ]
    },
    {
      "id": "rq_12",
      "kind": "one_of",
      "options": [
        {
          "id": "rq_13",
          "kind": "questionnaire",
          "questions": [
            {
              "max": null,
              "min": 1,
              "type": "multiple_choice",
              "title": "How do you plan to use your account?",
              "choices": [
                {
                  "id": "trade",
                  "label": "Buy / sell crypto-assets"
                },
                {
                  "id": "payroll",
                  "label": "Receive salary / payroll"
                },
                {
                  "id": "invest",
                  "label": "Capital / investments"
                },
                {
                  "id": "remit",
                  "label": "Send money to family / friends"
                },
                {
                  "id": "spend",
                  "label": "Everyday spending / purchases"
                },
                {
                  "id": "business",
                  "label": "Business operations / payments"
                }
              ],
              "questionId": "purpose",
              "requiredWhen": null
            },
            {
              "type": "single_choice",
              "title": "How much do you plan to transact per month?",
              "choices": [
                {
                  "id": "min",
                  "label": "Less than $1,000"
                },
                {
                  "id": "10k",
                  "label": "$1,000 ~ 10,000"
                },
                {
                  "id": "50k",
                  "label": "$10,000 ~ 50,000"
                },
                {
                  "id": "max",
                  "label": "$50,000 or more"
                }
              ],
              "questionId": "volumes",
              "requiredWhen": null
            },
            {
              "type": "single_choice",
              "title": "What is your occupation?",
              "choices": [
                {
                  "id": "accountant_tax_advisor_auditor",
                  "label": "Accountant / Tax advisor / Auditor"
                },
                {
                  "id": "administrative_office_worker",
                  "label": "Administrative / Office worker"
                },
                {
                  "id": "agriculture_farming",
                  "label": "Agriculture / Farming"
                },
                {
                  "id": "arms_defense_trade",
                  "label": "Arms / Defense trade professional"
                },
                {
                  "id": "art_antiques_dealer",
                  "label": "Art / Antiques dealer"
                },
                {
                  "id": "casino_gambling",
                  "label": "Casino / Gambling industry worker"
                },
                {
                  "id": "charity_ngo_nonprofit",
                  "label": "Charity / NGO / Non-profit worker"
                },
                {
                  "id": "civil_servant_public_sector",
                  "label": "Civil servant / Public sector employee"
                },
                {
                  "id": "construction_contractor",
                  "label": "Construction / Contractor"
                },
                {
                  "id": "crypto_digital_asset_professional",
                  "label": "Crypto / Digital asset professional"
                },
                {
                  "id": "engineer",
                  "label": "Engineer (civil, mechanical, electrical, etc.)"
                },
                {
                  "id": "entertainment_sports_media",
                  "label": "Entertainment / Sports / Media professional"
                },
                {
                  "id": "financial_services_professional",
                  "label": "Financial services professional"
                },
                {
                  "id": "freelancer_independent_consultant",
                  "label": "Freelancer / Independent consultant"
                },
                {
                  "id": "healthcare_medical",
                  "label": "Healthcare / Medical professional"
                },
                {
                  "id": "homemaker",
                  "label": "Homemaker"
                },
                {
                  "id": "import_export_trader",
                  "label": "Import / Export trader"
                },
                {
                  "id": "influencer_content_creator",
                  "label": "Influencer / Content creator"
                },
                {
                  "id": "investment_professional_fund_manager",
                  "label": "Investment professional / Fund manager"
                },
                {
                  "id": "it_software_technology",
                  "label": "IT / Software / Technology professional"
                },
                {
                  "id": "jewelry_precious_metals_stones",
                  "label": "Jewelry / Precious metals / Stones dealer"
                },
                {
                  "id": "lawyer_notary_legal",
                  "label": "Lawyer / Notary / Legal professional"
                },
                {
                  "id": "manufacturing_factory_worker",
                  "label": "Manufacturing / Factory worker"
                },
                {
                  "id": "marketing_communications_design",
                  "label": "Marketing / Communications / Design"
                },
                {
                  "id": "mining_extractive_industries",
                  "label": "Mining / Extractive industries worker"
                },
                {
                  "id": "money_service_currency_exchange",
                  "label": "Money service / Currency exchange operator"
                },
                {
                  "id": "politician_senior_government",
                  "label": "Politician / Senior government official"
                },
                {
                  "id": "professional_poker_player_gambler",
                  "label": "Professional poker player / Gambler"
                },
                {
                  "id": "real_estate_property_dealer",
                  "label": "Real estate agent / Property dealer"
                },
                {
                  "id": "restaurant_hospitality_hotel",
                  "label": "Restaurant / Hospitality / Hotel owner"
                },
                {
                  "id": "retail_wholesale_trade",
                  "label": "Retail / Wholesale trade"
                },
                {
                  "id": "retired",
                  "label": "Retired"
                },
                {
                  "id": "scientist_researcher",
                  "label": "Scientist / Researcher"
                },
                {
                  "id": "student",
                  "label": "Student"
                },
                {
                  "id": "teacher_academic_educator",
                  "label": "Teacher / Academic / Educator"
                },
                {
                  "id": "trader_investor_self_directed",
                  "label": "Trader / Investor (self-directed)"
                },
                {
                  "id": "transportation_logistics",
                  "label": "Transportation / Logistics worker"
                },
                {
                  "id": "trust_company_service_provider",
                  "label": "Trust or company service provider"
                },
                {
                  "id": "unemployed_not_working",
                  "label": "Unemployed / Not working"
                }
              ],
              "questionId": "occupation",
              "requiredWhen": null
            },
            {
              "type": "single_choice",
              "title": "What is your primary source of wealth?",
              "choices": [
                {
                  "id": "employment",
                  "label": "Employment"
                },
                {
                  "id": "investments",
                  "label": "Investments"
                },
                {
                  "id": "savings",
                  "label": "Savings"
                },
                {
                  "id": "inheritance",
                  "label": "Inheritance"
                },
                {
                  "id": "loans",
                  "label": "Loans / Credit"
                },
                {
                  "id": "family",
                  "label": "Family Support"
                },
                {
                  "id": "other",
                  "label": "Other"
                }
              ],
              "questionId": "sow",
              "requiredWhen": null
            },
            {
              "type": "text",
              "title": "If 'Other', please specify.",
              "questionId": "sow_other",
              "requiredWhen": {
                "value": "other",
                "questionId": "sow"
              }
            }
          ],
          "templateId": "kycQuestionnaireV1",
          "answered": true
        },
        {
          "id": "rq_14",
          "kind": "group",
          "items": []
        }
      ]
    }
  ],
  "blockers": [],
  "lastDelivery": {
    "at": "2026-09-24T12:00:05.000Z",
    "outcome": "completed",
    "refusedRequirementIds": []
  },
  "sync": {
    "state": "fresh",
    "lastSyncedAt": "2026-09-24T12:00:00.000Z"
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/data-requests/{id}/responses

**Send answers: field values and questionnaires**

Operation id: `sendDataRequestResponses`

Send values for the request's `field` requirements (`fields`, key to value) and whole questionnaires (`questionnaires`, every question the questionnaire asks, choices from its list, `true` or `false` (as strings) for a `boolean` question, and for a `files` question the `fileIndex` places of the files already uploaded for it with POST /v1/data-requests/{id}/documents and `documentType` `file`) for the named `revision`. Values are checked against that revision and kept only encrypted, for at most 24 hours, until the provider confirmed them; sending a key or a questionnaire again replaces the earlier one. The answer is `202` with a receipt of the keys and questionnaires received, never values. A newer revision answers 409 revision_conflict (read the request again), a request not taking data 409 invalid_state.

#### Parameters

- `id` (path, string, required): Data request id (drq_...) from the customer's identity entry (`dataRequests`) or GET /v1/customers/{id}/data-requests
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: DataRequestResponsesRequest (see Schemas)

Example "Example request (replace the values)": Use the keys, question ids and choice ids of your own request from GET /v1/data-requests/{id}, with your user's real values.

```json
{
  "revision": 1,
  "fields": {
    "lastName": "Taylor",
    "dob": "1990-04-12",
    "phone": "+447700900123",
    "residenceCountry": "GB"
  },
  "questionnaires": [
    {
      "templateId": "kycQuestionnaireV1",
      "answers": [
        {
          "questionId": "purpose",
          "values": [
            "trade"
          ]
        },
        {
          "questionId": "volumes",
          "values": [
            "min"
          ]
        },
        {
          "questionId": "occupation",
          "values": [
            "it_software_technology"
          ]
        },
        {
          "questionId": "sow",
          "values": [
            "employment"
          ]
        }
      ]
    }
  ]
}
```

#### Responses

**HTTP 202**: Received. Progress shows on GET /v1/data-requests/{id}.

Content type `application/json`.

Type: DataRequestResponsesReceipt (see Schemas)

Example "Example: fields and a questionnaire received": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0",
  "revision": 1,
  "status": "action_required",
  "received": {
    "fields": [
      "dob",
      "lastName",
      "phone",
      "residenceCountry"
    ],
    "questionnaires": [
      "kycQuestionnaireV1"
    ]
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 400 invalid_request (invalid_data)": `details.issues` names each refused `requirementId`, `key` and `problem`, never the value. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "The data does not fit this request's requirements",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "invalid_data",
      "issues": [
        {
          "requirementId": "rq_5",
          "key": "phone",
          "problem": "invalid_format"
        },
        {
          "requirementId": null,
          "key": "favouriteColour",
          "problem": "unknown_key"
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

Example "Example: 409 revision_conflict": The request has a newer revision (`details.currentRevision`): read it again with GET /v1/data-requests/{id} and send against that revision. Nothing from this call was kept.

```json
{
  "error": {
    "code": "revision_conflict",
    "message": "The data request has a newer revision",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "currentRevision": 2
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/data-requests/{id}/documents

**Send one side of a document**

Operation id: `uploadDataRequestDocument`

The request body is the file's bytes, with `Content-Type` `image/jpeg`, `image/png` or `application/pdf`; the bytes must start like that type. The query names the `revision`, the document requirement (`requirementId`), one of its options (`documentType`) and a `side` of it; the `Document-Issuing-Country` header names the country that issued the document (it describes the person, so it is never in the URL). A request whose URL also names another issuing country answers `400 invalid_request` with `details.reason` `issuing_country_conflict` before anything is stored: send the country in the header only. Up to 10 MiB per file, 12 files and 60 MiB per request. Kept only encrypted, for at most 24 hours, until the provider confirmed it; sending the same side again replaces it. Rheon never asks for or stores your file name. The answer is `202` with a receipt of the side and its size.

#### Parameters

- `id` (path, string, required): Data request id (drq_...) from the customer's identity entry (`dataRequests`) or GET /v1/customers/{id}/data-requests
- `revision` (query, integer, required, min 1): The revision you answer (`revision` of GET /v1/data-requests/{id}).
- `requirementId` (query, string, required): The `document` requirement this side answers (rq_...), or for `documentType` `file` the `questionnaire` requirement whose `files` question the file answers.
- `documentType` (query, string, required): One of the requirement's options: `id_card`, `passport`, `residence_permit`, `selfie`, `utility_bill` or `income_source`; or `file` for a file a `files` question asks for (then `questionId` and `fileIndex` are required and `side` is `single`).
- `side` (query, string, required): A side of that option: `front`, `back` or `single`.
- `questionId` (query, string, optional): `file` only: the `files` question of the questionnaire `requirementId` names.
- `fileIndex` (query, integer, optional, min 1): `file` only: the file's place, 1 to the question's `max` (today 1: the provider keeps one file per question, so merge several documents into one PDF of up to 10 MiB). Answer the question with these places (`values: ["1"]`) after uploading; sending a place again replaces that file and drops the questionnaire's kept answers, so send them again.
- `Document-Issuing-Country` (header, string, required): ISO 3166-1 alpha-2 code of the country that issued the document, e.g. DE. Sent as a header so it stays out of URLs that proxies and logs keep.
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

The file's bytes, with its content type.

Required.

Content type `image/jpeg`.

Type: string (binary)

Content type `image/png`.

Type: string (binary)

Content type `application/pdf`.

Type: string (binary)

#### Responses

**HTTP 202**: Received. Progress shows on GET /v1/data-requests/{id}.

Content type `application/json`.

Type: DataRequestDocumentReceipt (see Schemas)

Example "Example: one side received": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0",
  "revision": 1,
  "status": "action_required",
  "received": {
    "requirementId": "rq_9",
    "documentType": "passport",
    "side": "single",
    "byteSize": 16
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 413 payload_too_large": A file over 10 MiB, or a request already holding 12 files or 60 MiB (`details.reason` `request_file_limit` or `request_size_limit`). Nothing from this call was kept.

```json
{
  "error": {
    "code": "payload_too_large",
    "message": "This request holds the most bytes it takes",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "request_size_limit"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 415 unsupported_media_type": Only `image/jpeg`, `image/png` and `application/pdf`, and the bytes must start like the type named (`details.reason` `content_mismatch`). Nothing from this call was kept.

```json
{
  "error": {
    "code": "unsupported_media_type",
    "message": "The file is not the content type it names",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "content_mismatch"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 400 invalid_request (invalid_data)": `details.issues` names each refused `requirementId`, `key` and `problem`, never the value. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "The data does not fit this request's requirements",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "invalid_data",
      "issues": [
        {
          "requirementId": "rq_5",
          "key": "phone",
          "problem": "invalid_format"
        },
        {
          "requirementId": null,
          "key": "favouriteColour",
          "problem": "unknown_key"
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

Example "Example: 409 revision_conflict": The request has a newer revision (`details.currentRevision`): read it again with GET /v1/data-requests/{id} and send against that revision. Nothing from this call was kept.

```json
{
  "error": {
    "code": "revision_conflict",
    "message": "The data request has a newer revision",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "currentRevision": 2
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/data-requests/{id}/submit

**Submit: deliver the data to the provider**

Operation id: `submitDataRequest`

Say the named `revision` is complete. Taken only when every requirement is met by what the provider holds plus what you sent (otherwise 400 invalid_request with `details.requirementIds`) and while your key may onboard through the request's identity target (otherwise 403 permission_denied). The answer is `202` and the request is `submitting`: it takes no more data until the delivery ends. Rheon sends the data to the provider step by step, then asks it to review. Follow GET /v1/data-requests/{id}: `in_review` (the decision appears on the customer's identity), `action_required` with `lastDelivery.outcome` `refused` (fix the listed `refusedRequirementIds`, then submit again) or `failed` (nothing more was sent; submit again), `blocked` (contact support) or `closed` (the provider finalized the request first). A native Apple Pay questionnaire request is delivered as the signed-in user: send the user's `email` (the one the quote that opened the request used) and `userIp` (the user's public IP) too, else 400 invalid_request (`details.reason` `user_session_required` with `missingFields`, `email_mismatch`, `user_ip_invalid`); they are kept encrypted for that delivery only (at most 1 hour). Each questionnaire is sent on its own; with no answer the request stays `in_review` and is never sent again by Rheon: quote again, the quote reads the provider's need check. Ignored on other requests.

#### Parameters

- `id` (path, string, required): Data request id (drq_...) from the customer's identity entry (`dataRequests`) or GET /v1/customers/{id}/data-requests
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: DataRequestSubmitRequest (see Schemas)

Example "Example request": The `revision` of your own request from GET /v1/data-requests/{id}.

```json
{
  "revision": 1
}
```

Example "Example request: a native Apple Pay questionnaire": A native Apple Pay questionnaire request: the `revision`, the user's `email` (the quote's) and `userIp`.

```json
{
  "revision": 1,
  "email": "user-8842@example.com",
  "userIp": "8.8.8.8"
}
```

#### Responses

**HTTP 202**: Taken. Follow the delivery on GET /v1/data-requests/{id} (`statusUrl`).

Content type `application/json`.

Type: DataRequestSubmitReceipt (see Schemas)

Example "Example: delivery started": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "dataRequestId": "drq_01m34ex7k2c9w5d8f3h6j1n4q0",
  "status": "submitting",
  "revision": 1,
  "statusUrl": "/v1/data-requests/drq_01m34ex7k2c9w5d8f3h6j1n4q0"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 400 invalid_request (requirements_unsatisfied)": `details.requirementIds` are the requirements not met yet by what the provider holds plus what you sent (an unmet `one_of` is named itself). Nothing started.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "Some requirements are not met yet",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "requirements_unsatisfied",
      "requirementIds": [
        "rq_10",
        "rq_11"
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

Example "Example: 409 revision_conflict": The request has a newer revision (`details.currentRevision`): read it again with GET /v1/data-requests/{id} and send against that revision. Nothing from this call was kept.

```json
{
  "error": {
    "code": "revision_conflict",
    "message": "The data request has a newer revision",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "currentRevision": 2
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (identity target)": The `identity.target` is not one of your key's available identity targets in GET /v1/config (unknown, not set up, or not switched on for your account yet): `details.reason` is `not_enabled` or `temporarily_unavailable`. Nothing was created and no provider was called.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Identity target acme is not available for this key",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "onboarding",
      "reason": "not_enabled",
      "target": "acme"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Pricing**: Indicative estimates without a customer, firm quotes, and what a customer still needs on a route.

### POST /v1/estimate

**Indicative price, no customer needed**

Operation id: `createEstimate`

Needs the pricing grant. Prices an amount on the route you name: `routeId` and its `provider` from GET /v1/config. `exact_in` fixes `amount` in the route's `from` asset, `exact_out` in its `to` asset. `totalFee` is every charge, in the source asset, already inside `sourceAmount`; `fxRate` is source units per one destination unit. Nothing is reserved or created; use POST /v1/quote for a firm price. Bank on-ramp, bank off-ramp, native Apple Pay, native Google Pay and card checkout routes have an estimate. On a native Apple Pay route (`product: apple_pay_onramp`) or a native Google Pay route (`product: google_pay_onramp`) it is the provider's price for that wallet with no user: no customer, no KYC, no wallet, no IP, no country, `exact_in` only; it does not tell whether a given user gets the wallet or which checks they need (the quote does, and refuses users the wallet does not serve, such as the EEA, the UK and, for Google Pay, the US), and a user's quote can differ because the provider prices that user. On a native Apple Pay, Google Pay or card checkout route, when the provider refuses the estimate as invalid although it carries no user data (Rheon's own setup of the route is wrong), the answer is `502 upstream_error` with `partnerCode: provider_unavailable` and `retry.safe: true`: nothing to fix in the request, try again later. The provider's amount limits still answer `400 invalid_request`. On a card checkout route (`product: card_onramp`) it is the provider's card price with no user, the same way: no customer, no KYC, no wallet, no IP, no country, `exact_in` only; the quote prices the user's wallet, IP and country and refuses the countries the route blocks. A virtual account route has no estimate: `400 invalid_request` with `details.reason: product_mismatch`. Send only these four keys. Any other key is ignored today and may be refused later with `400 invalid_request` naming it in `details.issues`.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: EstimateRequest (see Schemas)

Example "Example request": Replace `routeId` with a route of your own from GET /v1/config; any amount within its limits.

```json
{
  "provider": "due",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

#### Responses

**HTTP 200**: Indicative price; it can change until you take a quote.

Content type `application/json`.

Type: EstimateResponse (see Schemas)

Example "Example: indicative price": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "due",
  "product": "bank_onramp",
  "exactMode": "exact_in",
  "sourceAmount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "expectedDeliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "totalFee": {
    "amount": "1.03",
    "asset": {
      "code": "EUR"
    }
  },
  "fxRate": "0.87335524404",
  "indicative": true
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 422 exact_mode_not_supported (bank off-ramp)": A bank off-ramp route prices `exact_in` only: the crypto amount the user sells is fixed, the bank payout follows from it. Nothing was priced.

```json
{
  "error": {
    "code": "exact_mode_not_supported",
    "message": "This route prices exact_in only",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z7c",
    "details": {
      "exactMode": "exact_out",
      "supported": [
        "exact_in"
      ],
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 400 invalid_request (product_mismatch)": The route has no estimate: a card checkout route (take a quote) or a virtual account route (not priced). Fix the request; trying again later gives the same answer. Nothing was priced and no provider was called.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "This route does not serve this request",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z8d",
    "details": {
      "reason": "product_mismatch",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k7p"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 502 upstream_error (provider_unavailable)": The provider refused the estimate as invalid although it carries no user data: Rheon's own setup of this route is wrong, not your request. Nothing was priced; try again later. A quote refused the same way still answers 400 invalid_request provider_validation.

```json
{
  "error": {
    "code": "upstream_error",
    "message": "The provider cannot price this route now",
    "requestId": "req_01m81q67xsgzt2de43zcb8az8c",
    "partnerCode": "provider_unavailable",
    "retry": {
      "safe": true,
      "afterMs": 60000,
      "action": "backoff"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/quote

**Firm quote for a customer**

Operation id: `createQuote`

Native KYC-first Apple Pay exception to the stored-readiness rules below: a pending contact-only identity is enough to start the live provider check. Provider sign-in, the user's rate/kyc_limits, current full-KYC status when needed and questionnaires decide the quote. A 422 can therefore follow provider reads; it never stores a price. Here `checks.kyc: not_required` means either no full KYC is currently needed or the provider reports it complete, not that contact-only creation verified the user. Full KYC returns provide_share_token; submit it through POST /v1/customers/{id}/identity and quote again. The provider controls cumulative usage and can still require verification at payment. Needs the pricing grant. Same route and amount rules as POST /v1/estimate. Name the customer by `customerId` or by your own `externalId` (the one you created the customer with), never both; it is a lookup only, nothing is created. When the customer is not ready the answer is `422 identity_required` with ONE next step in `details`: `status` (`action_required`, `pending`, `unknown` or `unavailable`), `nextAction` (`create_customer`, `provide_share_token`, `provide_data`, `wait_for_review` or `contact_support`, null when there is nothing to do through the API), `missing` (the fields that step's endpoint refuses to go without, as request paths) and `checks.kyc`; nothing is priced or stored and no provider is called. An `externalId` that is not a customer yet answers `create_customer`. A ready quote pins its route, provider, fee and rate; it is valid until `expiresAt` and can be used for one transaction. Native Apple Pay (`product: apple_pay_onramp`, body `ApplePayQuoteRequest`): also send `destination.walletAddress` (checked by the route's chain: an address on that chain, kept exactly as sent; anything else answers `400 invalid_request`, `details.reason: wallet_address_invalid`), `userIp` (the user's public IP, as your backend saw it) and `country` (the user's country of residence); the provider prices for exactly that wallet and location, and `expectedDeliveredAmount` is what reaches the wallet (provider bonus points are never counted). Users whose country or IP location is in the EEA or the UK, or cannot be told, get no native Apple Pay quote (`400 no_route`, `details.reason: not_available_for_user`). Native Apple Pay quotes are short-lived (minutes): show the Apple Pay sheet right after. A user that cannot get native Apple Pay for their country is pointed to the card checkout: `details.alternativeProduct: card_onramp`. A native Apple Pay or card checkout route may refuse users of some countries, listed in its `blockedCountries` in GET /v1/config: a user whose `country` is in the list answers `400 no_route`, `details.reason: not_available_for_user`, `partnerCode: country_not_supported_for_route`, before any provider call; on native Apple Pay a user whose IP location (as the provider reads it) is in the list answers the same with `partnerCode: ip_country_not_supported_for_route`. No other product is offered for these. Card checkout (`product: card_onramp`, body `CardQuoteRequest`, the provider's own card page): the same `destination.walletAddress`, `userIp` and `country`; the answer carries `indicative: true` because the provider's page prices the payment itself at payment time: `sourceAmount`, `expectedDeliveredAmount` (what reaches the wallet, bonus points never counted) and `totalFee` are the provider's estimate for this user now, and the page may show other numbers. Rheon adds no fee of its own on this route. `checks.kyc` is `not_required` only when the provider verified the customer, `unknown` when only the provider can tell; a ready quote never guarantees the provider will not ask for more. `email` (the user's email) is required on every quote of a route whose provider needs the user's email on every request: that provider reads the user's KYC status only as the user, so a customer it holds but has not verified is read there with this email, which is used for this request only and kept nowhere. Other routes ignore it. Sandbox only: on a native Apple Pay route set to Rheon's sandbox fixed test rate, the quote is priced by Rheon, not by the provider, and says so with `simulated: true`: 1.00 USD per token unit, exactly one fee of 3% of the amount (rounded half up to the cent; no other fee component), USD only (another currency answers `no_route` `asset_not_offered`), the same country, IP and amount rules. There the user's IP is not checked against the provider's own location data, so `ip_country_not_supported`, `ip_country_unknown` and `ip_country_not_supported_for_route` are answered in production only. Send only the keys listed in the schema. Any other key is ignored today and may be refused later with `400 invalid_request` naming it in `details.issues`.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: QuoteBody (see Schemas)

Example "Example request (replace customerId)": Replace `routeId` with a route of your own and `customerId` with one of your own verified customers.

```json
{
  "provider": "due",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

Example "Example request by your own user id (replace externalId)": Replace `routeId` with a route of your own and `externalId` with your own user id. Send `customerId` or `externalId`, not both.

```json
{
  "provider": "due",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "externalId": "partner-user-42",
  "exactMode": "exact_in",
  "amount": "25.00"
}
```

#### Responses

**HTTP 201**: Quote created. Use `quoteId` from the Server response in POST /v1/transactions.

Content type `application/json`.

Type: QuoteResponse (see Schemas)

Example "Example: firm quote": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "quoteId": "qte_01m3282zehrspkkjakv9k20pay",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "due",
  "product": "bank_onramp",
  "exactMode": "exact_in",
  "sourceAmount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "expectedDeliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "totalFee": {
    "amount": "1.03",
    "asset": {
      "code": "EUR"
    }
  },
  "fxRate": "0.87335524404",
  "expiresAt": "2026-09-24T12:01:50.000Z",
  "checks": {
    "kyc": "not_required"
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 422 identity_required (no customer yet)": No customer has this `externalId` (or none was named): create it at `nextAction.endpoint` with the fields in `missing`, then quote again. Nothing was created.

```json
{
  "error": {
    "code": "identity_required",
    "message": "The customer is not ready for this route",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6c",
    "details": {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
      "provider": "due",
      "customerId": null,
      "status": "action_required",
      "checks": {
        "kyc": "required"
      },
      "missing": [
        "externalId",
        "contact.firstName",
        "contact.lastName",
        "contact.email",
        "contact.country",
        "contact.employmentStatus",
        "identity.provider",
        "identity.shareToken",
        "identity.target"
      ],
      "nextAction": {
        "type": "create_customer",
        "endpoint": "POST /v1/customers"
      },
      "identity": []
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 422 identity_required (identity pending)": The provider is still reviewing the customer: poll GET /v1/customers/{id} and quote again once the identity is `verified`. Nothing was priced.

```json
{
  "error": {
    "code": "identity_required",
    "message": "The customer is not ready for this route",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6d",
    "details": {
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
      "provider": "due",
      "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
      "status": "pending",
      "checks": {
        "kyc": "required"
      },
      "missing": [],
      "nextAction": {
        "type": "wait_for_review"
      },
      "identity": [
        {
          "target": "due",
          "providerEnvironment": "sandbox",
          "state": "pending",
          "nextAction": {
            "type": "wait_for_review"
          },
          "dataRequests": [],
          "updatedAt": "2026-09-21T15:06:53.467Z"
        }
      ]
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 400 no_route (native Apple Pay not for this user)": Native Apple Pay is not offered to this user: a country of residence or IP location in the EEA or the UK, any country Rheon or the provider cannot tell, or the provider's own answer for this user. `partnerCode` says which (`provider_kyc_failed`: the provider's verification of this user failed); for a country, `alternativeProduct: card_onramp` names the card checkout to offer instead, only when that card checkout serves the user (a card route on the provider's native card API serves no EEA, UK or unknown user, so none is named then). Nothing was stored; offer another route.

```json
{
  "error": {
    "code": "no_route",
    "message": "This route is not available for this user",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "partnerCode": "country_not_supported",
    "details": {
      "reason": "not_available_for_user",
      "alternativeProduct": "card_onramp"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 400 no_route (a country this route refuses)": The user's `country` is in the route's `blockedCountries` (GET /v1/config): `partnerCode` `country_not_supported_for_route`, answered before any provider call. On a native Apple Pay route the country the provider reads from `userIp` is checked too: `ip_country_not_supported_for_route` (not on the sandbox fixed test rate, which asks the provider nothing). No other product is offered instead. Nothing was stored.

```json
{
  "error": {
    "code": "no_route",
    "message": "This route is not available for this user",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6c",
    "partnerCode": "country_not_supported_for_route",
    "details": {
      "reason": "not_available_for_user"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 422 exact_mode_not_supported (bank off-ramp)": A bank off-ramp route prices `exact_in` only: the crypto amount the user sells is fixed, the bank payout follows from it. Nothing was priced.

```json
{
  "error": {
    "code": "exact_mode_not_supported",
    "message": "This route prices exact_in only",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z7c",
    "details": {
      "exactMode": "exact_out",
      "supported": [
        "exact_in"
      ],
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/routes/{id}/readiness

**What a customer still needs on a route**

Operation id: `getRouteReadiness`

Needs the pricing grant. The same answer a quote on this route would give for this customer, without pricing anything: `status`, ONE `nextAction`, the `missing` fields of that step's endpoint and `checks.kyc` (see POST /v1/quote). Name the customer by `customerId` in the query or by your own user id (the one you created the customer with) in the `Customer-External-Id` header: one of them, or none for a user you have not created yet. Your own user id goes in the header, never in the URL, since it may be the user's email. It never creates anything and calls no provider, except on a route whose provider needs the user's email on every request: there the user's email is required in the `User-Email` header (never in the URL), and a customer that provider holds but has not verified is read at the provider with it (used for this read only and kept nowhere). A request this route cannot serve answers `400 invalid_request`, and `details.reason` says why: `product_mismatch` (a route that is not priced, such as a virtual account route, whose pricing GET /v1/config shows as not supported), `provider_mismatch` (the provider named is not this route's provider), `email_conflict` (on any route: the URL also names another email; send the user's email in the header only), `external_id_conflict` (on any route: the URL also names another user id; send it in the header only), and on a route whose provider needs the user's email on every request `email_required`, `email_invalid` or `email_too_long`. No customer is read and no provider is called before such an answer.

#### Parameters

- `id` (path, string, required): Route id (rte_...) from GET /v1/config
- `provider` (query, string, required): The route's `provider` from GET /v1/config.
- `customerId` (query, string, optional, min length 1): Rheon's customer id (cus_...). Not with the `Customer-External-Id` header.
- `Customer-External-Id` (header, string, optional, min length 1, max length 200): Your own user id, the one you created the customer with (1 to 200 characters). Not with `customerId`. Sent as a header so it stays out of URLs that proxies and logs keep, since it may be the user's email.
- `User-Email` (header, string (email), optional): The user's email. Required on a route whose provider needs the user's email on every request (without it `400 invalid_request` with `details.reason` `email_required`, a malformed one `email_invalid`); ignored elsewhere. Sent as a header so it stays out of URLs that proxies and logs keep. Used for this read only, kept nowhere. Where the provider limits the email length, at most 64 characters: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field` `email` and `details.maxLength` 64, before any provider call.

#### Responses

**HTTP 200**: Where the customer stands on this route.

Content type `application/json`.

Type: QuoteReadiness (see Schemas)

Example "Example: a customer that needs a new share token": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "due",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "action_required",
  "checks": {
    "kyc": "required"
  },
  "missing": [
    "provider",
    "shareToken",
    "target"
  ],
  "nextAction": {
    "type": "provide_share_token",
    "target": "due"
  }
}
```

Example "Example: the provider verifies the user itself, start its check": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "due",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "action_required",
  "checks": {
    "kyc": "required"
  },
  "missing": [
    "target",
    "routeId",
    "contact.firstName",
    "contact.lastName",
    "contact.email",
    "contact.country",
    "contact.employmentStatus"
  ],
  "nextAction": {
    "type": "start_provider_kyc",
    "target": "due",
    "endpoint": "POST /v1/customers/{id}/identity"
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 400 invalid_request (product_mismatch)": The route is not priced, such as a virtual account route: readiness is read on routes that are priced. Name a route whose pricing GET /v1/config shows as enabled. Nothing was read.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "This route does not serve this request",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z8d",
    "details": {
      "reason": "product_mismatch",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k7p"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Payments**: Bank on-ramps (the user pays by bank transfer, the crypto goes to their wallet) and bank off-ramps (the user sends crypto, the money is paid out to their own bank account).

### GET /v1/routes/{id}/payout-banks

**The banks a local bank payout route pays to**

Operation id: `listPayoutBanks`

Needs the payments grant. On a bank off-ramp route whose `paymentMethod` takes `payoutAccount` type `local_bank` (`hk_fps_payout`, `pk_raast_payout`, `th_bank_payout`, `my_bank_payout`, `id_bank_payout`), the banks it pays to: send the user's bank's `bankId` as `destination.payoutAccount.bankId` in POST /v1/transactions. On a bank on-ramp route paid by mobile money (`*_wallet_transfer`), the wallet providers the payer may pay from: send the user's provider's `bankId` as `payer.bankId`. The list is read from the provider (kept up to an hour). Another route answers `400 invalid_request` with `details.reason` `no_bank_list`; a list the provider did not answer, `502 upstream_error` with `retry.safe` true. Nothing is created.

#### Parameters

- `id` (path, string, required): Route id (rte_...) from GET /v1/config
- `provider` (query, string, required): The route's `provider` from GET /v1/config.

#### Responses

**HTTP 200**: The route's banks.

Content type `application/json`.

Type: PayoutBanksResponse (see Schemas)

Example "Example: the banks of an HKD FPS route": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m8xbs5x0gf14936sjzm5cnp9",
  "paymentMethod": "hk_fps_payout",
  "banks": [
    {
      "bankId": "bnk_hk_qZTX5sVLEuiP4Yq9",
      "name": "Nanyang Commercial Bank"
    },
    {
      "bankId": "bnk_hk_qZTX5sVYO0juWDfF",
      "name": "CIMB BANK BERHAD"
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/transactions

**Start a payment from a quote**

Operation id: `createTransaction`

Needs the payments grant for the quote's route. The quote decides the route, provider, amounts and fee; nothing is chosen again and the body carries no amount. Bank on-ramp: send `destination.walletAddress`; the bank transfer instructions for the user appear once the provider accepts it (`awaiting_user`), and the crypto has arrived only when the status is `completed` with a delivered amount. Bank off-ramp (`exact_in` quotes only): send `source.walletAddress` (the only wallet the crypto may come from) and `destination.bankAccount` (`iban`, `firstName`, `lastName`). The account MUST be the customer's own, held in their name: third-party accounts are not supported and the names are passed to the provider as given. Once the provider accepts it the status is `action_required` with a `send_crypto` step: send exactly `amount` of the token to `address`, in one transaction, from `fromAddress`, before `expiresAt`. The payout is done when the status is `completed` with a delivered amount (the provider's final payout status; SEPA gives no on-chain hash). Native Apple Pay: send `quoteId` and `email` (the user's email; used for this payment only and kept nowhere). Nothing is charged here (Rheon only reads the provider's terms for the user's jurisdiction, the country the provider resolved for the quote's user IP; if that read fails, outside the US the provider's documented global links are used, and for a US user creation answers 502 upstream_error provider_terms_unavailable with retry.safe true and nothing stored): the answer is `action_required` with a `present_apple_pay` step (the exact amount and currency of the Apple Pay sheet, the processor facts the sheet needs, `termsLinks` the user must accept before paying, `expiresAt` and the `submit` path); then call POST /v1/transactions/{id}/apple-pay with what the sheet returned. Native Google Pay: the same body (`quoteId`, `email`) and the same rules; the answer is `action_required` with a `present_google_pay` step (the exact amount and currency of the Google Pay sheet, Google's `environment`, the processor's merchant and tokenization values, `termsLinks`, `expiresAt` and the `submit` path); then call POST /v1/transactions/{id}/google-pay with what the sheet returned. Card checkout (body `CreateCardTransactionRequest`): send `quoteId`, `destination.walletAddress` (it must be the wallet the quote was made for: another one answers `400`, `details.reason: wallet_mismatch`), `userIp` (the user's public IP as your backend saw it: the provider's page is signed for it, so open the link from the same connection), `email` (the user's email; used for this request only and kept nowhere) and optionally `redirectUrl` (https, where the page sends the user back). Nothing is charged here: the answer is `action_required` with `open_url` purpose `card_checkout`: open `url` before `expiresAt` (at most one hour). The page takes the card, may ask the user to verify, and prices the payment itself; amount, currencies and the wallet are fixed from the quote. A user the provider holds for you may arrive signed in: that sign-in is in this answer only and in each GET /v1/transactions/{id} with the `User-Email` header, never in a replay of this request. Card cash-out (body `CreateCardCashOutTransactionRequest`): send `quoteId`, `source.walletAddress` (the wallet the user sends the crypto from; the provider returns the crypto there if the cash-out fails on its side) and `email` (the user's email; the provider signs the user in with it; used for this request only and kept nowhere). Nothing moves here: the answer is `action_required` with `open_url` purpose `card_payout_setup`: open `url` before `expiresAt` (at most one hour). On that page the user enters the card to be paid and sees where to send the crypto. Once the provider accepted the user's cash-out the step is `send_crypto`: send exactly `amount` of the token to `address`, in one transaction, before `expiresAt`. `instructions` are present only while the user has to act, in their step's status (`awaiting_user` for the on-ramp bank details, `action_required` with `type: send_crypto` for the off-ramp, `action_required` with `present_apple_pay` or `open_url` purpose `provider_kyc` for native Apple Pay, `present_google_pay` or `open_url` purpose `provider_kyc` for native Google Pay, `action_required` with `open_url` purpose `card_checkout` before its `expiresAt` for the card checkout, `action_required` with `open_url` purpose `card_payout_setup` before its `expiresAt`, then `send_crypto` before its `expiresAt`, for the card cash-out); in every other status, and while Rheon waits for the provider (a bank create answers `preparing`), `instructions` is null: keep polling GET /v1/transactions/{id}. The answer also says where the money goes (`destination`: the wallet and its chain, or on the off-ramp the bank account as the last 4 characters of its IBAN, never the full IBAN or the names) and, on the off-ramp, where it comes from (`source`: the sending wallet); `deliveryProof` is null until the transaction is `completed`. A replay of this request with the same key answers the same while its step is still the transaction's step; once that step is over it answers the transaction's status, `instructions` and fields as they are now.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateTransactionRequest (see Schemas)

Example "Example request, bank on-ramp (replace quoteId)": Replace `quoteId` with a quote from your own POST /v1/quote, and the wallet with the user's wallet.

```json
{
  "quoteId": "qte_01m3282zehrspkkjakv9k20pay",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  }
}
```

Example "Example request, bank off-ramp (replace quoteId)": Replace `quoteId` with a quote of your own bank off-ramp route, the wallet with the user's sending wallet and the bank account with the customer's own account.

```json
{
  "quoteId": "qte_01m3282zehrspkkjakv9k20paz",
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "destination": {
    "bankAccount": {
      "iban": "DE89370400440532013000",
      "firstName": "Anna",
      "lastName": "Kowalska"
    }
  }
}
```

Example "Example request, native Apple Pay (replace quoteId)": Replace `quoteId` with a quote of your own native Apple Pay route and `email` with the user's email. No wallet: the quote fixed it.

```json
{
  "quoteId": "qte_01m3283b5c6d7e8f9g0h1j2k3m",
  "email": "user-8842@example.com"
}
```

Example "Example request, card checkout (replace quoteId)": Replace `quoteId` with a quote of your own card checkout route, the wallet with the quote's wallet, the user's public IP, `email` and your return address.

```json
{
  "quoteId": "qte_01m3283n2p3q4r5s6t7u8v9w0x",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "userIp": "81.2.69.160",
  "email": "user-8842@example.com",
  "redirectUrl": "https://partner.example/return"
}
```

#### Responses

**HTTP 201**: Created. Follow it with GET /v1/transactions/{id} using the id from the Server response.

Content type `application/json`.

Type: CreateTransactionResponse (see Schemas)

Example "Example: accepted, preparing at the provider": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "status": "preparing",
  "instructions": null,
  "deliveredAmount": null,
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "source": null,
  "deliveryProof": null,
  "statusUrl": "/v1/transactions/txn_01m3282zg0baezckbjjcdaby6z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 400 quote_expired": The quote is no longer valid; take a new quote.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/transactions/{id}

**Transaction status**

Operation id: `getTransaction`

Reads your transaction's status from Rheon's records, as of this read; it never asks the provider for a status (a native Apple Pay sheet past its `expiresAt` reads `expired` even before the record is moved). An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found. `instructions` are present only while the user has to act, in their step's status: `awaiting_user` for the bank on-ramp's `bank_transfer` details, `action_required` with `type: send_crypto` for the bank off-ramp, `action_required` with `present_apple_pay` (before its `expiresAt`; from that instant the transaction reads `expired`) or `open_url` purpose `provider_kyc` for native Apple Pay, `action_required` with `open_url` purpose `card_checkout` before its `expiresAt` (or `provider_kyc` with `paymentHold`) for the card checkout. In every other status `instructions` is null, so a payment in progress, done or ended never asks the user to pay or send again. `destination` says where the money goes (the wallet and its chain, or on the off-ramp the bank account as the last 4 characters of its IBAN) and `source` where it comes from on the off-ramp (the sending wallet). `deliveryProof` is the proof the money got there once the status is `completed`: the on-chain `transactionHash` and `chain` of a crypto delivery, or the provider's `reference` of a bank payout (which has no hash); null before. On the off-ramp, `instructions` can briefly be null in `action_required` while the funding address is fetched again; keep polling. `fundsNotice` is null unless there is something to tell about the money: `funds_received_after_end` when money arrived for the transaction after it ended (`expired` or `failed`; it was not credited, is not returned automatically, and the user must not be asked to pay again for it), or `received_amount_differs_from_quote` when a bank on-ramp received another amount than quoted and went on with it. Card checkout: send the user's email in the `User-Email` header (never in the URL) to get the link with the user signed in on the provider's page where the provider holds that user for you; each such read gets a fresh sign-in, and the link's id and signature never change. Without it, or for anyone else, the link opens the page signed out. A request whose URL also names another email answers `400 invalid_request` with `details.reason` `email_conflict` before anything is read: send the user's email in the header only.

#### Parameters

- `id` (path, string, required): Transaction id (txn_...) from the Server response of your own POST /v1/transactions
- `User-Email` (header, string (email), optional): Card checkout only: the user's email, to sign the user in on the provider's page in this answer (a fresh sign-in each read, never stored). Sent as a header so it stays out of URLs that proxies and logs keep. Used for this read only, kept nowhere. A malformed one answers `400 invalid_request` with `details.reason` `email_invalid`; at most 64 characters where the provider limits the email length: a longer one answers `email_too_long`, before any provider call. Ignored on other transactions.

#### Responses

**HTTP 200**: The transaction as of this read.

Content type `application/json`.

Type: TransactionResponse (see Schemas)

Example "Example: waiting for the bank transfer": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "product": "bank_onramp",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "due",
  "quoteId": "qte_01m3282zehrspkkjakv9k20pay",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "awaiting_user",
  "instructions": {
    "type": "bank_transfer",
    "reference": "118815",
    "details": {
      "iban": "NL15CLRB0091798053",
      "bic": "CLRBNL2A031",
      "accountHolder": "Example Payments SL",
      "schema": "bank_sepa"
    }
  },
  "sourceAmount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "paidAmount": null,
  "expectedDeliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "totalFee": {
    "amount": "1.03",
    "asset": {
      "code": "EUR"
    }
  },
  "deliveredAmount": null,
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "source": null,
  "deliveryProof": null,
  "failureReason": null,
  "fundsNotice": null,
  "sync": {
    "state": "fresh",
    "lastKnownStatus": "awaiting_user",
    "lastSyncedAt": "2026-09-24T12:00:59.120Z"
  },
  "createdAt": "2026-09-24T12:00:55.900Z",
  "updatedAt": "2026-09-24T12:00:59.120Z"
}
```

Example "Example: bank off-ramp waiting for the crypto": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby7a",
  "product": "bank_offramp",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n",
  "provider": "due",
  "quoteId": "qte_01m3282zehrspkkjakv9k20paz",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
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
    "rules": [
      "exact_amount",
      "single_transaction",
      "from_address_only"
    ]
  },
  "sourceAmount": {
    "amount": "25.000000",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "expectedDeliveredAmount": {
    "amount": "20.93",
    "asset": {
      "code": "EUR"
    }
  },
  "totalFee": {
    "amount": "1.150292",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "deliveredAmount": null,
  "destination": {
    "bankAccount": {
      "ibanLast4": "3000"
    }
  },
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "deliveryProof": null,
  "failureReason": null,
  "fundsNotice": null,
  "sync": {
    "state": "fresh",
    "lastKnownStatus": "action_required",
    "lastSyncedAt": "2026-09-30T11:59:58.900Z"
  },
  "createdAt": "2026-09-30T11:59:57.400Z",
  "updatedAt": "2026-09-30T11:59:58.900Z"
}
```

Example "Example: bank on-ramp completed, with the on-chain proof": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "product": "bank_onramp",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m",
  "provider": "due",
  "quoteId": "qte_01m3282zehrspkkjakv9k20pay",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "completed",
  "instructions": null,
  "sourceAmount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "paidAmount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "expectedDeliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "totalFee": {
    "amount": "1.03",
    "asset": {
      "code": "EUR"
    }
  },
  "deliveredAmount": {
    "amount": "27.445876",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "source": null,
  "deliveryProof": {
    "type": "onchain",
    "chain": "base-sepolia",
    "transactionHash": "0x4f1c2b7e9a3d5c8f0b6e2a4d7c9f1e3b5a8d0c2f4e6a9b1d3c5e7f9a2b4c6d8e"
  },
  "failureReason": null,
  "fundsNotice": null,
  "sync": {
    "state": "fresh",
    "lastKnownStatus": "completed",
    "lastSyncedAt": "2026-09-24T12:14:31.000Z"
  },
  "createdAt": "2026-09-24T12:00:55.900Z",
  "updatedAt": "2026-09-24T12:14:31.000Z"
}
```

Example "Example: bank off-ramp paid out, with the payout reference": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby7a",
  "product": "bank_offramp",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n",
  "provider": "due",
  "quoteId": "qte_01m3282zehrspkkjakv9k20paz",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "completed",
  "instructions": null,
  "sourceAmount": {
    "amount": "25.000000",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "expectedDeliveredAmount": {
    "amount": "20.93",
    "asset": {
      "code": "EUR"
    }
  },
  "totalFee": {
    "amount": "1.150292",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "deliveredAmount": {
    "amount": "20.93",
    "asset": {
      "code": "EUR"
    }
  },
  "destination": {
    "bankAccount": {
      "ibanLast4": "3000"
    }
  },
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "deliveryProof": {
    "type": "bank_payout",
    "reference": "tf_2hL0exampleRef"
  },
  "failureReason": null,
  "fundsNotice": null,
  "sync": {
    "state": "fresh",
    "lastKnownStatus": "completed",
    "lastSyncedAt": "2026-09-30T12:31:02.000Z"
  },
  "createdAt": "2026-09-30T11:59:57.400Z",
  "updatedAt": "2026-09-30T12:31:02.000Z"
}
```

Example "Example: bank off-ramp expired, but the user sent a different amount": The user sent 3 USDC instead of 25 to the funding address. The transaction stays `expired`; `fundsNotice` says money arrived after the end, that it was not credited, and that the user must not be asked to pay again for it.

```json
{
  "transactionId": "txn_01m3282zg0baezckbjjcdaby7a",
  "product": "bank_offramp",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k6n",
  "provider": "due",
  "quoteId": "qte_01m3282zehrspkkjakv9k20paz",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "status": "expired",
  "instructions": null,
  "sourceAmount": {
    "amount": "25.000000",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "expectedDeliveredAmount": {
    "amount": "20.93",
    "asset": {
      "code": "EUR"
    }
  },
  "totalFee": {
    "amount": "1.150292",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "deliveredAmount": null,
  "destination": {
    "bankAccount": {
      "ibanLast4": "3000"
    }
  },
  "source": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "chain": "base-sepolia"
  },
  "deliveryProof": null,
  "failureReason": null,
  "fundsNotice": {
    "code": "funds_received_after_end",
    "receivedAmount": {
      "amount": "3.000000",
      "asset": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      }
    },
    "expectedAmount": {
      "amount": "25.000000",
      "asset": {
        "code": "USDC",
        "chain": "base-sepolia",
        "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
      }
    },
    "message": "Money arrived for this transaction after it ended. It is not credited to this transaction and does not go back on its own. Rheon is following it up and asks the payment provider to return it. Do not ask the user to send it again.",
    "status": "open",
    "resolvedAt": null
  },
  "sync": {
    "state": "fresh",
    "lastKnownStatus": "expired",
    "lastSyncedAt": "2026-09-30T14:05:12.300Z"
  },
  "createdAt": "2026-09-30T11:59:57.400Z",
  "updatedAt": "2026-09-30T14:20:03.100Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/transactions/{id}/apple-pay

**Pay a native Apple Pay transaction with the Apple Pay token**

Operation id: `submitApplePayPayment`

For a transaction in `action_required` with a `present_apple_pay` step only. Send what the Apple Pay sheet returned: `paymentToken`, the base64 of the Apple Pay token's `paymentData` alone (the JSON object with exactly `version`, `data`, `signature` and `header`), the same for iOS apps and the web: in an iOS app PKPaymentToken.paymentData, which already holds that JSON's bytes, base64-encoded as is (`payment.token.paymentData.base64EncodedString()`); on the web ApplePayPayment.token.paymentData serialized with JSON.stringify and base64-encoded; never the whole token with `paymentMethod` and `transactionIdentifier`. Also send `email`, the email the user gave on the sheet (ask for it with `requiredShippingContactFields` `email` and read the shipping contact's `emailAddress`: Apple returns only the name and postal address in the billing contact), which must be the same address as the transaction's `email` (the user's account at the provider; prefill the sheet's shipping contact with it), the billing contact's `firstName`, `lastName` and `billingAddress`, and `userIp`, the same address as the quote's `userIp` (the provider prices the quote for that IP and the payment must carry the same one). No amount, currency or wallet: the quote fixed them and any such key is refused. Rheon submits the payment to the provider at most once (never a second call; an unknown outcome is looked up by its id), under its transaction id, and answers the transaction: `processing` (submitted and in progress, not proof that the money was taken or the crypto delivered; poll GET /v1/transactions/{id}), `action_required` with `open_url` purpose `provider_kyc` (the provider asks the user to verify on its page: open `url` before `expiresAt`; with `paymentHold.status: held_until` the payment continues there after the user verifies, with `cancelled` the user pays again on that page, and either way the result lands on this transaction), `failed` (refused; `failureReason` starting with `create_new_quote` means quote again) or `unknown` (the provider did not answer in time; the payment may have been taken). Rheon looks the payment up without submitting it again. When it finds the payment, the transaction follows its verified status. If the outcome cannot be established, it can remain `unknown` and need operator review; contact Rheon support and do not retry or create a new quote while it remains unknown. On `unknown` your app closes the Apple Pay sheet as submitted (iOS `PKPaymentAuthorizationResult` status `.success`, web `completePayment(ApplePaySession.STATUS_SUCCESS)`), shows a waiting screen and polls GET /v1/transactions/{id} until the status changes; it never shows "failed, try again" and never starts a new payment or quote for this user meanwhile, or the user could pay twice. The provider-call timeout defaults to 20 seconds and is configurable; total submit latency also includes other processing and network time, so an answer before the Apple Pay sheet's deadline is not guaranteed. A billing country in the EEA or the UK, an unreadable token, the whole token instead of `paymentData` alone, a sheet email that is not the transaction's, a user IP that is not public or another address than the quote's is refused before any charge (`400`, `details.reason` `billing_country_not_supported`, `payment_token_invalid`, `payment_token_not_payment_data`, `email_mismatch`, `user_ip_invalid` or `user_ip_mismatch`, `retry.action: create_new_quote`) and the transaction ends (`failed`): every new Apple Pay authorization needs a new quote, a quote is never paid twice. One payment per transaction and one transaction per Apple Pay payment: a second submit, or the same Apple Pay token on another transaction, answers `409 invalid_state`. After `expiresAt` the answer is `400 quote_expired` and the transaction expires; once Rheon has already expired it, the answer is `409 invalid_state` with `details.reason: not_awaiting_apple_pay`. Both carry `retry.action: create_new_quote`: take a new quote. The same 409 on a transaction still moving without a payment from this endpoint (a sandbox simulation) carries `retry.action: none`. The token, the payer's data and the email are used for the charge only and kept nowhere afterwards. Sandbox only: on a transaction whose quote said `simulated: true` (Rheon's sandbox fixed test rate) the same checks run, plus the token's `version` (`EC_v1` or `RSA_v1`) and its header keys (`ephemeralPublicKey` or `wrappedKey`, and `publicKeyHash`); then the provider is never called: the answer is `processing` with `simulated: true`, and it stays `processing` until you play the outcome with POST /v1/transactions/{id}/simulate-checkout (`paid`, then `delivered`; or `failed`). The token is never decrypted there, so it is accepted by its shape only. Until the provider's payment processing certificate is on your Apple Merchant ID, Apple gives your app no real token, and the iOS Simulator's token can be empty (refused as `payment_token_invalid`, as in production); so send Rheon's sandbox test token from a debug build: the base64 of `{"version":"EC_v1","data":"UkhFT05fU0FOREJPWF9URVNUX1RPS0VO","signature":"<any non-empty base64>","header":{"ephemeralPublicKey":"<any non-empty base64>","publicKeyHash":"<any non-empty base64>","transactionId":"<a new hex id for every payment>"}}` (example `sandbox_test_token`). On any other transaction, and always in production, Rheon's test token is refused before any charge (`400`, `details.reason: payment_token_test_only`) and the transaction ends. Rheon's sandbox fixed test rate never shows the provider's verification step: in production a user the provider has not verified yet gets `action_required` with `open_url` purpose `provider_kyc` here (see above), so handle it even though that path never answers it. Sandbox with your own Apple Merchant ID: once the provider's payment processing certificate is on your Merchant ID and Rheon has set up your sandbox route for it, send the real token from your app; Rheon's test token is refused there (`payment_token_test_only`). The provider's sandbox authorizes the payment and never settles it: the transaction is `processing`, then `failed` with a `failureReason` starting with `provider_sandbox_not_settled`, which is the expected successful end of the test (no real money moves and no crypto is sent). A user the provider must verify first gets `action_required` with `open_url` purpose `provider_kyc` there, as in production. A customer whose identity at this provider was rejected after the transaction was created is refused before any charge: `422 identity_required` (the identity entry says `contact_support`) and the transaction is `failed`.

#### Parameters

- `id` (path, string, required): Transaction id (txn_...) from the Server response of your own POST /v1/transactions
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SubmitApplePayRequest (see Schemas)

Example "Example request (a real token comes from the Apple Pay sheet)": The token here only shows the shape (base64 of the paymentData JSON: `version`, `data`, `signature`, `header` with its `transactionId`); a real one comes from Apple Pay and cannot be made by hand.

```json
{
  "paymentToken": "eyJ2ZXJzaW9uIjoiRUNfdjEiLCJkYXRhIjoiLi4uIiwic2lnbmF0dXJlIjoiLi4uIiwiaGVhZGVyIjp7ImVwaGVtZXJhbFB1YmxpY0tleSI6Ii4uLiIsInB1YmxpY0tleUhhc2giOiIuLi4iLCJ0cmFuc2FjdGlvbklkIjoiYzBmZmVlMDEyMyJ9fQ==",
  "email": "user-8842@example.com",
  "firstName": "Alex",
  "lastName": "Taylor",
  "billingAddress": {
    "countryCode": "US",
    "streetLine1": "Asden Ct",
    "streetLine2": "123",
    "stateCode": "OH",
    "city": "Reynoldsburg",
    "zipCode": "43068"
  },
  "userIp": "8.8.8.8"
}
```

Example "Example (sandbox only): Rheon's sandbox test token": Accepted only on a sandbox transaction whose quote said `simulated: true`. Its paymentData is `{"version":"EC_v1","data":"UkhFT05fU0FOREJPWF9URVNUX1RPS0VO",...,"header":{...,"transactionId":"5a4db0c1e2f3"}}`: build your own with a new hex `transactionId` for every payment (the same one twice answers `409 invalid_state` `apple_payment_already_used`). Refused everywhere else before any charge.

```json
{
  "paymentToken": "eyJ2ZXJzaW9uIjoiRUNfdjEiLCJkYXRhIjoiVWtoRlQwNWZVMEZPUkVKUFdGOVVSVk5VWDFSUFMwVk8iLCJzaWduYXR1cmUiOiJVa2hGVDA1ZlUwRk9SRUpQV0Y5VVJWTlVYMU5KUjA1QlZGVlNSUT09IiwiaGVhZGVyIjp7ImVwaGVtZXJhbFB1YmxpY0tleSI6IlVraEZUMDVmVTBGT1JFSlBXRjlVUlZOVVgwdEZXUT09IiwicHVibGljS2V5SGFzaCI6IlVraEZUMDVmVTBGT1JFSlBXRjlVUlZOVVgwaEJVMGc9IiwidHJhbnNhY3Rpb25JZCI6IjVhNGRiMGMxZTJmMyJ9fQ==",
  "email": "user-8842@example.com",
  "firstName": "Alex",
  "lastName": "Taylor",
  "billingAddress": {
    "countryCode": "US",
    "streetLine1": "Asden Ct",
    "streetLine2": "123",
    "stateCode": "OH",
    "city": "Reynoldsburg",
    "zipCode": "43068"
  },
  "userIp": "8.8.8.8"
}
```

#### Responses

**HTTP 200**: The transaction after Rheon accepted the Apple Pay submission.

Content type `application/json`.

Type: TransactionResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 409 invalid_state (the Apple Pay payment was used already)": This Apple Pay payment was submitted for another transaction, or a payment was already submitted for this transaction (`details.reason` says which; a repeat submit is refused even while the first payment's outcome is still open). This request sent nothing to the provider.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This Apple Pay payment was already submitted for another transaction",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "apple_payment_already_used"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 400 quote_expired": The sheet's time is over: the transaction expired, nothing was charged; take a new quote.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/transactions/{id}/google-pay

**Pay a native Google Pay transaction with the Google Pay token**

Operation id: `submitGooglePayPayment`

For a transaction in `action_required` with a `present_google_pay` step only. Show the Google Pay sheet (Google Pay API in your Android app, or Google Pay API for web on any device) with exactly the step's values: `environment`; `merchantInfo` `merchantId` and `merchantName`; one `CARD` method with the step's `allowedAuthMethods` and `allowedCardNetworks`, `billingAddressRequired: true` with `billingAddressParameters.format` `FULL`, and `tokenizationSpecification` type `DIRECT` with the step's `protocolVersion` and `publicKey`; `transactionInfo` with `totalPrice` `amount`, `currencyCode` `currency`, `countryCode` `merchantCountryCode` and `totalPriceStatus` `FINAL`; and `emailRequired: true`. The user must see and accept the step's `termsLinks` before paying. Then send what the sheet returned: `paymentToken`, Google's `paymentMethodData.tokenizationData.token` exactly as returned (a JSON string; never parse, re-encode or base64-encode it); `email`, Google's `email`, which must be the same address as the transaction's `email`; `firstName` and `lastName` from the billing address `name` (split at its last space); `billingAddress` from Google's billing address (`address1` as `streetLine1`, `address2` and `address3` joined with a space as `streetLine2`, `locality` as `city`, `administrativeArea` as `stateCode`, `postalCode` as `zipCode`, `countryCode`); and `userIp`, the same address as the quote's `userIp`. No amount, currency or wallet: the quote fixed them and any such key is refused. Everything else is as POST /v1/transactions/{id}/apple-pay: Rheon submits the payment to the provider at most once (an unknown outcome is looked up, never submitted again) and answers the transaction: `processing`, `action_required` with `open_url` purpose `provider_kyc`, `failed` or `unknown` (close the sheet as submitted, show a waiting screen and poll GET /v1/transactions/{id}; never start a new payment meanwhile). A billing country in the EEA or the UK, a token that is not a Google Pay DIRECT token, an email that is not the transaction's, or a user IP that is not public or not the quote's is refused before any charge (`400`, `details.reason` `billing_country_not_supported`, `payment_token_invalid`, `email_mismatch`, `user_ip_invalid` or `user_ip_mismatch`, `retry.action: create_new_quote`) and the transaction ends. One payment per transaction and one transaction per Google Pay token: a second submit answers `409 invalid_state`. After `expiresAt` the answer is `400 quote_expired`; take a new quote. A native Apple Pay transaction sent here, or a Google Pay one sent to the Apple Pay submit, is `400 invalid_request` with `details.reason: product_mismatch` before any provider call. The token, the payer's data and the email are used for the charge only and kept nowhere afterwards. Sandbox: Google's `TEST` environment; the provider's sandbox authorizes a payment and never settles it, so `failed` with a `failureReason` starting with `provider_sandbox_not_settled` is the expected end of a sandbox test (no real money moves and no crypto is sent).

#### Parameters

- `id` (path, string, required): Transaction id (txn_...) from the Server response of your own POST /v1/transactions
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SubmitGooglePayRequest (see Schemas)

Example "Example request (a real token comes from the Google Pay sheet)": The token here only shows the shape of Google's DIRECT ECv2 token; a real one comes from Google Pay and cannot be made by hand.

```json
{
  "paymentToken": "{\"signature\":\"MEQCIH6Q...\",\"intermediateSigningKey\":{\"signedKey\":\"{\\\"keyValue\\\":\\\"...\\\",\\\"keyExpiration\\\":\\\"...\\\"}\",\"signatures\":[\"MEYCIQ...\"]},\"protocolVersion\":\"ECv2\",\"signedMessage\":\"{\\\"encryptedMessage\\\":\\\"...\\\",\\\"ephemeralPublicKey\\\":\\\"...\\\",\\\"tag\\\":\\\"...\\\"}\"}",
  "email": "user-8842@example.com",
  "firstName": "Alex",
  "lastName": "Taylor",
  "billingAddress": {
    "countryCode": "CA",
    "streetLine1": "1 Main St",
    "streetLine2": "Unit 4",
    "stateCode": "ON",
    "city": "Toronto",
    "zipCode": "M5V 2T6"
  },
  "userIp": "24.48.0.1"
}
```

#### Responses

**HTTP 200**: The transaction after Rheon accepted the Google Pay submission.

Content type `application/json`.

Type: TransactionResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 400 quote_expired": The sheet's time is over: the transaction expired, nothing was charged; take a new quote.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/transactions/{id}/simulate-bank-transfer

**Sandbox only: send the user's bank transfer for your transaction**

Operation id: `simulateTransactionBankTransfer`

Sandbox keys only; on production this call answers `403 permission_denied` with `details.reason: sandbox_only` and nothing is sent. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key. Needs the payments grant on the transaction's route and that route enabled, like every payment call: otherwise `403 permission_denied` with `details.stage: payments` and its `reason`. Asks the provider's sandbox to send the bank transfer the user would send for one of your own bank transactions waiting for it (`status: awaiting_user`), with the transaction's own amount, reference and bank details: there is nothing to choose, so a test payment always matches what the transaction asks for. Another status answers `409 invalid_state` with `reason: not_awaiting_bank_transfer`; bank details that expired answer `409` with `reason: expired` (create a new quote and transaction); a transaction without complete bank details `409` with `reason: no_bank_details`; a route that is not a bank transfer `403` with `reason: not_supported`. The answer `202` only says the provider's sandbox accepted the transfer. This call never moves the transaction itself: it moves on in GET /v1/transactions/{id} (first to `processing`) once the provider reports it, exactly like a real payment, and only `completed` means delivered. The same Idempotency-Key always answers from the first attempt and never sends a second transfer. A new key after a transfer that was accepted or got no clear answer answers `409 invalid_state` with `reason: already_sent` (another one may fund the transaction twice): read the transaction first, and send `sendAgain: true` with a new key to send one more anyway. One simulation per transaction at a time: while one is still with the provider the answer is `409 invalid_state` with `reason: simulation_in_progress` and `retry.safe: true`. Each key may send 10 at once, refilled at 10 per minute (`429 rate_limited` with `retry.afterMs` beyond that); refused requests do not count. When the provider's sandbox refuses the transfer the answer is `502 upstream_error` with `reason: provider_rejected` (nothing was paid in); when it gives no clear answer, `502` with `reason: outcome_unknown` (the payment may still arrive: read the transaction before sending another one).

#### Parameters

- `id` (path, string, required): Transaction id (txn_...) from the Server response of your own POST /v1/transactions
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SimulateBankTransferRequest (see Schemas)

Example "Example request": The first transfer: an empty body.

```json
{}
```

Example "Example: one more after an earlier transfer": Only after reading the transaction: it may fund the transaction twice.

```json
{
  "sendAgain": true
}
```

#### Responses

**HTTP 202**: The provider's sandbox accepted the test transfer. Follow the transaction with GET /v1/transactions/{id}.

Content type `application/json`.

Type: SimulateBankTransferResponse (see Schemas)

Example "Example: sent": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "simulationId": "sba_01m4c3p9z1e5g7h0j3k6m8n2q4",
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "status": "sent",
  "amount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "reference": "118815",
  "transactionUrl": "/v1/transactions/txn_01m3282zg0baezckbjjcdaby6z",
  "createdAt": "2026-10-12T12:30:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 409 invalid_state (a transfer was already sent)": Read the transaction first; send `sendAgain: true` with a new key to send one more anyway.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "A simulated bank transfer for this transaction was already accepted or got no clear answer, so it may already be on its way and another may fund it twice. Read GET /v1/transactions/{id} first; to send one more anyway, send sendAgain: true with a new Idempotency-Key. Nothing was sent.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "already_sent"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/transactions/{id}/simulate-checkout

**Sandbox only: simulate the outcome of your card or Apple Pay payment**

Operation id: `simulateTransactionCheckout`

Sandbox keys only; on production this call answers `403 permission_denied` with `details.reason: sandbox_only` and nothing is changed. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key. Needs the payments grant on the transaction's route and that route enabled, like every payment call: otherwise `403 permission_denied` with `details.stage: payments` and its `reason`. Plays what happens next on one of your own card checkout or native Apple Pay transactions, as if the provider reported it, through the same rules as the provider's own reports, so you can build and test your payment screens without a card or an Apple Pay device. The provider is never called. `outcome`: `paid` (the user paid the transaction's own amount, buying the quoted crypto: `processing`), `failed` (the payment failed: `failed`), `delivered` (the crypto reached the user's wallet: `completed`, with `deliveredAmount` exactly the quoted `expectedDeliveredAmount`). The amounts are always the transaction's own: there is nothing to choose. The rule that a delivery must equal what the paid payment bought therefore always holds for simulations (both come from the quote): this tests your handling of each status, not the provider's numbers. The same rules as real payments apply: `failed` after `paid` puts the transaction in `manual_review`; the same outcome twice changes nothing; a final status never reopens. `delivered` while the transaction has no paid payment yet (never `paid`, or `failed` without `paid`) answers `409 invalid_state` with `details.reason: simulate_paid_first` and nothing is changed: simulate `paid` first, then `delivered`. A simulated delivery has no on-chain transfer, so `deliveryProof` stays `null`; GET /v1/transactions/{id} answers `simulated: true` on every simulated transaction. Only a transaction the provider has not reported anything about can be simulated (status `action_required`, the checkout not used, the Apple Pay payment not submitted): otherwise `409 invalid_state` with `reason: provider_activity`, and from then on only the provider's reports move it. Once simulated, the provider's reports never move it. A checkout whose window is over answers `409` with `reason: expired` while the transaction was not yet simulated (create a new quote and transaction); once it was simulated, its next outcomes are still taken after the window, under the same rules. Another product answers `403 permission_denied` with `reason: not_supported`. The same Idempotency-Key always answers from the first request and never simulates twice. Each key may send 10 at once, refilled at 10 per minute (`429 rate_limited` with `retry.afterMs` beyond that); refused requests do not count. Sandbox only: a native Apple Pay transaction whose quote said `simulated: true` (Rheon's sandbox fixed test rate) shows `simulated: true` from its creation, and can also be simulated after its Apple Pay token was submitted (`processing`), since nothing of it ever reaches the provider; its sheet's window still applies before the submit.

#### Parameters

- `id` (path, string, required): Transaction id (txn_...) from the Server response of your own POST /v1/transactions
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SimulateCheckoutRequest (see Schemas)

Example "Example: the user paid": The transaction moves to `processing`.

```json
{
  "outcome": "paid"
}
```

Example "Example: the crypto was delivered": After `paid`: the transaction moves to `completed` with the quoted amount and no delivery proof.

```json
{
  "outcome": "delivered"
}
```

#### Responses

**HTTP 200**: The simulated outcome was applied; `status` is the transaction's status right after it. Read the transaction with GET /v1/transactions/{id}.

Content type `application/json`.

Type: SimulateCheckoutResponse (see Schemas)

Example "Example: paid": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "simulationId": "csm_01m4c3p9z1e5g7h0j3k6m8n2q4",
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "outcome": "paid",
  "status": "processing",
  "simulated": true,
  "transactionUrl": "/v1/transactions/txn_01m3282zg0baezckbjjcdaby6z",
  "createdAt": "2026-10-12T12:30:00.000Z"
}
```

Example "Example: delivered": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "simulationId": "csm_01m4c3pb2f6h8j1k4m7n9p3r5s",
  "transactionId": "txn_01m3282zg0baezckbjjcdaby6z",
  "outcome": "delivered",
  "status": "completed",
  "simulated": true,
  "transactionUrl": "/v1/transactions/txn_01m3282zg0baezckbjjcdaby6z",
  "createdAt": "2026-10-12T12:31:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 409 invalid_state (the provider already reported on it)": Only the provider's own reports move this transaction. Nothing was changed.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "The provider already reported on this transaction (or its Apple Pay payment was sent), so only the provider's own reports move it. Nothing was changed.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6c",
    "details": {
      "reason": "provider_activity"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 409 invalid_state (`delivered` before `paid`)": The transaction has no paid payment yet: simulate `paid` first, then `delivered`. Nothing was changed.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This transaction has no paid payment yet: simulate `paid` first, then `delivered`. Nothing was changed.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6d",
    "details": {
      "reason": "simulate_paid_first"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Virtual accounts**: A dedicated IBAN per verified customer: every bank deposit is converted and delivered to their wallet.

### POST /v1/virtual-accounts

**Create a virtual account for a verified customer**

Operation id: `createVirtualAccount`

Needs the payments grant for the `virtual_account` route you name (`routeId` and its `provider` from GET /v1/config) and a verified customer. The chain and asset come from the route; you give the wallet. The account starts `provisioning`; the IBAN details appear when it is `active`. Every deposit to that IBAN becomes a deposit delivered to the wallet.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateVirtualAccountRequest (see Schemas)

Example "Example request (replace customerId)": Replace `routeId` with your `virtual_account` route, `customerId` with one of your own verified customers, and the wallet with theirs.

```json
{
  "provider": "due",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "reference": "user-42-main"
}
```

Example "Example request for a company (with walletProof)": A company sends the challenge it signed (POST /v1/virtual-accounts/wallet-challenges). A company may open any number of live accounts, one per proven wallet. Without `walletProof` a company answers `400 invalid_request` with `details.reason: wallet_proof_required`; an unknown, used or expired challenge, or one for another wallet or chain, `409 invalid_state` with `wallet_challenge_expired`; a signature that does not match `403 permission_denied` with `wallet_proof_unavailable`; a wallet already proven for another customer `409 invalid_state` with `wallet_bound_to_other_customer`. Nothing is created on any of them.

```json
{
  "provider": "due",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  },
  "walletProof": {
    "challengeId": "bwc_01m3282z0a1b2c3d4e5f6g7h8j",
    "signature": "0x5d99b6f7f6d1f73d1a26497f2b1c7d6f0a3c8f8e4c2e5a6b7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f61b"
  },
  "reference": "acme-eur-main"
}
```

#### Responses

**HTTP 201**: Created. Follow it with GET /v1/virtual-accounts/{id} using the id from the Server response.

Content type `application/json`.

Type: VirtualAccountResponse (see Schemas)

Example "Example: provisioning": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "provider": "due",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "state": "provisioning",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "receivingDetails": null,
  "reference": "user-42-main",
  "createdAt": "2026-09-24T12:02:40.000Z",
  "updatedAt": "2026-09-24T12:02:40.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 400 invalid_request (wallet_proof_required)": A company's virtual account needs `walletProof`: ask for a challenge with POST /v1/virtual-accounts/wallet-challenges, have the wallet sign it, and send both. Nothing was created.

```json
{
  "error": {
    "code": "invalid_request",
    "message": "A company's virtual account needs walletProof from POST /v1/virtual-accounts/wallet-challenges",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6d",
    "details": {
      "reason": "wallet_proof_required",
      "field": "walletProof"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 409 invalid_state (wallet_bound_to_other_customer)": This wallet is already proven for another customer; a proven wallet belongs to one company. Use another wallet. Nothing was created.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This wallet is already proven for another customer",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6e",
    "details": {
      "reason": "wallet_bound_to_other_customer",
      "field": "walletProof"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/virtual-accounts/wallet-challenges

**A company's wallet challenge (business customers)**

Operation id: `createWalletChallenge`

For a company (a customer onboarded with `company`) verified at the route's provider: the text its wallet signs (EIP-191 `personal_sign`) to prove it controls the wallet before its virtual account is opened. Send the signature as `walletProof` in POST /v1/virtual-accounts within 5 minutes; a challenge works once. The text names your partner, the environment, the customer, the chain and the wallet, and authorizes no payment or transfer. Only on EVM chains, and only for a key that signs messages itself (a contract wallet cannot). A person answers `400 invalid_request` with `details.reason: customer_type_mismatch`; an unverified company `422 identity_required`.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateWalletChallengeRequest (see Schemas)

Example "Example request (replace customerId)": Replace `routeId` with your `virtual_account` route, `customerId` with one of your verified companies, and the wallet with the company's own.

```json
{
  "provider": "due",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
  }
}
```

#### Responses

**HTTP 201**: The message to sign, its challenge id and when it expires.

Content type `application/json`.

Type: WalletChallengeResponse (see Schemas)

Example "Example: the text to sign": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "challengeId": "bwc_01m3282z0a1b2c3d4e5f6g7h8j",
  "message": "Rheon company wallet proof\nThis signature only proves that you control this wallet. It authorizes no payment or transfer.\nPartner: ptn_01m3282t0a1b2c3d4e5f6g7h8j\nEnvironment: sandbox\nCustomer: cus_01m3282x4v7c0m8h3n9k2q7f5e\nChain: base-sepolia\nWallet: 0x8ba1f109551bd432803012645ac136ddd64dba72\nNonce: 3f6c0b9e1d3a4c559f0e6a1b2c3d4e5f\nExpires: 2026-11-20T12:05:00.000Z\nChallenge: bwc_01m3282z0a1b2c3d4e5f6g7h8j",
  "expiresAt": "2026-11-20T12:05:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/virtual-accounts/{id}

**Virtual account state and receiving details**

Operation id: `getVirtualAccount`

Reads the stored state; the receiving IBAN is shown only while the account is `active`. An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Virtual account id (vac_...) from the Server response of your own POST /v1/virtual-accounts

#### Responses

**HTTP 200**: The virtual account as Rheon stores it now.

Content type `application/json`.

Type: VirtualAccountResponse (see Schemas)

Example "Example: active with its IBAN": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "provider": "due",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "state": "active",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "receivingDetails": {
    "iban": "IE73MODR99035504018387",
    "bic": "MODRIE22XXX",
    "accountHolder": "Example Payments EOOD",
    "schema": "bank_sepa"
  },
  "reference": "user-42-main",
  "createdAt": "2026-09-24T12:02:40.000Z",
  "updatedAt": "2026-09-24T12:02:41.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/virtual-accounts/{id}/close

**Close a company's virtual account (sandbox)**

Operation id: `closeVirtualAccount`

Sandbox keys only for now (production answers `403 permission_denied`, `details.reason` `virtual_account_close_sandbox_only`), and only for a company's account (a person's answers `403 permission_denied`, `virtual_account_close_not_offered`). No body. Answers `202` with the account and `close.state` `requested`: from then on `receivingDetails` are no longer shown, and the provider is asked in the background. The account turns `inactive` once the provider shows it closed; the company can then open a new account, for example for another wallet. `close.state` `refused` means the provider does not close this account: it stays active and its details are shown again. A second request answers the same account and asks nothing. Money can still arrive on a closed IBAN: it is recorded and delivered as any deposit, and Rheon reviews it. An account not open at the provider yet answers `409 invalid_state`, `virtual_account_not_ready`. An id that does not exist, or that belongs to another partner or environment, answers the same 404 not_found.

#### Parameters

- `id` (path, string, required): Virtual account id (vac_...) from the Server response of your own POST /v1/virtual-accounts
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 202**: Accepted. Follow it with GET /v1/virtual-accounts/{id}.

Content type `application/json`.

Type: VirtualAccountResponse (see Schemas)

Example "Example: close asked, the provider is being contacted": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "provider": "due",
  "routeId": "rte_01m3282v8m7x2c5b1n0q3r6s8t",
  "state": "active",
  "destination": {
    "walletAddress": "0x8ba1f109551bD432803012645Ac136ddd64DBA72",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "receivingDetails": null,
  "reference": "company-7-eur",
  "close": {
    "state": "requested",
    "requestedAt": "2026-11-21T07:10:00.000Z",
    "reason": null
  },
  "createdAt": "2026-11-20T16:09:20.000Z",
  "updatedAt": "2026-11-21T07:10:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/virtual-accounts/{id}/transactions

**Deposits received on a virtual account**

Operation id: `listVirtualAccountDeposits`

Every bank deposit on the account, newest first, one page at a time. Only `funded` means the crypto was delivered to the wallet. Follow `nextCursor` until it is null (`hasMore` false). Paging walks the records: the status of a deposit already read can still change (read pending ones again), and deposits that arrive later appear on the first page (start again from it to find them).

#### Parameters

- `id` (path, string, required): Virtual account id (vac_...) from the Server response of your own POST /v1/virtual-accounts
- `limit` (query, integer, optional, min 1, max 100, default `50`): Deposits per page, 1 to 100; 50 when omitted.
- `cursor` (query, string, optional): `nextCursor` of the previous page of this same list. A cursor of another list, account or key answers 400 invalid_request with `reason` invalid_cursor.

#### Responses

**HTTP 200**: One page of deposits, newest first.

Content type `application/json`.

Type: DepositListResponse (see Schemas)

Example "Example: the last page, one processing and one funded deposit": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "items": [
    {
      "depositId": "txn_01m32b8d2e4f6g8h0j2k4m6n8p",
      "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
      "status": "processing",
      "receivedAmount": {
        "amount": "35.50",
        "asset": {
          "code": "EUR"
        }
      },
      "deliveredAmount": null,
      "totalFee": {
        "amount": "1.08",
        "asset": {
          "code": "EUR"
        }
      },
      "providerReference": "tf_2hJwwVQwtzhSx6",
      "senderReference": "INV-2026-0042",
      "failureReason": null,
      "createdAt": "2026-09-24T12:02:52.000Z",
      "updatedAt": "2026-09-24T12:02:53.000Z"
    },
    {
      "depositId": "txn_01m32b8c5d7e9f1g3h5j7k9m1n",
      "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
      "status": "funded",
      "receivedAmount": {
        "amount": "20.00",
        "asset": {
          "code": "EUR"
        }
      },
      "deliveredAmount": {
        "amount": "21.750049",
        "asset": {
          "code": "USDC",
          "chain": "base-sepolia",
          "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
        }
      },
      "totalFee": {
        "amount": "1.00",
        "asset": {
          "code": "EUR"
        }
      },
      "providerReference": "tf_2hJwwVVshE1rtb",
      "senderReference": null,
      "failureReason": null,
      "createdAt": "2026-09-24T12:02:50.000Z",
      "updatedAt": "2026-09-24T12:03:05.000Z"
    }
  ],
  "nextCursor": null,
  "hasMore": false
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/virtual-accounts/{id}/simulate-deposit

**Sandbox only: send a test deposit to your virtual account**

Operation id: `simulateVirtualAccountDeposit`

Sandbox keys only; on production this call answers `403 permission_denied` with `details.reason: sandbox_only` and nothing is sent. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key. Needs the payments grant on the account's route and that route enabled, like every payment call: otherwise `403 permission_denied` with `details.stage: payments` and its `reason` (`not_enabled`, `temporarily_unavailable` or `not_supported`). Asks the provider's sandbox to send a test bank transfer of `amount` in `currency` to the IBAN of one of your own `active` virtual accounts, as the user's bank would. `currency` must be the account's own (EUR for a SEPA account): another one answers `400 invalid_request` with `details.reason: currency_mismatch`. `amount` is a positive decimal string with at most the currency's decimals, up to 100000 (otherwise `400`, `reason: amount_invalid`). The answer `202` only says the provider's sandbox accepted the transfer. This call never creates a deposit: the deposit appears in GET /v1/virtual-accounts/{id}/transactions once the provider reports it, exactly like a real one (usually within a few minutes), and only `funded` means delivered to the wallet. The transfer's `reference` is the `simulationId`. The same Idempotency-Key always answers from the first attempt and never sends a second transfer; a new key is a new test deposit. One simulation per account at a time: while one is still with the provider the answer is `409 invalid_state` with `reason: simulation_in_progress` and `retry.safe: true`. Each key may send 10 at once, refilled at 10 per minute (`429 rate_limited` with `retry.afterMs` beyond that); refused requests do not count. An account that is not `active` answers `409 invalid_state` (`reason: not_active`). When the provider's sandbox refuses the transfer the answer is `502 upstream_error` with `reason: provider_rejected` (nothing was deposited); when it gives no clear answer, `502` with `reason: outcome_unknown` (the deposit may still arrive: read the deposits before sending another one with a new key).

#### Parameters

- `id` (path, string, required): Virtual account id (vac_...) from the Server response of your own POST /v1/virtual-accounts
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SimulateDepositRequest (see Schemas)

Example "Example request": 25.00 EUR to the account's own IBAN. Use your account's own currency.

```json
{
  "amount": "25.00",
  "currency": "EUR"
}
```

#### Responses

**HTTP 202**: The provider's sandbox accepted the test transfer. Follow the deposit with GET /v1/virtual-accounts/{id}/transactions.

Content type `application/json`.

Type: SimulateDepositResponse (see Schemas)

Example "Example: sent": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "simulationId": "sba_01m4b2k7x9c3d5f8g1h4j6k0m2",
  "virtualAccountId": "vac_01m32b7q3k9d2x8w4r6t1y5z0a",
  "status": "sent",
  "amount": {
    "amount": "25.00",
    "asset": {
      "code": "EUR"
    }
  },
  "reference": "sba_01m4b2k7x9c3d5f8g1h4j6k0m2",
  "depositsUrl": "/v1/virtual-accounts/vac_01m32b7q3k9d2x8w4r6t1y5z0a/transactions",
  "createdAt": "2026-10-08T12:30:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (a production key)": Test deposits exist only in the sandbox. Nothing was sent.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "Simulated deposits exist only in the sandbox: use a sandbox key. Nothing was sent.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 502 upstream_error (no clear answer from the provider's sandbox)": The deposit may still arrive. The same key answers the same; read the deposits before sending another one with a new key.

```json
{
  "error": {
    "code": "upstream_error",
    "message": "The provider's sandbox gave no clear answer, so the deposit may still arrive. Read GET /v1/virtual-accounts/{id}/transactions before sending another one with a new Idempotency-Key.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "outcome_unknown",
      "simulationId": "sba_01m4b2k7x9c3d5f8g1h4j6k0m2"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Bridge**: Crypto to crypto between networks (not offered yet): several providers are compared per transfer and the user's wallet signs the selected plan. No customer and no KYC.

### POST /v1/bridge/transfers

**Compare the route's providers and freeze one plan**

Operation id: `createBridgeTransfer`

Switched on per partner: your bridge routes are in GET /v1/config `bridgeRoutes` once Rheon sets one up for you. Name a bridge `routeId` from GET /v1/config (`bridgeRoutes`) and an optional `preference`, never a provider. Rheon asks every provider of the route that is on, in parallel, ranks their quotes by the guaranteed minimum delivered (`best_rate`) or the stated time (`fastest`), asks the selected one for an executable quote and answers ONE plan of unsigned wallet steps, checked against the provider's pinned contracts and your request. Your user's wallet signs; Rheon never signs and never holds funds. No customer and no KYC. A transfer whose provider answer was lost shows `unknown` until Rheon looks it up: it then shows the plan, or `expired` with `nextAction` `create_new_transfer`; it is never created twice.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateBridgeTransferRequest (see Schemas)

Example "Example: 100 USDC across networks": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01kbridge0000000000000000",
  "from": {
    "code": "USDC",
    "chain": "base-sepolia"
  },
  "to": {
    "code": "USDC",
    "chain": "ethereum-sepolia"
  },
  "sourceAmount": "100.00",
  "sourceAddress": "0x1111111111111111111111111111111111111111",
  "destinationAddress": "0x2222222222222222222222222222222222222222",
  "preference": "best_rate"
}
```

#### Responses

**HTTP 201**: The transfer: its plan to sign, or why it ended

Content type `application/json`.

Type: BridgeTransferResponse (see Schemas)

Example "Example: no plan could be confirmed": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "transferId": "brt_01kbridgetransfer00000000",
  "routeId": "rte_01kbridge0000000000000000",
  "status": "expired",
  "policy": "best_rate",
  "sourceAmount": {
    "amount": "100.000000",
    "asset": {
      "code": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25F95273291F9108A500844050A43bc5f42d74F"
    }
  },
  "sourceAddress": "0x1111111111111111111111111111111111111111",
  "destination": {
    "asset": {
      "code": "USDC",
      "chain": "ethereum-sepolia",
      "contract": "0x04aA5387F595ED1377b807116fA8E112ba03aa23"
    },
    "address": "0x2222222222222222222222222222222222222222"
  },
  "pair": {
    "from": {
      "symbol": "USDC",
      "chain": "base-sepolia",
      "contract": "0xd25f95273291f9108a500844050a43bc5f42d74f",
      "decimals": 6
    },
    "to": {
      "symbol": "USDC",
      "chain": "ethereum-sepolia",
      "contract": "0x04aa5387f595ed1377b807116fa8e112ba03aa23",
      "decimals": 6
    }
  },
  "quote": null,
  "steps": null,
  "funding": null,
  "submission": null,
  "delivery": null,
  "endReason": "not_recovered",
  "nextAction": "create_new_transfer",
  "createdAt": "2026-11-26T12:00:00.000Z",
  "updatedAt": "2026-11-26T12:00:01.000Z",
  "statusUrl": "/v1/bridge/transfers/brt_01kbridgetransfer00000000"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/bridge/transfers/{id}/submission

**Bind what the wallet produced for the plan**

Operation id: `submitBridgeTransfer`

Send once the wallet broadcast the plan's source transaction (`source_transaction`) or signed its order (`signature`, handed to the provider once). `chain` and `sender` must be the plan's source chain and source address. A plan whose time ran out takes no submission (409 `invalid_state`, `plan_expired`): create a new transfer. One submission per transfer and per source transaction.

#### Parameters

- `id` (path, string, required): Bridge transfer id (brt_...) from the Server response of your own POST /v1/bridge/transfers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SubmitBridgeTransferRequest (see Schemas)

Example "Example: a broadcast transaction": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "kind": "source_transaction",
  "chain": "base-sepolia",
  "sender": "0x1111111111111111111111111111111111111111",
  "txHash": "0x3333333333333333333333333333333333333333333333333333333333333333"
}
```

#### Responses

**HTTP 200**: The transfer after the submission

Content type `application/json`.

Type: BridgeTransferResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (bridge transfer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/bridge/transfers/{id}/refresh

**Get a fresh copy of the plan's wallet steps**

Operation id: `refreshBridgeTransfer`

Call right before the wallet signs. A Solana transaction lands only within about a minute of its recent blockhash, while the plan's price holds until `quote.expiresAt`; this answers the same plan with its `steps` re-issued for signing now (the same transaction on a recent blockhash). Amounts, addresses, fees and instructions never change, and of all the copies handed out at most one can ever move money. A plan whose steps do not age (EVM) answers unchanged. No body; send a new Idempotency-Key on every refresh (a replay returns the first copy, its blockhash already old). Only while `awaiting_signature` with no submission and time left (409 `invalid_state`: `not_awaiting_signature`, `plan_expired`); when no fresh copy can be made now, 502 `upstream_error`: retry, never sign an old copy past its minute. Every refresh also reads the source wallet again (`funding`): when `funding.enough` is false the send would fail on chain (`short`: `token`, or `gas`: on EVM less of the chain's coin than the plan's calls send as value, such as a provider's fixed fee per order; on Tron a contract call with no TRX and no free energy; on Solana less SOL than the transactions' fees plus a fee the provider charges in SOL, the quote's `extraCost.paid`), so stop before the wallet signs; null means it could not be read now, or on EVM that the wallet holds exactly the calls' value and nothing for gas, which a paymaster may still pay.

#### Parameters

- `id` (path, string, required): Bridge transfer id (brt_...) from the Server response of your own POST /v1/bridge/transfers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: The transfer with its steps re-issued

Content type `application/json`.

Type: BridgeTransferResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (bridge transfer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/bridge/transfers/{id}

**Read a bridge transfer**

Operation id: `getBridgeTransfer`

The transfer as Rheon holds it now: its status, the frozen plan (steps only while `awaiting_signature`), the submission, for a `completed` transfer the `delivery` read on the destination chain, and for an ended transfer `endReason`. Never calls a provider: after the submission Rheon reads the provider's status itself about every minute.

#### Parameters

- `id` (path, string, required): Bridge transfer id (brt_...) from the Server response of your own POST /v1/bridge/transfers

#### Responses

**HTTP 200**: The transfer

Content type `application/json`.

Type: BridgeTransferResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (bridge transfer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/bridge/routes/{id}/quotes

**Every provider's price for one transfer, to pick fastest or cheapest**

Operation id: `listBridgeRouteQuotes`

Asks every provider of the route in parallel for an indicative price of this transfer and answers each one that priced it, best first by the policy (`preference`, else the route's default). `cheapest` marks the highest guaranteed minimum (`minDeliveredAmount`), `fastest` the shortest known time (none when no provider states one); both ignore the policy. Send a route's `option` back as POST /v1/bridge/transfers `option` to have only that provider plan the transfer: when it no longer quotes, the transfer ends `no_quote`, never with another provider. A read: nothing is stored or reserved, and the prices are indicative (the create asks again). No provider pricing it is a 200 with an empty `routes`. The two wallets go in the `Source-Address` and `Destination-Address` headers, never in the URL. The same checks as the create answer 400 (pair, addresses, a missing header, a wallet in the URL: `address_in_url`), 403 (route off) and 404.

#### Parameters

- `id` (path, string, required): A bridge route id (rte_...) from GET /v1/config (`bridgeRoutes`, or `bridgeCatalogues` for an open route)
- `fromCode` (query, string, required, max length 40): The source token's symbol, as `from.code`.
- `fromChain` (query, string, required, max length 40): The source chain, as `from.chain`.
- `fromContract` (query, string, optional, max length 128): The source token's contract, as `from.contract` (an open route).
- `toCode` (query, string, required, max length 40): The destination token's symbol, as `to.code`.
- `toChain` (query, string, required, max length 40): The destination chain, as `to.chain`.
- `toContract` (query, string, optional, max length 128): The destination token's contract, as `to.contract` (an open route).
- `sourceAmount` (query, string, required): The amount the user sends, a decimal string.
- `preference` (query, string, optional, one of `best_rate`, `fastest`): `best_rate` or `fastest`; the route's default when omitted.
- `Source-Address` (header, string, required, min length 1, max length 128): The wallet that sends, as the transfer's `sourceAddress`. Sent as a header so the user's wallet stays out of URLs that proxies and logs keep.
- `Destination-Address` (header, string, required, min length 1, max length 128): Where the destination token is delivered, as the transfer's `destinationAddress`. A header, like `Source-Address`.

#### Responses

**HTTP 200**: Every provider's route, best first

Content type `application/json`.

Type: BridgeRouteQuotesResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (bridge route)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/bridge/routes/{id}/chains

**The chains an open bridge route offers**

Operation id: `listBridgeRouteChains`

For a route in GET /v1/config `bridgeCatalogues` (an open route: any token on any offered chain, limits in USD). Each chain says whether it can be a transfer's source, destination or both; `chain` is what `from.chain` and `to.chain` take. A sandbox route offers testnets only. A fixed route in `bridgeRoutes` has no catalogue and answers 404 not_found, the same as an id your key cannot see. Never promises a transfer: POST /v1/bridge/transfers still asks the provider and answers 400 `pair_not_offered` for a pair it cannot route now.

#### Parameters

- `id` (path, string, required): A bridge route id (rte_...) from GET /v1/config (`bridgeRoutes`, or `bridgeCatalogues` for an open route)

#### Responses

**HTTP 200**: The route's chains

Content type `application/json`.

Type: BridgeCatalogueChainsResponse (see Schemas)

Example "Example: two sandbox testnets": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "chains": [
    {
      "chain": "ethereum-sepolia",
      "chainName": "Ethereum Sepolia",
      "chainFamily": "evm",
      "evmChainId": 11155111,
      "nativeSymbol": "ETH",
      "source": true,
      "destination": true,
      "swap": true
    },
    {
      "chain": "base-sepolia",
      "chainName": "Base Sepolia",
      "chainFamily": "evm",
      "evmChainId": 84532,
      "nativeSymbol": "ETH",
      "source": true,
      "destination": true,
      "swap": true
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (bridge route)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/bridge/routes/{id}/tokens

**The tokens of one chain of an open bridge route**

Operation id: `listBridgeRouteTokens`

The tokens one chain of the route offers on one side, in the provider's order. Name a token in POST /v1/bridge/transfers by `chain` and `contract` (`native` for the chain's own coin) with its `symbol` as `code`. A source token always has a USD price (`priceUsd`), by which the route's USD limits are counted; a destination is never the chain's native coin or its wrapped coin. Rheon keeps each chain's list for up to an hour. A chain the route does not offer on that side, or a provider that cannot answer now, gives an empty list.

#### Parameters

- `id` (path, string, required): A bridge route id (rte_...) from GET /v1/config (`bridgeRoutes`, or `bridgeCatalogues` for an open route)
- `chain` (query, string, required, max length 40): A `chain` from GET /v1/bridge/routes/{id}/chains.
- `side` (query, string, required, one of `source`, `destination`): `source` (what the user sends) or `destination` (what the user receives).
- `search` (query, string, optional, max length 100): Matches the symbol or name, in any case, or the exact contract.
- `limit` (query, integer, optional, min 1, max 200, default `50`): Tokens to answer, 1 to 200; 50 when omitted.

#### Responses

**HTTP 200**: The chain's tokens on that side

Content type `application/json`.

Type: BridgeCatalogueTokensResponse (see Schemas)

Example "Example: source tokens on a testnet": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "tokens": [
    {
      "symbol": "ETH",
      "name": "ETH",
      "chain": "ethereum-sepolia",
      "chainName": "Ethereum Sepolia",
      "chainFamily": "evm",
      "contract": "native",
      "decimals": 18,
      "priceUsd": "1644.9"
    },
    {
      "symbol": "USDC",
      "name": "USD Coin",
      "chain": "ethereum-sepolia",
      "chainName": "Ethereum Sepolia",
      "chainFamily": "evm",
      "contract": "0x1c7d4b196cb0c7b01d743fbc6116a902379c7238",
      "decimals": 6,
      "priceUsd": "0.9998128282"
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (bridge route)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Cards**: Card issuing (not offered yet): a card the provider issues to your user, spending from the user's own wallet through a spending approval the wallet signs. Rheon holds no money, no card number and no cardholder contact.

### POST /v1/customers/{id}/cardholder

**Open the customer's cardholder at the card provider**

Operation id: `openCardholder`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed. Opening is asynchronous: the answer is the cardholder in `opening`; the email and phone go to the provider once and Rheon keeps neither. A second call for a cardholder that exists answers it as it is.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: OpenCardholderRequest (see Schemas)

Example "Example: open a cardholder": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "contact": {
    "email": "cardholder@example.com",
    "phone": "+4915112345678"
  }
}
```

#### Responses

**HTTP 202**: The cardholder

Content type `application/json`.

Type: CardholderResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (customer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/customers/{id}/cardholder

**Read the cardholder and its one next step**

Operation id: `getCardholder`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `routeId` (query, string, required): The card issuing route.

#### Responses

**HTTP 200**: The cardholder

Content type `application/json`.

Type: CardholderResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (customer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/cardholder/verification-session

**A token for the provider's verification SDK**

Operation id: `startCardholderVerification`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CardholderRouteRequest (see Schemas)

Example "Example: the card issuing route": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r"
}
```

#### Responses

**HTTP 200**: Short-lived; never kept by Rheon, not replayed

Content type `application/json`.

Type: VerificationSessionResponse (see Schemas)

Example "Example: a session (not a working token)": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "sdk": "sumsub_websdk",
  "token": "_act-sbx-example-not-a-token",
  "expiresAt": "2026-12-11T10:10:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (customer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/cardholder/share

**Share a verification the user passed elsewhere**

Operation id: `shareCardholderVerification`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: ShareCardholderVerificationRequest (see Schemas)

Example "Example: a share token (not a working one)": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "shareToken": "_act-sbx-example-share-token"
}
```

Example "Example: Rheon's own verification of the person (sandbox; the person is `verified` in the customer's `kyc`)": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "provider": "rheon"
}
```

#### Responses

**HTTP 200**: The cardholder after the share

Content type `application/json`.

Type: CardholderResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (customer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/customers/{id}/cardholder/wallets

**Link the user's wallet to the cardholder**

Operation id: `linkCardholderWallet`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Customer id (cus_...) from the Server response of your own POST /v1/customers; ids in examples are not stored customers
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: LinkCardholderWalletRequest (see Schemas)

Example "Example: the user's wallet": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "address": "0x8ba1f109551bD432803012645Ac136ddd64DBA72"
}
```

#### Responses

**HTTP 200**: The cardholder with the wallet

Content type `application/json`.

Type: CardholderResponse (see Schemas)

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (customer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/card-routes/{id}/spending-approval

**What the wallet approves**

Operation id: `getSpendingApproval`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): A card issuing route id (rte_...) from GET /v1/config (product `card_issuing`)

#### Responses

**HTTP 200**: The chain, token and spender of `approve(spender, amount)`

Content type `application/json`.

Type: SpendingApprovalResponse (see Schemas)

Example "Example: USDC on Arbitrum Sepolia": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "asset": {
    "code": "USDC",
    "chain": "arbitrum-sepolia",
    "contract": "0x75faf114eafb1BDbe2F0316DF893fd58CE46AA4d"
  },
  "chainId": "421614",
  "tokenContract": "0x119623a0841af21dbcd75ba8b827c0fc0b55cbe2",
  "spender": "0x0000000000000000000000000000000000c0de01"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards

**Issue a card**

Operation id: `createCard`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateCardRequest (see Schemas)

Example "Example: a card on the route's currency": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r"
}
```

#### Responses

**HTTP 202**: The card, issuing

Content type `application/json`.

Type: CardResponse (see Schemas)

Example "Example: issuing": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "currency": "EUR",
  "state": "issuing",
  "blockedBy": null,
  "scheme": null,
  "last4": null,
  "expiryMonth": null,
  "expiryYear": null,
  "replacedCardId": null,
  "version": 1,
  "createdAt": "2026-12-11T10:30:00.000Z",
  "updatedAt": "2026-12-11T10:30:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (a route id your key cannot see)": A `routeId` that is not one of your key's routes in GET /v1/config: `details.reason` is `unknown_route`. Use a `routeId` from GET /v1/config, never one copied from these examples. A route id that does not exist and one that belongs to another partner or environment both answer this same 404, so a response never reveals another partner's routes. An unknown URL path is a different 404 (`Route not found`, no `details`).

```json
{
  "error": {
    "code": "not_found",
    "message": "Unknown routeId: it is not one of your routes. Use a routeId from GET /v1/config",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "unknown_route"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "fix_request"
    }
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/cards

**A customer's cards, newest first**

Operation id: `listCards`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `customerId` (query, string, required): The customer.
- `limit` (query, integer, optional, min 1, max 100, default `50`): Cards to answer, 1 to 100; 50 when omitted.
- `cursor` (query, string, optional): The `nextCursor` of the previous page.

#### Responses

**HTTP 200**: The cards

Content type `application/json`.

Type: CardListResponse (see Schemas)

Example "Example: one card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "items": [
    {
      "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
      "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
      "currency": "EUR",
      "state": "active",
      "blockedBy": null,
      "scheme": "visa",
      "last4": "4242",
      "expiryMonth": 12,
      "expiryYear": 2029,
      "replacedCardId": null,
      "version": 2,
      "createdAt": "2026-12-11T10:30:00.000Z",
      "updatedAt": "2026-12-11T10:31:00.000Z"
    }
  ],
  "nextCursor": null,
  "hasMore": false
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (customer)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/cards/{id}

**Read a card**

Operation id: `getCard`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards

#### Responses

**HTTP 200**: The card

Content type `application/json`.

Type: CardResponse (see Schemas)

Example "Example: an active card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "currency": "EUR",
  "state": "active",
  "blockedBy": null,
  "scheme": "visa",
  "last4": "4242",
  "expiryMonth": 12,
  "expiryYear": 2029,
  "replacedCardId": null,
  "version": 2,
  "createdAt": "2026-12-11T10:30:00.000Z",
  "updatedAt": "2026-12-11T10:31:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards/{id}/freeze

**Freeze a card**

Operation id: `freezeCard`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: The card after the change

Content type `application/json`.

Type: CardResponse (see Schemas)

Example "Example: an active card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "currency": "EUR",
  "state": "active",
  "blockedBy": null,
  "scheme": "visa",
  "last4": "4242",
  "expiryMonth": 12,
  "expiryYear": 2029,
  "replacedCardId": null,
  "version": 2,
  "createdAt": "2026-12-11T10:30:00.000Z",
  "updatedAt": "2026-12-11T10:31:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards/{id}/unfreeze

**Unfreeze a card**

Operation id: `unfreezeCard`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: The card after the change

Content type `application/json`.

Type: CardResponse (see Schemas)

Example "Example: an active card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "currency": "EUR",
  "state": "active",
  "blockedBy": null,
  "scheme": "visa",
  "last4": "4242",
  "expiryMonth": 12,
  "expiryYear": 2029,
  "replacedCardId": null,
  "version": 2,
  "createdAt": "2026-12-11T10:30:00.000Z",
  "updatedAt": "2026-12-11T10:31:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards/{id}/close

**Close a card**

Operation id: `closeCard`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed. Closing is final.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: The card after the change

Content type `application/json`.

Type: CardResponse (see Schemas)

Example "Example: an active card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "currency": "EUR",
  "state": "active",
  "blockedBy": null,
  "scheme": "visa",
  "last4": "4242",
  "expiryMonth": 12,
  "expiryYear": 2029,
  "replacedCardId": null,
  "version": 2,
  "createdAt": "2026-12-11T10:30:00.000Z",
  "updatedAt": "2026-12-11T10:31:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards/{id}/replace

**Replace a card: the old one closes**

Operation id: `replaceCard`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: ReplaceCardRequest (see Schemas)

Example "Example: keep the number": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "keepNumber": true
}
```

#### Responses

**HTTP 200**: The new card

Content type `application/json`.

Type: CardResponse (see Schemas)

Example "Example: an active card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "customerId": "cus_01m3282x4v7c0m8h3n9k2q7f5e",
  "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5r",
  "currency": "EUR",
  "state": "active",
  "blockedBy": null,
  "scheme": "visa",
  "last4": "4242",
  "expiryMonth": 12,
  "expiryYear": 2029,
  "replacedCardId": null,
  "version": 2,
  "createdAt": "2026-12-11T10:30:00.000Z",
  "updatedAt": "2026-12-11T10:31:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards/{id}/details-page

**The provider's one-time page with the full card details**

Operation id: `getCardDetailsPage`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: Single use; never kept by Rheon, not replayed

Content type `application/json`.

Type: CardDetailsPageResponse (see Schemas)

Example "Example: a page link": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "url": "https://cards.provider.example/details/one-time-page"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/cards/{id}/limits

**The card's spending limits**

Operation id: `getCardLimits`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards

#### Responses

**HTTP 200**: The provider's, yours and the ones in effect

Content type `application/json`.

Type: CardLimitsResponse (see Schemas)

Example "Example: limits": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "provider": [
    {
      "scope": "all",
      "period": "day",
      "amount": "5000.00"
    }
  ],
  "partner": [
    {
      "scope": "purchases",
      "period": "per_payment",
      "amount": "250.00"
    }
  ],
  "effective": [
    {
      "scope": "all",
      "period": "day",
      "amount": "5000.00"
    },
    {
      "scope": "purchases",
      "period": "per_payment",
      "amount": "250.00"
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### PATCH /v1/cards/{id}/limits

**Set or remove your limits on a card**

Operation id: `setCardLimits`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards

#### Request body

Required.

Content type `application/json`.

Type: SetCardLimitsRequest (see Schemas)

Example "Example: set one, remove one": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "limits": [
    {
      "scope": "purchases",
      "period": "per_payment",
      "amount": "250.00"
    },
    {
      "scope": "cash_withdrawals",
      "period": "day",
      "amount": null
    }
  ]
}
```

#### Responses

**HTTP 200**: The limits after the change

Content type `application/json`.

Type: CardLimitsResponse (see Schemas)

Example "Example: limits": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "provider": [
    {
      "scope": "all",
      "period": "day",
      "amount": "5000.00"
    }
  ],
  "partner": [
    {
      "scope": "purchases",
      "period": "per_payment",
      "amount": "250.00"
    }
  ],
  "effective": [
    {
      "scope": "all",
      "period": "day",
      "amount": "5000.00"
    },
    {
      "scope": "purchases",
      "period": "per_payment",
      "amount": "250.00"
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/cards/{id}/payments

**The card's payments as Rheon stored them**

Operation id: `listCardPayments`

Rheon switches card issuing on for each partner. Name a card issuing `routeId` from GET /v1/config (product `card_issuing`). A route that is off refuses every call as the payments gate does (403 `permission_denied`); nothing is stored and no provider is called. Your user's money stays in their own wallet: the wallet approves the provider to spend it (`approve(spender, amount)`) and the provider debits it per card payment. Rheon reads the provider back about every minute; partner webhooks `customer.cardholder.updated`, `card.updated` and `card.payment.updated` say when something changed.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `limit` (query, integer, optional, min 1, max 100, default `50`): Payments to answer, 1 to 100; 50 when omitted.
- `cursor` (query, string, optional): The `nextCursor` of the previous page.

#### Responses

**HTTP 200**: The payments, newest first

Content type `application/json`.

Type: CardPaymentListResponse (see Schemas)

Example "Example: a purchase": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "items": [
    {
      "cardPaymentId": "cpm_01m3283b1b2c3d4e5f6g7h8j9k",
      "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
      "kind": "purchase",
      "state": "completed",
      "amount": "-12.50",
      "currency": "EUR",
      "originalAmount": null,
      "originalCurrency": null,
      "merchantName": "Example Coffee",
      "merchantCountry": "DE",
      "declineReason": null,
      "occurredAt": "2026-12-11T11:00:00.000Z",
      "version": 2,
      "updatedAt": "2026-12-11T11:05:00.000Z"
    }
  ],
  "nextCursor": null,
  "hasMore": false
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/cards/{id}/simulate-payment

**Sandbox only: make a test payment on your card**

Operation id: `simulateCardPayment`

Sandbox keys only; on production this call answers `403 permission_denied` with `details.reason: sandbox_only` and nothing is stored. The card must be `active` (`409 invalid_state`, `card_not_active` otherwise) and its card issuing route switched on. Makes one test purchase at a test merchant, `completed` or `declined` as you choose, so you can build and test your payment list, your webhook and your decline screen. It shows at once in GET /v1/cards/{id}/payments with `simulated: true` and sends `card.payment.updated`, like any card payment. You choose the outcome: the wallet's balance, its spending approval and the card's limits are not checked, and no money or test token moves. `amount` is positive, in the card's currency; the payment shows it negative, as a debit. For a purchase in another currency send `originalAmount` and `originalCurrency` too; Rheon converts nothing. A declined payment carries `declineReason: insufficient_funds`. The card provider is never called, so the payment does not exist in its own records. The same Idempotency-Key always answers from the first request and never makes a second payment. Each key may send 10 at once, refilled at 10 per minute (`429 rate_limited` with `retry.afterMs` beyond that); refused requests do not count.

#### Parameters

- `id` (path, string, required): Card id (crd_...) from the Server response of your own POST /v1/cards
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: SimulateCardPaymentRequest (see Schemas)

Example "Example: a purchase that goes through": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "outcome": "completed",
  "amount": "10.00"
}
```

Example "Example: a declined purchase": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "outcome": "declined",
  "amount": "60.00"
}
```

Example "Example: a purchase in USD on a EUR card": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "outcome": "completed",
  "amount": "8.60",
  "originalAmount": "10.00",
  "originalCurrency": "USD"
}
```

#### Responses

**HTTP 201**: The test payment, as GET /v1/cards/{id}/payments lists it

Content type `application/json`.

Type: CardPaymentResponse (see Schemas)

Example "Example: completed": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardPaymentId": "cpm_01m3283c1b2c3d4e5f6g7h8j9k",
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "kind": "purchase",
  "state": "completed",
  "amount": "-10.00",
  "currency": "EUR",
  "originalAmount": null,
  "originalCurrency": null,
  "merchantName": "Test merchant",
  "merchantCountry": "DE",
  "declineReason": null,
  "simulated": true,
  "occurredAt": "2026-12-31T20:00:00.000Z",
  "version": 1,
  "updatedAt": "2026-12-31T20:00:00.000Z"
}
```

Example "Example: declined": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "cardPaymentId": "cpm_01m3283d1b2c3d4e5f6g7h8j9k",
  "cardId": "crd_01m3283a1b2c3d4e5f6g7h8j9k",
  "kind": "purchase",
  "state": "declined",
  "amount": "-60.00",
  "currency": "EUR",
  "originalAmount": null,
  "originalCurrency": null,
  "merchantName": "Test merchant",
  "merchantCountry": "DE",
  "declineReason": "insufficient_funds",
  "simulated": true,
  "occurredAt": "2026-12-31T20:00:00.000Z",
  "version": 1,
  "updatedAt": "2026-12-31T20:00:00.000Z"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (card)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied": The stage is not available on this route for your key: `details.reason` is `not_enabled`, `temporarily_unavailable` or `not_supported`, as GET /v1/config shows it. Nothing was created.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "This route is not available for pricing",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "stage": "pricing",
      "reason": "not_enabled",
      "routeId": "rte_01m3282v8k3q0d6f2g7h9j4k5m"
    }
  }
}
```

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

Group: **Webhooks**: Signed notices that one of your resources changed, on sandbox and production keys; the resource's GET stays the evidence.

### POST /v1/webhook-endpoints

**Register your webhook endpoint**

Operation id: `createWebhookEndpoint`

Sandbox and production keys. One endpoint per key's partner and environment; a second answers `409 invalid_state` with `details.reason: webhook_endpoint_exists` (delete the first). `url` must be `https://` on port 443 with a host name (no IP address, no user or password) whose every address is public; otherwise `400 invalid_request` with `details.reason: webhook_url_invalid`. The answer carries `signingKey.secret` once (a same-key retry shows it again); keep it on your server. From then on Rheon POSTs a JSON event for every change of your transactions, deposits, virtual accounts and customer identities: `{eventId, type, environment, createdAt, data: {resourceType, resourceId, version, virtualAccountId?, target?}}`. Events carry ids and a version only: read the resource with its GET for the facts. Each delivery has the headers `Rheon-Event-Id`, `Rheon-Key-Id` and `Rheon-Signature: t=<unix seconds>,v1=<hex>`, where v1 is HMAC-SHA256 of `<t>.<raw body>` keyed with the secret's text; check it and the time before trusting the body. Answer 2xx within 10 seconds. Anything else is retried after 1, 5 and 30 minutes, 2, 6, 12 and 24 hours, then the delivery is `failed`. Events may arrive more than once and out of order: deduplicate on `eventId` and keep the highest `version` per resource. Rheon never follows a redirect and checks the host's addresses again at every delivery.

#### Parameters

- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Request body

Required.

Content type `application/json`.

Type: CreateWebhookEndpointRequest (see Schemas)

Example "Example request": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "url": "https://hooks.partner.example/rheon"
}
```

#### Responses

**HTTP 201**: Registered. The signing secret is shown in this answer only.

Content type `application/json`.

Type: WebhookEndpointResponse (see Schemas)

Example "Example: created": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "endpointId": "whe_01m3282z0a1b2c3d4e5f6g7h8j",
  "url": "https://hooks.partner.example/rheon",
  "keyId": "whk_01m3282z0a1b2c3d4e5f6g7h8k",
  "createdAt": "2026-11-20T12:00:00.000Z",
  "signingKey": {
    "keyId": "whk_01m3282z0a1b2c3d4e5f6g7h8k",
    "secret": "whsec_EXAMPLE0nlyN0tARealSecretXXXXXXXXXXXXXXXXX"
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/webhook-endpoints

**Your webhook endpoint**

Operation id: `listWebhookEndpoints`

Sandbox and production keys. The live endpoint of this key's partner and environment (none or one), without its secret.

#### Responses

**HTTP 200**: The live endpoint, if any.

Content type `application/json`.

Type: WebhookEndpointList (see Schemas)

Example "Example: one endpoint": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "items": [
    {
      "endpointId": "whe_01m3282z0a1b2c3d4e5f6g7h8j",
      "url": "https://hooks.partner.example/rheon",
      "keyId": "whk_01m3282z0a1b2c3d4e5f6g7h8k",
      "createdAt": "2026-11-20T12:00:00.000Z"
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/webhook-endpoints/{id}/rotate-key

**Replace the signing key**

Operation id: `rotateWebhookKey`

Sandbox and production keys. Retires the current key and answers a new one with its secret (shown once). Every delivery from now on, retries included, is signed with the new key.

#### Parameters

- `id` (path, string, required): Webhook endpoint id (whe_...) from POST or GET /v1/webhook-endpoints
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: The endpoint with its new key and secret.

Content type `application/json`.

Type: WebhookEndpointResponse (see Schemas)

Example "Example: new key": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "endpointId": "whe_01m3282z0a1b2c3d4e5f6g7h8j",
  "url": "https://hooks.partner.example/rheon",
  "keyId": "whk_01m3282z0a1b2c3d4e5f6g7h8k",
  "createdAt": "2026-11-20T12:00:00.000Z",
  "signingKey": {
    "keyId": "whk_01m3282z0a1b2c3d4e5f6g7h8k",
    "secret": "whsec_EXAMPLE0nlyN0tARealSecretXXXXXXXXXXXXXXXXX"
  }
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/webhook-endpoints/{id}/delete

**Delete your webhook endpoint**

Operation id: `deleteWebhookEndpoint`

Sandbox and production keys. No new events are written and the undelivered ones are dropped. Register a new endpoint to start again.

#### Parameters

- `id` (path, string, required): Webhook endpoint id (whe_...) from POST or GET /v1/webhook-endpoints
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: Deleted.

Content type `application/json`.

Type: DeleteWebhookEndpointResponse (see Schemas)

Example "Example: deleted": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "endpointId": "whe_01m3282z0a1b2c3d4e5f6g7h8j",
  "deleted": true
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### GET /v1/webhook-events

**Recent webhook events and their delivery**

Operation id: `listWebhookEvents`

Sandbox and production keys. The last 100 events of the past 7 days, newest first, with each one's delivery state (`pending`, `delivered`, `failed`, `dropped`), attempts and your endpoint's last status.

#### Parameters

- `state` (query, string, optional, one of `pending`, `delivered`, `failed`, `dropped`): Only events whose delivery is in this state.

#### Responses

**HTTP 200**: Recent events.

Content type `application/json`.

Type: WebhookEventList (see Schemas)

Example "Example: one delivered event": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "items": [
    {
      "eventId": "wev_3f6c0b9e1d3a4c559f0e6a1b2c3d4e5f",
      "type": "deposit.updated",
      "environment": "sandbox",
      "createdAt": "2026-11-20T12:03:10.000Z",
      "data": {
        "resourceType": "deposit",
        "resourceId": "txn_01m3282x4v7c0m8h3n9k2q7f5e",
        "version": 3,
        "virtualAccountId": "vac_01m3282x4v7c0m8h3n9k2q7f5f"
      },
      "delivery": {
        "state": "delivered",
        "attempts": 1,
        "lastStatus": 200,
        "lastAttemptAt": "2026-11-20T12:04:00.000Z"
      }
    }
  ]
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

### POST /v1/webhook-events/{id}/redeliver

**Send an event again**

Operation id: `redeliverWebhookEvent`

Sandbox and production keys. Queues the event for delivery again, signed with the current key. An event whose endpoint was deleted answers `409 invalid_state` with `details.reason: webhook_endpoint_deleted`.

#### Parameters

- `id` (path, string, required): Webhook event id (wev_...) from a delivery or GET /v1/webhook-events
- `Idempotency-Key` (header, string, required, min length 1, max length 200): Keep the same key only to retry the exact same request: the same key and body replay the first answer, and after 24 hours a finished key is forgotten; a key whose first request stopped without any answer is kept until we resolve it. An answer whose `retry.safe` is true (a 5xx, a 429, or a 409 saying a request is still running) is not kept: send the same request with the same key again after `retry.afterMs`. A 409 idempotency_conflict with `details.reason` `unresolved_after_crash` means the first request with this key stopped without an answer and may have run: do not send it again with a new key; check whether the resource exists (for example GET it; for a customer, send POST /v1/customers again with the same `externalId`: if the customer exists, the answer is 409 customer_exists with its id and nothing on it changes) or contact support with the key. Use a new key for every new intentional action. The same key with a different body answers 409 idempotency_conflict.

#### Responses

**HTTP 200**: Queued.

Content type `application/json`.

Type: RedeliverWebhookEventResponse (see Schemas)

Example "Example: queued": Illustrative data. The ids in this example are not stored records: use the ids from the Server response of your own requests.

```json
{
  "eventId": "wev_3f6c0b9e1d3a4c559f0e6a1b2c3d4e5f",
  "state": "pending"
}
```

**Any error**: Error. Every error uses one envelope; `code` is stable and `requestId` identifies the request.

Content type `application/json`.

Type: ErrorEnvelope (see Schemas)

Example "Example: 409 invalid_state": The request does not take this now (`details.status`), for example while it is `submitting`. Nothing from this call was kept.

```json
{
  "error": {
    "code": "invalid_state",
    "message": "This data request does not take data now",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "status": "in_review"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: 404 not_found (an id your key cannot see)": Answered for an id your key cannot see. An id that does not exist and an id that belongs to another partner or environment both answer the same 404 not_found, so a response never reveals another partner's records.

```json
{
  "error": {
    "code": "not_found",
    "message": "Customer not found",
    "requestId": "req_..."
  }
}
```

Example "Example: 403 permission_denied (a production key in the docs playground)": The request playground in the Rheon docs takes sandbox keys only. On production, a production key sent from there is refused before anything runs; the same key works from your own server. The sandbox does not accept a production key at all: it answers `401 unauthorized`, as for an unknown key.

```json
{
  "error": {
    "code": "permission_denied",
    "message": "The docs playground takes sandbox keys only: use a sandbox key in the docs playground. Nothing was done.",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "sandbox_only"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "none"
    }
  }
}
```

Example "Example: error envelope": Every error uses this envelope. `code` is stable; quote `requestId` when you contact support.

```json
{
  "error": {
    "code": "quote_expired",
    "message": "Quote is no longer valid",
    "requestId": "req_01m3282zfq2c4n6r8t0v2x4z6b",
    "details": {
      "reason": "expired"
    },
    "retry": {
      "safe": false,
      "afterMs": null,
      "action": "create_new_quote"
    }
  }
}
```

## Schemas

### PartnerWalletSessionRequest

Type: object

- `provider` (string, required, one of `para`)
- `externalId` (string, required, min length 1, max length 200)
- `chain` (string, required, one of `base-sepolia`)
- `clientOrigin` (string (uri), required, max length 300)
- No other fields are allowed.

### PartnerWalletChallengeRequest

Type: object

- `jwt` (string, required, min length 1, max length 32768)
- `providerWalletId` (string, required, min length 1, max length 200)
- `walletAddress` (string, required, pattern `^0x[0-9a-fA-F]{40}$`)
- No other fields are allowed.

### PartnerWalletBindRequest

Type: object

- `challengeId` (string (uuid), required, pattern `^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$`)
- `signature` (string, required, pattern `^0x[0-9a-fA-F]{130}$`)
- No other fields are allowed.

### PartnerWalletSessionResponse

Type: object

- `sessionId` (string, required, min length 1)
- `status` (string, required, one of `action_required`, `ready`, `expired`)
- `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z))$`)
- `wallet` (object, required, nullable)
  - `walletId` (string, required, min length 1)
  - `provider` (string, required, one of `para`)
  - `walletAddress` (string, required, pattern `^0x[0-9a-fA-F]{40}$`)
  - `chain` (string, required, one of `base-sepolia`)
  - No other fields are allowed.
- `nextAction` (one of: object | object, required, nullable)
  - Variant 1: object
    - `type` (string, required, one of `para_authenticate`)
    - `client` (object, required)
      - `provider` (string, required, one of `para`)
      - `environment` (string, required, one of `beta`)
      - `sdkPublicKey` (string, required, pattern `^beta_[A-Za-z0-9_-]+$`)
      - `jwtAudience` (string (uuid), required, pattern `^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$`)
      - `configVersion` (string, required, min length 1)
      - `storageNamespace` (string, required, min length 1)
      - No other fields are allowed.
    - `chain` (string, required, one of `base-sepolia`)
    - `expectedWallet` (object, required, nullable)
      - `walletAddress` (string, required, pattern `^0x[0-9a-fA-F]{40}$`)
      - `chain` (string, required, one of `base-sepolia`)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `para_sign_message`)
    - `challengeId` (string (uuid), required, pattern `^([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}|00000000-0000-0000-0000-000000000000|ffffffff-ffff-ffff-ffff-ffffffffffff)$`)
    - `message` (string, required, min length 1)
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z))$`)
    - `walletAddress` (string, required, pattern `^0x[0-9a-fA-F]{40}$`)
    - `chain` (string, required, one of `base-sepolia`)
    - No other fields are allowed.
- No other fields are allowed.

### PartnerWalletResponse

Type: object

- `walletId` (string, required, min length 1)
- `provider` (string, required, one of `para`)
- `walletAddress` (string, required, pattern `^0x[0-9a-fA-F]{40}$`)
- `chain` (string, required, one of `base-sepolia`)
- `status` (string, required, one of `bound`)
- No other fields are allowed.

### ErrorEnvelope

Type: object

- `error` (object, required)
  - `code` (string, required, one of `invalid_request`, `quote_expired`, `no_route`, `unauthorized`, `permission_denied`, `execution_capped`, `not_found`, `customer_exists`, `idempotency_conflict`, `identity_required`, `identity_token_invalid`, `exact_mode_not_supported`, `revision_conflict`, `invalid_state`, `payload_too_large`, `unsupported_media_type`, `rate_limited`, `internal`, `upstream_error`)
  - `message` (string, required)
  - `requestId` (string, optional)
  - `partnerCode` (string, optional)
  - `details` (object, optional)
  - `retry` (object, optional)
    - `safe` (boolean, required)
    - `afterMs` (integer, required, nullable, min 0, max 9007199254740991)
    - `action` (string, required, one of `replay`, `create_new_quote`, `fix_request`, `use_existing`, `backoff`, `none`)
    - No other fields are allowed.
  - No other fields are allowed.
- No other fields are allowed.

### ConfigResponse

Type: object

- `environment` (string, required, one of `sandbox`, `production`)
- `access` (object, required)
  - `onboarding` (object, required)
    - `enabled` (boolean, required)
    - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
    - No other fields are allowed.
  - `pricing` (object, required)
    - `enabled` (boolean, required)
    - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
    - No other fields are allowed.
  - No other fields are allowed.
- `identityTargets` (array of object, required)
  - Each item:
    - `target` (string, required)
    - `providerEnvironment` (string, required, one of `sandbox`, `production`)
    - `availability` (object, required)
      - `enabled` (boolean, required)
      - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
      - No other fields are allowed.
    - `requiredContactFields` (array of string, required): The `contact` fields, as request paths (`contact.firstName`, ...), a body that opens the user's account at this target must include. Other `contact` fields are optional for this target.
    - No other fields are allowed.
- `routes` (array of object, required)
  - Each item:
    - `routeId` (string, required)
    - `product` (string, required, documented values `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`, open: other values can appear): What the route does: `bank_onramp` (bank on-ramp: the user pays by bank transfer and gets crypto in their wallet), `bank_offramp` (bank off-ramp: the user sends crypto and the money is paid out to their own bank account), `virtual_account` (an IBAN for the user: every deposit to it is delivered as crypto to their wallet), `card_onramp` (card checkout: the user pays by card on the provider's hosted page and gets crypto in their wallet), `apple_pay_hosted_onramp` (hosted Apple Pay: the user pays on the provider's mobile-pay page and gets crypto in their wallet), `apple_pay_onramp` (native Apple Pay: the user pays with Apple Pay in your app or on your website and gets crypto in their wallet), `card_offramp` (card cash-out: the user sells crypto on the provider's hosted page and the money is paid out to the user's card), `google_pay_onramp` (native Google Pay: the user pays with Google Pay in your Android app or on your website, on Android, Apple devices and computers, and gets crypto in their wallet), `card_issuing` (card issuing: the provider issues the user a card that spends from the user's own wallet through a spending approval the wallet signs; Rheon holds no money and no card number; not priced). Documented values: `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
    - `provider` (string, required)
    - `providerEnvironment` (string, required, one of `sandbox`, `production`)
    - `from` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - `to` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - `paymentMethod` (string, required, documented values `sepa_bank_transfer`, `us_bank_transfer`, `sepa_payout`, `faster_payments_transfer`, `faster_payments_payout`, `spei_transfer`, `spei_payout`, `ach_payout`, `wire_payout`, `swift_payout`, `uae_bank_payout`, `alipay_payout`, `wechat_pay_payout`, `upi_payout`, `hk_fps_payout`, `pk_raast_payout`, `th_bank_payout`, `my_bank_payout`, `id_bank_payout`, `pix_transfer`, `pix_payout`, `breb_transfer`, `breb_payout`, `ng_bank_transfer`, `ph_qr_transfer`, `au_bank_transfer`, `ug_wallet_transfer`, `zm_wallet_transfer`, `sl_wallet_transfer`, `sn_wallet_transfer`, `ci_wallet_transfer`, `bj_wallet_transfer`, `bf_wallet_transfer`, `bo_qr_transfer`, `dk_bank_payout`, `no_bank_payout`, `sa_bank_payout`, `eg_bank_payout`, `bd_wallet_payout`, `do_wallet_payout`, `gt_wallet_payout`, `id_wallet_payout`, `ph_wallet_payout`, `pk_wallet_payout`, `ng_bank_payout`, `ug_wallet_payout`, `tz_wallet_payout`, `zm_wallet_payout`, `sl_wallet_payout`, `sn_wallet_payout`, `ci_wallet_payout`, `bj_wallet_payout`, `bf_wallet_payout`, `bo_bank_payout`, `kr_bank_payout`, `ca_bank_payout`, `jp_bank_payout`, `cl_bank_payout`, `do_bank_payout`, `gt_bank_payout`, `jm_bank_payout`, `bd_bank_payout`, `ph_bank_payout`, `co_bank_payout`, `au_bank_payout`, `cr_bank_payout`, `apple_pay`, `google_pay`, `card`, open: other values can appear): Documented values: `sepa_bank_transfer`, `us_bank_transfer`, `sepa_payout`, `faster_payments_transfer`, `faster_payments_payout`, `spei_transfer`, `spei_payout`, `ach_payout`, `wire_payout`, `swift_payout`, `uae_bank_payout`, `alipay_payout`, `wechat_pay_payout`, `upi_payout`, `hk_fps_payout`, `pk_raast_payout`, `th_bank_payout`, `my_bank_payout`, `id_bank_payout`, `pix_transfer`, `pix_payout`, `breb_transfer`, `breb_payout`, `ng_bank_transfer`, `ph_qr_transfer`, `au_bank_transfer`, `ug_wallet_transfer`, `zm_wallet_transfer`, `sl_wallet_transfer`, `sn_wallet_transfer`, `ci_wallet_transfer`, `bj_wallet_transfer`, `bf_wallet_transfer`, `bo_qr_transfer`, `dk_bank_payout`, `no_bank_payout`, `sa_bank_payout`, `eg_bank_payout`, `bd_wallet_payout`, `do_wallet_payout`, `gt_wallet_payout`, `id_wallet_payout`, `ph_wallet_payout`, `pk_wallet_payout`, `ng_bank_payout`, `ug_wallet_payout`, `tz_wallet_payout`, `zm_wallet_payout`, `sl_wallet_payout`, `sn_wallet_payout`, `ci_wallet_payout`, `bj_wallet_payout`, `bf_wallet_payout`, `bo_bank_payout`, `kr_bank_payout`, `ca_bank_payout`, `jp_bank_payout`, `cl_bank_payout`, `do_bank_payout`, `gt_bank_payout`, `jm_bank_payout`, `bd_bank_payout`, `ph_bank_payout`, `co_bank_payout`, `au_bank_payout`, `cr_bank_payout`, `apple_pay`, `google_pay`, `card`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
    - `limits` (object, required)
      - `minSourceAmount` (string, optional, pattern `^-?\d+(\.\d+)?$`)
      - `maxSourceAmount` (string, optional, pattern `^-?\d+(\.\d+)?$`)
      - No other fields are allowed.
    - `availability` (object, required)
      - `pricing` (object, required)
        - `enabled` (boolean, required)
        - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
        - No other fields are allowed.
      - `payments` (object, required)
        - `enabled` (boolean, required)
        - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
        - No other fields are allowed.
      - No other fields are allowed.
    - `kyc` (one of: object | object | object | object, required, nullable)
      - Variant 1: object
        - `mode` (string, required, one of `partner_kyc`)
        - `shareToken` (object, required)
          - `type` (string, required, one of `sumsub_share_token`)
          - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
          - No other fields are allowed.
        - `onboarding` (string, optional, one of `contact_only`): When present, create the customer with CreateCustomerContactRequest, without a share token. The quote decides whether full KYC is needed; send a token only on provide_share_token. The identity mode is unchanged.
        - No other fields are allowed.
      - Variant 2: object
        - `mode` (string, required, one of `provider_kyc`)
        - `shareToken` (string, required, nullable, one of `null`)
        - No other fields are allowed.
      - Variant 3: object
        - `mode` (string, required, one of `rheon_kyc`)
        - `shareToken` (string, required, nullable, one of `null`)
        - No other fields are allowed.
      - Variant 4: object
        - `mode` (string, required, one of `not_available`)
        - `shareToken` (string, required, nullable, one of `null`)
        - No other fields are allowed.
    - `payoutAccount` (object, required, nullable)
      - `type` (string, required, nullable): The `destination.payoutAccount.type` this route takes (`uk_bank`, `us_bank`, `local_bank`, ...). Null on a `sepa_payout` route, which takes `destination.bankAccount` without a type.
      - `requiredFields` (object, required): The fields, as request paths (`destination.payoutAccount.accountNumber`, `destination.payoutAccount.address.city`, ...), the body must include besides `type`: `person` for an account held by a person (`firstName`, `lastName`; on `pix` the key alone), `company` for a company customer's own account (`companyName`). Null when the route pays no such account. Other fields of the account type are optional or refused on this route; GET /v1/routes/{id}/payout-banks lists the `bankId` values where one is required.
        - `person` (array of string, required, nullable)
        - `company` (array of string, required, nullable)
        - No other fields are allowed.
      - `purpose` (object, required, nullable): `destination.purpose`: whether this route requires it and the values it takes. Null when the route takes none (sending one answers 400 `purpose_not_supported`).
        - `required` (boolean, required)
        - `allowed` (array of string, required, each item one of `family_support`, `personal_transfer`, `salary`, `supplier_payment`)
        - No other fields are allowed.
      - No other fields are allowed.
    - `blockedCountries` (array of string, required, each item min length 2, each item max length 2): Countries whose users this route refuses (ISO 3166-1 alpha-2, upper case), set by Rheon for your account; empty when none. A quote for a user whose `country` is in the list answers `400 no_route` with `details.reason` `not_available_for_user` and `partnerCode` `country_not_supported_for_route`, before any provider call. On native Apple Pay routes the country the provider reads from `userIp` is checked too (`ip_country_not_supported_for_route`), except on the sandbox fixed test rate. No other product is offered instead. Estimates are not affected (they have no user).
    - No other fields are allowed.
- `wallets` (array of object, optional)
  - Each item:
    - `provider` (string, required, one of `para`)
    - `environment` (string, required, one of `beta`)
    - `chains` (array of string, required, each item one of `base-sepolia`)
    - `availability` (object, required)
      - `enabled` (boolean, required)
      - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`)
      - No other fields are allowed.
    - No other fields are allowed.
- `bridgeRoutes` (array of object, optional)
  - Each item:
    - `routeId` (string, required)
    - `product` (string, required, one of `cross_chain_bridge`)
    - `from` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - `to` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - `defaultPolicy` (string, required, one of `best_rate`, `fastest`): How the providers' quotes are compared: `best_rate`, the highest guaranteed minimum delivered; `fastest`, the shortest stated time (an unknown time last). Absent: the route's default.
    - `availability` (object, required)
      - `payments` (object, required)
        - `enabled` (boolean, required)
        - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
        - No other fields are allowed.
      - No other fields are allowed.
    - `providers` (array of string, required): The providers this route asks for each transfer, in parallel, before picking the best quote for the policy: Rheon's provider codes (`lifi`, `circle_cctp`, ...), as a transfer's `quote.provider` names them. Those whose candidates are on and served, after the partner's own choice of providers; whether the route itself takes transfers is `availability`. Empty while none is usable.
    - `limits` (object, required)
      - `minSourceAmount` (string, optional, pattern `^-?\d+(\.\d+)?$`)
      - `maxSourceAmount` (string, optional, pattern `^-?\d+(\.\d+)?$`)
      - No other fields are allowed.
    - No other fields are allowed.
- `bridgeCatalogues` (array of object, optional)
  - Each item:
    - `routeId` (string, required)
    - `product` (string, required, one of `cross_chain_bridge`)
    - `defaultPolicy` (string, required, one of `best_rate`, `fastest`): How the providers' quotes are compared: `best_rate`, the highest guaranteed minimum delivered; `fastest`, the shortest stated time (an unknown time last). Absent: the route's default.
    - `availability` (object, required)
      - `payments` (object, required)
        - `enabled` (boolean, required)
        - `reason` (string, required, nullable, one of `not_enabled`, `temporarily_unavailable`, `not_supported`): Null when enabled. `not_enabled`: not switched on for your account yet; ask Rheon. `temporarily_unavailable`: paused for now; try again later. `not_supported`: the route does not offer this stage, such as pricing on a virtual account route.
        - No other fields are allowed.
      - No other fields are allowed.
    - `providers` (array of string, required): The providers this route asks for each transfer, in parallel, before picking the best quote for the policy: Rheon's provider codes (`lifi`, `circle_cctp`, ...), as a transfer's `quote.provider` names them. Those whose candidates are on and served, after the partner's own choice of providers; whether the route itself takes transfers is `availability`. Empty while none is usable.
    - `usdLimits` (object, required)
      - `minSourceUsd` (string, optional, pattern `^-?\d+(\.\d+)?$`)
      - `maxSourceUsd` (string, optional, pattern `^-?\d+(\.\d+)?$`)
      - No other fields are allowed.
    - No other fields are allowed.
- No other fields are allowed.

### EstimateRequest

Type: object

- `provider` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `exactMode` (string, required, one of `exact_in`, `exact_out`)
- `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
- No other fields are allowed.

### EstimateResponse

Type: object

- `routeId` (string, required)
- `provider` (string, required)
- `product` (string, required, documented values `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`, open: other values can appear): What the route does: `bank_onramp` (bank on-ramp: the user pays by bank transfer and gets crypto in their wallet), `bank_offramp` (bank off-ramp: the user sends crypto and the money is paid out to their own bank account), `virtual_account` (an IBAN for the user: every deposit to it is delivered as crypto to their wallet), `card_onramp` (card checkout: the user pays by card on the provider's hosted page and gets crypto in their wallet), `apple_pay_hosted_onramp` (hosted Apple Pay: the user pays on the provider's mobile-pay page and gets crypto in their wallet), `apple_pay_onramp` (native Apple Pay: the user pays with Apple Pay in your app or on your website and gets crypto in their wallet), `card_offramp` (card cash-out: the user sells crypto on the provider's hosted page and the money is paid out to the user's card), `google_pay_onramp` (native Google Pay: the user pays with Google Pay in your Android app or on your website, on Android, Apple devices and computers, and gets crypto in their wallet), `card_issuing` (card issuing: the provider issues the user a card that spends from the user's own wallet through a spending approval the wallet signs; Rheon holds no money and no card number; not priced). Documented values: `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
- `exactMode` (string, required, one of `exact_in`, `exact_out`)
- `sourceAmount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `expectedDeliveredAmount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `totalFee` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `fxRate` (string, required, pattern `^-?\d+(\.\d+)?$`)
- `indicative` (boolean, required, one of `true`)
- No other fields are allowed.

### CreateCustomerOnlyRequest

Type: object

- `externalId` (string, required, min length 1, max length 200)
- No other fields are allowed.

### CreateCustomerContactRequest

Type: object

- `externalId` (string, required, min length 1, max length 200)
- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `contact` (object, required)
  - `firstName` (string, required, min length 1)
  - `lastName` (string, required, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)
  - No other fields are allowed.
- `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
- `termsAccepted` (boolean, required, one of `true`)
- `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
- No other fields are allowed.

### UpgradeCustomerContactRequest

Contact-only onboarding for an existing customer created with `externalId` alone that has no identity, provider account or payment yet, on a route whose `kyc.onboarding` is `contact_only`. The same fields as CreateCustomerContactRequest without `externalId`; the customer keeps its id and externalId.

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `contact` (object, required)
  - `firstName` (string, required, min length 1)
  - `lastName` (string, required, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)
  - No other fields are allowed.
- `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
- `termsAccepted` (boolean, required, one of `true`)
- `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
- No other fields are allowed.

### CreateCustomerContactWithoutNamesRequest

CreateCustomerContactRequest with `contact.firstName` and `contact.lastName` optional, both or neither (one without the other answers `400 invalid_request` `names_required`). Accepted only where Rheon has switched email-only contact on; GET /v1/routes/{id}/readiness then lists `contact.email` without the names in `missing`. The Apple Pay sheet brings the names at payment.

Type: object

- `externalId` (string, required, min length 1, max length 200)
- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `contact` (object, required)
  - `firstName` (string, optional, min length 1)
  - `lastName` (string, optional, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)
  - No other fields are allowed.
- `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
- `termsAccepted` (boolean, required, one of `true`)
- `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
- No other fields are allowed.

### UpgradeCustomerContactWithoutNamesRequest

UpgradeCustomerContactRequest with `contact.firstName` and `contact.lastName` optional, both or neither, where Rheon has switched email-only contact on (as CreateCustomerContactWithoutNamesRequest).

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `contact` (object, required)
  - `firstName` (string, optional, min length 1)
  - `lastName` (string, optional, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)
  - No other fields are allowed.
- `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
- `termsAccepted` (boolean, required, one of `true`)
- `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
- No other fields are allowed.

### CreateCustomerOnboardingBody

Type: object

- `externalId` (string, required, min length 1, max length 200)
- `contact` (object, required)
  - `firstName` (string, required, min length 1)
  - `lastName` (string, required, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The user's email. Some providers limit the email length. Where the email is sent to such a provider (a body that opens the user at that provider's identity target, and every quote and readiness read of a route whose provider needs the user's email on every request), it is at most 64 characters: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field`, `details.maxLength` 64 and `details.target`, before any provider call. Other providers have no such limit.
  - `phone` (string, optional, pattern `^\+[1-9]\d{1,14}$`)
  - `country` (string, required, min length 2, max length 2): The country the user lives in, as an ISO 3166-1 alpha-2 code. On a route whose provider verifies some users itself, those are users who live in an EU member state and users whose `country` is not an officially assigned ISO 3166-1 alpha-2 code: for such a user Rheon neither sends nor stores the share token.
  - `nationality` (string, optional, min length 2, max length 2)
  - `employmentStatus` (string, optional, one of `employed`, `self_employed`, `unemployed`, `retired`, `student`): The user's own employment situation, asked by you. Required in a body that opens the user's account at an identity target whose `requiredContactFields` in GET /v1/config lists `contact.employmentStatus`: without it such a request answers `400 invalid_request` with `details.missingFields` and nothing is stored. Optional for other targets. When sent, it is checked against these values for every target. Rheon only passes it on.
  - No other fields are allowed.
- `identity` (object, required)
  - `provider` (string, required, one of `sumsub`)
  - `shareToken` (string, required, min length 1)
  - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
  - `termsAccepted` (boolean, optional): The user accepted the target provider's terms of service in your UI. Required, and `true`, when the target provider opens an account for the user and asks for their consent: without it, or with `false`, the request answers `400 invalid_request` and nothing is stored. Any boolean is ignored for other targets and for a user the provider verifies itself.
  - `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
  - No other fields are allowed.
- No other fields are allowed.

### CreateCustomerDocumentedBody

One of: `externalId` alone; the contact-only body (CreateCustomerContactRequest, or CreateCustomerContactWithoutNamesRequest where Rheon has switched email-only contact on); or `externalId` with `contact` and `identity`.

Type: any of: CreateCustomerOnlyRequest (see Schemas) | CreateCustomerContactRequest (see Schemas) | CreateCustomerContactWithoutNamesRequest (see Schemas) | CreateCustomerOnboardingBody (see Schemas)

- Variant 1: CreateCustomerOnlyRequest (see Schemas)
- Variant 2: CreateCustomerContactRequest (see Schemas)
- Variant 3: CreateCustomerContactWithoutNamesRequest (see Schemas)
- Variant 4: CreateCustomerOnboardingBody (see Schemas)

### UpgradeCustomerContactDocumentedBody

UpgradeCustomerContactRequest, or UpgradeCustomerContactWithoutNamesRequest where Rheon has switched email-only contact on.

Type: any of: UpgradeCustomerContactRequest (see Schemas) | UpgradeCustomerContactWithoutNamesRequest (see Schemas)

- Variant 1: UpgradeCustomerContactRequest (see Schemas)
- Variant 2: UpgradeCustomerContactWithoutNamesRequest (see Schemas)

### CustomerResponse

Type: object

- `customerId` (string, required)
- `externalId` (string, required)
- `customerType` (string, optional, one of `business`): `business` for a company: onboarded with `company` (its identity is the company's verification) or verified by Rheon (`kyb`); absent for a person.
- `identity` (array of object, required)
  - Each item:
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `providerEnvironment` (string, required, one of `sandbox`, `production`)
    - `state` (string, required, one of `verified`, `pending`, `needs_more_data`, `rejected`)
    - `nextAction` (one of: object | object | object | object | object | object | object | object, required)
      - Variant 1: object
        - `type` (string, required, one of `wait_for_review`)
        - No other fields are allowed.
      - Variant 2: object
        - `type` (string, required, one of `provide_share_token`)
        - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
        - No other fields are allowed.
      - Variant 3: object
        - `type` (string, required, one of `provide_data`)
        - `dataRequestIds` (array of string, required, min items 1)
        - No other fields are allowed.
      - Variant 4: object
        - `type` (string, required, one of `contact_support`)
        - No other fields are allowed.
      - Variant 5: object
        - `type` (string, required, one of `open_provider_page`)
        - `purpose` (string, required, documented values `provider_kyc`, open: other values can appear): Documented values: `provider_kyc`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
        - No other fields are allowed.
      - Variant 6: object
        - `type` (string, required, one of `start_provider_kyc`)
        - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
        - `endpoint` (string, required, one of `POST /v1/customers/{id}/identity`)
        - No other fields are allowed.
      - Variant 7: object
        - `type` (string, required, one of `share_rheon_kyc`)
        - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
        - `endpoint` (string, required, one of `POST /v1/customers/{id}/identity`)
        - No other fields are allowed.
      - Variant 8: object
        - `type` (string, required, one of `none`)
        - No other fields are allowed.
    - `failureReason` (string, optional): Present only when the entry needs action because the provider has no account for this customer: `provider_account_not_created: ...` (the provider did not open it; the text says how to try again) or `provider_account_unconfirmed: ...` (Rheon could not confirm it; contact support); or because Rheon could not confirm that the provider received a share whose answer was lost: `identity_share_not_seen: ...` (no sign of it at the provider; a new share token may be sent, and Rheon keeps checking for 24 hours) or `identity_share_unconfirmed: ...` (the provider could not be read; contact support, do not send a new token); or because the provider did not accept a share token for a document that is no longer current: `share_token_documents_outdated: ...` (verify the user again on your side and send a fresh share token). A code, a colon, then plain words. Absent otherwise.
    - `dataRequests` (array of object, required)
      - Each item:
        - `dataRequestId` (string, required)
        - `status` (string, required, one of `action_required`, `submitting`, `in_review`, `blocked`, `closed`)
        - No other fields are allowed.
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `providerPage` (object, optional): Present only in GET /v1/customers/{id}, only while `nextAction` is `open_provider_page`: the provider's page for that step. Open `url` in a new browser tab or a popup, never in a frame (the provider's pages refuse to load inside another site). It is a one-person link: show it only to this user, never log or share it, and read it again from GET /v1/customers/{id} each time you need it (Rheon renews it when the provider asks the user to send their identity again). `expiresAt` is null: the provider gives no end time. The provider records the user's own acceptance of its terms on the `provider_terms` page; Rheon never accepts them for the user.
      - `purpose` (string, required, documented values `provider_kyc`, open: other values can appear): Documented values: `provider_kyc`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
      - `url` (string (uri), required)
      - `expiresAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
      - No other fields are allowed.
    - `shareToken` (object, optional): Native Apple Pay targets whose provider takes the share token at payment time only, in `partner_kyc`: where the share token you sent stands. `kept_for_payment`: kept, encrypted, until the user's first Apple Pay quote (the provider needs the user's IP, which Rheon first has then); it is sent only when the provider says this payment needs full KYC. A share token lives 20 minutes by default and works once, and its applicant's email must be the customer's contact email: send it close to the payment; Rheon sends it only within 18 minutes of receiving it. `sent`: sent, no answer read yet. `under_review`: the provider is reviewing it. `accepted`: the provider verified the user; the payment goes through without a KYC step, and the entry's `state` is `verified` (`nextAction` `none`). `not_finished`: the provider's verification is not finished; it asks the user at payment. `not_usable`: the provider cannot take a share for this user; it verifies the user itself at payment. `failed`: the provider's verification failed; this user cannot pay with this provider, and the entry's `state` is `rejected` (`nextAction` `contact_support`). `expired`: the token waited too long (18 minutes after Rheon received it) and was never sent; the provider verifies the user at payment, or send a fresh share token with `POST /v1/customers/{id}/identity` shortly before the payment. `not_kept`: the token was not kept and never sent, and the request was answered as before (the provider verifies the user at payment); `reason` says why: `terms_not_accepted` (`termsAccepted` was not `true`) or `email_too_long` (the email is longer than the provider takes, 64 characters). `documents_outdated`: the provider did not accept the token because the user's identity document or proof of address behind it is no longer current; the entry is `needs_more_data` with `nextAction` `provide_share_token` and `failureReason` `share_token_documents_outdated: ...`: verify the user again on your side, send a fresh share token with `POST /v1/customers/{id}/identity` (Rheon sends it once, at the next quote), then quote again. Absent for every other identity. The token itself is never returned.
      - `status` (string, required, one of `kept_for_payment`, `sent`, `under_review`, `accepted`, `not_finished`, `not_usable`, `failed`, `expired`, `not_kept`, `documents_outdated`)
      - `reason` (string, optional, one of `terms_not_accepted`, `email_too_long`)
      - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
      - No other fields are allowed.
    - `ssnCheck` (object, optional): Native Apple Pay with SSN light KYC (US users, sandbox only for now): where the SSN check sent with POST /v1/customers/{id}/identity/ssn stands. `submitted`: sent, the provider's answer not read yet. `under_review`: the provider is reviewing it; quote again later. `passed`: the provider accepted it; a quote prices. `not_needed`: the provider needs no SSN check for this user. `failed`: the provider refused it (`reason` `rejected`: the provider rejected the data; `failed`: its check failed); it is never sent again and the user goes to full KYC (`provide_share_token`). `not_finished`: the provider did not finish it; full KYC as for `failed`. `kyc_failed`: the user's full KYC failed too; this user cannot pay with this provider. `needs_support`: the provider's answer stayed unreadable or under review too long; contact Rheon. Absent when no SSN check was sent. The SSN, birth date, address and names are never stored or returned.
      - `status` (string, required, one of `submitted`, `under_review`, `passed`, `not_needed`, `failed`, `kyc_failed`, `not_finished`, `needs_support`)
      - `reason` (string, optional, one of `rejected`, `failed`)
      - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
      - No other fields are allowed.
    - No other fields are allowed.
- `currencyAccess` (array of object, optional): The customer's requests for access to another currency (POST /v1/customers/{id}/currency-access), one per target and currency. Absent when there is none.
  - Each item:
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `currency` (string, required, one of `USD`, `BRL`, `GBP`, `AUD`)
    - `state` (string, required, one of `requesting`, `action_required`, `in_review`, `approved`, `not_approved`, `needs_support`): `requesting`: Rheon is asking the provider. `action_required`: the company gives more information on the provider's pages (`providerPages`, every one of them). `in_review`: the provider reviews it; nothing to do. `approved`: the provider allows the currency. `not_approved`: the provider declined; there is nothing to do. `needs_support`: the provider could not process it; contact support.
    - `providerPage` (object, optional): The first page of `providerPages`, kept for integrations written before it. The provider may ask on more than one page: read `providerPages`.
      - `url` (string (uri), required)
      - `expiresAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
      - No other fields are allowed.
    - `providerPages` (array of object, optional, min items 1): Present only in GET /v1/customers/{id}, only while `state` is `action_required`: every page of the provider that still waits on the company, in the order the provider opened them (for example one for the company's documents and one for a director's details). `action_required` lasts until all of them are finished; a finished page leaves the list. Open each in a new tab, never in a frame. One-person links: never log or share them; read them again each time you need them.
      - Each item:
        - `url` (string (uri), required)
        - `expiresAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
        - `applicant` (string, required, nullable, one of `company`, `person`): Whose information the page asks: `company` (the company's own, such as its documents) or `person` (one of its directors or owners, such as their address); null when the provider does not say.
        - No other fields are allowed.
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
- `kyb` (object, optional): Rheon's own verification of the company (POST /v1/customers/{id}/kyb). Absent when there is none.
  - `state` (string, required, one of `starting`, `action_required`, `in_review`, `verified`, `rejected`, `needs_support`): `starting`: Rheon is opening the verification. `action_required`: the company completes it on the hosted page (`page`): company details, documents, and its directors and owners. `in_review`: under review; nothing to do. `verified`: the company passed. `rejected`: the company did not pass; there is nothing to do. `needs_support`: it could not be processed; contact support.
  - `page` (object, optional): Present only in GET /v1/customers/{id}, only while `state` is `action_required`: the hosted page where the company completes its verification. Open it in a new tab, never in a frame. A one-company link: never log or share it; read it again each time you need it (a new one replaces it before it expires).
    - `url` (string (uri), required)
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
  - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `kyc` (object, optional): Rheon's own verification of the person (POST /v1/customers/{id}/kyc). Absent when there is none.
  - `state` (string, required, one of `starting`, `action_required`, `in_review`, `verified`, `rejected`, `needs_support`): `starting`: Rheon is opening the verification. `action_required`: the person completes it in your app (ask for a session with POST /v1/customers/{id}/kyc/session and start the verification SDK it names in `sdk` with its token). `in_review`: under review; nothing to do. `verified`: the person passed. `rejected`: the person did not pass; there is nothing to do. `needs_support`: it could not be processed; contact support.
  - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### SubmitIdentityRequest

Type: object

- `provider` (string, required, one of `sumsub`)
- `shareToken` (string, required, min length 1)
- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `contact` (object, optional)
  - `firstName` (string, required, min length 1)
  - `lastName` (string, required, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The user's email. Some providers limit the email length. Where the email is sent to such a provider (a body that opens the user at that provider's identity target, and every quote and readiness read of a route whose provider needs the user's email on every request), it is at most 64 characters: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field`, `details.maxLength` 64 and `details.target`, before any provider call. Other providers have no such limit.
  - `phone` (string, optional, pattern `^\+[1-9]\d{1,14}$`)
  - `country` (string, required, min length 2, max length 2): The country the user lives in, as an ISO 3166-1 alpha-2 code. On a route whose provider verifies some users itself, those are users who live in an EU member state and users whose `country` is not an officially assigned ISO 3166-1 alpha-2 code: for such a user Rheon neither sends nor stores the share token.
  - `nationality` (string, optional, min length 2, max length 2)
  - `employmentStatus` (string, optional, one of `employed`, `self_employed`, `unemployed`, `retired`, `student`): The user's own employment situation, asked by you. Required in a body that opens the user's account at an identity target whose `requiredContactFields` in GET /v1/config lists `contact.employmentStatus`: without it such a request answers `400 invalid_request` with `details.missingFields` and nothing is stored. Optional for other targets. When sent, it is checked against these values for every target. Rheon only passes it on.
  - No other fields are allowed.
- `termsAccepted` (boolean, optional): The user accepted the target provider's terms of service in your UI. Required, and `true`, when the target provider opens an account for the user and asks for their consent: without it, or with `false`, the request answers `400 invalid_request` and nothing is stored. Any boolean is ignored for other targets and for a user the provider verifies itself.
- `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
- `routeId` (string, optional, min length 1, max length 100): One of your routes of the target from GET /v1/config, on for payments: the route the user is about to use. Where the target opens the user's account at first use (readiness lists `routeId` in `missing`), required while the customer has no account there: the account opens only for a route that is on. Elsewhere optional; when sent, the route must be on and decides how the account opens.
- No other fields are allowed.

### StartProviderKycRequest

Starts the provider's own identity check for a customer whose identity target verifies the user itself before payment (the route's `kyc.mode` is `provider_kyc` and readiness answers `start_provider_kyc`). No share token and no `termsAccepted`: the user accepts the provider's terms on its own page.

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`): The provider that verifies the user, e.g. `due`.
- `routeId` (string, required, min length 1, max length 100): One of your routes of that provider from GET /v1/config, available for payments: the account is opened only for a route that is on. One verification serves all your routes of that provider.
- `contact` (object, required)
  - `firstName` (string, required, min length 1)
  - `lastName` (string, required, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)
  - `country` (string, required, min length 2, max length 2): The country the user lives in, as an ISO 3166-1 alpha-2 code. On a route whose provider verifies some users itself, those are users who live in an EU member state and users whose `country` is not an officially assigned ISO 3166-1 alpha-2 code: for such a user Rheon neither sends nor stores the share token.
  - `employmentStatus` (string, required, one of `employed`, `self_employed`, `unemployed`, `retired`, `student`): The user's own employment situation, asked by you. Rheon only passes it on.
  - `phone` (string, optional, pattern `^\+[1-9]\d{1,14}$`)
  - `nationality` (string, optional, min length 2, max length 2)
  - No other fields are allowed.
- `returnUrl` (string (uri), optional, max length 2000): Optional. An https address of your app (at most 2000 characters) passed to the provider as the return address for its pages. Do not depend on a redirect: the sandbox identity-check simulator does not redirect; keep polling the customer. Arriving there only means the user finished the page, not that they passed: read the outcome from GET /v1/customers/{id}.
- No other fields are allowed.

### StartBusinessProviderKycRequest

Starts a company's verification at the provider (business customers only): the company accepts the provider's terms and passes its business verification on the provider's hosted pages.

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`): The provider that verifies the company, e.g. `due`.
- `routeId` (string, required, min length 1, max length 100): One of your routes of that provider from GET /v1/config, available for payments: the account is opened only for a route that is on. One verification serves all your routes of that provider.
- `company` (object, required)
  - `legalName` (string, required, min length 1, max length 200): The company's registered legal name, as on its registration documents.
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): A contact email of the company.
  - `country` (string, required, min length 2, max length 2): The company's country of registration (ISO 3166-1 alpha-2, e.g. `PL`).
  - `businessCategory` (string, required, min length 1, max length 100): The company's business category, one of the provider's business category codes listed in the integration docs (e.g. `information_technology`).
  - No other fields are allowed.
- `returnUrl` (string (uri), optional, max length 2000): Optional. An https address of your app (at most 2000 characters) passed to the provider as the return address for its pages. Do not depend on a redirect: the sandbox identity-check simulator does not redirect; keep polling the customer. Arriving there only means the user finished the page, not that they passed: read the outcome from GET /v1/customers/{id}.
- No other fields are allowed.

### SubmitIdentityBody

Type: any of: SubmitIdentityRequest (see Schemas) | object | StartProviderKycRequest (see Schemas) | StartBusinessProviderKycRequest (see Schemas)

- Variant 1: SubmitIdentityRequest (see Schemas)
- Variant 2: object
  - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
  - `contact` (object, optional)
    - `firstName` (string, required, min length 1)
    - `lastName` (string, required, min length 1)
    - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The user's email. Some providers limit the email length. Where the email is sent to such a provider (a body that opens the user at that provider's identity target, and every quote and readiness read of a route whose provider needs the user's email on every request), it is at most 64 characters: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field`, `details.maxLength` 64 and `details.target`, before any provider call. Other providers have no such limit.
    - `phone` (string, optional, pattern `^\+[1-9]\d{1,14}$`)
    - `country` (string, required, min length 2, max length 2): The country the user lives in, as an ISO 3166-1 alpha-2 code. On a route whose provider verifies some users itself, those are users who live in an EU member state and users whose `country` is not an officially assigned ISO 3166-1 alpha-2 code: for such a user Rheon neither sends nor stores the share token.
    - `nationality` (string, optional, min length 2, max length 2)
    - `employmentStatus` (string, optional, one of `employed`, `self_employed`, `unemployed`, `retired`, `student`): The user's own employment situation, asked by you. Required in a body that opens the user's account at an identity target whose `requiredContactFields` in GET /v1/config lists `contact.employmentStatus`: without it such a request answers `400 invalid_request` with `details.missingFields` and nothing is stored. Optional for other targets. When sent, it is checked against these values for every target. Rheon only passes it on.
    - No other fields are allowed.
  - `termsAccepted` (boolean, optional): The user accepted the target provider's terms of service in your UI. Required, and `true`, when the target provider opens an account for the user and asks for their consent: without it, or with `false`, the request answers `400 invalid_request` and nothing is stored. Any boolean is ignored for other targets and for a user the provider verifies itself.
  - `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
  - `routeId` (string, optional, min length 1, max length 100): One of your routes of the target from GET /v1/config, on for payments: the route the user is about to use. Where the target opens the user's account at first use (readiness lists `routeId` in `missing`), required while the customer has no account there: the account opens only for a route that is on. Elsewhere optional; when sent, the route must be on and decides how the account opens.
  - `provider` (string, required, one of `rheon`): Rheon's own verification of the person (POST /v1/customers/{id}/kyc).
  - No other fields are allowed.
- Variant 3: StartProviderKycRequest (see Schemas)
- Variant 4: StartBusinessProviderKycRequest (see Schemas)

### CurrencyAccessRequest

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `currency` (string, required, one of `USD`, `BRL`, `GBP`, `AUD`): `USD`: a company's access (companies only), needed before its USD virtual account. `GBP`: a company's access (companies only), needed before its GBP virtual account. `BRL`: a person's or a company's access, needed before any Pix payment. `AUD`: a person's access, needed before their AUD virtual account (sandbox); a company's request is accepted but opens no account.
- No other fields are allowed.

### CompanyKybRequest

Starts Rheon's own verification of a company (KYB). The company then completes it on the hosted page shown in GET /v1/customers/{id}.

Type: object

- `company` (object, required)
  - `legalName` (string, required, min length 1, max length 200): The company's registered legal name, as on its registration documents.
  - `country` (string, required, min length 2, max length 2): The company's country of registration (ISO 3166-1 alpha-2, e.g. `PL`).
  - `registrationNumber` (string, required, min length 1, max length 100): The company's registration number in that country's company register.
  - No other fields are allowed.
- No other fields are allowed.

### SubmitSsnCheckRequest

The US user's SSN light KYC check, after a quote answered `provide_ssn`. Sent to the provider once; the SSN, birth date, address and names are never stored, logged or returned.

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`): The identity target the quote named in `nextAction.target` of its `provide_ssn` step.
- `routeId` (string, required, min length 1, max length 128): Your native Apple Pay route of that target from GET /v1/config, the one the user is about to pay on.
- `email` (string, required, max length 254, pattern `^[^\s@]+@[^\s@]+\.[^\s@]+$`): The user's email, the same one you send in their quotes: the check is bound to it.
- `userIp` (string, required, min length 1, max length 64): The user's real public IP address. The check applies only to a user on a US IP address.
- `country` (string, required, pattern `^[A-Za-z]{2}$`): The user's country of residence, ISO 3166-1 alpha-2: `US`.
- `firstName` (string, required, min length 1, max length 100)
- `lastName` (string, required, min length 1, max length 100)
- `dateOfBirth` (string, required, pattern `^\d{4}-\d{2}-\d{2}$`): YYYY-MM-DD.
- `ssn` (string, required, pattern `^(?:\d{9}|\d{3}-\d{2}-\d{4})$`): The user's Social Security number: 9 digits, with or without dashes.
- `address` (object, required): The user's US residential address.
  - `line1` (string, required, min length 1, max length 200)
  - `line2` (string, optional, min length 1, max length 200)
  - `city` (string, required, min length 1, max length 100)
  - `state` (string, required, pattern `^US-[A-Z]{2}$`): ISO 3166-2 code of the US state, such as `US-CA`.
  - `postalCode` (string, required, pattern `^\d{5}(?:-\d{4})?$`): ZIP code: 12345 or 12345-6789.
  - No other fields are allowed.
- `termsAccepted` (boolean, optional): Required, and `true`, unless the user's acceptance of the provider's terms is already on file with Rheon (a contact-only onboarding or a share token sent with `termsAccepted: true`): the check signs the user in at the provider. Without it the request answers `400 invalid_request` with `details.reason` `terms_consent_required`, and nothing is sent.
- `termsVersion` (string, optional, pattern `^trm_[0-9a-f]{24}$`): Optional. The `termsVersion` GET /v1/terms answered for the links you showed the user before they accepted. Rheon keeps it with the acceptance and its time. One Rheon did not serve to you answers `400 invalid_request` with `details.reason` `terms_version_unknown`, and nothing is stored.
- No other fields are allowed.

### QuoteBody

Type: object

- `provider` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `exactMode` (string, required, one of `exact_in`, `exact_out`)
- `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
- `customerId` (string, optional, min length 1)
- `externalId` (string, optional, min length 1, max length 200)
- `email` (string, optional): The user's email. Required on every quote of a route whose provider needs the user's email on every request; a missing one answers `400 invalid_request` with `email` in `details.missingFields`. Used for this request only and kept nowhere. Where the provider limits the email length, at most 64 characters: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field` `email` and `details.maxLength` 64, before any provider call. Ignored on other routes.
- `destination` (any, optional)
- `userIp` (any, optional)
- `country` (any, optional): Native Apple Pay and card checkout routes: required, the user's country of residence (see `CardQuoteRequest`). Card cash-out routes (`card_offramp`): optional, the seller's country of residence (ISO 3166-1 alpha-2). A seller in the EEA, the UK or the US answers `400 no_route` with `partnerCode` `location_not_permitted` before any provider call (the provider pays out only EUR and USD to cards, and not in those countries); a value that is not a country code answers `400 invalid_request` with `details.reason` `country_invalid`. Ignored on other routes.
- No other fields are allowed.

### SubmitApplePayRequest

Type: object

- `paymentToken` (string, required, min length 1, max length 32768)
- `email` (string (email), required, max length 254, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The email the user gave on the Apple Pay sheet (request it with `requiredShippingContactFields` `email`, read it from the shipping contact's `emailAddress`). It must be the same address as the transaction's `email` (letter case and surrounding spaces aside): another one answers `400 invalid_request` with `details.reason` `email_mismatch` before any provider call, and the transaction ends.
- `firstName` (string, required, min length 1, max length 64)
- `lastName` (string, required, min length 1, max length 64)
- `billingAddress` (object, required)
  - `countryCode` (string, required, min length 2, max length 2)
  - `streetLine1` (string, required, min length 1, max length 255)
  - `streetLine2` (string, optional, min length 1, max length 255)
  - `stateCode` (string, optional, min length 1, max length 64)
  - `city` (string, required, min length 1, max length 255)
  - `zipCode` (string, required, min length 1, max length 32)
  - No other fields are allowed.
- `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
- No other fields are allowed.

### SubmitGooglePayRequest

Type: object

- `paymentToken` (string, required, min length 1, max length 32768): Google's `paymentMethodData.tokenizationData.token`, exactly the string Google returned (a DIRECT ECv2 token: a JSON object with `signature`, `intermediateSigningKey`, `protocolVersion` and `signedMessage`). Do not parse, re-encode or base64-encode it.
- `email` (string (email), required, max length 254, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The email Google returned on the sheet (request it with `emailRequired: true`). It must be the same address as the transaction's `email` (letter case and surrounding spaces aside): another one answers `400 invalid_request` with `details.reason` `email_mismatch` before any provider call, and the transaction ends.
- `firstName` (string, required, min length 1, max length 64)
- `lastName` (string, required, min length 1, max length 64)
- `billingAddress` (object, required)
  - `countryCode` (string, required, min length 2, max length 2)
  - `streetLine1` (string, required, min length 1, max length 255)
  - `streetLine2` (string, optional, min length 1, max length 255)
  - `stateCode` (string, optional, min length 1, max length 64)
  - `city` (string, required, min length 1, max length 255)
  - `zipCode` (string, required, min length 1, max length 32)
  - No other fields are allowed.
- `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
- No other fields are allowed.

### QuoteResponse

Type: object

- `quoteId` (string, required)
- `customerId` (string, required)
- `routeId` (string, required)
- `provider` (string, required)
- `product` (string, required, documented values `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`, open: other values can appear): What the route does: `bank_onramp` (bank on-ramp: the user pays by bank transfer and gets crypto in their wallet), `bank_offramp` (bank off-ramp: the user sends crypto and the money is paid out to their own bank account), `virtual_account` (an IBAN for the user: every deposit to it is delivered as crypto to their wallet), `card_onramp` (card checkout: the user pays by card on the provider's hosted page and gets crypto in their wallet), `apple_pay_hosted_onramp` (hosted Apple Pay: the user pays on the provider's mobile-pay page and gets crypto in their wallet), `apple_pay_onramp` (native Apple Pay: the user pays with Apple Pay in your app or on your website and gets crypto in their wallet), `card_offramp` (card cash-out: the user sells crypto on the provider's hosted page and the money is paid out to the user's card), `google_pay_onramp` (native Google Pay: the user pays with Google Pay in your Android app or on your website, on Android, Apple devices and computers, and gets crypto in their wallet), `card_issuing` (card issuing: the provider issues the user a card that spends from the user's own wallet through a spending approval the wallet signs; Rheon holds no money and no card number; not priced). Documented values: `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
- `exactMode` (string, required, one of `exact_in`, `exact_out`)
- `sourceAmount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `expectedDeliveredAmount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `totalFee` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `fxRate` (string, required, pattern `^-?\d+(\.\d+)?$`)
- `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `checks` (object, required)
  - `kyc` (string, required, one of `required`, `not_required`, `unknown`): `not_required`: no KYC step is needed for this quote (on native Apple Pay with KYC before payment: the provider needs none, or its status read in this quote said complete). `required`: the customer's KYC is needed first (`nextAction` says how). `unknown`: only the provider can tell, at payment.
  - No other fields are allowed.
- `indicative` (boolean, optional, one of `true`): Present (true) when the provider prices the payment itself at payment time, on its own page (card checkout): the amounts and the fee are the provider's estimate for this user now, and the page may show other numbers. What the user paid and received comes from the transaction. Absent: the quote is the price.
- `simulated` (boolean, optional, one of `true`): Sandbox only: present (true) when the quote is priced with Rheon's sandbox fixed test rate, not a provider price (native Apple Pay on a sandbox route set to it: 1.00 USD per token unit, one test fee of 3%, USD only). Its payment is never sent to the provider: the Apple Pay submit is accepted locally and you finish the payment with POST /v1/transactions/{id}/simulate-checkout. Absent on every provider price and always in production.
- No other fields are allowed.

### QuoteReadiness

Type: object

- `routeId` (string, required)
- `provider` (string, required)
- `customerId` (string, required, nullable)
- `status` (string, required, one of `ready`, `action_required`, `pending`, `unknown`, `unavailable`)
- `checks` (object, required)
  - `kyc` (string, required, one of `required`, `not_required`, `unknown`): `not_required`: no KYC step is needed for this quote (on native Apple Pay with KYC before payment: the provider needs none, or its status read in this quote said complete). `required`: the customer's KYC is needed first (`nextAction` says how). `unknown`: only the provider can tell, at payment.
  - No other fields are allowed.
- `missing` (array of string, required)
- `nextAction` (one of: object | object | object | object | object | object | object | object | object, required, nullable)
  - Variant 1: object
    - `type` (string, required, one of `create_customer`)
    - `endpoint` (string, required, one of `POST /v1/customers`)
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `provide_share_token`)
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - No other fields are allowed.
  - Variant 3: object
    - `type` (string, required, one of `provide_ssn`)
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `endpoint` (string, required, one of `POST /v1/customers/{id}/identity/ssn`)
    - No other fields are allowed.
  - Variant 4: object
    - `type` (string, required, one of `provide_data`)
    - `dataRequestIds` (array of string, required, min items 1)
    - No other fields are allowed.
  - Variant 5: object
    - `type` (string, required, one of `wait_for_review`)
    - No other fields are allowed.
  - Variant 6: object
    - `type` (string, required, one of `contact_support`)
    - No other fields are allowed.
  - Variant 7: object
    - `type` (string, required, one of `start_provider_kyc`)
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `endpoint` (string, required, one of `POST /v1/customers/{id}/identity`)
    - No other fields are allowed.
  - Variant 8: object
    - `type` (string, required, one of `share_rheon_kyc`)
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `endpoint` (string, required, one of `POST /v1/customers/{id}/identity`)
    - No other fields are allowed.
  - Variant 9: object
    - `type` (string, required, one of `open_provider_page`)
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `purpose` (string, required, documented values `provider_kyc`, open: other values can appear): Documented values: `provider_kyc`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
    - No other fields are allowed.
- No other fields are allowed.

### ProviderTermsResponse

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required)
- `termsVersion` (string, required, pattern `^trm_[0-9a-f]{24}$`): This set of links. Send it as `termsVersion` with `termsAccepted: true` once the user accepted them; the same links always have the same version.
- `links` (array of object, required, min items 1): Show every link to the user, in this order, and ask them to accept the terms before you send `termsAccepted: true`.
  - Each item:
    - `name` (string, required)
    - `url` (string (uri), required)
    - No other fields are allowed.
- No other fields are allowed.

### PayoutBanksResponse

Type: object

- `routeId` (string, required)
- `paymentMethod` (string, required)
- `banks` (array of object, required)
  - Each item:
    - `bankId` (string, required): Send as destination.payoutAccount.bankId on this route.
    - `name` (string, required): The bank's name, as the provider lists it.
    - No other fields are allowed.
- No other fields are allowed.

### CreateTransactionRequest

Type: any of: object | object | object | object | object

- Variant 1: object
  - `quoteId` (string, required, min length 1)
  - `payer` (object, optional): Mobile money buys only (`*_wallet_transfer`), and required there: the user's own mobile money wallet that pays. `phoneNumber` in E.164 with the route's country code; `bankId` its wallet provider from GET /v1/routes/{id}/payout-banks. On a bank buy of any other method the answer is 400 `payer_not_supported`; other bodies do not take the field.
    - `phoneNumber` (string, required, min length 1, max length 32)
    - `bankId` (string, required, min length 1, max length 64)
    - No other fields are allowed.
  - `destination` (any of: object | object, required)
    - Variant 1: object
      - `walletAddress` (string, required, min length 1): The user's wallet that receives the crypto, on the route's chain.
      - No other fields are allowed.
    - Variant 2: object
      - `walletId` (string, required, min length 1, max length 200): Rheon's durable bound-wallet ID, not the provider's providerWalletId. Sandbox bank buy only; exclusive with walletAddress. Resolved for the quote's stored customer, partner, environment, audience and chain. Customer-External-Id is required on wallet operations, NOT on this transaction call: your backend must authorize the quote for its signed-in user. Missing/foreign binding: 404 not_found; disabled access: 403 permission_denied/not_enabled; incompatible audience or chain: 403 permission_denied/wallet_proof_unavailable. Refusal does not consume the quote. Requires the payments grant, JSON, Bearer auth and a distinct stable Idempotency-Key. Success and replay: 201; changed request under a used key: 409 idempotency_conflict; expired/used quote: 400 quote_expired; unresolved KYC: 422 identity_required.
      - No other fields are allowed.
  - No other fields are allowed.
- Variant 2: object
  - `quoteId` (string, required, min length 1)
  - `source` (object, required)
    - `walletAddress` (string, required, min length 1): The wallet the user sends the crypto from: the only wallet the provider accepts it from.
    - No other fields are allowed.
  - `destination` (any of: object | object, required)
    - Variant 1: object
      - `bankAccount` (object, required)
        - `iban` (string, required, min length 1, max length 64)
        - `firstName` (string, optional, min length 1, max length 100)
        - `lastName` (string, optional, min length 1, max length 100)
        - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
        - `thirdParty` (boolean, optional, one of `true`): A company customer's payout to someone else's account (a supplier): the payee's IBAN, and its firstName and lastName or companyName. Only for a verified company; without it the account must be the customer's own.
        - No other fields are allowed.
      - No other fields are allowed.
    - Variant 2: object
      - `payoutAccount` (one of: object | object | object | object | object | object | object | object | object | object | object | object | object | object | object, required)
        - Variant 1: object
          - `type` (string, required, one of `uk_bank`)
          - `sortCode` (string, required, min length 1, max length 16): The 6-digit sort code.
          - `accountNumber` (string, required, min length 1, max length 16): The 8-digit account number.
          - `firstName` (string, optional, min length 1, max length 100)
          - `lastName` (string, optional, min length 1, max length 100)
          - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
          - `thirdParty` (boolean, optional, one of `true`): A company customer's payout to someone else's account: a supplier or an employee. The holder is the payee, its firstName and lastName or companyName. Only for a verified company, on `sepa_payout`, `faster_payments_payout`, `ach_payout` and `wire_payout`; without it the account must be the customer's own.
          - No other fields are allowed.
        - Variant 2: object
          - `type` (string, required, one of `mx_clabe`)
          - `clabe` (string, required, min length 1, max length 32): The 18-digit CLABE; its check digit must be valid.
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
        - Variant 3: object
          - `type` (string, required, one of `us_bank`)
          - `routingNumber` (string, required, min length 1, max length 16): The 9-digit ABA routing number.
          - `accountNumber` (string, required, min length 1, max length 24): The account number, 4 to 17 digits.
          - `firstName` (string, optional, min length 1, max length 100)
          - `lastName` (string, optional, min length 1, max length 100)
          - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
          - `address` (object, required)
            - `line1` (string, required, min length 1, max length 100)
            - `line2` (string, optional, max length 100)
            - `city` (string, required, min length 1, max length 100)
            - `postalCode` (string, required, min length 1, max length 20)
            - `country` (string, required, min length 2, max length 2)
            - `state` (string, required, min length 1, max length 10)
            - No other fields are allowed.
          - `thirdParty` (boolean, optional, one of `true`): A company customer's payout to someone else's account: a supplier or an employee. The holder is the payee, its firstName and lastName or companyName. Only for a verified company, on `sepa_payout`, `faster_payments_payout`, `ach_payout` and `wire_payout`; without it the account must be the customer's own.
          - No other fields are allowed.
        - Variant 4: object
          - `type` (string, required, one of `swift`)
          - `bic` (string, required, min length 1, max length 16): The bank's 8 or 11 character BIC.
          - `accountNumber` (string, required, min length 1, max length 40): The account number or IBAN the bank knows, 4 to 34 letters or digits.
          - `firstName` (string, optional, min length 1, max length 100)
          - `lastName` (string, optional, min length 1, max length 100)
          - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
          - `address` (object, required)
            - `line1` (string, required, min length 1, max length 100)
            - `line2` (string, optional, max length 100)
            - `city` (string, required, min length 1, max length 100)
            - `postalCode` (string, required, min length 1, max length 20)
            - `country` (string, required, min length 2, max length 2)
            - `state` (string, required, min length 1, max length 10)
            - No other fields are allowed.
          - No other fields are allowed.
        - Variant 5: object
          - `type` (string, required, one of `au_bank`)
          - `bsb` (string, required, min length 1, max length 10): The account's 6-digit BSB (bank and branch).
          - `accountNumber` (string, required, min length 1, max length 16): The account number at that BSB, 4 to 10 digits.
          - `firstName` (string, optional, min length 1, max length 100)
          - `lastName` (string, optional, min length 1, max length 100)
          - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
          - `address` (object, required)
            - `line1` (string, required, min length 1, max length 100)
            - `line2` (string, optional, max length 100)
            - `city` (string, required, min length 1, max length 100)
            - `postalCode` (string, required, min length 1, max length 20)
            - `country` (string, required, min length 2, max length 2)
            - `state` (string, required, min length 1, max length 10)
            - No other fields are allowed.
          - No other fields are allowed.
        - Variant 6: object
          - `type` (string, required, one of `ae_iban`)
          - `iban` (string, required, min length 1, max length 40): The UAE IBAN (AE...).
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - `address` (object, required)
            - `line1` (string, required, min length 1, max length 100)
            - No other fields are allowed.
          - No other fields are allowed.
        - Variant 7: object
          - `type` (string, required, one of `alipay`)
          - `phoneNumber` (string, required, min length 1, max length 24): The phone number the wallet is registered to, in E.164 form (+86...).
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
        - Variant 8: object
          - `type` (string, required, one of `wechat_pay`)
          - `phoneNumber` (string, required, min length 1, max length 24): The phone number the wallet is registered to, in E.164 form (+86...).
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
        - Variant 9: object
          - `type` (string, required, one of `upi`)
          - `vpa` (string, required, min length 1, max length 320): The UPI address (name@bank).
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
        - Variant 10: object
          - `type` (string, required, one of `in_bank`)
          - `ifsc` (string, required, min length 1, max length 16): The branch's 11-character IFSC: 4 letters, a 0, then 6 letters or digits.
          - `accountNumber` (string, required, min length 1, max length 24): The account number, 9 to 18 digits.
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
        - Variant 11: object
          - `type` (string, required, one of `pix`)
          - `pixKey` (string, required, min length 1, max length 77): The customer's own Pix key: an email, a +55 phone number, a CPF or CNPJ, or a random key.
          - No other fields are allowed.
        - Variant 12: object
          - `type` (string, required, one of `breb`)
          - `key` (string, required, min length 1, max length 80): The customer's own Bre-B key: an alias (@...), a mobile number, an email or an ID document number.
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
        - Variant 13: object
          - `type` (string, required, one of `local_bank`)
          - `bankId` (string, required, min length 1, max length 40): The bank, by its bankId from GET /v1/routes/{id}/payout-banks.
          - `accountNumber` (string, required, min length 1, max length 40): The account number at that bank, 4 to 34 letters or digits.
          - `firstName` (string, optional, min length 1, max length 100)
          - `lastName` (string, optional, min length 1, max length 100)
          - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
          - `address` (object, optional): Required on my_bank_payout (MYR), ca_bank_payout (CAD), jp_bank_payout (JPY) and jm_bank_payout (JMD).
            - `line1` (string, required, min length 1, max length 100)
            - `line2` (string, optional, max length 100)
            - `city` (string, required, min length 1, max length 100)
            - `postalCode` (string, required, min length 1, max length 20)
            - `country` (string, required, min length 2, max length 2)
            - `state` (string, required, min length 1, max length 10)
            - No other fields are allowed.
          - `phoneNumber` (string, optional, min length 1, max length 24): The holder's phone number in international format. Required on jp_bank_payout, gt_bank_payout, jm_bank_payout and on kr_bank_payout to a person's account; absent on the others.
          - `branchNumber` (string, optional, min length 1, max length 16): The account's branch number, digits: 3 on jp_bank_payout; required there and on jm_bank_payout and bd_bank_payout, absent on the others.
          - `routingNumber` (string, optional, min length 1, max length 12): The Canadian routing number: 0, the 3-digit institution and the 5-digit transit number (9 digits), or the 5-digit transit number. Required on ca_bank_payout, absent on the others.
          - `nationality` (string, optional, min length 2, max length 2): The holder's nationality, ISO 3166-1 alpha-2. Required on jp_bank_payout to a person's account; absent on the others.
          - `idDocument` (object, optional): The holder's own ID document: its type and number (4 to 20 letters or digits). Required on bo_bank_payout (national_id or resident_card) and on a person's account on cl_bank_payout, do_bank_payout (any of the four) and co_bank_payout (national_id, resident_card or passport); absent on the others.
            - `type` (string, required, one of `national_id`, `resident_card`, `passport`, `driving_license`)
            - `number` (string, required, min length 1, max length 20)
            - No other fields are allowed.
          - `bankAccountType` (string, optional, one of `checking`, `savings`, `deposit`, `other`): The account's kind. Required on cl_bank_payout, do_bank_payout, gt_bank_payout, jm_bank_payout and co_bank_payout (not other there); absent on the others.
          - `taxId` (string, optional, min length 1, max length 24): The company's tax id (RUT in Chile, RNC in the Dominican Republic, NIT in Colombia), 4 to 20 letters or digits. Required on a company's account on cl_bank_payout, do_bank_payout and co_bank_payout; absent on the others.
          - `city` (string, optional, min length 1, max length 60): The holder's city. Required on cl_bank_payout, absent on the others.
          - No other fields are allowed.
        - Variant 14: object
          - `type` (string, required, one of `local_iban`)
          - `iban` (string, required, min length 1, max length 42): The account's IBAN, of the route's country; its check digits must be valid.
          - `bankId` (string, optional, min length 1, max length 40): The bank, by its bankId from GET /v1/routes/{id}/payout-banks. Required on sa_bank_payout and eg_bank_payout, absent on the others.
          - `firstName` (string, optional, min length 1, max length 100)
          - `lastName` (string, optional, min length 1, max length 100)
          - `companyName` (string, optional, min length 1, max length 140): A company customer's own account: its legal name, instead of firstName and lastName. A company customer must send it.
          - `address` (object, optional): Required on eg_bank_payout (EGP).
            - `line1` (string, required, min length 1, max length 100)
            - `line2` (string, optional, max length 100)
            - `city` (string, required, min length 1, max length 100)
            - `postalCode` (string, required, min length 1, max length 20)
            - `country` (string, required, min length 2, max length 2)
            - `state` (string, required, min length 1, max length 10)
            - No other fields are allowed.
          - `phoneNumber` (string, optional, min length 1, max length 24): The holder's phone number in international format. Required on cr_bank_payout, absent on the others.
          - `taxId` (string, optional, min length 1, max length 24): The company's tax id (Costa Rica's cédula jurídica), 4 to 20 letters or digits. Required on cr_bank_payout, absent on the others.
          - No other fields are allowed.
        - Variant 15: object
          - `type` (string, required, one of `mobile_wallet`)
          - `bankId` (string, required, min length 1, max length 40): The wallet provider, by its bankId (`ewl_...`) from GET /v1/routes/{id}/payout-banks.
          - `phoneNumber` (string, required, min length 1, max length 24): The wallet's phone number in international format, such as +8801712345678.
          - `firstName` (string, required, min length 1, max length 100)
          - `lastName` (string, required, min length 1, max length 100)
          - No other fields are allowed.
      - `purpose` (string, optional, documented values `family_support`, `personal_transfer`, `salary`, open: other values can appear): Documented values: `family_support`, `personal_transfer`, `salary`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
      - No other fields are allowed.
  - No other fields are allowed.
- Variant 3: object
  - `quoteId` (string, required, min length 1)
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The user's email, required on every operation of a route whose provider needs the user's email on every request; used for this request only, kept nowhere. At most 64 characters where that provider limits the email length: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field` `email` and `details.maxLength` 64, before any provider call.
  - No other fields are allowed.
- Variant 4: object
  - `quoteId` (string, required, min length 1)
  - `destination` (object, required)
    - `walletAddress` (string, required, min length 1): The user's wallet that receives the crypto, on the route's chain.
    - No other fields are allowed.
  - `userIp` (string, required, min length 1, max length 64): The user's own public IP address as your backend saw it. A private, loopback or other non-public address answers `400`.
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The user's email, required on every operation of a route whose provider needs the user's email on every request; used for this request only, kept nowhere. At most 64 characters where that provider limits the email length: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field` `email` and `details.maxLength` 64, before any provider call.
  - `redirectUrl` (string (uri), optional, max length 2048): Where the provider's card page sends the user back after the payment: an https address of yours, at most 2048 characters. Optional; without it the page's own setting applies.
  - No other fields are allowed.
- Variant 5: object
  - `quoteId` (string, required, min length 1)
  - `source` (object, required)
    - `walletAddress` (string, required, min length 1): The wallet the user sends the crypto from; the provider returns the crypto there if the cash-out fails on its side.
    - No other fields are allowed.
  - `email` (string (email), required, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`): The user's email, required on every operation of a route whose provider needs the user's email on every request; used for this request only, kept nowhere. At most 64 characters where that provider limits the email length: a longer one answers `400 invalid_request` with `details.reason` `email_too_long`, `details.field` `email` and `details.maxLength` 64, before any provider call.
  - No other fields are allowed.

### CreateTransactionResponse

Type: object

- `transactionId` (string, required)
- `status` (string, required, one of `preparing`, `action_required`, `awaiting_user`, `processing`, `manual_review`, `unknown`, `completed`, `failed`, `expired`, `refunding`, `refunded`)
- `instructions` (one of: object | object | object | object | object | object | object, required, nullable): The step the user must take now, or null when there is nothing for the user to do. It is present only in these states: bank on-ramp `bank_transfer` details, or on `bo_qr_transfer` `open_url` with purpose `bank_payment_page` (the provider's page to pay on, until its `expiresAt`), or on a mobile money buy (`*_wallet_transfer`) `confirm_on_phone` (the user approves the request on their phone, until its `expiresAt`), while `status` is `awaiting_user`; bank off-ramp `send_crypto` while `status` is `action_required`; native Apple Pay `present_apple_pay` and native Google Pay `present_google_pay` (show the sheet) and `open_url` with purpose `provider_kyc` (the provider asks for KYC; the payment continues there) while `status` is `action_required`; card cash-out `open_url` with purpose `card_payout_setup` (the provider's card cash-out page) while `status` is `action_required` and before its `expiresAt`, then, once the provider accepted the user's cash-out, `send_crypto` (send exactly `amount` to `address` in one transfer) while `status` is `action_required` and before its `expiresAt`; card checkout `open_url` with purpose `card_checkout` (the provider's card page) while `status` is `action_required` and before its `expiresAt`, and `open_url` with purpose `provider_kyc` and `paymentHold` (the card is authorized and held until the user passes the provider's verification; no end time is given) while `status` is `action_required`. In every other status it is null: a payment that is in progress, done or ended never shows its old step again, so the user is never asked to pay or send twice. While Rheon waits for the provider (for example right after the create) it is null too: keep polling GET /v1/transactions/{id}. On the off-ramp it can briefly be null in `action_required` when the funding address could not be fetched yet; keep polling. On a card cash-out each step is shown only before its own `expiresAt`, never after, even while `status` is still `action_required`.
  - Variant 1: object
    - `type` (string, required, one of `bank_transfer`)
    - `reference` (string, required)
    - `details` (object, required)
      - any key: string
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `confirm_on_phone`)
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
  - Variant 3: object
    - `type` (string, required, one of `send_crypto`)
    - `address` (string, required)
    - `chain` (string, required)
    - `asset` (string, required)
    - `contract` (string, optional)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `fromAddress` (string, optional)
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `rules` (array of string, optional, each item one of `exact_amount`, `single_transaction`, `from_address_only`)
    - No other fields are allowed.
  - Variant 4: object
    - `type` (string, required, one of `open_url`)
    - `url` (string (uri), required)
    - `purpose` (string, optional, documented values `card_checkout`, `provider_kyc`, `card_payout_setup`, `bank_payment_page`, open: other values can appear): Why the user opens the page: `card_checkout` = the provider's hosted card payment page; `apple_pay_checkout` = sandbox Apple Pay on the provider's hosted mobile-pay page (not a native sheet); `provider_kyc` = the provider's own identity check, asked at payment time (on native Apple Pay the payment continues there; on a card checkout the card is authorized and held until the user passes it); `card_payout_setup` = the provider's hosted card cash-out page, where the user enters the card to be paid and sees where to send the crypto; `bank_payment_page` = the provider's hosted bank payment page of a bank on-ramp (`bo_qr_transfer`), where the user pays from their bank app (by QR code), until `expiresAt`. Absent on older answers. Documented values: `card_checkout`, `provider_kyc`, `card_payout_setup`, `bank_payment_page`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `paymentHold` (one of: object | object, optional)
      - Variant 1: object
        - `status` (string, required, one of `held_until`)
        - `until` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
        - No other fields are allowed.
      - Variant 2: object
        - `status` (string, required, one of `cancelled`)
        - No other fields are allowed.
    - No other fields are allowed.
  - Variant 5: object
    - `type` (string, required, one of `poll`)
    - `intervalMs` (integer, required, min 0, max 9007199254740991)
    - No other fields are allowed.
  - Variant 6: object
    - `type` (string, required, one of `present_apple_pay`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `currency` (string, required)
    - `merchantCountryCode` (string, required, min length 2, max length 2)
    - `processorName` (string, required)
    - `supportedNetworks` (array of string, required)
    - `merchantCapabilities` (array of string, required)
    - `requiredBillingContactFields` (array of string, required)
    - `requiredShippingContactFields` (array of string, optional)
    - `termsLinks` (array of object, required)
      - Each item:
        - `name` (string, required)
        - `url` (string (uri), required)
        - No other fields are allowed.
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `submit` (object, required)
      - `method` (string, required, one of `POST`)
      - `path` (string, required)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 7: object
    - `type` (string, required, one of `present_google_pay`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `currency` (string, required)
    - `environment` (string, required, one of `TEST`, `PRODUCTION`)
    - `merchantId` (string, required)
    - `merchantName` (string, required)
    - `merchantCountryCode` (string, required, min length 2, max length 2)
    - `allowedAuthMethods` (array of string, required)
    - `allowedCardNetworks` (array of string, required)
    - `protocolVersion` (string, required)
    - `publicKey` (string, required)
    - `termsLinks` (array of object, required)
      - Each item:
        - `name` (string, required)
        - `url` (string (uri), required)
        - No other fields are allowed.
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `submit` (object, required)
      - `method` (string, required, one of `POST`)
      - `path` (string, required)
      - No other fields are allowed.
    - No other fields are allowed.
- `deliveredAmount` (object, required, nullable)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `destination` (any of: object | object | object | object, required, nullable): Where the money goes. Crypto delivered to a wallet (bank on-ramp, card checkout, native Apple Pay, virtual account deposit): `walletAddress` and its `chain` (the delivered asset's chain). Bank off-ramp paid out in EUR by SEPA: `bankAccount.ibanLast4`, the last 4 characters of the customer's IBAN; `ibanLast4` is null on off-ramps created before 2026-10-12. Bank off-ramp in another currency: `payoutAccount.last4`, the last 4 characters of the account number (UK, US or SWIFT account number, CLABE, UAE IBAN, wallet phone number, UPI address). Rheon never answers the full account number or the holder names. null when not known.
  - Variant 1: object
    - `walletAddress` (string, required)
    - `chain` (string, required)
    - No other fields are allowed.
  - Variant 2: object
    - `bankAccount` (object, required)
      - `ibanLast4` (string, required, nullable)
      - `thirdParty` (boolean, optional, one of `true`)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 3: object
    - `payoutAccount` (object, required)
      - `last4` (string, required)
      - `thirdParty` (boolean, optional, one of `true`)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 4: object
    - `card` (object, required)
      - `currency` (string, required)
      - No other fields are allowed.
    - No other fields are allowed.
- `source` (object, required, nullable): Where the money comes from, when it is a wallet: on a bank off-ramp the customer's sending wallet (`walletAddress`, `chain`), the only wallet the crypto may come from. null on every other product.
  - `walletAddress` (string, required)
  - `chain` (string, required)
  - No other fields are allowed.
- `deliveryProof` (one of: object | object | object, required, nullable): The proof that the money got there, null until `status` is `completed`. Crypto delivered to a wallet: `type: onchain` with the `chain` and the `transactionHash` of the transfer to the wallet. A bank payout: `type: bank_payout` with the provider's `reference` for the payout (a bank payout has no on-chain hash; give this reference when the customer asks their bank or support about the payment). A card cash-out paid out to the user's card: `type: card_payout` with the provider's `reference` for that payout. null when the payment completed without a proof Rheon can show.
  - Variant 1: object
    - `type` (string, required, one of `onchain`)
    - `chain` (string, required)
    - `transactionHash` (string, required)
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `bank_payout`)
    - `reference` (string, required)
    - No other fields are allowed.
  - Variant 3: object
    - `type` (string, required, one of `card_payout`)
    - `reference` (string, required)
    - No other fields are allowed.
- `statusUrl` (string, required)
- No other fields are allowed.

### TransactionResponse

Type: object

- `transactionId` (string, required)
- `product` (string, required, documented values `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`, open: other values can appear): What the route does: `bank_onramp` (bank on-ramp: the user pays by bank transfer and gets crypto in their wallet), `bank_offramp` (bank off-ramp: the user sends crypto and the money is paid out to their own bank account), `virtual_account` (an IBAN for the user: every deposit to it is delivered as crypto to their wallet), `card_onramp` (card checkout: the user pays by card on the provider's hosted page and gets crypto in their wallet), `apple_pay_hosted_onramp` (hosted Apple Pay: the user pays on the provider's mobile-pay page and gets crypto in their wallet), `apple_pay_onramp` (native Apple Pay: the user pays with Apple Pay in your app or on your website and gets crypto in their wallet), `card_offramp` (card cash-out: the user sells crypto on the provider's hosted page and the money is paid out to the user's card), `google_pay_onramp` (native Google Pay: the user pays with Google Pay in your Android app or on your website, on Android, Apple devices and computers, and gets crypto in their wallet), `card_issuing` (card issuing: the provider issues the user a card that spends from the user's own wallet through a spending approval the wallet signs; Rheon holds no money and no card number; not priced). Documented values: `bank_onramp`, `bank_offramp`, `virtual_account`, `card_onramp`, `apple_pay_onramp`, `card_offramp`, `google_pay_onramp`, `card_issuing`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
- `routeId` (string, required)
- `provider` (string, required)
- `quoteId` (string, required, nullable)
- `customerId` (string, required, nullable)
- `status` (string, required, one of `preparing`, `action_required`, `awaiting_user`, `processing`, `manual_review`, `unknown`, `completed`, `failed`, `expired`, `refunding`, `refunded`): The transaction's status. On a card cash-out, `failed` and `expired` are not final: either can still move to `manual_review` (`failureReason` `provider_outcome_disputed`, `fundsNotice` `provider_records_disagree`) at any later time, with no time limit, when the provider reports that it paid the card; an `expired` one also moves there when a deposit sent inside the cash-out's window is found later. Partners must not pay the user back or ask the user to send again because of `failed` or `expired` alone; keep showing the latest status (read the transaction again whenever you show it). A `refunded` card cash-out (the crypto sent back to the user's wallet, see `returned`) can move to `manual_review` the same way, at any later time, when the provider reports that it paid the card. `completed` is the only certain end of a card cash-out. On a bank off-ramp, `completed` means the provider paid out; the receiving bank can still return the payout later, with no time limit, and the transaction then moves to `refunding` and `refunded` (the provider refunds the sender; `deliveredAmount` becomes null).
- `instructions` (one of: object | object | object | object | object | object | object, required, nullable): The step the user must take now, or null when there is nothing for the user to do. It is present only in these states: bank on-ramp `bank_transfer` details, or on `bo_qr_transfer` `open_url` with purpose `bank_payment_page` (the provider's page to pay on, until its `expiresAt`), or on a mobile money buy (`*_wallet_transfer`) `confirm_on_phone` (the user approves the request on their phone, until its `expiresAt`), while `status` is `awaiting_user`; bank off-ramp `send_crypto` while `status` is `action_required`; native Apple Pay `present_apple_pay` and native Google Pay `present_google_pay` (show the sheet) and `open_url` with purpose `provider_kyc` (the provider asks for KYC; the payment continues there) while `status` is `action_required`; card cash-out `open_url` with purpose `card_payout_setup` (the provider's card cash-out page) while `status` is `action_required` and before its `expiresAt`, then, once the provider accepted the user's cash-out, `send_crypto` (send exactly `amount` to `address` in one transfer) while `status` is `action_required` and before its `expiresAt`; card checkout `open_url` with purpose `card_checkout` (the provider's card page) while `status` is `action_required` and before its `expiresAt`, and `open_url` with purpose `provider_kyc` and `paymentHold` (the card is authorized and held until the user passes the provider's verification; no end time is given) while `status` is `action_required`. In every other status it is null: a payment that is in progress, done or ended never shows its old step again, so the user is never asked to pay or send twice. While Rheon waits for the provider (for example right after the create) it is null too: keep polling GET /v1/transactions/{id}. On the off-ramp it can briefly be null in `action_required` when the funding address could not be fetched yet; keep polling. On a card cash-out each step is shown only before its own `expiresAt`, never after, even while `status` is still `action_required`.
  - Variant 1: object
    - `type` (string, required, one of `bank_transfer`)
    - `reference` (string, required)
    - `details` (object, required)
      - any key: string
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `confirm_on_phone`)
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
  - Variant 3: object
    - `type` (string, required, one of `send_crypto`)
    - `address` (string, required)
    - `chain` (string, required)
    - `asset` (string, required)
    - `contract` (string, optional)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `fromAddress` (string, optional)
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `rules` (array of string, optional, each item one of `exact_amount`, `single_transaction`, `from_address_only`)
    - No other fields are allowed.
  - Variant 4: object
    - `type` (string, required, one of `open_url`)
    - `url` (string (uri), required)
    - `purpose` (string, optional, documented values `card_checkout`, `provider_kyc`, `card_payout_setup`, `bank_payment_page`, open: other values can appear): Why the user opens the page: `card_checkout` = the provider's hosted card payment page; `apple_pay_checkout` = sandbox Apple Pay on the provider's hosted mobile-pay page (not a native sheet); `provider_kyc` = the provider's own identity check, asked at payment time (on native Apple Pay the payment continues there; on a card checkout the card is authorized and held until the user passes it); `card_payout_setup` = the provider's hosted card cash-out page, where the user enters the card to be paid and sees where to send the crypto; `bank_payment_page` = the provider's hosted bank payment page of a bank on-ramp (`bo_qr_transfer`), where the user pays from their bank app (by QR code), until `expiresAt`. Absent on older answers. Documented values: `card_checkout`, `provider_kyc`, `card_payout_setup`, `bank_payment_page`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
    - `expiresAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `paymentHold` (one of: object | object, optional)
      - Variant 1: object
        - `status` (string, required, one of `held_until`)
        - `until` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
        - No other fields are allowed.
      - Variant 2: object
        - `status` (string, required, one of `cancelled`)
        - No other fields are allowed.
    - No other fields are allowed.
  - Variant 5: object
    - `type` (string, required, one of `poll`)
    - `intervalMs` (integer, required, min 0, max 9007199254740991)
    - No other fields are allowed.
  - Variant 6: object
    - `type` (string, required, one of `present_apple_pay`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `currency` (string, required)
    - `merchantCountryCode` (string, required, min length 2, max length 2)
    - `processorName` (string, required)
    - `supportedNetworks` (array of string, required)
    - `merchantCapabilities` (array of string, required)
    - `requiredBillingContactFields` (array of string, required)
    - `requiredShippingContactFields` (array of string, optional)
    - `termsLinks` (array of object, required)
      - Each item:
        - `name` (string, required)
        - `url` (string (uri), required)
        - No other fields are allowed.
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `submit` (object, required)
      - `method` (string, required, one of `POST`)
      - `path` (string, required)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 7: object
    - `type` (string, required, one of `present_google_pay`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `currency` (string, required)
    - `environment` (string, required, one of `TEST`, `PRODUCTION`)
    - `merchantId` (string, required)
    - `merchantName` (string, required)
    - `merchantCountryCode` (string, required, min length 2, max length 2)
    - `allowedAuthMethods` (array of string, required)
    - `allowedCardNetworks` (array of string, required)
    - `protocolVersion` (string, required)
    - `publicKey` (string, required)
    - `termsLinks` (array of object, required)
      - Each item:
        - `name` (string, required)
        - `url` (string (uri), required)
        - No other fields are allowed.
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `submit` (object, required)
      - `method` (string, required, one of `POST`)
      - `path` (string, required)
      - No other fields are allowed.
    - No other fields are allowed.
- `sourceAmount` (object, required, nullable)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `paidAmount` (object, optional, nullable): Actual recorded funding in the source asset, separate from sourceAmount (the requested/quoted amount). null until funding evidence and its amount are recorded, or on a simulated sandbox transaction. Never filled from a quote, and not proof of delivery. A provider that omits the funding amount leaves this null. New reads include this field; optional for older responses.
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `expectedDeliveredAmount` (object, required, nullable)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `totalFee` (object, required, nullable): The total fee in the source asset, from the quote's fee breakdown; null when that breakdown cannot be expressed in the source asset. On a card cash-out this is the quoted fee: the fee taken on the actual payout can differ (for example when the user sent another amount), and `deliveredAmount` is the net amount paid to the card.
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `deliveredAmount` (object, required, nullable)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `receivedAmount` (object, optional, nullable): Card cash-out only, absent for every other product: the crypto that reached the deposit address, in the source asset, as Rheon read it on chain (null until then). This is money received, not a payout: `deliveredAmount` stays null until the card is paid.
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `returned` (object, optional, nullable): Card cash-out only, absent for every other product: the crypto Rheon proved was sent back to the user's refund wallet after the cash-out failed, in the source asset, with the hashes of the transfers on the source chain; null until Rheon proved one. Rheon proves it from the provider's own record tying the return to this cash-out and from the transfer on chain. `status` is then `refunded`; when `amount` is less than `receivedAmount`, the rest was not returned yet (`fundsNotice` `crypto_partly_returned`).
  - `amount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `transactionHashes` (array of string, required)
  - No other fields are allowed.
- `destination` (any of: object | object | object | object, required, nullable): Where the money goes. Crypto delivered to a wallet (bank on-ramp, card checkout, native Apple Pay, virtual account deposit): `walletAddress` and its `chain` (the delivered asset's chain). Bank off-ramp paid out in EUR by SEPA: `bankAccount.ibanLast4`, the last 4 characters of the customer's IBAN; `ibanLast4` is null on off-ramps created before 2026-10-12. Bank off-ramp in another currency: `payoutAccount.last4`, the last 4 characters of the account number (UK, US or SWIFT account number, CLABE, UAE IBAN, wallet phone number, UPI address). Rheon never answers the full account number or the holder names. null when not known.
  - Variant 1: object
    - `walletAddress` (string, required)
    - `chain` (string, required)
    - No other fields are allowed.
  - Variant 2: object
    - `bankAccount` (object, required)
      - `ibanLast4` (string, required, nullable)
      - `thirdParty` (boolean, optional, one of `true`)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 3: object
    - `payoutAccount` (object, required)
      - `last4` (string, required)
      - `thirdParty` (boolean, optional, one of `true`)
      - No other fields are allowed.
    - No other fields are allowed.
  - Variant 4: object
    - `card` (object, required)
      - `currency` (string, required)
      - No other fields are allowed.
    - No other fields are allowed.
- `source` (object, required, nullable): Where the money comes from, when it is a wallet: on a bank off-ramp the customer's sending wallet (`walletAddress`, `chain`), the only wallet the crypto may come from. null on every other product.
  - `walletAddress` (string, required)
  - `chain` (string, required)
  - No other fields are allowed.
- `deliveryProof` (one of: object | object | object, required, nullable): The proof that the money got there, null until `status` is `completed`. Crypto delivered to a wallet: `type: onchain` with the `chain` and the `transactionHash` of the transfer to the wallet. A bank payout: `type: bank_payout` with the provider's `reference` for the payout (a bank payout has no on-chain hash; give this reference when the customer asks their bank or support about the payment). A card cash-out paid out to the user's card: `type: card_payout` with the provider's `reference` for that payout. null when the payment completed without a proof Rheon can show.
  - Variant 1: object
    - `type` (string, required, one of `onchain`)
    - `chain` (string, required)
    - `transactionHash` (string, required)
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `bank_payout`)
    - `reference` (string, required)
    - No other fields are allowed.
  - Variant 3: object
    - `type` (string, required, one of `card_payout`)
    - `reference` (string, required)
    - No other fields are allowed.
- `failureReason` (string, required, nullable): Why the transaction failed, in plain words, or null. On a bank on-ramp, a reason starting with `different_amount_not_accepted` means the user paid another amount than quoted: it was not accepted and nothing is delivered; the money is held by the payment provider until it is claimed and Rheon asks the payment provider to send it back to the sender (see `fundsNotice`); if a delivery is reported for it afterwards, the reason says so instead and Rheon checks it. On native Apple Pay, a reason starting with `provider_kyc_required` (status `expired`, only on routes where Rheon asks for KYC before payment) means the provider still asked for the user's verification at payment: no KYC page is shown, the user does not pay on this transaction; quote again and pay with a new transaction. If the provider takes that payment late after all, the transaction moves on as normal and the reason becomes one starting with `late_payment_accepted`. On a bank off-ramp, a reason starting with `bank_account_name_mismatch` (status `failed`, before any transfer, so nothing moved and the user sends nothing) means the user's bank account (IBAN) is already saved for this customer under another holder name: the payout goes only to the name it was saved under, so ask the user to create a new transaction with that name or with a different bank account; the saved name is never returned. `payout_failed` on a card cash-out: the crypto was received (`receivedAmount`) and the provider reported the cash-out as failed, so Rheon paid nothing out; the amount is not returned yet, Rheon's team follows it up, and the user must not be asked to send again. This is not always final: if the provider later reports that it paid the card, the transaction moves to `manual_review` with `provider_outcome_disputed` and `fundsNotice` `provider_records_disagree` (see `status`). On a card cash-out that is `expired`: `user_did_not_start`, no cash-out was started in time (if the user still finishes on the provider's page, the transaction can still complete, and this reason is then cleared); `no_crypto_received`, no crypto arrived within 6 hours and nothing was paid out (this too moves to `manual_review` with `provider_outcome_disputed`, at any later time, if the provider later reports a payout or a deposit sent inside the window is found later). On a card cash-out in `manual_review`: `provider_outcome_disputed`, the provider's records disagree about this money (see `fundsNotice`); Rheon paid nothing out. Sandbox only: on native Apple Pay, a reason starting with `provider_sandbox_not_settled` means the provider's sandbox authorized the payment and then ended it without settling, which is the expected successful end of a sandbox test (no real money moves and no crypto is sent).
- `fundsNotice` (object, required, nullable): A plain notice about the money behind the transaction, or null when there is nothing to tell. `funds_received_after_end`: money arrived for the transaction after it ended (`status` is `expired` or `failed`), for example a different amount, several sends, a send from another wallet or a late one. It was not credited and does not go back on its own. On a bank on-ramp or a virtual account deposit the payment provider holds it until it is claimed, and may refund it to the sender after 30 days if nobody claims it; Rheon's team follows it up and asks the payment provider to send it back to the sender, and the user must not be asked to pay again for it. On a bank off-ramp (crypto sent after the transaction ended) Rheon's team follows it up and asks the payment provider to return it, and the user must not be asked to send it again. The status does not change because of it. `different_amount_not_accepted`: on a bank on-ramp the user paid another amount than the quoted one. It is not accepted for the transaction and nothing is delivered. The money is not credited and does not go back on its own: the payment provider holds it until it is claimed, and may refund it to the sender after 30 days if nobody claims it; Rheon asks the payment provider to send it back to the sender. The transaction is `failed` (later `refunding` or `refunded` when the refund is reported) with a `failureReason` starting `different_amount_not_accepted`, or stays `expired` when it had already expired. Do not show the bank details again; to pay, the user needs a new quote and transaction and must send exactly its amount with its reference. If a delivery is reported for it afterwards, `message` says so and that Rheon is checking it; do not ask the user to pay again until it is resolved. `received_amount_differs_from_quote`: deprecated on a bank on-ramp (2026-10-17), never given for a new bank on-ramp payment; it still appears on a bank on-ramp that recorded a received amount different from the quote before that date, and on a card cash-out once it is paid out on another crypto amount than quoted. Once `completed`, the transaction went on with the amount actually received and `deliveredAmount` shows the result; while it is still moving, `message` says it is not finished yet and that it completes with the amount received if it completes; when it is `failed`, `refunding`, `refunded` or `expired`, `message` says it did not complete and the transaction's `status` shows what happened. `receivedAmount` is what arrived and `expectedAmount` what was asked, both in the source asset. `status` is `open` while Rheon's team follows it up and `resolved` once it dealt with the money: the notice stays and `resolvedAt` says when; `message` becomes "Rheon has dealt with this money." for `funds_received_after_end`, and for `different_amount_not_accepted` and `received_amount_differs_from_quote` keeps its sentence about the amount with "Rheon has dealt with this money." added. Money that arrives after that opens it again (`open`, the total in `receivedAmount`). On a card cash-out only: `funds_after_cash_out_window` when crypto reached the deposit address after the cash-out had ended (after its 6 hour window, the transaction then `expired`, or after the provider ended it early, while the transaction still waits to expire): it was not paid out, the provider added it to the user's account with the provider as a deposit, the user can withdraw it from there, and Rheon cannot move it (`receivedAmount` is what arrived late); `provider_records_disagree` when the provider's records about the cash-out contradict each other (for example a payout reported after the provider expired it): the transaction is `manual_review`, Rheon paid nothing out, it must not be treated as paid, and `receivedAmount` is all the crypto that reached the deposit address, including crypto Rheon received and shows in the transaction's own `receivedAmount` (zero when nothing was found yet); `crypto_return_unconfirmed` when the provider reports crypto sent back to the user for this cash-out and Rheon has not confirmed it (Rheon's team checks it): it must not be treated as returned yet, and the user must not be asked to send again (`receivedAmount` is the crypto Rheon received); `crypto_partly_returned` when the cash-out is `refunded` but only part of the crypto Rheon received came back (`returned` shows how much): the rest was not paid out and not returned yet, Rheon's team follows it up, and the user must not be asked to send again; `extra_crypto_received` when more crypto reached the deposit address than the one transfer the provider processed for the cash-out (sent twice, or sent again after the payout): the provider pays out one transfer per cash-out, the extra was not paid out and is not returned automatically, Rheon's team follows it up, and the user must not be asked to send again (`receivedAmount` is the extra crypto only; the transaction's own `receivedAmount` stays the transfer that was processed). These stay `open` until Rheon's team dealt with them. A bank payment of the wrong amount, without the payment reference or with a wrong one, or paid after `expiresAt` is often never reported to Rheon at all: the transaction then shows `expired` with no notice. A second payment for a transaction the first payment already completed is not reported either: the transaction shows `completed` for the first payment, and only the second payment is held. If a user says they paid, send Rheon support the `transactionId`, the amount, the date and the reference they used; Rheon asks the payment provider to send the money back to the sender. If a user says they sent crypto for a bank off-ramp and the transaction shows no notice, send Rheon support the `transactionId`, the amount, the date and the transaction hash; Rheon support handles it.
  - `code` (string, required, one of `funds_received_after_end`, `different_amount_not_accepted`, `received_amount_differs_from_quote`, `funds_after_cash_out_window`, `provider_records_disagree`, `crypto_return_unconfirmed`, `crypto_partly_returned`, `extra_crypto_received`)
  - `receivedAmount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `expectedAmount` (object, required, nullable)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `message` (string, required)
  - `status` (string, required, one of `open`, `resolved`)
  - `resolvedAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `sync` (object, required)
  - `state` (string, required, one of `fresh`, `stale`, `syncing`, `error`)
  - `lastKnownStatus` (string, required, one of `preparing`, `action_required`, `awaiting_user`, `processing`, `manual_review`, `unknown`, `completed`, `failed`, `expired`, `refunding`, `refunded`)
  - `lastSyncedAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `simulated` (boolean, optional, one of `true`): Sandbox only: present (true) on a transaction moved by POST /v1/transactions/{id}/simulate-checkout, and on a native Apple Pay transaction priced with Rheon's sandbox fixed test rate (from its creation). Its outcomes are simulated, not reported by the provider. Absent otherwise, and always in production.
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### CreateVirtualAccountRequest

Type: object

- `provider` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `customerId` (string, required, min length 1)
- `destination` (object, required)
  - `walletAddress` (string, required, min length 1): The user's wallet that receives the crypto, on the route's chain.
  - No other fields are allowed.
- `walletProof` (object, optional)
  - `challengeId` (string, required, min length 1, max length 100)
  - `signature` (string, required, max length 1000, pattern `^0x[0-9a-fA-F]+$`)
  - No other fields are allowed.
- `reference` (string, optional, min length 1, max length 100)
- No other fields are allowed.

### CreateWebhookEndpointRequest

Registers the one webhook endpoint of this key's partner and environment.

Type: object

- `url` (string, required, min length 1, max length 2000): Where Rheon POSTs events: an `https://` URL on port 443 with a host name (no IP address, no user or password), whose host resolves only to public addresses.
- No other fields are allowed.

### WebhookEndpointResponse

Type: object

- `endpointId` (string, required)
- `url` (string, required)
- `keyId` (string, required)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `signingKey` (object, optional)
  - `keyId` (string, required): Sent with every delivery as the `Rheon-Key-Id` header.
  - `secret` (string, required): The HMAC-SHA256 secret, shown only in this answer (and a same-key retry of it). Keep it on your server.
  - No other fields are allowed.
- No other fields are allowed.

### WebhookEndpointList

Type: object

- `items` (array of object, required)
  - Each item:
    - `endpointId` (string, required)
    - `url` (string, required)
    - `keyId` (string, required)
    - `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `signingKey` (object, optional)
      - `keyId` (string, required): Sent with every delivery as the `Rheon-Key-Id` header.
      - `secret` (string, required): The HMAC-SHA256 secret, shown only in this answer (and a same-key retry of it). Keep it on your server.
      - No other fields are allowed.
    - No other fields are allowed.
- No other fields are allowed.

### DeleteWebhookEndpointResponse

Type: object

- `endpointId` (string, required)
- `deleted` (boolean, required, one of `true`)
- No other fields are allowed.

### WebhookEventList

Type: object

- `items` (array of object, required)
  - Each item:
    - `eventId` (string, required): Stable: a redelivery sends the same id. Deduplicate on it.
    - `type` (string, required, one of `transaction.updated`, `deposit.updated`, `virtual_account.updated`, `customer.identity.updated`, `customer.currency_access.updated`, `customer.kyb.updated`, `customer.kyc.updated`, `customer.cardholder.updated`, `card.updated`, `card.payment.updated`, `data_request.updated`)
    - `environment` (string, required, one of `sandbox`, `production`)
    - `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `data` (object, required)
      - `resourceType` (string, required, one of `transaction`, `deposit`, `virtual_account`, `customer`, `card`, `card_payment`, `data_request`)
      - `resourceId` (string, required)
      - `version` (integer, required, min 0, max 9007199254740991)
      - `virtualAccountId` (string, optional)
      - `target` (string, optional)
      - `currency` (string, optional)
      - `routeId` (string, optional)
      - `cardId` (string, optional)
      - No other fields are allowed.
    - `delivery` (object, required)
      - `state` (string, required, one of `pending`, `delivered`, `failed`, `dropped`)
      - `attempts` (integer, required, min 0, max 9007199254740991)
      - `lastStatus` (integer, required, nullable, min -9007199254740991, max 9007199254740991)
      - `lastAttemptAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
      - No other fields are allowed.
    - No other fields are allowed.
- No other fields are allowed.

### RedeliverWebhookEventResponse

Type: object

- `eventId` (string, required)
- `state` (string, required, one of `pending`)
- No other fields are allowed.

### CreateWalletChallengeRequest

Type: object

- `provider` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `routeId` (string, required, min length 1, max length 100)
- `customerId` (string, required, min length 1)
- `destination` (object, required)
  - `walletAddress` (string, required, min length 1): The user's wallet that receives the crypto, on the route's chain.
  - No other fields are allowed.
- No other fields are allowed.

### WalletChallengeResponse

Type: object

- `challengeId` (string, required)
- `message` (string, required)
- `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### VirtualAccountResponse

Type: object

- `virtualAccountId` (string, required)
- `customerId` (string, required)
- `provider` (string, required)
- `routeId` (string, required)
- `state` (string, required, one of `provisioning`, `active`, `inactive`)
- `destination` (object, required)
  - `walletAddress` (string, required)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `receivingDetails` (object, required, nullable)
  - any key: string
- `reference` (string, required, nullable)
- `close` (object, optional)
  - `state` (string, required, one of `requested`, `refused`)
  - `requestedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - `reason` (string, required, nullable)
  - No other fields are allowed.
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### DepositListResponse

Type: object

- `items` (array of object, required)
  - Each item:
    - `depositId` (string, required)
    - `virtualAccountId` (string, required)
    - `status` (string, required, one of `detected`, `processing`, `manual_review`, `funded`, `failed`, `refunding`, `refunded`, `unknown`)
    - `receivedAmount` (object, required, nullable)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `deliveredAmount` (object, required, nullable)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `totalFee` (object, required, nullable)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `providerReference` (string, required, nullable)
    - `senderReference` (string, required, nullable)
    - `failureReason` (string, required, nullable)
    - `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
- `nextCursor` (string, required, nullable)
- `hasMore` (boolean, required)
- No other fields are allowed.

### SimulateDepositRequest

Type: object

- `amount` (string, required)
- `currency` (string, required)
- No other fields are allowed.

### SimulateDepositResponse

Type: object

- `simulationId` (string, required)
- `virtualAccountId` (string, required)
- `status` (string, required, one of `sent`)
- `amount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `reference` (string, required)
- `depositsUrl` (string, required)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### SimulateVerificationRequest

Type: object

- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- No other fields are allowed.

### SimulateVerificationResponse

Type: object

- `simulationId` (string, required)
- `customerId` (string, required)
- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `outcome` (string, required, one of `approved`)
- `status` (string, required, one of `sent`)
- `customerUrl` (string, required)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### SimulateBankTransferRequest

Type: object

- `sendAgain` (boolean, optional)
- No other fields are allowed.

### SimulateBankTransferResponse

Type: object

- `simulationId` (string, required)
- `transactionId` (string, required)
- `status` (string, required, one of `sent`)
- `amount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `reference` (string, required)
- `transactionUrl` (string, required)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### SimulateCheckoutRequest

Type: object

- `outcome` (string, required, one of `paid`, `failed`, `delivered`)
- No other fields are allowed.

### SimulateCheckoutResponse

Type: object

- `simulationId` (string, required)
- `transactionId` (string, required)
- `outcome` (string, required, one of `paid`, `failed`, `delivered`)
- `status` (string, required, one of `preparing`, `action_required`, `awaiting_user`, `processing`, `manual_review`, `unknown`, `completed`, `failed`, `expired`, `refunding`, `refunded`)
- `simulated` (boolean, required, one of `true`)
- `transactionUrl` (string, required)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### DataRequestResponse

Type: object

- `dataRequestId` (string, required)
- `customerId` (string, required)
- `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
- `purpose` (string, required, documented values `identity_verification`, open: other values can appear): Documented values: `identity_verification`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
- `subject` (object, required)
  - `type` (string, required, one of `customer`)
  - `customerId` (string, required)
  - No other fields are allowed.
- `status` (string, required, one of `action_required`, `submitting`, `in_review`, `blocked`, `closed`)
- `revision` (integer, required, min 1, max 9007199254740991)
- `schemaVersion` (integer, required, min 1, max 9007199254740991)
- `nextAction` (one of: object | object | object | object | object, required)
  - Variant 1: object
    - `type` (string, required, one of `provide_data`)
    - `party` (string, required, one of `partner`)
    - No other fields are allowed.
  - Variant 2: object
    - `type` (string, required, one of `wait`)
    - `party` (string, required, one of `rheon`)
    - No other fields are allowed.
  - Variant 3: object
    - `type` (string, required, one of `wait_for_review`)
    - `party` (string, required, one of `provider`)
    - No other fields are allowed.
  - Variant 4: object
    - `type` (string, required, one of `contact_support`)
    - `party` (string, required, one of `partner`)
    - No other fields are allowed.
  - Variant 5: object
    - `type` (string, required, one of `none`)
    - No other fields are allowed.
- `requirements` (array of RequirementNode (see Schemas), required)
- `blockers` (array of object, required)
  - Each item:
    - `requirementId` (string, required, pattern `^rq_\d+$`)
    - `reason` (string, required, one of `field_type`, `question_type`, `document_type`, `agreement`, `beneficiary`, `condition`, `requirement_kind`)
    - No other fields are allowed.
- `lastDelivery` (object, required, nullable)
  - `outcome` (string, required, one of `completed`, `refused`, `failed`)
  - `at` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - `refusedRequirementIds` (array of string, required, each item pattern `^rq_\d+$`)
  - No other fields are allowed.
- `sync` (object, required)
  - `state` (string, required, one of `fresh`, `stale`)
  - `lastSyncedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### DataRequestPage

Type: object

- `items` (array of object, required)
  - Each item:
    - `dataRequestId` (string, required)
    - `customerId` (string, required)
    - `target` (string, required, pattern `^[a-z][a-z0-9_]{0,31}$`)
    - `purpose` (string, required, documented values `identity_verification`, open: other values can appear): Documented values: `identity_verification`. The API can also answer values not documented here, such as a product or method these docs do not describe: skip a route or record with a value you do not know.
    - `status` (string, required, one of `action_required`, `submitting`, `in_review`, `blocked`, `closed`)
    - `revision` (integer, required, min 1, max 9007199254740991)
    - `nextAction` (one of: object | object | object | object | object, required)
      - Variant 1: object
        - `type` (string, required, one of `provide_data`)
        - `party` (string, required, one of `partner`)
        - No other fields are allowed.
      - Variant 2: object
        - `type` (string, required, one of `wait`)
        - `party` (string, required, one of `rheon`)
        - No other fields are allowed.
      - Variant 3: object
        - `type` (string, required, one of `wait_for_review`)
        - `party` (string, required, one of `provider`)
        - No other fields are allowed.
      - Variant 4: object
        - `type` (string, required, one of `contact_support`)
        - `party` (string, required, one of `partner`)
        - No other fields are allowed.
      - Variant 5: object
        - `type` (string, required, one of `none`)
        - No other fields are allowed.
    - `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
- `nextCursor` (string, required, nullable)
- `hasMore` (boolean, required)
- No other fields are allowed.

### DataRequestResponsesRequest

Type: object

- `revision` (integer, required, min 1, max 9007199254740991)
- `fields` (object, optional)
  - any key: string
- `questionnaires` (array of object, optional, max items 8)
  - Each item:
    - `templateId` (string, required, min length 1, max length 64)
    - `answers` (array of object, required, max items 64)
      - Each item:
        - `questionId` (string, required, min length 1, max length 64)
        - `values` (array of string, required, max items 64)
        - No other fields are allowed.
    - No other fields are allowed.
- No other fields are allowed.

### DataRequestResponsesReceipt

Type: object

- `dataRequestId` (string, required)
- `revision` (integer, required, min 1, max 9007199254740991)
- `status` (string, required, one of `action_required`, `submitting`, `in_review`, `blocked`, `closed`)
- `received` (object, required)
  - `fields` (array of string, required)
  - `questionnaires` (array of string, required)
  - No other fields are allowed.
- No other fields are allowed.

### DataRequestDocumentReceipt

Type: object

- `dataRequestId` (string, required)
- `revision` (integer, required, min 1, max 9007199254740991)
- `status` (string, required, one of `action_required`, `submitting`, `in_review`, `blocked`, `closed`)
- `received` (object, required)
  - `requirementId` (string, required, pattern `^rq_\d+$`)
  - `documentType` (string, required, one of `id_card`, `passport`, `residence_permit`, `selfie`, `utility_bill`, `income_source`, `file`)
  - `side` (string, required, one of `front`, `back`, `single`)
  - `questionId` (string, optional)
  - `fileIndex` (integer, optional, min 1, max 9007199254740991)
  - `byteSize` (integer, required, min 1, max 9007199254740991)
  - No other fields are allowed.
- No other fields are allowed.

### DataRequestSubmitRequest

Type: object

- `revision` (integer, required, min 1, max 9007199254740991)
- `email` (string, optional, max length 320)
- `userIp` (string, optional, max length 64)
- No other fields are allowed.

### DataRequestSubmitReceipt

Type: object

- `dataRequestId` (string, required)
- `status` (string, required, one of `submitting`)
- `revision` (integer, required, min 1, max 9007199254740991)
- `statusUrl` (string, required)
- No other fields are allowed.

### CreateBridgeTransferRequest

Type: object

- `routeId` (string, required, min length 1, max length 100)
- `from` (object, required)
  - `code` (string, required, min length 1)
  - `chain` (string, optional, min length 1)
  - `contract` (string, optional, min length 1)
  - No other fields are allowed.
- `to` (object, required)
  - `code` (string, required, min length 1)
  - `chain` (string, optional, min length 1)
  - `contract` (string, optional, min length 1)
  - No other fields are allowed.
- `sourceAmount` (string, required, pattern `^-?\d+(\.\d+)?$`)
- `sourceAddress` (string, required, min length 1, max length 128)
- `destinationAddress` (string, required, min length 1, max length 128)
- `preference` (string, optional, one of `best_rate`, `fastest`): How the providers' quotes are compared: `best_rate`, the highest guaranteed minimum delivered; `fastest`, the shortest stated time (an unknown time last). Absent: the route's default.
- `option` (string, optional, min length 1, max length 80)
- `replaces` (string, optional, pattern `^brt_[0-9a-z]{1,64}$`)
- No other fields are allowed.

### SubmitBridgeTransferRequest

Type: one of: object | object

- Variant 1: object
  - `kind` (string, required, one of `source_transaction`)
  - `chain` (string, required, min length 1)
  - `sender` (string, required, min length 1, max length 128)
  - `txHash` (string, required, min length 1, max length 200): The plan's own source transaction: on EVM the one holding the plan's last `sign_transaction` call (sent directly, inside a wallet batch, or relayed for `sender`), on Tron and Bitcoin the last step's `txId`. Another transaction of the same sender, such as the approval or the fee transfer, is refused (`submission_mismatch`) once the chain shows it, so the plan's transaction can still be submitted.
  - `feeTxHash` (string, optional, min length 1, max length 200): The broadcast transaction of the plan's `rheon_fee` step; required when the plan has one, and only then. On EVM, when one wallet batch (EIP-5792 `wallet_sendCalls`) carried the fee with the other calls, send the same hash as `txHash`: Rheon checks that this one transaction pays exactly the fee from `sender` to Rheon's fee wallet (by its Transfer log) and holds the provider's call.
  - No other fields are allowed.
- Variant 2: object
  - `kind` (string, required, one of `signature`)
  - `chain` (string, required, min length 1)
  - `sender` (string, required, min length 1, max length 128)
  - `signature` (string, required, min length 1, max length 4096)
  - `feeTxHash` (string, optional, min length 1, max length 200): The broadcast transaction of the plan's `rheon_fee` step; required when the plan has one, and only then.
  - No other fields are allowed.

### BridgeTransferResponse

Type: object

- `transferId` (string, required)
- `routeId` (string, required)
- `status` (string, required, one of `preparing`, `awaiting_signature`, `source_submitted`, `source_confirmed`, `in_flight`, `completed`, `partial`, `refunding`, `refunded`, `failed`, `unknown`, `expired`)
- `policy` (string, required, one of `best_rate`, `fastest`): How the providers' quotes are compared: `best_rate`, the highest guaranteed minimum delivered; `fastest`, the shortest stated time (an unknown time last). Absent: the route's default.
- `sourceAmount` (object, required)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `sourceAddress` (string, required)
- `destination` (object, required)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - `address` (string, required)
  - No other fields are allowed.
- `pair` (object, required)
  - `from` (object, required)
    - `symbol` (string, required)
    - `chain` (string, required)
    - `contract` (string, required)
    - `decimals` (integer, required, min 0, max 9007199254740991)
    - No other fields are allowed.
  - `to` (object, required)
    - `symbol` (string, required)
    - `chain` (string, required)
    - `contract` (string, required)
    - `decimals` (integer, required, min 0, max 9007199254740991)
    - No other fields are allowed.
  - No other fields are allowed.
- `quote` (object, required, nullable)
  - `provider` (string, required)
  - `sourceAmount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `expectedDeliveredAmount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `minDeliveredAmount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `fees` (array of object, required)
    - Each item:
      - `kind` (string, required, one of `provider`, `network`, `rheon`)
      - `amount` (object, required)
        - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
        - `asset` (object, required)
          - `code` (string, required, min length 1)
          - `chain` (string, optional, min length 1)
          - `contract` (string, optional, min length 1)
          - No other fields are allowed.
        - No other fields are allowed.
      - No other fields are allowed.
  - `feeDisclosure` (string, required, one of `itemized`, `inside_rate`)
  - `totalFee` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `fxRate` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `eta` (object, required)
    - `seconds` (integer, required, nullable, min 0, max 9007199254740991)
    - `basis` (string, required, one of `provider_stated`, `measured`, `unknown`)
    - No other fields are allowed.
  - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - `provenance` (object, required)
    - `protocol` (string, required)
    - `underlyingTool` (string, required, nullable)
    - No other fields are allowed.
  - `extraCost` (object, optional)
    - `paid` (object, required)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `value` (object, required)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - No other fields are allowed.
  - No other fields are allowed.
- `steps` (array of one of: object | object | object | object | object | object | object | object | object, required, nullable): The wallet steps of the frozen plan; set only while the status is `awaiting_signature`. EVM, one confirmation: a wallet that batches atomically (EIP-5792 `wallet_getCapabilities` shows `atomic` `supported` or `ready` on the step's `chainId`) may send the steps as ONE `wallet_sendCalls` with `atomicRequired: true` instead of one by one: each `approve_token` as ERC-20 `approve(spender, amount)` on `amount.asset.contract` (needed only when the allowance is short; with `resetFirst` and a non-zero allowance, `approve(spender, 0)` before it), each `sign_transaction` as `{ to, data, value }`, in the steps' order. Submit the batch's one transaction hash as `txHash`, and as `feeTxHash` too when the plan has a `rheon_fee` step. Any other wallet, or a plan with `sign_typed_data`: the steps one by one.
  - Each item:
    - Variant 1: object
      - `kind` (string, required, one of `switch_chain`)
      - `chain` (string, required)
      - `chainId` (integer, optional, min 0, max 9007199254740991)
      - No other fields are allowed.
    - Variant 2: object
      - `kind` (string, required, one of `approve_token`)
      - `chain` (string, required)
      - `chainId` (integer, optional, min 0, max 9007199254740991)
      - `owner` (string, required)
      - `spender` (string, required)
      - `amount` (object, required)
        - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
        - `asset` (object, required)
          - `code` (string, required, min length 1)
          - `chain` (string, optional, min length 1)
          - `contract` (string, optional, min length 1)
          - No other fields are allowed.
        - No other fields are allowed.
      - `resetFirst` (boolean, optional)
      - No other fields are allowed.
    - Variant 3: object
      - `kind` (string, required, one of `sign_transaction`)
      - `chain` (string, required)
      - `chainId` (integer, optional, min 0, max 9007199254740991)
      - `from` (string, required)
      - `to` (string, required)
      - `data` (string, required)
      - `value` (string, required, pattern `^[0-9]{1,78}$`)
      - `gasLimit` (string, optional)
      - `purpose` (string, optional, one of `rheon_fee`)
      - No other fields are allowed.
    - Variant 4: object
      - `kind` (string, required, one of `sign_typed_data`)
      - `chain` (string, required)
      - `signer` (string, required)
      - `domain` (object, required)
        - `name` (string, optional)
        - `version` (string, optional)
        - `chainId` (integer, required, min -9007199254740991, max 9007199254740991)
        - `verifyingContract` (string, required)
        - No other fields are allowed.
      - `types` (object, required)
        - any key: array of object
      - `primaryType` (string, required)
      - `message` (object, required)
      - No other fields are allowed.
    - Variant 5: object
      - `kind` (string, required, one of `sign_solana_message`)
      - `chain` (string, required)
      - `signer` (string, required)
      - `message` (string, required)
      - `programIds` (array of string, required)
      - No other fields are allowed.
    - Variant 6: object
      - `kind` (string, required, one of `sign_solana_transactions`)
      - `chain` (string, required)
      - `signer` (string, required)
      - `transactions` (array of string, required)
      - `programIds` (array of string, required)
      - `atomic` (boolean, required)
      - No other fields are allowed.
    - Variant 7: object
      - `kind` (string, required, one of `sign_tron_transaction`)
      - `chain` (string, required)
      - `signer` (string, required)
      - `contract` (string, required)
      - `rawDataHex` (string, required)
      - `rawData` (object, required)
      - `txId` (string, required)
      - `purpose` (string, optional, one of `rheon_fee`)
      - No other fields are allowed.
    - Variant 8: object
      - `kind` (string, required, one of `sign_bitcoin_psbt`)
      - `chain` (string, required)
      - `signer` (string, required)
      - `psbt` (string, required)
      - `txId` (string, required)
      - No other fields are allowed.
    - Variant 9: object
      - `kind` (string, required, one of `poll`)
      - `intervalMs` (integer, required, min 0, max 9007199254740991)
      - No other fields are allowed.
- `funding` (object, required, nullable)
  - `enough` (boolean, required, nullable)
  - `balance` (object, required, nullable)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `gasBalance` (object, required, nullable)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `short` (string, required, nullable, one of `token`, `gas`)
  - `checkedAt` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `submission` (object, required, nullable)
  - `kind` (string, required, one of `source_transaction`, `signature`)
  - `chain` (string, required)
  - `txHash` (string, required, nullable)
  - `submittedAt` (string (date-time), optional, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - `blockTime` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `delivery` (object, required, nullable)
  - `txHash` (string, required)
  - `deliveredAmount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `blockTime` (string (date-time), required, nullable, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `arrival` (object, optional, nullable)
  - `txHash` (string, required)
  - `deliveredAmount` (object, required)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - No other fields are allowed.
  - `arrivedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
  - No other fields are allowed.
- `endReason` (string, required, nullable, one of `no_quote`, `selection_failed`, `not_recovered`, `abandoned`, `plan_expired`, `submission_rejected`, `source_failed`, `price_changed`): Set when the transfer ended without a delivery: `no_quote` (no provider priced it), `selection_failed` (no provider confirmed an executable quote), `not_recovered` (a provider's answer was lost and could not be found again), `abandoned` (the request stopped before a plan was returned), `plan_expired` (the plan's time ran out before the wallet's submission), `submission_rejected` (the provider refused the signed order), `source_failed` (the source transaction failed on its chain: nothing left the wallet), `price_changed` (the provider's executable price fell more than 0.3% below its estimate, also when asked again: show the user the new price, then create a new transfer). Nothing was signed in the first four or in `price_changed`. Create a new transfer.
- `providerMinSourceAmount` (object, optional, nullable)
  - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
  - `asset` (object, required)
    - `code` (string, required, min length 1)
    - `chain` (string, optional, min length 1)
    - `contract` (string, optional, min length 1)
    - No other fields are allowed.
  - No other fields are allowed.
- `amountBelowProviderMinimum` (boolean, optional)
- `finalitySeconds` (integer, optional, nullable, min 0, max 9007199254740991)
- `nextAction` (string, required, one of `sign_and_submit`, `wait`, `create_new_transfer`, `none`)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `statusUrl` (string, required)
- No other fields are allowed.

### BridgeRouteQuotesResponse

Type: object

- `policy` (string, required, one of `best_rate`, `fastest`): How the providers' quotes are compared: `best_rate`, the highest guaranteed minimum delivered; `fastest`, the shortest stated time (an unknown time last). Absent: the route's default.
- `recommended` (string, required, nullable)
- `routes` (array of object, required)
  - Each item:
    - `provider` (string, required)
    - `sourceAmount` (object, required)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `expectedDeliveredAmount` (object, required)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `minDeliveredAmount` (object, required)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `fees` (array of object, required)
      - Each item:
        - `kind` (string, required, one of `provider`, `network`, `rheon`)
        - `amount` (object, required)
          - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
          - `asset` (object, required)
            - `code` (string, required, min length 1)
            - `chain` (string, optional, min length 1)
            - `contract` (string, optional, min length 1)
            - No other fields are allowed.
          - No other fields are allowed.
        - No other fields are allowed.
    - `feeDisclosure` (string, required, one of `itemized`, `inside_rate`)
    - `totalFee` (object, required)
      - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
      - `asset` (object, required)
        - `code` (string, required, min length 1)
        - `chain` (string, optional, min length 1)
        - `contract` (string, optional, min length 1)
        - No other fields are allowed.
      - No other fields are allowed.
    - `fxRate` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `eta` (object, required)
      - `seconds` (integer, required, nullable, min 0, max 9007199254740991)
      - `basis` (string, required, one of `provider_stated`, `measured`, `unknown`)
      - No other fields are allowed.
    - `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `provenance` (object, required)
      - `protocol` (string, required)
      - `underlyingTool` (string, required, nullable)
      - No other fields are allowed.
    - `extraCost` (object, optional)
      - `paid` (object, required)
        - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
        - `asset` (object, required)
          - `code` (string, required, min length 1)
          - `chain` (string, optional, min length 1)
          - `contract` (string, optional, min length 1)
          - No other fields are allowed.
        - No other fields are allowed.
      - `value` (object, required)
        - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
        - `asset` (object, required)
          - `code` (string, required, min length 1)
          - `chain` (string, optional, min length 1)
          - `contract` (string, optional, min length 1)
          - No other fields are allowed.
        - No other fields are allowed.
      - No other fields are allowed.
    - `option` (string, required)
    - `cheapest` (boolean, required)
    - `fastest` (boolean, required)
    - No other fields are allowed.
- No other fields are allowed.

### BridgeCatalogueChainsResponse

Type: object

- `chains` (array of object, required)
  - Each item:
    - `chain` (string, required)
    - `chainName` (string, required)
    - `chainFamily` (string, required)
    - `evmChainId` (integer, optional, min 0, max 9007199254740991)
    - `nativeSymbol` (string, required)
    - `source` (boolean, required)
    - `destination` (boolean, required)
    - `swap` (boolean, required)
    - No other fields are allowed.
- No other fields are allowed.

### BridgeCatalogueTokensResponse

Type: object

- `tokens` (array of object, required)
  - Each item:
    - `symbol` (string, required)
    - `name` (string, required)
    - `chain` (string, required)
    - `chainName` (string, required)
    - `chainFamily` (string, required)
    - `contract` (string, required)
    - `decimals` (integer, required, min 0, max 9007199254740991)
    - `priceUsd` (string, required, nullable, pattern `^-?\d+(\.\d+)?$`)
    - No other fields are allowed.
- No other fields are allowed.

### OpenCardholderRequest

Opens the customer's cardholder at the route's card provider. The email and phone go to the provider once and are not kept by Rheon; the provider takes each only once per partner, and the email can never change.

Type: object

- `routeId` (string, required, min length 1, max length 100)
- `contact` (object, required)
  - `email` (string (email), required, max length 254, pattern `^(?:[A-Za-z0-9_'+\-]+\.)*[A-Za-z0-9_'+\-]*[A-Za-z0-9_+-]@(?:[A-Za-z0-9][A-Za-z0-9\-]*\.)+[A-Za-z]{2,}$`)
  - `phone` (string, required, pattern `^\+[1-9]\d{6,14}$`)
  - No other fields are allowed.
- No other fields are allowed.

### CardholderResponse

Type: object

- `customerId` (string, required)
- `routeId` (string, required, min length 1, max length 100)
- `provider` (string, required)
- `state` (string, required, one of `opening`, `not_started`, `in_review`, `verified`, `retry`, `rejected`, `failed`): `opening`: Rheon is opening the cardholder at the card provider. `not_started`: the user has not sent their verification yet, or the provider asks for it again. `in_review`: the provider is checking it. `verified`: a card can be issued. `retry`: the check was refused and a new attempt is allowed. `rejected`: refused for good, no card can be issued. `failed`: the cardholder could not be opened (`failureReason`), contact Rheon.
- `failureReason` (string, required, nullable, one of `contact_in_use`, `conflict`, `invalid`, `not_opened`)
- `country` (string, required, nullable)
- `wallets` (array of object, required)
  - Each item:
    - `address` (string, required): Lower case.
    - `asset` (object, required)
      - `code` (string, required, min length 1)
      - `chain` (string, optional, min length 1)
      - `contract` (string, optional, min length 1)
      - No other fields are allowed.
    - `approvedAmount` (string, required, pattern `^-?\d+(\.\d+)?$`): The approved amount the provider last read on-chain, in the asset's major units; `0` until the approval is read.
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
- `nextStep` (string, required, nullable, one of `wait`, `start_verification`, `link_wallet`, `approve_spending`, `issue_card`, `contact_support`): The one thing the next call needs. `start_verification`: POST .../cardholder/verification-session (or .../share for a verification the user already passed). `link_wallet`: POST .../cardholder/wallets. `approve_spending`: the wallet signs `approve(spender, amount)` with GET /v1/card-routes/{routeId}/spending-approval; the provider reads the approval from finalized blocks, several minutes late. `issue_card`: POST /v1/cards. Null when nothing is needed.
- `version` (integer, required, min 0, max 9007199254740991)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### CardholderRouteRequest

Type: object

- `routeId` (string, required, min length 1, max length 100)
- No other fields are allowed.

### ShareCardholderVerificationRequest

Type: any of: object | object

- Variant 1: object
  - `routeId` (string, required, min length 1, max length 100)
  - `shareToken` (string, required, min length 1, max length 2000): A one-use token of a verification the user passed elsewhere; never kept.
  - No other fields are allowed.
- Variant 2: object
  - `routeId` (string, required, min length 1, max length 100)
  - `provider` (string, required, one of `rheon`): Rheon's own verification of the person (POST /v1/customers/{id}/kyc).
  - No other fields are allowed.

### LinkCardholderWalletRequest

Type: object

- `routeId` (string, required, min length 1, max length 100)
- `address` (string, required, pattern `^0x[0-9a-fA-F]{40}$`)
- No other fields are allowed.

### VerificationSessionResponse

Type: object

- `sdk` (string, required): The verification SDK the token is for (`sumsub_websdk`).
- `token` (string, required): Short-lived; never kept by Rheon. Ask again for a new one.
- `expiresAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### SpendingApprovalResponse

Type: object

- `routeId` (string, required, min length 1, max length 100)
- `asset` (object, required)
  - `code` (string, required, min length 1)
  - `chain` (string, optional, min length 1)
  - `contract` (string, optional, min length 1)
  - No other fields are allowed.
- `chainId` (string, required): The EVM chain id, decimal (`421614`).
- `tokenContract` (string, required): The ERC-20 the wallet approves.
- `spender` (string, required): The spender of `approve(spender, amount)`.
- No other fields are allowed.

### CreateCardRequest

Type: object

- `customerId` (string, required, min length 1)
- `routeId` (string, required, min length 1, max length 100): A card issuing route: the card's currency is the route's `to`.
- No other fields are allowed.

### CardResponse

Type: object

- `cardId` (string, required)
- `customerId` (string, required)
- `routeId` (string, required, min length 1, max length 100)
- `currency` (string, required)
- `state` (string, required, one of `issuing`, `active`, `frozen`, `blocked`, `closed`, `failed`): `issuing`: the provider is issuing it. `active`: it can pay. `frozen`: you froze it (unfreeze to use it again). `blocked`: blocked by Rheon or by the provider's risk rules (`blockedBy`). `closed`: closed for good. `failed`: it could not be issued.
- `blockedBy` (string, required, nullable, one of `client`, `provider_risk`)
- `scheme` (string, required, nullable, one of `visa`, `mastercard`)
- `last4` (string, required, nullable)
- `expiryMonth` (integer, required, nullable, min -9007199254740991, max 9007199254740991)
- `expiryYear` (integer, required, nullable, min -9007199254740991, max 9007199254740991)
- `replacedCardId` (string, required, nullable)
- `version` (integer, required, min 0, max 9007199254740991)
- `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### CardListResponse

Type: object

- `items` (array of object, required)
  - Each item:
    - `cardId` (string, required)
    - `customerId` (string, required)
    - `routeId` (string, required, min length 1, max length 100)
    - `currency` (string, required)
    - `state` (string, required, one of `issuing`, `active`, `frozen`, `blocked`, `closed`, `failed`): `issuing`: the provider is issuing it. `active`: it can pay. `frozen`: you froze it (unfreeze to use it again). `blocked`: blocked by Rheon or by the provider's risk rules (`blockedBy`). `closed`: closed for good. `failed`: it could not be issued.
    - `blockedBy` (string, required, nullable, one of `client`, `provider_risk`)
    - `scheme` (string, required, nullable, one of `visa`, `mastercard`)
    - `last4` (string, required, nullable)
    - `expiryMonth` (integer, required, nullable, min -9007199254740991, max 9007199254740991)
    - `expiryYear` (integer, required, nullable, min -9007199254740991, max 9007199254740991)
    - `replacedCardId` (string, required, nullable)
    - `version` (integer, required, min 0, max 9007199254740991)
    - `createdAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
- `nextCursor` (string, required, nullable)
- `hasMore` (boolean, required)
- No other fields are allowed.

### ReplaceCardRequest

Type: object

- `keepNumber` (boolean, required): true keeps the card number, false issues a new one.
- No other fields are allowed.

### CardDetailsPageResponse

Type: object

- `url` (string, required): The provider's own short-lived, single-use page with the full card details. Open it at once; Rheon never keeps or logs it.
- No other fields are allowed.

### CardLimitsResponse

Type: object

- `provider` (array of object, required)
  - Each item:
    - `scope` (string, required, one of `all`, `purchases`, `cash_withdrawals`)
    - `period` (string, required, one of `per_payment`, `day`, `month`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - No other fields are allowed.
- `partner` (array of object, required)
  - Each item:
    - `scope` (string, required, one of `all`, `purchases`, `cash_withdrawals`)
    - `period` (string, required, one of `per_payment`, `day`, `month`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - No other fields are allowed.
- `effective` (array of object, required)
  - Each item:
    - `scope` (string, required, one of `all`, `purchases`, `cash_withdrawals`)
    - `period` (string, required, one of `per_payment`, `day`, `month`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - No other fields are allowed.
- No other fields are allowed.

### SetCardLimitsRequest

Type: object

- `limits` (array of object, required, min items 1, max items 9)
  - Each item:
    - `scope` (string, required, one of `all`, `purchases`, `cash_withdrawals`)
    - `period` (string, required, one of `per_payment`, `day`, `month`)
    - `amount` (string, required, nullable, pattern `^\d+(\.\d+)?$`): null removes your limit of this scope and period.
    - No other fields are allowed.
- No other fields are allowed.

### CardPaymentListResponse

Type: object

- `items` (array of object, required)
  - Each item:
    - `cardPaymentId` (string, required)
    - `cardId` (string, required)
    - `kind` (string, required, one of `purchase`, `atm_withdrawal`, `refund`, `adjustment`, `other`)
    - `state` (string, required, one of `pending`, `completed`, `declined`, `reversed`)
    - `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
    - `currency` (string, required)
    - `originalAmount` (string, required, nullable, pattern `^-?\d+(\.\d+)?$`)
    - `originalCurrency` (string, required, nullable)
    - `merchantName` (string, required, nullable)
    - `merchantCountry` (string, required, nullable)
    - `declineReason` (string, required, nullable)
    - `simulated` (boolean, optional, one of `true`): Sandbox only: present (true) on a payment POST /v1/cards/{id}/simulate-payment made; absent on every other payment.
    - `occurredAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - `version` (integer, required, min 0, max 9007199254740991)
    - `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
    - No other fields are allowed.
- `nextCursor` (string, required, nullable)
- `hasMore` (boolean, required)
- No other fields are allowed.

### SimulateCardPaymentRequest

Type: object

- `outcome` (string, required, one of `completed`, `declined`)
- `amount` (string, required, pattern `^\d{1,9}(\.\d{1,6})?$`): What the user pays, in the card's currency, major units, positive; at most the currency's decimals.
- `originalAmount` (string, optional, pattern `^\d{1,9}(\.\d{1,6})?$`): For a purchase in another currency: the amount in it, positive. Rheon converts nothing. Send it with `originalCurrency`.
- `originalCurrency` (string, optional, pattern `^[A-Z]{3}$`): The currency of `originalAmount`, such as USD.
- No other fields are allowed.

### CardPaymentResponse

Type: object

- `cardPaymentId` (string, required)
- `cardId` (string, required)
- `kind` (string, required, one of `purchase`, `atm_withdrawal`, `refund`, `adjustment`, `other`)
- `state` (string, required, one of `pending`, `completed`, `declined`, `reversed`)
- `amount` (string, required, pattern `^-?\d+(\.\d+)?$`)
- `currency` (string, required)
- `originalAmount` (string, required, nullable, pattern `^-?\d+(\.\d+)?$`)
- `originalCurrency` (string, required, nullable)
- `merchantName` (string, required, nullable)
- `merchantCountry` (string, required, nullable)
- `declineReason` (string, required, nullable)
- `simulated` (boolean, optional, one of `true`): Sandbox only: present (true) on a payment POST /v1/cards/{id}/simulate-payment made; absent on every other payment.
- `occurredAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- `version` (integer, required, min 0, max 9007199254740991)
- `updatedAt` (string (date-time), required, pattern `^(?:(?:\d\d[2468][048]|\d\d[13579][26]|\d\d0[48]|[02468][048]00|[13579][26]00)-02-29|\d{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12]\d|3[01])|(?:0[469]|11)-(?:0[1-9]|[12]\d|30)|(?:02)-(?:0[1-9]|1\d|2[0-8])))T(?:(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?(?:Z|([+-](?:[01]\d|2[0-3]):[0-5]\d)))$`)
- No other fields are allowed.

### RequirementNode

Type: one of: object | object | object | object | object | object

- Variant 1: object
  - `id` (string, required, pattern `^rq_\d+$`)
  - `kind` (string, required, one of `group`)
  - `items` (array of RequirementNode (see Schemas), required)
  - No other fields are allowed.
- Variant 2: object
  - `id` (string, required, pattern `^rq_\d+$`)
  - `kind` (string, required, one of `one_of`)
  - `options` (array of RequirementNode (see Schemas), required)
  - No other fields are allowed.
- Variant 3: object
  - `id` (string, required, pattern `^rq_\d+$`)
  - `kind` (string, required, one of `field`)
  - `key` (string, required)
  - `type` (string, required, one of `text`, `date`, `phone`, `country`, `subdivision`): The value's format: `text`; `date` (YYYY-MM-DD); `phone` (E.164, e.g. `+14155550123`); `country` (ISO 3166-1 alpha-2, e.g. `US`); `subdivision` (ISO 3166-2: the country, a hyphen and 1 to 3 letters or digits, e.g. `US-CA`). More types may be added without a new `schemaVersion`: show a field of a type you do not know as a plain text input; Rheon checks the value when you send it.
  - `required` (boolean, required)
  - `provided` (boolean, required)
  - No other fields are allowed.
- Variant 4: object
  - `id` (string, required, pattern `^rq_\d+$`)
  - `kind` (string, required, one of `document`)
  - `category` (string, required, one of `identity_document`, `selfie`, `proof_of_address`, `income_source`)
  - `options` (array of object, required, min items 1)
    - Each item:
      - `documentType` (string, required, one of `id_card`, `passport`, `residence_permit`, `selfie`, `utility_bill`, `income_source`)
      - `sides` (array of string, required, min items 1, each item one of `front`, `back`, `single`)
      - No other fields are allowed.
  - `received` (array of object, required)
    - Each item:
      - `documentType` (string, required, one of `id_card`, `passport`, `residence_permit`, `selfie`, `utility_bill`, `income_source`)
      - `side` (string, required, one of `front`, `back`, `single`)
      - No other fields are allowed.
  - No other fields are allowed.
- Variant 5: object
  - `id` (string, required, pattern `^rq_\d+$`)
  - `kind` (string, required, one of `questionnaire`)
  - `templateId` (string, required)
  - `questions` (array of object, required)
    - Each item:
      - `questionId` (string, required)
      - `title` (string, required)
      - `type` (string, required, one of `single_choice`, `multiple_choice`, `text`, `boolean`, `files`)
      - `choices` (array of object, optional)
        - Each item:
          - `id` (string, required)
          - `label` (string, required)
          - No other fields are allowed.
      - `min` (integer, optional, min 0, max 9007199254740991)
      - `max` (integer, optional, nullable, min 1, max 9007199254740991)
      - `requiredWhen` (object, required, nullable)
        - `questionId` (string, required)
        - `value` (string, required)
        - No other fields are allowed.
      - No other fields are allowed.
  - `answered` (boolean, required)
  - No other fields are allowed.
- Variant 6: object
  - `id` (string, required, pattern `^rq_\d+$`)
  - `kind` (string, required, one of `unsupported`)
  - `reason` (string, required, one of `field_type`, `question_type`, `document_type`, `agreement`, `beneficiary`, `condition`, `requirement_kind`)
  - No other fields are allowed.
