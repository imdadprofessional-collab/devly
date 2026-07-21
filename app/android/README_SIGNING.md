# Release signing

`android/app/build.gradle.kts`'s `release` build type signs with a real
keystore when these four environment variables are set, falling back to the
debug keystore (as before) when they're not — so builds without access to the
secrets (e.g. external PRs) still succeed, just not Play-signed.

The CI workflow (`.github/workflows/android-build.yml`) reads them from
repository secrets of the same name (minus `_PATH`, which it derives itself
by decoding `ANDROID_KEYSTORE_BASE64` to a temp file):

| GitHub secret               | Used as                          |
|------------------------------|-----------------------------------|
| `ANDROID_KEYSTORE_BASE64`    | base64 of the `.keystore` file    |
| `ANDROID_KEYSTORE_PASSWORD`  | keystore password                 |
| `ANDROID_KEY_ALIAS`          | key alias inside the keystore     |
| `ANDROID_KEY_PASSWORD`       | key password (same as store password for this keystore — PKCS12 requires them to match) |

Add them at **Settings → Secrets and variables → Actions → New repository
secret** on GitHub.

## Keep the keystore file itself safe

The keystore file is *not* committed to this repo (signing material never
should be) — it was generated in this session and handed to you separately.
**Back it up somewhere durable** (password manager, encrypted drive): losing
it means you can no longer publish updates under the same signing identity,
and Play Console update checks are strict about this. If you ever rotate it,
regenerate a new keystore and update all four secrets together.
