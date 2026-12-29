LINKORA STARTER — IMPORTANT NOTES

This package is a first visual/PWA prototype, not a production marketplace yet.

WHAT WORKS IN DEMO MODE
- Responsive website layout
- Browse sample listings, search and category filter
- Demo seller membership lasting 60 days on this browser
- Demo product posting on this browser
- Call and WhatsApp links
- PWA manifest and service worker for installable-app support

WHAT IS NOT CONNECTED YET
- No shared online database or real user accounts
- Listings and seller details are stored only in the current browser
- Uploaded demo photos use temporary browser URLs and are not uploaded to a server
- ₹100 activation is a TEST button, not a real payment
- No admin dashboard or verified expiry enforcement yet

NEXT BUILD STEP
Connect this project to Supabase with secure database policies and storage.
Do not use a Supabase service-role key in browser code. Only a public anon/publishable key may be used in a properly secured app.
Real ₹100 payments require a payment provider and server-side verification. Do not treat a button click as proof of payment.

FREE HOSTING
You can host the static PWA on GitHub Pages. It must be served over HTTPS for service worker installation.
On Android, open the deployed HTTPS website in Chrome and choose Install app / Add to Home screen.
A PWA is an Android-installable web app; publishing a separate APK or Google Play Store app is a separate later step.

PROJECT FILES
index.html             Main website/app screen
manifest.webmanifest   PWA install metadata
sw.js                 Offline app shell
icon.svg              App icon
README.txt             This guide
