LINKORA UPDATED WEBSITE PACKAGE

WHAT IS INCLUDED
- index.html: public buyer browsing; seller-only OTP registration/login; seller dashboard; call and WhatsApp buttons; advertisement placeholders.
- privacy.html, terms.html, about.html, contact.html: draft public information pages.
- manifest.webmanifest: basic install metadata.
- _headers: baseline security headers for hosts that support this file (Cloudflare Pages supports _headers; verify behavior if deploying via Workers).

IMPORTANT — DO NOT UPLOAD THIS AS A CLAIM OF PRODUCTION COMPLETION
1. The Supabase publishable key in index.html is intended for public browser use. Never put a service_role/secret key in this file.
2. Supabase Phone Auth and an SMS provider must be enabled and tested before seller OTP works.
3. Existing Supabase Row Level Security policies must be reviewed and updated. Public users must only be able to SELECT safe active listings. Sellers must only insert/update/delete their own listings when an active, verified membership exists. Do not rely on front-end checks as security.
4. The current front-end membership display is not a secure payment verification or expiry service. A trusted server-side process must verify UPI/payment references, activate memberships, hide listings at paid expiry, enforce the 14-day renewal grace period and remove seller privileges after grace while preserving public browsing and buyer access. Do not automatically delete payment/audit history.
5. The UPI link opens a payment app but does not prove payment. Membership must remain inactive until a trusted verification/approval process confirms payment.
6. Buyer-to-seller contact is direct: buyers can call or WhatsApp sellers. Sellers can reply in that conversation. A seller cannot independently message an anonymous buyer unless the buyer shares contact details or a separate in-app chat/contact-request feature is built.
7. Advertising: ad spaces are placeholders only. Do not add AdSense/AdMob code or IDs until you own the relevant accounts, the policies are final, consent/privacy requirements are addressed, and Google approves the website/app. AdMob requires a compatible Android app integration; it does not work merely by inserting website ad code.
8. Replace every [bracketed placeholder] in the legal pages with real operator/business/support details and get appropriate legal review before publishing.
9. Test the site, seller signup, OTP, listing permissions, membership expiry, call/WhatsApp links and mobile layout before making it public.

DEPLOYMENT
Replace the repository's existing index.html and add the other files at the website root. Keep any existing logo, images, service worker or other assets unless you have confirmed they are unused. Do not delete database tables or existing data as part of this upload.
