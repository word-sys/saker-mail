# Saker Mail — Zone A Upstream Patch Ledger (`UPSTREAM_PATCHES.md`)

> **Upstream baseline:** `thunderbird/thunderbird-android` tag `K9MAIL_26_1` (`070afee2da2edd363db422a7ea1ba2e2a2be77a5`)
> **Policy:** Every modification to **Zone A** (upstream mail, backend, protocol, core, security, and shared build-infra files) MUST be recorded below so monthly upstream upgrades remain minimal, auditable, and mechanical.

## Active Zone A Patches

| Patch ID | Step | File(s) / Module | Category | Summary / Rationale | Re-apply Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `PATCH-001` | `003` | `gradle.properties` | Build / RAM | Lowered `org.gradle.jvmargs` and `kotlin.daemon.jvmargs` from `-Xmx10g` to `-Xmx2048m`, set `org.gradle.parallel=false`, `org.gradle.configuration-cache.parallel=false`, `org.gradle.tooling.parallel=false`, and `org.gradle.workers.max=2` for 16 GB RAM workstation hygiene. | Keep applied after every upstream sync. |
| `PATCH-002` | `006` | `settings.gradle.kts` | Zone B Wiring | Added `include(":app-saker")` to register Saker Mail's standalone plain-XML application module. | Keep applied after every upstream sync. |
| `PATCH-003` | `007` | `gradle.properties` | Branding / Privacy | Cleared `tfa.featureflag.remote.url` to an empty string so `FeatureFlagLibraryPlugin` does not fail configuration while removing the remote Thunderbird catalog URL. | Keep applied after every upstream sync. |
| `PATCH-004` | `007` | `mail/common/.../MessageIdGenerator.kt` (+ test) | Branding | Replaced fallback Message-ID hostname `"fallback.k9mail.app"` with `"fallback.saker.invalid"`. | Re-apply on upstream `MessageIdGenerator` changes. |
| `PATCH-005` | `017` | `build-plugin/.../ProjectConfig.kt` | API 23 Floor | Reverted `ProjectConfig.Android.sdkMin` from `24` to `23` (keeping `sdkTarget = 36`, `sdkCompile = 37`). | Keep applied after every upstream sync. |
| `PATCH-006` | `019` | `gradle/libs.versions.toml` | API 23 Pins | Annotated API 23 pin comments for `androidxWebkit` (`1.15.0`), `androidxLifecycle` (`2.10.0`), and `androidxWork` (`2.11.2`); enforced via project-local resolution guard in `:app-saker/build.gradle.kts`. | Keep pinned after every upstream sync. |
| `PATCH-007` | `020` | `gradle/libs.versions.toml` | API 23 Pins | Annotated API 23 pin comments for `androidxActivity` (`1.13.0`), `androidxDatastore` (`1.2.1`), `androidxCore` (`1.18.0`, `< 1.20.0`), and `androidxCoordinatorLayout` (`1.3.0`, `< 1.4.0-rc01`); enforced via artifact-scoped resolution guard in `:app-saker/build.gradle.kts` (preserving `core-splashscreen:1.2.0` and `core-viewtree:1.0.0`). | Keep pinned after every upstream sync. |
| `PATCH-008` | `021` | `gradle/libs.versions.toml` | API 23 Pins | Downgraded `okhttp` from `5.5.1` to `4.12.1` (avoiding `5.5.x` line); excluded `androidx.camera` and `androidx.navigation` from `:app-saker`. | Keep pinned after every upstream sync; verify `okio` compat in `Step 022`. |

## Documented Protocol-Functional Exceptions (Unmodified)

- `mail/protocols/smtp/.../SmtpTransport.kt`: `SMTP_HELLO_NAME = "ehlo.thunderbird.net"` (privacy-preserving SMTP EHLO hostname per upstream spec).
- `feature/autodiscovery/autoconfig/.../IspDbAutoconfigUrlProvider.kt`: `https://autoconfig.thunderbird.net/v1.1/` (public ISPDB autodiscovery endpoint).
- Upstream hardcoded OAuth2 client IDs and `com.fsck.k9://oauth2redirect` live solely inside unlinked `app-k9mail/` and `app-thunderbird/` shells (scheduled for Phase 8 excision); `:app-saker` binds `SakerOAuthConfigurationFactory` returning `emptyMap()`.

## Pending API 24+ Shim Catalog (Populated in Phase 1 — `Step 024`)

| File / Module | API Level | Call Site | Planned API 23 Fallback | Status |
| :--- | :--- | :--- | :--- | :--- |
| _Pending Step 024 Lint `NewApi`/`InlinedApi` scan_ | — | — | — | Pending |
