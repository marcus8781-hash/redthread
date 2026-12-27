# RedThreadCircle

A maroon-red and white blood donor and blood request website with an installable web app (PWA). The website and PWA share the same source.

## Live website

https://marcus8781-hash.github.io/redthread/

## Install on a phone

RedThreadCircle is a progressive web app. Open the live website in your phone's browser and use the site's **Install app** button for instructions. On Android, Chrome can install it from its menu. On iPhone or iPad, open it in Safari and choose Share → Add to Home Screen. No APK or app-store download is required.

## Supabase setup

The frontend is connected to RedThreadCircle's dedicated Supabase project in the ap-south-1 region. The app uses the browser-safe publishable key and row-level security. Never put a service-role key in this static website.

For blood-request email/password signup, set the Site URL to the home page and add these URLs in Supabase Dashboard → Authentication → URL Configuration → Redirect URLs:

- https://marcus8781-hash.github.io/redthread/
- https://marcus8781-hash.github.io/redthread/register.html
- https://marcus8781-hash.github.io/redthread/request.html

Keep email confirmation enabled for the blood-request account flow. Donor signup now uses Supabase phone OTP instead. Phone OTP will only send after the project owner enables Phone Auth and configures a supported SMS provider (MessageBird, Twilio, Vonage, or Textlocal) in Authentication → Providers. For India, finish applicable TRAI sender/header/template registration with the provider, set delivery and message templates, configure CAPTCHA and OTP rate limits, and run a real test to an owned phone number. Provider credentials must be entered in Supabase settings, not GitHub or this website.

## Connected features

- Donor registrations and blood requests are saved to Supabase.
- Donors remain pending and hidden until a trusted operator verifies them; the website cannot set verified status.
- Donor phone numbers and requester's name, phone, and hospital are stored in owner-only tables. Public requests show only blood type, units, city, area, and urgency.
- Donors provide a six-digit PIN code. People can search the verified donor directory by city, neighbourhood, or exact PIN code. The PIN code is shown as an approximate postal area, never as an exact location.
- Google Maps opens key-free searches for nearby blood services and donor/request areas. Showing RedThreadCircle donor pins inside an embedded Google map requires a Google Maps API key.
- Donor registration and blood requests each have their own page: `register.html` and `request.html`.
- Private donor conversations and the inbox are in `messages.html`; only verified, available donors can start a conversation.
- Donor registration verifies phone control through Supabase SMS OTP. This is phone verification only and does not establish Aadhaar identity.
- Verified, available donors can send private in-app messages. Message content is readable only by the two participants; phone numbers are not disclosed. The app does not send message notifications yet, so donors must check their inbox.
- Terms and Privacy are published at terms.html. Donor and request registration require separate unchecked Terms and Privacy choices; the accepted policy version and timestamp are stored with each donor profile or request. Donor public-listing consent remains separate.

## Terms, privacy, and Indian legal review

