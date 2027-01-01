# Prepare Apple Pay

> The Apple side of Apple Pay, on a website or in an iOS app: your Apple developer account, a merchant ID, the certificates and the setup for your platform.

You can take Apple Pay on your website, in your iOS app, or in both. Some steps are the same
for every partner, and some depend on where you show the Apple Pay sheet. You do this once.

## What every partner needs

**Step 1. Get an Apple Developer Program account**

You need a membership in the Apple Developer Program, and the Account Holder or Admin role
in it, for the steps below.

**Step 2. Create a merchant ID**

In Certificates, Identifiers & Profiles in your Apple developer account, click Identifiers,
then the add button (+). Select Merchant IDs and click Continue. Enter a description and an
identifier, such as merchant.com.yourcompany, click Continue, then Register. A merchant ID
never expires, and one merchant ID can serve your websites and your apps.

**Step 3. Exchange the payment processing certificate with Rheon**

Apple encrypts the payment data with this certificate. One certificate serves your website
and your apps.

Tell Rheon your merchant ID. Rheon sends you a certificate request file (a CSR, with the
extension .certSigningRequest). Use that file, not one you create yourself: the certificate
has to match the private key paired with that request.

In Certificates, Identifiers & Profiles, click Identifiers, choose Merchant IDs in the
filter on the top right and select your merchant ID. Under Apple Pay Payment Processing
Certificate, click Create Certificate, then Continue. Click Choose File, select Rheon's
request file, click Continue, then Download.

Send the downloaded certificate (the .cer file) back to Rheon. Apple's certificate expires
after 25 months: ask Rheon for a new request file before then.

Your Apple Pay sheet must ask the user for their name, email address and postal address, on
every platform. The name and the postal address are billing contact fields, and the email is a
shipping contact field: Apple returns only the name and the postal address in the billing
contact. The values are below for each platform, and each payment's instructions from Rheon
carry them too.

## On a website

Apple Pay on the web needs two more things in your Apple developer account, and a step on your
own backend for every payment. Your pages with Apple Pay must be served over HTTPS.

**Step 1. Register and verify your domains**

Register every domain and subdomain where you show the Apple Pay button. In Certificates,
Identifiers & Profiles, click Identifiers, choose Merchant IDs in the filter on the top
right and select your merchant ID. Under Merchant Domains, click Add Domain, enter the
fully qualified domain name and click Save. Click Download, place the downloaded file
where Apple tells you on that domain, then click Verify, then Done.

The domain cannot be behind a proxy or a redirect, and Apple's servers must be able to
reach it. The verification lasts as long as the domain's SSL certificate: renew that
certificate before it expires and the domain stays verified, otherwise verify it again.

**Step 2. Create your merchant identity certificate**

Under Apple Pay Merchant Identity Certificate of the same merchant ID, click Create
Certificate. This time you create the certificate request yourself, on your Mac, then
click Continue, Choose File, select your request file, click Continue, then Download.

This certificate is yours: keep it and its private key on your own backend. Rheon never
sees it, and you do not send it to Rheon. It expires after 25 months: renew it before then.

**Step 3. Validate the merchant session on your backend**

Before Apple shows the sheet, your page asks your backend for a merchant session. Your
backend requests it from Apple's Apple Pay server, using your merchant identity
certificate, and passes the session back to the page. Use a new session for each payment.
With Apple Pay JS, this happens in `ApplePaySession.onvalidatemerchant`, and the page
passes the session to `ApplePaySession.completeMerchantValidation`. With the Payment
Request API, the merchant validation step is the same.

You show the sheet with Apple Pay JS (`ApplePaySession` with an `ApplePayPaymentRequest`) or
with the Payment Request API (Apple Pay as the payment method, with an `ApplePayRequest` as its
data). For the contact fields, set
`ApplePayPaymentRequest.requiredBillingContactFields` (or the same field of `ApplePayRequest`)
to `"postalAddress"` and `"name"`, and `ApplePayPaymentRequest.requiredShippingContactFields`
(or the same field of `ApplePayRequest`) to `"email"`.

## In an iOS app

An app needs no domain, no merchant identity certificate and no merchant session.

**Step 1. Enable Apple Pay in your app**

In Xcode, add the Apple Pay capability to your app's target, and check your merchant ID in
its Merchant IDs list. Xcode adds the merchant ID to the target's entitlements.

For the contact fields, set `PKPaymentRequest.requiredBillingContactFields` to
`PKContactField.name` and `PKContactField.postalAddress`, and
`PKPaymentRequest.requiredShippingContactFields` to `PKContactField.emailAddress`.

## What to send Rheon

- Your merchant ID.
- The payment processing certificate (the .cer file) you made from Rheon's request file.

Nothing else. On a website, your merchant identity certificate and its key stay with you.

Rheon then switches Apple Pay on for your key, in the sandbox first.
In production, native Apple Pay runs from USD to USDC on `solana`, and Rheon switches it on for
each partner separately. The payment itself is on [Pay with Apple Pay](https://docs.rheon.io/integration/ai/products/apple-pay.md).
