# How your users are verified

> Who verifies your users is set per route. Read each route's KYC mode, then follow its path.

Every user of yours becomes a Rheon customer before they move money. How the user is verified
is set per route, not once for your account: each route in `GET /v1/config` has
`routes[].kyc.mode`, and two routes can have different modes. Read the mode of each route you
use, then follow its path:

- **`partner_kyc`: you verify users and share their KYC.** You verify the user in your own
  identity verification service and send a share token with the user's contact data when you create the customer. The
  provider checks the shared KYC, and when it needs more, you collect it in your own UI. Follow
  [You verify users and share their KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md).
- **`provider_kyc`: the payment provider verifies users.** You create the customer with your own
  user id alone and send no KYC. When a payment needs the provider to verify the user, it does
  it on its own page; which products allow that is on the path's page. Follow
  [The payment provider verifies users](https://docs.rheon.io/integration/ai/integration/provider-kyc.md).

If a route's `kyc.mode` is `not_available`, no way to verify its users is set up for your key:
ask Rheon.

An Apple Pay route can also advertise `kyc.onboarding` as `contact_only`. Its mode is still
`partner_kyc`, but you first create the customer with names, email, real public IP and terms
consent, without a share token. The quote asks the provider whether full verification is
needed; only then may it request the token. Follow
[Contact-only onboarding](https://docs.rheon.io/integration/ai/integration/create-customer.md#contact-only-onboarding) only when
your selected route advertises it. Other routes and existing token-first customers keep
their existing flow.

One user is one customer, whatever the routes. When your config has routes of both modes, create
the customer once and add what the `partner_kyc` path needs for those routes.

## Provider terms

Your users accept the terms of service and the privacy policy of the provider that serves them.
They accept inside your app, or on the provider's own page when the provider verifies them
there. Rheon never accepts them for the user. Where the terms come from depends on the step:

- **Native Apple Pay and Google Pay:** each transaction's `instructions.termsLinks` holds the
  links for this user, each with its `name`. Show exactly those links in your app and take the
  user's acceptance before you open the payment sheet, see
  [Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md).
- **You share KYC and the provider opens an account for the user:** show the provider's terms in
  your UI and send `termsAccepted` as `true` once the user accepts, see
  [Share your KYC](https://docs.rheon.io/integration/ai/integration/create-customer.md#share-your-kyc).
- **The provider verifies the user on its own page:** the user accepts the terms there, on the
  `provider_terms` step of the customer's `identity[].providerPage`, see
  [The payment provider verifies users](https://docs.rheon.io/integration/ai/integration/provider-kyc.md).

Rheon names the provider behind each of your routes, with its terms and privacy policy, before
production, once the agreement, the NDA and Rheon's KYB of your company are done. In the
sandbox and in these docs this is a next step.

## The two ids of a customer

`customerId` (`cus_...`) is Rheon's id for the user, returned when you create the customer.
`externalId` is your own id for the same user, which you send when you create it. Store the
`customerId` with your user. Calls that act for a customer take the `customerId`; a quote and
the readiness read also take your `externalId` instead.
