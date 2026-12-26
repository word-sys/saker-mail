# Saker Mail — API 23 Dependency Pins Ledger (`UPSTREAM_PINS.md`)

> **Policy:** `minSdk = 23` strictly enforced with **ZERO `tools:overrideLibrary` hacks**. Every AndroidX, OkHttp, and third-party artifact resolved into `:app-saker` MUST be verified against its published AAR `minSdkVersion` and locked via Gradle resolution constraints / lockfiles.
>
> **Audited sources (`Step 016`):** `gradle/libs.versions.toml` and `build-plugin/plugin/src/main/kotlin/net/thunderbird/gradle/plugin/ProjectConfig.kt` (`K9MAIL_26_1`, `070afee2da2edd363db422a7ea1ba2e2a2be77a5`).

---

## 1. SDK & Toolchain Floor Summary (`ProjectConfig.kt` & `libs.versions.toml`)

| Setting | Upstream `K9MAIL_26_1` Value | Saker Target / Action |
| :--- | :--- | :--- |
| `ProjectConfig.Android.sdkMin` | `24` | Reverted to **`23`** in **`Step 017`** (`PATCH-005`) |
| `ProjectConfig.Android.sdkTarget` | `36` | Keep `36` (verify API 33–36+ gates) |
| `ProjectConfig.Android.sdkCompile` | `37` | Keep `37` (monitor `okhttp` / AndroidX compatibility) |
| `androidGradlePlugin` | `9.2.1` | Keep (requires **JDK 21+**, Gradle `9.6.1`/`9.7.0`) |
| `kotlinBom` | `2.4.21` | Keep (disable Compose plugin on `:app-saker` in Phase 8) |
| `androidDesugar` | `2.1.5` (`desugar_jdk_libs_nio`) | Keep enabled for API 23 java.time / NIO support |
| `ProjectConfig.Compiler.jvmTarget` | `JVM_17` | Keep (`settings.gradle.kts` still enforces JDK 21+ to run Gradle) |

---

## 2. Baseline 10-Family Pin Table (`gradle/libs.versions.toml`)

| Artifact Family | Catalog Key | Target Max API 23 Line | Upstream `26.1` Version | Verified AAR `minSdk` | Disposition / Next Step |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `androidx.webkit` | `androidxWebkit` | `1.15.0` | **`1.15.0`** | Resolved `1.15.0` (AAR merged check in `Step 035`) | **Pinned & locked in `Step 019`** (`1.16.0` bumped to `minSdk 24`). |
| `androidx.lifecycle` | `androidxLifecycle` | `2.10.0` | **`2.10.0`** | **`23` verified** (11 cached AARs) | **Pinned & locked in `Step 019`** (all `lifecycle-*` at `2.10.0`). |
| `androidx.navigation` | `androidxNavigation` | `2.9.8` (or remove) | **`2.9.8`** | Excluded | **Excluded from `:app-saker` (`Step 021`)** — plain `Activity`/`Fragment` nav replaces Navigation. |
| `androidx.work` | `androidxWork` | `2.11.2` | **`2.11.2`** | Resolved `2.11.2` (AAR merged check in `Step 035`) | **Pinned & locked in `Step 019`**. |
| `androidx.activity` | `androidxActivity` | `1.13.0` | **`1.13.0`** | Verify merged AAR (`Step 035`) | **Pinned & locked in `Step 020`** (`activity`, `activity-ktx`). |
| `androidx.datastore` | `androidxDatastore` | `1.2.1` | **`1.2.1`** | Verify merged AAR (`Step 035`) | **Pinned & locked in `Step 020`** (if retained by Zone A). |
| `androidx.camera` | `androidxCamera` | `1.6.1` (or drop) | **`1.6.1`** | Excluded | **Excluded from `:app-saker` (`Step 021`)** — `:feature:migration:qrcode` not wired. |
| `androidx.core` | `androidxCore` | `< 1.20.0` | **`1.18.0`** | Verify merged AAR (`Step 035`) | **Pinned & locked in `Step 020`** (`core`, `core-ktx` only; preserves `core-splashscreen:1.2.0`). |
| `androidx.coordinatorlayout` | `androidxCoordinatorLayout` | `< 1.4.0-rc01` | **`1.3.0`** | Verify merged AAR (`Step 035`) | **Pinned & locked in `Step 020`** (if retained). |
| `com.squareup.okhttp3:okhttp` | `okhttp` | `4.12.x` (`4.12.1`) | **`5.5.1` → `4.12.1`** | Locked in `app-saker/gradle.lockfile` | **Pinned & locked (`Step 021`–`022`, `PATCH-008`)**; resolves cleanly alongside `okio:3.18.2` (runtime) / `3.6.0` (compile). |

