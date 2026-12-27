# RedThread

A maroon-red and white blood donor and blood request website with an installable web app (PWA). The website and PWA share the same source.

## Live website

https://marcus8781-hash.github.io/redthread/

## Install on a phone

RedThread is a progressive web app. Open the live website in your phone's browser and use the site's **Install app** button for instructions. On Android, Chrome can install it from its menu. On iPhone or iPad, open it in Safari and choose Share → Add to Home Screen. No APK or app-store download is required.

## Supabase setup

The frontend is connected to RedThread's dedicated Supabase project in the ap-south-1 region. The app uses the browser-safe publishable key and row-level security. Never put a service-role key in this static website.

Before email confirmation can return users to the forms, set the Site URL to the home page and add these URLs in Supabase Dashboard → Authentication → URL Configuration → Redirect URLs:

- https://marcus8781-hash.github.io/redthread/
- https://marcus8781-hash.github.io/redthread/register.html
- https://marcus8781-hash.github.io/redthread/request.html

Keep email confirmation enabled. Once a user confirms their email, they can return to the site and sign in to complete donor registration or post a request.

## Connected features

- Donor registrations and blood requests are saved to Supabase.
- Donors remain pending and hidden until a trusted operator verifies them; the website cannot set verified status.
- Donor phone numbers and requester's name, phone, and hospital are stored in owner-only tables. Public requests show only blood type, units, city, area, and urgency.
- Google Maps opens key-free searches for nearby blood services and donor/request areas. Showing RedThread donor pins inside an embedded Google map requires a Google Maps API key.
- Donor registration and blood requests each have their own page: `register.html` and `request.html`.

## GPS, maps, and API details

See the public [GPS and verification guide](integrations.html) for the in-app explanation. RedThread uses the browser Geolocation API only after a user taps **Use my location**. The current site uses the coordinates in a Google Maps search link; it does not save a GPS trail or donor coordinates. The coordinates are included in the outbound Google Maps link when the user opens it. GPS access requires HTTPS and browser permission. If permission is denied, people can search by city or area instead.

The current Maps integration uses Google Maps URLs (`https://www.google.com/maps/search/?api=1&query=...`). That URL method needs no Google API key. An embedded interactive Google map, Places lookup, or Geocoding API would need a Google Cloud project, enabled API, restricted browser key, and billing configuration. Do not put server credentials in this static website.

The browser uses Supabase Auth and PostgREST through `@supabase/supabase-js`:

- Project base URL: `https://uzpqieajglzbragcbhhy.supabase.co`
- Auth: Supabase email/password sign-up and sign-in, with email confirmation enabled.
- Public reads: `redthread_donors` (verified and available fields only) and `redthread_requests` (public request summary only).
- Authenticated writes: donor profile + `redthread_donor_private`, and request + `redthread_request_private`.
- The browser publishable key is safe to expose only because Row Level Security is enabled. Never expose a service-role key. Schema and policies are in `supabase-schema.sql`.

## Aadhaar KYC is not enabled

The app intentionally does not collect Aadhaar QR/XML files or claim Aadhaar verification. UIDAI offline verification is not a generic browser API key integration. Before accepting Secure QR or Paperless Offline e-KYC XML, RedThread's responsible organization must establish the applicable Offline Verification Seeking Entity (OVSE) status and follow UIDAI's current conditions. A production integration needs a secure server-side verification workflow that validates UIDAI's digital signature against the appropriate UIDAI certificates, records consent and a minimal verification result, restricts operator access, and deletes source documents/share codes promptly under an approved retention policy. Do not upload Aadhaar artifacts, share codes, or identity data to GitHub or store them in public tables. Until that work and the required organizational checks are complete, do not mark donors verified.

Official references:

- [UIDAI OVSE registration and technical requirements](https://uidai.gov.in/pa/ovse)
- [UIDAI OVSE FAQs](https://www.uidai.gov.in/hi/ovse-faq)
- [Aadhaar offline verification regulations](https://www.uidai.gov.in/images/The_Aadhaar_Authentication_and_Offline_Verifications_Regulations_2021-_Clean_copy-30122025.pdf)
- [UIDAI offline XML and secure QR certificates](https://uidai.gov.in/en/data-and-download.html)
- [Google Maps URLs (no API key)](https://developers.google.com/maps/documentation/urls/get-started)
- [Browser Geolocation API requirements](https://developer.mozilla.org/en-US/docs/Web/API/Geolocation_API)

## Source files

- index.html, register.html, request.html, styles.css — responsive website, dedicated forms, and shared styling
- supabase-schema.sql — RedThread tables, grants, and row-level access policies
- manifest.webmanifest, sw.js, icon.svg, icon-192.png, icon-512.png — PWA assets
- redthread-source.zip — complete source bundle

