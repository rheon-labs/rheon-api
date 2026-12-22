# Pricing errors

> The codes of estimates and quotes.

These codes come on top of the [errors every call can answer](https://docs.rheon.io/integration/ai/concepts/errors.md).

| HTTP and `code` | When, and what you do |
| --- | --- |
| 400 `invalid_request` | The same code answers a `provider` that is not the route's, a route that does not fit the call (`details.reason` `product_mismatch` on an estimate for a virtual account route, which is not priced), and a quote that sends both `customerId` and `externalId`. |
| 400 `quote_expired` | The quote expired or was already used. Take a new quote. |
| 400 `no_route` | On an estimate or quote, the provider cannot price the route right now. On a quote, `details.reason` `not_available_for_user` means the route is not offered to this user. When the user's country is in the route's `blockedCountries`, `partnerCode` is `country_not_supported_for_route`, or `ip_country_not_supported_for_route` when it is the user's IP location on native Apple Pay; no other product is offered. Offer another route. |
| 404 `not_found` | A `routeId` that is not one of your key's routes in `GET /v1/config`: `details.reason` is `unknown_route`. A route id that does not exist and one of another partner or environment get this same answer. Use a `routeId` from `GET /v1/config`, never one copied from an example. |
| 403 `permission_denied` | Pricing on a route is not available for your key; `details` names the stage `pricing`, the reason and the `routeId`. Nothing is created. Check `GET /v1/config`, then ask Rheon. |
| 403 `execution_capped` | The amount is outside the route's `limits`; `details` gives the minimum or maximum source amount. Change the amount. |
| 422 `identity_required` | A quote for a customer that is not ready for the route, or an `externalId` that is not a customer yet. Nothing is priced. `details` gives one `nextAction`, the `missing` fields of that step, `status` and `checks`: see [When the customer is not ready](https://docs.rheon.io/integration/ai/products/quote.md#when-the-customer-is-not-ready). On a native Apple Pay route with KYC before the payment, the quote can also answer `provide_data` when the provider asks the user a questionnaire (answer the data requests in `dataRequestIds`, then quote again), and `contact_support` usually comes with `error.partnerCode`, such as `provider_kyc_failed` or `provider_questionnaire_repeated`: see [Routes with KYC before the payment](https://docs.rheon.io/integration/ai/products/apple-pay.md#routes-with-kyc-before-the-payment). |
| 502 `upstream_error` | The provider did not answer, or its answer could not be used. Send the same request with the same key after `retry.afterMs`. |
| 422 `exact_mode_not_supported` | `exact_out` on a bank off-ramp route; `details.supported` lists the modes it takes, `exact_in`. Nothing is priced. Send `exact_in`. |
