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

## Aadhaar KYC is not enabled

The app intentionally does not collect Aadhaar QR/XML files or claim Aadhaar verification. UIDAI Offline Verification Seeking Entity (OVSE) registration and approval are required before the operator performs Aadhaar offline verification. After approval, add server-side signature verification, explicit consent, retention, and access-control procedures. Until then, do not mark donors verified.

Official references:

- [UIDAI OVSE registration and technical requirements](https://uidai.gov.in/pa/ovse)
- [UIDAI OVSE FAQs](https://www.uidai.gov.in/hi/ovse-faq)
- [Aadhaar offline verification regulations](https://www.uidai.gov.in/images/The_Aadhaar_Authentication_and_Offline_Verifications_Regulations_2021-_Clean_copy-30122025.pdf)
- [UIDAI offline XML and secure QR certificates](https://uidai.gov.in/en/data-and-download.html)
- [Google Maps URLs (no API key)](https://developers.google.com/maps/documentation/urls/get-started)

## Source files

- index.html, register.html, request.html, styles.css — responsive website, dedicated forms, and shared styling
- supabase-schema.sql — RedThread tables, grants, and row-level access policies
- manifest.webmanifest, sw.js, icon.svg, icon-192.png, icon-512.png — PWA assets
- redthread-source.zip — complete source bundle