The Terms & Privacy page describes the public/private fields, purposes, service providers, location behavior, user controls, and the service's limits. Its contact is marcus8781@gmail.com; the displayed operator is RedThreadCircle because a registered legal entity name and address have not been supplied. Before broader launch, the operator should confirm those details, a monitored grievance workflow and response timelines, and have Indian counsel review the page against the service's actual operating model and applicable laws. It is a practical service notice, not a legal-compliance certification. See the official [DPDP Act, 2023](https://www.indiacode.nic.in/bitstream/123456789/22037/1/a2023-22.pdf), [DPDP Rules, 2025](https://www.meity.gov.in/documents/act-and-policies/digital-personal-data-protection-rules-2025-gDOxUjMtQWa?pageTitle=Digital-Personal-Data-Protection-Rules-2025%3B), and [Consumer Protection (E-Commerce) Rules, 2020](https://consumeraffairs.nic.in/sites/default/files/E%20commerce%20rules_0.pdf). Whether e-commerce rules apply depends on the service model.

## GPS, maps, and API details

See the public [GPS and verification guide](integrations.html) for the in-app explanation. RedThreadCircle uses the browser Geolocation API only after a user taps **Use my location**. The current site uses the coordinates in a Google Maps search link; it does not save a GPS trail or donor coordinates. The coordinates are included in the outbound Google Maps link when the user opens it. GPS access requires HTTPS and browser permission. If permission is denied, people can search by city or area instead.

The current Maps integration uses Google Maps URLs (`https://www.google.com/maps/search/?api=1&query=...`). That URL method needs no Google API key. An embedded interactive Google map, Places lookup, or Geocoding API would need a Google Cloud project, enabled API, restricted browser key, and billing configuration. Do not put server credentials in this static website.

The browser uses Supabase Auth and PostgREST through `@supabase/supabase-js`:

- Project base URL: `https://uzpqieajglzbragcbhhy.supabase.co`
- Auth: Supabase email/password sign-up and sign-in, with email confirmation enabled.
- Public reads: `redthread_donors` (verified and available fields, including broad area and PIN code only) and `redthread_requests` (public request summary only).
- Authenticated writes: donor profile + `redthread_donor_private`, request + `redthread_request_private`, and private donor-to-donor messages in `redthread_messages` (participants only).
- The browser publishable key is safe to expose only because Row Level Security is enabled. Never expose a service-role key. Schema and policies are in `supabase-schema.sql`.

## Aadhaar KYC is not enabled

The app intentionally does not collect Aadhaar QR/XML files or claim Aadhaar verification. Phone SMS OTP is separate from Aadhaar OTP and Aadhaar identity verification. UIDAI's current handbook distinguishes verification routes: registration is not mandatory for the limited display/authenticity check of a Secure QR/e-Aadhaar document, while Paperless Offline e-KYC XML and Aadhaar-app Verifiable Credential verification require the entity to register as an OVSE under Regulation 13A. In either case, use only a lawful, disclosed purpose, obtain and record informed consent, provide viable alternatives, and follow current UIDAI and privacy/security requirements. RedThreadCircle has no Aadhaar verifier or approved OVSE integration today, so do not upload Aadhaar artifacts, share codes, or identity data to this site or GitHub, and do not mark donors Aadhaar-verified.

For an OVSE path, UIDAI's handbook lists an entity PAN; incorporation/registration proof and number; company profile; a compliance and lawful-purpose self-declaration; registered domain and callback/redirect URL; Class 3 public certificate (two-year validity); and an OVSE SVG logo under 10 KB. UIDAI reviews the application and provides the selected integration path/specifications. Its handbook describes interim submission by email to `ovse.registration@uidai.net.in` while the portal is being made available; confirm the current process with UIDAI before applying. Plan the server-side signature validation, consent logs, operator controls, deletion/withdrawal handling, audit and incident processes before handling any Aadhaar artifact. Never place UIDAI private credentials or Aadhaar files in client code.

Official references:

- [UIDAI OVSE registration and technical requirements](https://uidai.gov.in/pa/ovse)
- [UIDAI Aadhaar offline verification handbook](https://www.uidai.gov.in/images/OVSE_Playbook.pdf)
- [UIDAI OVSE FAQs](https://www.uidai.gov.in/hi/ovse-faq)
- [Aadhaar offline verification regulations](https://www.uidai.gov.in/images/The_Aadhaar_Authentication_and_Offline_Verifications_Regulations_2021-_Clean_copy-30122025.pdf)
- [UIDAI offline XML and secure QR certificates](https://uidai.gov.in/en/data-and-download.html)
- [Google Maps URLs (no API key)](https://developers.google.com/maps/documentation/urls/get-started)
- [Browser Geolocation API requirements](https://developer.mozilla.org/en-US/docs/Web/API/Geolocation_API)
- [Supabase phone OTP setup](https://supabase.com/docs/guides/auth/phone-login)
- [TRAI advice to SMS senders](https://www.trai.gov.in/advice-to-senders/)

## Source files

- index.html, register.html, request.html, messages.html, styles.css — responsive website, donor messaging, dedicated forms, and shared styling
- supabase-schema.sql — RedThreadCircle tables, grants, and row-level access policies
- manifest.webmanifest, sw.js, icon.svg, icon-192.png, icon-512.png — PWA assets
- redthread-source.zip — complete source bundle



## Copyright

The site and PWA display a copyright notice and link to the copyright and permitted-use section of Terms & Privacy. The notice is limited to original materials and rights held by the operator; third-party materials remain under their own licences, and user submissions remain subject to their stated terms. Copyright registration in India is not required for copyright to arise, but registration may provide evidentiary value. Confirm ownership of contributed code, artwork, and other assets before any commercial reuse or filing.
