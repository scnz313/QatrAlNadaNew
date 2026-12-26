# Production Android Release Signing

`android/app/build.gradle.kts` supports production signing through either a local `android/key.properties` file (never commit it!) or CI environment variables. When neither is present, release builds fall back to debug signing for direct sideloading previews.

## 1. Generate a Release Keystore (run locally once)

```bash
keytool -genkey -v -keystore ~/qatr-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias qatralnada
```

Back up `~/qatr-release-key.jks` and both passwords safely outside Git — losing this key prevents publishing updates to Google Play.

## 2a. Local Signed Build (`android/key.properties`)

Create `android/key.properties` (already ignored or keep untracked):

```properties
storeFile=/absolute/path/to/qatr-release-key.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=qatralnada
keyPassword=YOUR_KEY_PASSWORD
```

Then run:

```bash
flutter build appbundle --release
# or split APKs:
flutter build apk --release --split-per-abi
```

## 2b. GitHub Actions Signed Build

Encode the keystore as base64 on your machine:

```bash
base64 -w0 ~/qatr-release-key.jks
```

Add these **4 Repository Secrets** in GitHub (`Settings → Secrets and variables → Actions`):

- `ANDROID_KEYSTORE_BASE64` — base64 string of `qatr-release-key.jks`
- `ANDROID_KEYSTORE_PASSWORD` — keystore password
- `ANDROID_KEY_ALIAS` — `qatralnada`
- `ANDROID_KEY_PASSWORD` — key password

`.github/workflows/build-release-apk.yml` automatically decodes the keystore and signs release APKs when those secrets exist, and otherwise publishes debug-signed preview APKs.
