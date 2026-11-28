# Reply to App Review (Guideline 2.1, Information Needed)

Paste the block below into **App Store Connect → the version → App Review Information → Notes**
(limit 4,000 characters; this is about 3,400). Upload the screen recording in **Attachment** in
the same section. Replace the three numbers and the code in brackets first.

Before submitting: in the dashboard, Settings → Subscriptions → "Plan purchase in the iOS app" must be **Off**
(it is by default), and give the demo provider an active plan from the dashboard.

---

1. SCREEN RECORDING
Attached in App Review Information → Attachment (recorded on iPhone, latest iOS). It starts at launch and shows: browsing as a guest, sign-up with phone + SMS code, booking a service, uploading a payment receipt, the provider approving and confirming, writing a review, reporting and blocking a user/content, and Profile → Delete account.

2. PURPOSE AND AUDIENCE
Munyati (منيتي) is a wedding-services marketplace for Saudi Arabia. Brides find verified service providers (makeup artists, photographers, venues, henna artists and more), see their photos, full prices and reviews, and request a booking for a date and time. Providers (Saudi businesses and freelancers) receive and manage those requests. It solves a real problem: today brides plan through scattered Instagram and WhatsApp messages with no clear prices, availability or reviews. The app is Arabic-first with full English.

3. HOW TO USE IT (DEMO ACCOUNTS)
Sign-in is by Saudi mobile number + SMS code. These numbers accept the fixed code [CODE] (no SMS is sent):
- Bride: [+9665XXXXXXX1]. On the first screen choose "I'm a bride". Has bookings in several states.
- Provider (approved, active plan): [+9665XXXXXXX2]. Choose "I'm a service provider". Has services and incoming bookings.
- New provider: [+9665XXXXXXX3]. Shows the join form and an automatic demo booking request to practise on.
Browsing works without an account; login is asked only to book, favourite or review.
Main flow: Home → open a service → Book → pick day and time → send. The provider approves in Bookings. The bride then pays the provider directly and uploads the receipt in the booking; the provider confirms it; after the date both sides can review.

PRICE: the app is free for brides and providers. It has no in-app purchases, subscriptions or paid features.
BOOKING PAYMENTS: brides pay providers directly (bank transfer or wallet) for services performed in person at the wedding, outside the app (guideline 3.1.3(e)). No money passes through the app; it only stores the receipt image the bride uploads.

USER CONTENT: service photos/videos, reviews and receipts. Every review, service, provider and user can be reported (⋯ → Report) and blocked (⋯ → Block); blocked users' content is hidden at once. Reports reach our admin team and are handled within 24 hours. Providers are approved by an admin before they appear.

ACCOUNT DELETION: Profile → Delete account (in the app; also https://munyati.co/delete-account).

4. EXTERNAL SERVICES
- Supabase: database, file storage and server functions (our own phone sign-in).
- OurSMS: sends the SMS sign-in codes (Saudi provider).
- Firebase (Google): push notifications via APNs, crash reports, analytics. No advertising and no tracking.
- Apple MapKit: the map of providers.
- Cloudflare: our website munyati.co (privacy, terms, support).
No payment processor and no AI services.

5. REGIONAL DIFFERENCES
The service operates in Saudi Arabia (currently Dammam, Khobar and Qatif) and sign-up accepts Saudi mobile numbers only. The demo numbers above work from any country. Features and content are otherwise the same everywhere.

6. REGULATION
Munyati is not in a regulated industry and contains no third-party protected material. It does not provide the wedding services itself; providers are independent and are reviewed by our team before listing. [Company: NAME, Commercial Registration No. XXXXXXXX.]

Contact: contact@munyati.co
