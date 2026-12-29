LINKORA REAL MARKETPLACE FOUNDATION
===================================

This package replaces the localStorage-only demo with a Supabase-backed marketplace foundation.
It includes:
- Free public product browsing (no buyer login)
- Seller mobile OTP UI through Supabase Auth
- Shared product listings in Supabase
- Product photo upload to Supabase Storage
- Seller-owned product and profile access protected by RLS
- Membership records and 14-day grace-period eligibility check
- Pending product moderation status
- PWA manifest and service worker for installable Android web app

IMPORTANT LIMITS / REQUIRED OWNER ACTIONS
-----------------------------------------
1. Existing public tables are NOT deleted or modified. The SQL creates separate linkora_* tables so it cannot guess or damage the old table structures.
2. In Supabase SQL Editor, run linkora_database.sql ONCE. It is additive and safe to re-run for the objects/policies it manages.
3. In Supabase Authentication > Providers, enable Phone and configure an SMS provider. SMS delivery may cost money. Configure OTP rate limits and CAPTCHA/abuse protection before public launch.
4. In Supabase project settings, copy the Project URL and public publishable key (or legacy anon key) into Seller account > Connect database. NEVER use service_role/secret key in the browser.
5. The membership payment provider is NOT integrated. The database intentionally prevents browser clients from activating memberships. A trusted server/Edge Function plus provider webhook and secret keys are required before taking ₹100 payments.
6. Product submissions are pending moderation. An administrator must review and set status='published' using a secure admin workflow.
7. Deploy the contents of this LINKORA folder to the existing Cloudflare Pages project. Keep the existing Supabase project and its old tables.
8. Android: after deployment over HTTPS, open the website in Chrome on Android > menu > Install app / Add to Home screen. This is an installable PWA, not a Play Store APK.

BUSINESS RULES
--------------
- Buyers browse free and contact sellers directly via WhatsApp.
- LINKORA does not process product payments or charge sales commissions.
- Seller membership target: INR 100 / 2 months.
- Membership grace period: 14 days after expiry.
- Do not publish listings unless membership is active and within the configured grace window.

SECURITY
--------
Only the Supabase public key belongs in this browser app. Never put database passwords, service-role keys, payment secrets, SMS provider secrets, or admin credentials in these files.