---

## 3. Additional Retained AndroidX & High-Priority AAR Watchlist

### Retained AndroidX Versions (verify AAR `minSdk <= 23` at first JDK 21 Gradle resolve)
| Catalog Key | Upstream `26.1` Version | Notes |
| :--- | :--- | :--- |
| `androidxAppCompat` | `1.7.1` | Direct `:app-saker` UI base. |
| `androidxCoreSplashscreen` | `1.2.0` | Pulled by `shared-android-app` bundle in `thunderbird.app.android`. |
| `androidxFragment` | `1.8.9` | Plain Fragment host & `:legacy:core`. |
| `androidxRecyclerView` | `1.4.0` | Dense message list & drawer. |
| `androidxSwiperefreshlayout` | `1.1.0` | Upstream pins `1.1.0` (avoids `1.2.0` stale RecyclerView bug). |
| `androidxPreference` | `1.2.1` | Check if needed by plain-XML settings. |
| `androidxConstraintLayout` | `2.2.1` | Optional; prefer lightweight `LinearLayout`/`FrameLayout` where practical. |
| `androidxWindow` | `1.5.1` | Verify if pulled transitively. |
| `androidxLocalBroadcastManager` | `1.1.0` | Pulled by `:legacy:core`. |
| `androidxAnnotation` | `1.10.0` | Annotations only (no runtime minSdk risk). |
| `androidxBiometric` | `1.1.0` | Verify if retained by any Zone A module. |
| `androidxAutofill` | `1.3.0` | Verify if pulled transitively. |
| `androidxProfileInstaller` | `1.4.1` | Verify if pulled transitively. |

### High-Priority Non-AndroidX AAR Watchlist
| Artifact / Key | Upstream `26.1` Version | Watch Item |
| :--- | :--- | :--- |
| `net.thunderbird.components:bom` (`tbMobileComponents`) | `0.1.0` | `core:outcome` & `core:logging:core` are pulled by `thunderbird.app.android` — confirm published AAR `minSdkVersion <= 23`. |
| `com.squareup.okio:okio` (`okio`) | `3.18.2` | Verify compatibility after pinning `okhttp` `5.5.1 → 4.12.1`. |
| `de.cketti.safecontentresolver` (`safeContentResolver`) | `1.0.0` | Pure `v21` safe-content-resolver wrapper. |
| `com.eygraber:uri-kmp` (`uri`) | `0.0.21` | Check AAR `minSdkVersion` at first resolve. |
| `io.insert-koin:koin-bom` (`koinBom`) | `4.2.2` | Verify `koin-android` AAR `minSdkVersion <= 23`. |
| `org.jsoup:jsoup` (`jsoup`) | `1.23.2` | Pure JVM HTML parser (used by `:legacy:core`). |
| `org.apache.james:apache-mime4j-*` (`mime4j`) | `0.8.15` | Pure JVM MIME parser. |

---

## 4. Excluded / Never-Wired Catalog Families (Zero Risk to `:app-saker`)

- **Material / Compose / Bolt / Glance:** `androidMaterial = 1.14.0`, `androidxComposeBom = 2026.05.01`, `jetbrainsCompose = 1.12.1`, `jetbrainsComposeMaterial3 = 1.9.0`, `jetbrainsComposeLifecycle = 2.11.0`, `jetbrainsComposeNavigation = 2.9.2`, `androidxGlance = 1.1.1`.
- **GMS / Billing / Telemetry:** `androidBilling = 9.1.0`, `mozillaAndroidComponents = 145.0.1` (`service-glean`).
- **Benchmarks (`minSdk 28`):** `androidxBenchmark = 1.5.0` (used only by `BaselineProfileProducerAppPlugin` / benchmark modules, never `:app-saker`).

> **Lockfile Status (`Step 022`):** `app-saker/gradle.lockfile` (154 entries) locks `debugCompileClasspath`, `debugRuntimeClasspath`, `releaseCompileClasspath`, and `releaseRuntimeClasspath`. Verified with `audit-upstream-pins.sh` (strict) and `audit-no-gms.sh --classpath app-saker/gradle.lockfile`. Note: `androidx.navigationevent:1.0.0` (via `androidx.activity`) transitively pulls the annotation-only leaf `androidx.compose.runtime:runtime-annotation(-android):1.9.0` — tracked in `audit-no-compose.sh --report` for Phase 8 resolution (`Step 146`–`147`).
>
> **Note:** Full resolved AAR `AndroidManifest.xml` inspection runs automatically via `scripts/audit-minsdk23.sh` and the Gradle manifest merger once Android SDK `platforms;android-37` is installed and **`Step 024` / `Step 035`** builds `:app-saker`.
