# LINKORA — Website + Android-installable PWA starter

## Upload
Upload **all files inside this folder** to the ROOT of your GitHub repository (not the folder itself):
- `index.html`
- `manifest.webmanifest`
- `sw.js`
- `linkora-icon.svg`
- `README.md`

Your GitHub Pages site should start at `index.html`.

## Included in this version
- LINKORA responsive marketplace front page
- Search and category filters
- Categories include fruits, vegetables, kitchen items, groceries, wholesale and more
- Product posting with optional photo and seller WhatsApp contact
- Product listings persist in the same browser using local storage
- Installable PWA files for Android-style installation over HTTPS

## Important: what is not production-ready
This is a front-end starter, not a fully launched marketplace. Local browser storage is only on the device/browser that created the listing. It does not provide shared listings or real accounts. The following still need secure backend/payment setup and testing:
1. Real sign-up/login and user profiles (one account can act as buyer or seller)
2. Shared database and secure image storage
3. Seller membership payment and verification: planned ₹100 for 2 months
4. Automatic membership expiry and hiding listings until renewal
5. Admin tools, reporting/complaints, moderation, privacy and security review
6. UPI membership payment integration

The planned marketplace model is direct buyer-to-seller contact/payment. LINKORA does not collect product payments or take sales commission. Do not collect Aadhaar or other sensitive identity information in this demo.

## Install on Android
1. Publish the website using GitHub Pages over HTTPS.
2. Open the published website in Chrome on Android.
3. Open Chrome menu (⋮) and choose **Install app** or **Add to Home screen**.

## Test safely
Use sample information only. A listing saved in one browser/device will not appear on another device until the shared backend is connected.
