# RedThread: website and installable web app

The website and installable PWA use the same frontend source. Run the `outputs` folder from an HTTPS web host (or a local development server) to enable location permissions and PWA installation.

## Google Maps

The app now uses Google's official cross-platform Maps search URLs. They need no Maps API key and open the location/search in Google Maps. The app does not yet show RedThread donor pins inside Google Maps: that requires real, shared donor records and location coordinates from a backend.

## Aadhaar offline verification status

The interface does **not** collect Aadhaar files or claim that a donor is verified. UIDAI's current OVSE framework requires an organization to apply for registration and be approved before it conducts Aadhaar offline verification. The registered OVSE must verify the secure QR/XML digital signature and obtain explicit, informed consent. UIDAI also says an OVSE cannot perform offline verification on behalf of another entity.

Before enabling Aadhaar QR/XML upload or marking a donor verified:

1. Apply for and receive OVSE registration for the organization that will operate RedThread.
2. Set up its approved domain, callback URL, and public certificate as required by UIDAI.
3. Implement secure QR/XML signature verification on a server using UIDAI's current published certificates and applicable technical specifications. Do not trust a client-side “verified” flag.
4. Present a clear consent notice stating the information requested, purpose, use, retention, and alternatives. Store only the minimum data required, with access controls and deletion procedures.
5. Connect donor signup to a shared backend so only successful verified records are listed and searchable.

Official information:

- [UIDAI OVSE registration and technical requirements](https://uidai.gov.in/pa/ovse)
- [UIDAI OVSE FAQs](https://www.uidai.gov.in/hi/ovse-faq)
- [Aadhaar offline verification regulations](https://www.uidai.gov.in/images/The_Aadhaar_Authentication_and_Offline_Verifications_Regulations_2021-_Clean_copy-30122025.pdf)
- [UIDAI offline XML and secure QR certificates](https://uidai.gov.in/en/data-and-download.html)
- [Google Maps URLs (no API key)](https://developers.google.com/maps/documentation/urls/get-started)

This source package is a frontend prototype. Registrations and blood requests are not sent to a server or shared with other users.
