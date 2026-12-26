# Saker Mail — API 23 Dependency Pins Ledger (`UPSTREAM_PINS.md`)

> **Policy:** `minSdk = 23` strictly enforced with **ZERO `tools:overrideLibrary` hacks**. Every AndroidX, OkHttp, and third-party artifact resolved into `:app-saker` MUST be verified against its published AAR `minSdkVersion` and locked via Gradle resolution constraints / lockfiles.

## Baseline Pin Targets (`gradle/libs.versions.toml` — Verified in `Step 016`)

| Artifact Family | Target Max API 23 Line | Upstream `26.1` Version | Verified AAR `minSdk` | Disposition / Notes |
| :--- | :--- | :--- | :--- | :--- |
| `androidx.webkit` | `1.15.0` | Pending Step 016 | Pending Step 016 | `1.16.0` (May 2026) bumped to `minSdk 24`. |
| `androidx.lifecycle` | `2.10.0` | Pending Step 016 | Pending Step 016 | Verify all transitive `lifecycle-*` artifacts match. |
| `androidx.navigation` | `2.9.8` (or remove) | Pending Step 016 | Pending Step 016 | Remove entirely if plain `Activity`/`Fragment` transactions suffice. |
| `androidx.work` | `2.11.2` | Pending Step 016 | Pending Step 016 | Required for periodic polling & background sync. |
| `androidx.activity` | `1.13.0` | Pending Step 016 | Pending Step 016 | Verify compatibility with AppCompat & Fragment lines. |
| `androidx.datastore` | `1.2.1` | Pending Step 016 | Pending Step 016 | Verify if retained by Zone A config store. |
| `androidx.camera` | `1.6.1` (or drop) | Pending Step 016 | Pending Step 016 | Excluded from `:app-saker` (no QR scanner module wired). |
| `androidx.core` | `< 1.20.0` | Pending Step 016 | Pending Step 016 | Watch `1.20.0` Dec 2026 shift to default `minSdk 24`. |
| `androidx.coordinatorlayout` | `< 1.4.0-rc01` | Pending Step 016 | Pending Step 016 | Watch `1.4.0-rc01` Dec 2026 shift to default `minSdk 24`. |
| `com.squareup.okhttp3:okhttp` | `4.12.x` (`4.12.1`) | Pending Step 016 | Pending Step 016 | Avoid `5.5.x` line requiring `compileSdk 37` / higher floors. |

## Additional Transitive Pins Discovered in `Step 016+`

| Artifact | Pinned Version | Verified AAR `minSdk` | Reason |
| :--- | :--- | :--- | :--- |
| _Pending Step 016 audit_ | — | — | — |
