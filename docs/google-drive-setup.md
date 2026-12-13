# Google Sign-In and Drive backup (Android)

Colpad uses Android Google Sign-In with the narrow `drive.file` scope. The
user explicitly grants permission to create backup files in their Google Drive;
no server, OAuth client secret, or Firebase is used. Data remains local first.

## Configure the Google project

1. Create or choose a Google Cloud project; enable **Google Drive API**.
2. Configure Google Auth Platform branding, audience and consent screen. Add the
   `https://www.googleapis.com/auth/drive.file` scope and test users if the app
   is in testing. Publishing may require Google's verification and privacy policy.
3. Create an **Android OAuth client** for package `com.example.apk_idk` and the
   SHA-1 fingerprint of the certificate that actually signs the APK. Register
   each distinct signing certificate (development, release, and Play App
   Signing, if applicable) with its own Android OAuth client. Do not change the
   application ID without an explicit migration/approval.
4. Build and install an APK signed with a matching certificate. The current CI
   release configuration uses the debug signing key; an ephemeral CI key may
   not match a locally registered fingerprint. Configure production signing
   securely outside source control before distribution. Never share private keys.
5. On a device with Google Play services, open Profile → Masuk Google, approve
   consent, and check My Drive for `colpad-backup-*.json`. Check error state,
   offline retry, logout, and manual restore on an empty test installation.

Google account setup and SHA-1 registration cannot be performed by the app.
An Android client ID is public; do not embed a client secret in the app.

## Behavior and limitations

Backups are append-only files in My Drive, including data and available photos.
After explicit sign-in the app uploads when signed in, on resume, and at five
minute intervals **while running in the foreground**. This is not a background
job or real-time sync: Android may stop the app and offline uploads retry only
while it is running. A session skips uploading unchanged data, but restarting
can produce another snapshot; files accumulate and use Drive quota. Deleting
or signing out never deletes Drive files. A missing photo prevents automatic
upload to avoid silently publishing an incomplete snapshot. File contents are
not additionally encrypted and inherit the user's Drive access controls.

Restore is manual: Backup & Restore → Pulihkan dari Drive → select the desired
file using Android's file picker. Only an empty local database without profile
can be restored. There is no multi-device merge, conflict resolution, per-account
local database isolation, or automatic cloud download. Sign out before sharing
an Android device; signing into a different Google account backs up the same
local data after consent. Native alarm event history is not in the JSON backup.
