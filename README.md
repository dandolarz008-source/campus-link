# CampusLink (Stage 4: accounts)
Accounts are real (Supabase). There is still **no VPN**: no traffic is protected,
server locations are planned only, and usage figures are labelled samples.

## 1. Set up Supabase
1. Create a project at supabase.com.
2. SQL Editor: run `supabase/migrations/20261225000000_stage4.sql` once.
3. Authentication > URL Configuration > Redirect URLs, add:
   `com.example.campuslink://login-callback`
4. Email: the built-in sender only mails your own Supabase team, a couple per
   hour. Test with your own address; set up custom SMTP before inviting students.
5. Copy the Project URL and the **publishable** (or legacy `anon`) key.
   Never use a `service_role` or `sb_secret_` key in the app or in GitHub variables.

## 2. Build with GitHub Actions
Repository Settings > Secrets and variables > Actions > **Variables**:
`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`. Push; download the artifacts from
the Actions run. Without the variables the app builds but stays on the login
screen. Each CI build is signed with a new debug key, so uninstall the old APK first.

## Run locally (Flutter 3.44.9; Windows needs Visual Studio C++ tools)
    cd app
    flutter create --platforms=android,windows --org com.example --project-name campuslink .
    python tool/patch_android.py
    flutter pub get
    flutter analyze
    flutter test
    flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...

## Limits at this stage
- Email confirmation and reset links open the Android app only, and must be
  opened on the device that requested them.
- `com.example` is a placeholder: choose the real app ID before any store release.
