# Reply to App Review (Guideline 2.1, Information Needed)

Paste the block below into **App Store Connect → the version → App Review Information → Notes**
(limit 4,000 characters). Upload the screen recording in **Attachment** in the same section.
Replace [CODE] with the 6-digit demo code (Supabase secret DEV_OTP_CODE) before pasting.

Demo numbers (Supabase secret DEV_PHONES): **+966500000103** bride, **+966500000105** approved
provider, **+966500000101** new provider. Keep 101 unused until Apple has reviewed, so it still
shows the join form. In **Sign-in information** enter username `500000105` and the demo code.

Before submitting, in the dashboard → Settings → Subscriptions: **"Free for all providers" must be On**
(it is by default) and "Plan purchase in the iOS app" Off. Every sentence about price below is only
true while that switch is on. If you ever turn it off and charge providers, tell App Review first and
update this reply, the screenshots, the website and the privacy policy and provider terms.

---

1. SCREEN RECORDING
Attached in App Review Information → Attachment (recorded on iPhone, latest iOS). It starts at launch and shows: browsing as a guest, sign-up with phone + SMS code, booking a service, uploading a payment receipt, the provider approving and confirming, writing a review, reporting and blocking a user/content, and Profile → Delete account.

2. PURPOSE AND AUDIENCE
Munyati (منيتي) is a wedding-services marketplace for Saudi Arabia. Brides find verified service providers (makeup artists, photographers, venues, henna artists and more), see their photos, full prices and reviews, and request a booking for a date and time. Providers (Saudi businesses and freelancers) receive and manage those requests. It solves a real problem: today brides plan through scattered Instagram and WhatsApp messages with no clear prices, availability or reviews. The app is Arabic-first with full English.

3. HOW TO USE IT (DEMO ACCOUNTS)
Sign-in is by Saudi mobile number + SMS code. The +966 prefix is already shown; type the 9 digits after it. These numbers accept the fixed code [CODE] (no SMS is sent):
- Bride: +966500000103 (type 500000103). On the first screen choose "I'm a bride". Book the demo provider's service to see the whole flow.
- Provider (approved): +966500000105 (type 500000105). Choose "I'm a service provider". Has a service and its booking requests.
- New provider: +966500000101 (type 500000101). Shows the join form and an automatic demo booking request to practise on.
Browsing works without an account; login is asked only to book, favourite or review.
Main flow: Home → open a service → Book → pick day and time → send. The provider approves in Bookings. The bride then pays the provider directly and uploads the receipt in the booking; the provider confirms it; after the date both sides can review.

PRICE: Munyati is completely free for brides and for providers. There are no in-app purchases, no subscriptions, no trials and no paid features, in the app or outside it. We charge no fees and take no commission.
BOOKING PAYMENTS: the wedding services themselves (makeup, photography, venues…) are performed in person, offline. The bride pays the provider directly, outside the app, using her own bank app or a Saudi e-wallet: a bank transfer to the provider's Saudi IBAN, or a transfer to the provider's wallet number (for example STC Pay). This is allowed by guideline 3.1.3(e). The app only shows the IBAN or wallet number the provider entered; it has no payment form, no card entry and no payment links. No money passes through the app or through us; the app only stores the receipt photo the bride uploads so both sides can track the booking.

USER CONTENT: service photos/videos, reviews and receipts. Every review, service, provider and user can be reported (⋯ → Report) and blocked (⋯ → Block); blocked users' content is hidden at once. Reports reach our admin team and are handled within 24 hours. Providers are approved by an admin before they appear.

ACCOUNT DELETION: Profile → Delete account (in the app; also https://munyati.co/delete-account).

4. EXTERNAL SERVICES
- Supabase: database, file storage and server functions (our own phone sign-in).
- OurSMS: sends the SMS sign-in codes (Saudi provider).
- Firebase (Google): push notifications via APNs, crash reports, analytics. No advertising and no tracking.
- Apple MapKit: the map of providers.
- Cloudflare: our website munyati.co (privacy, terms, support).
No payment processor is used by the app, and no AI services.

5. REGIONAL DIFFERENCES
The service operates in Saudi Arabia (currently Dammam, Khobar and Qatif) and sign-up accepts Saudi mobile numbers only. The demo numbers above work from any country. Features and content are otherwise the same everywhere.

6. REGULATION
Munyati is not in a regulated industry and contains no third-party protected material. It does not provide the wedding services itself; providers are independent and are reviewed by our team before listing. The app is published by an individual developer, not a company.

Contact: contact@munyati.co
