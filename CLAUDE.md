# Munyati (منيتي) — instructions for Claude

Munyati is an Arabic-first iOS marketplace where **brides** in Saudi Arabia book wedding services
from **service providers** (makeup, photography, venues, henna…). Providers subscribe to list
services; brides book a date/time, pay the provider directly by bank transfer or wallet, and
upload the receipt. Repo name is `Moniaty_iOS`, but the brand is **Munyati / منيتي** everywhere
(domain munyati.co, bundle id `co.munyati.app`).

## Read first
- `docs/PLAN.md`: product spec, booking state machine, data model, phases. **§16 holds the
  owner's decisions; follow them** (e.g. provider subscriptions via Tap for now; full payment
  only; providers need admin approval; cities Dammam/Khobar/Qatif, editable).
- `docs/research/*.md`: background research (App Store rules, OurSMS, costs, Saudi market,
  and analyses of the owner's earlier apps Kolna Al-Khafji and Lamha).
- `design/mockups/` and `design/logo/README.md`: approved screen mockups and logo usage.
- `supabase/README.md`: backend setup and rules.

## Architecture (from Kolna Al-Khafji)
- SwiftUI, iOS 17+, Swift 6 strict concurrency, MVVM + coordinators, local SPM packages,
  **XcodeGen** (`project.yml` is the source of truth; `*.xcodeproj` is generated and ignored).
- `Packages/Core` (ViewState, AppError, coordinator, remote config model) ·
  `Networking` (the only module that knows URLs; `APIEndpoint` namespaces) ·
  `Shared` (analytics recorder, auth gate, cache, image loading, `RemoteStrings`) ·
  `DesignSystem` (Munyati colors/fonts/components, brand assets) ·
  `Authentication` (role choice → phone → OTP → name).
  Feature packages live under `Packages/Features/<Name>`: `Catalog` (bride discovery: home,
  search, details, favorites, budget, map; `CatalogRoute` destinations), `ProviderStudio`
  (provider's Home tab: join form, services, stores, photo upload, plans and Tap checkout,
  insights; `StudioRoute` destinations) and `Booking` (requests,
  the booking lifecycle for both roles, receipts, disputes, working hours, payout methods;
  `BookingRoute` destinations) and `Trust` (reviews, report, block, support). Catalog and Booking
  don't import Trust: they expose view hooks (`CatalogTrustViews`, `BookingTrustViews`) that the
  App fills. Each has a Remote and a Mock repository; the App picks one in `AppEnvironment`.
- `App/` is the composition root: `AppEnvironment` builds repositories and is the **only**
  place that imports Firebase or knows Supabase. Features receive protocols and closures.
- `dashboard/` is the admin web app (Next.js 15, Arabic RTL, `@supabase/ssr`). It uses only the
  anon key: reads rely on admin RLS policies and writes on `admin_*` RPCs. It **can** be built and
  type-checked here (`npm install && npm run build`). Hosted on **Cloudflare Workers** (OpenNext,
  Worker `munyati-admin`, https://munyati-admin.munyati-dashboard.workers.dev, Munyati's own Cloudflare
  account `0c80992cee84e730d01943c5cd956dad`; never use another project's account or token). Every push
  to `main` touching `dashboard/` deploys via `.github/workflows/deploy-dashboard.yml` (secret
  `CLOUDFLARE_API_TOKEN`, variables `CLOUDFLARE_ACCOUNT_ID` + `NEXT_PUBLIC_SUPABASE_*`). Workers build:
  `npx opennextjs-cloudflare build`, local test `npx wrangler dev`. Auth runs in classic `middleware.ts`
  (fully supported; don't move it to Next 16 `proxy.ts`, which is experimental on Workers). No Vercel.
- The app talks to Supabase over plain HTTPS (PostgREST RPCs + edge functions); it does
  **not** use the Supabase SDK.
- `android/` is the Android app (Kotlin + Jetpack Compose, Gradle), identical to iOS in screens,
  flows and text; its modules mirror the Swift packages one to one (see `android/README.md`).
  iOS `.strings` are the source of truth: after changing text run `python3 android/tools/sync_strings.py`.
  When you change a flow on one platform, change it on the other. It **can** be built and tested
  here (`cd android && ./gradlew :app:assembleDebug testDebugUnitTest`).

## Conventions
- **Arabic first, RTL**, English second. Every user-facing string is localized (ar + en).
  App-target strings go through `L10n` (dashboard overrides via `RemoteStrings`); package
  strings use their module bundle.
- Use DesignSystem tokens (`Color.ds…`, `Font.ds…`, `DSSpacing`, `DSRadius`), never literals.
  Burgundy `#8A0D3A` primary, gold `#DFC389` for ornaments only (never small text on ivory).
- Analytics: curated events via `@Environment(\.analytics)` (`AnalyticsEvent` must match the
  Postgres enum); screens with `.trackScreen(_:)`; handled errors with `analytics.error`.
- Deep links: one parser, `App/Sources/Composition/DeepLink.swift`
  (`https://munyati.co/<p|s|store|c|b>/<id>`, `munyati://…`). Push payloads carry `deep_link`.
- Backend: RLS on every table, client writes only through RPCs, void RPCs return `jsonb`,
  admin checks via `has_admin_permission()`, admin tables audited. Migrations are additive.
- Phone numbers: Saudi mobiles only (`+9665XXXXXXXX`).

## Working in the cloud sandbox
- There is no Swift/Xcode toolchain on Linux: Swift code cannot be compiled here. Keep changes
  careful and small, mirror existing patterns, and say plainly that the owner must build in
  Xcode (`brew install xcodegen && xcodegen generate`, then open `Munyati.xcodeproj`).
- SQL **can** be verified: Postgres 16 is available locally; see "Testing migrations locally"
  in `supabase/README.md`.
- Edge functions can be type-checked with Deno from npm (`npm i deno`), then `deno check`.
- Develop on the session's `claude/*` branch; never push to `main` without being asked.

## Android on Google Play (2026-12-31)
- Play app «منيتي - Munyati», `co.munyati.app`, created 2026-12-23 under "Youssef Elbedwehy" (ID `7410621128839972837`). Closed test "Alpha" with the
  Google Group `pro-tssters-group@googlegroups.com`, 178 countries, release `1.0 (2026122201)`, sent for review 2026-12-23.
- v1 ships WITHOUT the Explore map (no Maps key: enabling Maps SDK needs billing in Google Cloud `moniaty-13630`, owner decision)
  and with provider plans hidden by the dashboard switch (`showsPlans` is fail-closed).
- Firebase project `moniaty-13630` (open it as `elbedwehyy@gmail.com`, `/u/1/`); Android app `co.munyati.app` registered there.
- Keys (Mac only, owner backs up): `android/munyati-upload.jks`, `android/keystore.properties`, `android/app/google-services.json`.
  Build with `android/scripts/build-play-bundle` (versionCode defaults to today's date + 01; raise it for each upload).
- After approval: add Play's signing SHA-256s to `website/.well-known/assetlinks.json` and the SHA-1s to the Maps key if one is created.
- Reviewer logins (Play "Sign-in details") are the demo numbers in `docs/APP_REVIEW_REPLY.md` with the demo OTP; the owner typed the code.

