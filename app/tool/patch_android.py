"""Apply CampusLink settings to the Android project made by `flutter create`.

The android/ folder is not committed, so CI (or you) run this after creating it:
    python tool/patch_android.py        # from the app/ folder
Safe to run more than once. Fails loudly if the template has changed.
"""
import pathlib
import shutil
import sys

root = pathlib.Path(__file__).resolve().parent.parent
main = root / "android/app/src/main"
manifest = main / "AndroidManifest.xml"
if not manifest.exists():
    sys.exit("Run `flutter create --platforms=android ...` first.")

# Launcher icon.
shutil.copytree(root / "tool/android/res", main / "res", dirs_exist_ok=True)

text = manifest.read_text(encoding="utf-8")


def insert(marker, anchor, addition, before=False):
    """Add `addition` next to `anchor`, unless `marker` is already present."""
    global text
    if marker in text:
        return
    if anchor not in text:
        sys.exit(f"Manifest template changed: {anchor!r} not found.")
    new = addition + anchor if before else anchor + addition
    text = text.replace(anchor, new, 1)


# Release builds have no network access without this permission.
insert(
    "android.permission.INTERNET",
    "<application",
    '<uses-permission android:name="android.permission.INTERNET"/>\n    ',
    before=True,
)
# Encrypted session data cannot be restored onto another device.
insert("android:allowBackup", "<application", '\n        android:allowBackup="false"')
insert("android:roundIcon", "<application",
       '\n        android:roundIcon="@mipmap/ic_launcher_round"')
# Email confirmation and password reset links.
insert(
    'android:scheme="com.example.campuslink"',
    "</activity>",
    """    <meta-data android:name="flutter_deeplinking_enabled" android:value="false"/>
            <intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="com.example.campuslink"
                    android:host="login-callback"/>
            </intent-filter>
        """,
    before=True,
)
manifest.write_text(text, encoding="utf-8")
print("Android icon and manifest settings applied.")
