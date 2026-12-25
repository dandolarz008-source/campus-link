# CAMPUSLINK_HANDOVER

Last updated: 25 December 2026, Stage 4.

## Requirements
CampusLink: an affordable, reliable VPN and network optimisation app, first for FUNAAB students (Abeokuta, Nigeria). Android and Windows first, then iOS and macOS.

Features: one-tap connect, fastest-server selection, free and premium tiers, US/UK/Nigeria/Ghana servers when available, live stats, auto-reconnect, diagnostics, usage modes (gaming, streaming, study, creator), kill switch and split tunneling where supported, secure auth, subscriptions, admin dashboard, privacy-focused design.

Look: futuristic premium; deep navy, black, electric cyan, subtle purple; smooth animation; responsive; not a generic VPN design.

## Rules from the owner
One stage at a time, wait for approval. Production-quality modular documented code. Never fake connections, locations or statistics. Label mock data. Only authorised, trusted servers. No invented encryption. Protect privacy and credentials. Report actual test results. No impossible speed or free-infrastructure promises. Do not rewrite working code unnecessarily. After each stage report completed work, modified files, tests, known issues, next steps. On "PREPARE HANDOVER": stop development, update this file, preserve sources, give a continuation prompt. When continuing: read this file and the source first, resume, do not restart.

## Technology
Flutter/Dart, Go, PostgreSQL, WireGuard, Docker, GitHub Actions, Redis only when needed. Stages: 1 research, 2 brand/UI, 3 Flutter foundation, 4 backend/auth, 5 WireGuard infrastructure, 6 speed/stability engine, 7 integration, 8 free/premium/admin, 9 security/testing, 10 launch.

## Decisions
Approved: the technology stack and design direction above (owner's brief).

Owner approved the Stage 2 design direction and Stage 3 (25 December 2026).

Owner reports: Android and Windows CI builds succeeded; APK installed and visually approved. Owner requested Stage 4 with **Supabase** for authentication and database (replaces the planned custom Go auth API).

Proposed in Stage 1, **awaiting approval**: MVP scope; 3 GB free cap; ₦500 weekly and ₦1,500 monthly test prices; London first, New York second, Lagos after testing; native tunnel layers; modular Go monolith.

Full detail: `docs/01-blueprint.md`.

## Status
- Current stage: Stage 4 written, **not yet compiled or tested; awaiting owner testing and approval**. Do not start Stage 5 before it.
- Completed: Stages 1-3. Stage 4 source: sign up, login, forgot and reset password, profile and sign out, route guard, secure session storage, database migration, Android launcher icon and manifest patch.
- Unfinished: Supabase project setup by owner; email links on Windows; delete account; Windows window sizing; consent, onboarding, diagnostics, preferences screens; light theme; app signing key; Stages 5-10.

## Stage 2 decisions (proposed)
Logo B "Node C". Dark theme only. Space Grotesk + Inter. Colours and sizes as in tokens.dart. Mobile tabs: Home, Servers, Usage, Settings. Desktop sidebar plus 360x520 compact window. Stage 1 proposals remain unapproved.

## Architecture, database and API (proposed, not built)
Built (Stage 4): Flutter UI -> `AuthService` -> Supabase Auth and Postgres (Row Level Security). PKCE flow; session and code verifier in flutter_secure_storage. Redirect: `com.example.campuslink://login-callback`.
Tables: profiles, vpn_servers (4 planned), plans (free only, no cap set), subscriptions, usage_monthly. Clients read only their own rows and can edit only their display name. Server endpoint columns are hidden from clients.
The app does not yet read servers, plans, subscriptions or usage; those screens are unchanged.
Proposed (not built): native WireGuard -> VPN node; a server-side service (Go or Supabase Edge Functions, undecided) for device registration, usage and payment webhooks; devices, payments and admin_audit tables.

## Folders
`app/lib/{auth,config,design,data,state,widgets,shell,screens}`, `app/tool/`, `supabase/migrations/`, `app/test/`, `app/assets/fonts/`, `.github/workflows/`, `docs/`. Planned: `backend/`, `admin/`, `infra/`.

## Important files and dependencies
`app/lib/main.dart`, `app/lib/auth/`, `app/lib/screens/auth/`, `app/tool/patch_android.py`, `supabase/migrations/20261225000000_stage4.sql`, `.github/workflows/build.yml`, `README.md`.
Dependencies: supabase_flutter ^2.18.6, flutter_secure_storage ^11.2.0 (no pubspec.lock committed yet). State: ChangeNotifier.
UI honesty rules in code: no connected/connecting state, ping/speed show a dash, servers say "Planned, not available", usage is labelled sample data.

## Setup and build commands
See `README.md`. Flutter 3.44.9. The android/ and windows/ folders are generated in CI and not committed.

## Environment variables (planned, no values)
In use: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` (GitHub Actions variables, passed with --dart-define; public client values).
Never in the app or repository: Supabase `service_role`/secret key.
Later: `WG_SERVER_PRIVATE_KEY` (node only), `PAYMENT_SECRET_KEY`, `PAYMENT_WEBHOOK_SECRET`, `EMAIL_API_KEY`.

## Known bugs, blockers, open questions
- Email links work on Android only, on the requesting device.
- Supabase's built-in email sender reaches team members only and is heavily rate limited; custom SMTP is needed for students.
- App ID `com.example` is a placeholder. CI signs with a new debug key each run. Settings and preferred server are not saved.
- Budget and funding unknown. Organisation account (D-U-N-S) needed for store release. Mac needed for iOS/macOS.
- Not verified: FUNAAB VPN policy, UDP on campus and carriers, Nigerian VPN operator duties and data protection duties, Lagos host terms, the name "CampusLink".
- `docs/01-blueprint.md` is referenced but not in the repository.

## Test results
- Stage 3 (owner reported): CI builds succeeded, APK installed and approved.
- Stage 4, performed: migration run on local PostgreSQL 16 with a stand-in `auth` schema (own-row access, blocked writes, hidden endpoints, constraint); manifest patch run twice on a sample manifest; XML and YAML parse; icon preview viewed.
- Stage 4, NOT performed: flutter analyze, flutter test, any build, real Supabase project, email links, icon on a device. No Flutter SDK was available.

## Exact next steps
1. Owner applies the patch, sets up Supabase (README), pushes, and reports CI errors.
2. Owner tests sign up, email confirm, restart (session kept), reset, sign out, and the icon.
3. Stage 5 (only after approval): WireGuard infrastructure.

## Stage 2 checks
Contrast calculated by script. Design files not visually tested; tokens.dart not compiled.
