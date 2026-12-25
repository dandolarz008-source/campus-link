# CampusLink (Stage 3: Flutter foundation)
UI preview only. There is no VPN, backend or speed test, and no traffic is protected.

## Run (Flutter 3.44.9; Windows builds need Visual Studio with "Desktop development with C++")
    cd app
    flutter create --platforms=android,windows --org com.example --project-name campuslink .
    flutter pub get
    flutter analyze
    flutter test
    flutter run -d windows      # or an Android device id from: flutter devices

No local setup? Push this folder to a GitHub repository; `.github/workflows/build.yml` builds an APK and a Windows folder as downloadable artifacts.
`com.example` is a placeholder: choose the real app ID before any store release.
