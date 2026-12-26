# Saker Mail — Repository Architecture & Module Map (`ARCHITECTURE.md`)

> **Baseline:** `thunderbird/thunderbird-android` tag `K9MAIL_26_1` (`070afee2da2edd363db422a7ea1ba2e2a2be77a5`)
> **Audited source:** `settings.gradle.kts` (**154 unique `include(...)` modules** + **2 `includeBuild(...)` composite builds**)
> **Git object-format note:** Local `saker-mail` uses SHA-256 (`extensions.objectformat=sha256`); upstream uses SHA-1, so future syncs (`scripts/sync-upstream.sh`) MUST use a separate SHA-1 temp/cache clone rather than fetching directly into `.git`.

---

## 1. Critical Toolchain & Architecture Findings

1. **JDK 21+ Required (Toolchain Mismatch Flagged):**
   - `settings.gradle.kts` (lines 321–331) and `.java-version` (`21`) strictly enforce **Java 21+** at Gradle configuration time.
   - Local Ubuntu 22.04 workstation currently has JDK 11 and JDK 17 (`/usr/lib/jvm/java-17-openjdk-amd64`). **JDK 21 must be installed locally (and configured in `JAVA_HOME` and GitHub Actions CI/release workflows) before running Gradle builds in Phase 1+.**
2. **Zone A Transitive Compose / Material Coupling Edges (Phase 8 Focus):**
   - `:legacy:core` uses the plain Android library plugin (`ThunderbirdPlugins.Library.android`), **not** Compose — however, it currently depends on:
     - `:core:featureflag` (uses `ThunderbirdPlugins.Library.kmpCompose`)
     - `:feature:notification:api` (flagged Compose/JVM)
     - `:feature:navigation:drawer:api` (Compose)
     - `:feature:mail:message:list:api` (Compose)
     - `:feature:mail:message:reader:api` (Compose)
     - `:feature:mail:message:composer:api` (Compose)
   - Decoupling those UI/featureflag edges from `:legacy:core` is mandatory before Phase 8's zero-Compose hard-fail gate.
   - Modules pulling `com.google.android.material`: `:legacy:ui:base`, `:core:ui:legacy:theme2:common`, `:ui-utils:toolbar-bottom-sheet`, `:feature:account:oauth`, `:feature:funding:googleplay`, and `:feature:widget:message-list-glance`.
3. **Zero-GMS / Zero-Telemetry Guardrails:**
   - `:feature:funding:googleplay` (Play Billing) and `:feature:telemetry:glean` (Mozilla Glean telemetry) MUST NEVER be wired into `:app-saker`.
   - Keep `:feature:telemetry:noop` (or pure no-op stub) for Zone A's `:feature:telemetry:api` contract.
   - `:feature:migration:qrcode` (camera/QR transfer) is excluded from `:app-saker` so `androidx.camera` is unnecessary.
4. **Reusable Non-Compose Modules Already Available:**
   - `:feature:mail:message:export:api` and `:feature:mail:message:export:impl-eml` provide non-Compose `.eml` export infrastructure (useful for `v0.2` D5).
   - `:ui-utils:item-touch-helper` and `:ui-utils:linear-layout-manager` are plain View helpers without Material dependencies.
5. **Upstream Tooling Inventory (`.github/` & `scripts/`):**
   - Upstream `K9MAIL_26_1` imported `.github/workflows/` (27 workflows) and `scripts/` (14 scripts + subdirs). Saker Mail's **Zone B** tooling (**7 `audit-*.sh` scripts + 1 `sync-upstream.sh` = 8 scripts total**, plus `.github/workflows/ci.yml` and `.github/workflows/release.yml`) will live cleanly alongside or replace unused upstream scripts without polluting Zone A.

---

## 2. Composite Builds (`includeBuild`)

| Build Directory | Substitutions / Role | Zone | Plan Action |
| :--- | :--- | :--- | :--- |
| `build-plugin` | Gradle convention plugins (`ThunderbirdPlugins.*`, badging, versioning, featureflag codegen) | **Zone A (Build Infra)** | Minimal auditable edits (`minSdk 23`, Lint `NewApi`/`InlinedApi`, Compose excision) logged in `UPSTREAM_PATCHES.md`. |
| `components` | Substitutes `net.thunderbird.components.ui.bolt:bolt` → `:ui:bolt` and `net.thunderbird.components.ui:testing` → `:ui:testing` | **Temporary Upstream UI** | Bolt is Thunderbird's Compose/M3 component library; excise from `:app-saker` graph in Phase 8. |

---

## 3. Zone B — Saker Mail Owned Layer (Planned)

| Component | Purpose | Planned Step |
| :--- | :--- | :--- |
| `:app-saker` | Application entrypoint (`io.github.word_sys.saker`, scheme `io.github.word_sys.saker://`), plain-XML Ultra-Sharp UI (`0dp`, `miter`/`square`, Deep Amber `#C05600`/`#F08A24`), `ThemeManager`, D1–D4 features, `EdgeToEdgeInsets`, `MessageWebView` | Step 006+ (Phases 0–10) |
| `scripts/audit-minsdk23.sh` | Enforces `minSdkVersion="23"`, zero `tools:overrideLibrary`, zero `minSdk 24+` AARs | Step 008 |
| `scripts/audit-upstream-pins.sh` | Verifies API-23 AndroidX/OkHttp pins match `UPSTREAM_PINS.md` | Step 009 |
| `scripts/audit-no-gms.sh` | Verifies zero GMS / Firebase / telemetry SDKs in release classpath | Step 010 |
| `scripts/audit-no-compose.sh` | Tracks Compose/M3 (Phases 3–7), hard-fails DEX/classpath (Phase 8+) | Step 011 |
| `scripts/audit-sharp-ui.sh` | Enforces `0dp`, `miter`/`square`, bounded ripples, semantic tokens, legacy mipmaps | Step 012 |
| `scripts/audit-branding.sh` | Verifies zero `com.fsck.k9` / `net.thunderbird` IDs, trademarks, or OAuth client IDs | Step 013 |
| `scripts/audit-modern-android.sh` | API 26–36+ gates (`exported`, `PendingIntent`, `POST_NOTIFICATIONS`, `foregroundServiceType`, `RECEIVER_NOT_EXPORTED`, insets/cutout, 16 KB ELF alignment) | Step 014 |
| `scripts/sync-upstream.sh` | Separate SHA-1 temp/cache clone diff helper for monthly upstream releases | Step 154 |
| `.github/workflows/ci.yml` & `release.yml` | Lightweight CI & tag-triggered draft GitHub Release (`ubuntu-24.04` + JDK 21) | Steps 160–161 |

---

## 4. Complete 154-Module Classification (`settings.gradle.kts`)

### 4A. Zone A — Retained Mail, Protocol, Backend, Crypto, Storage & Core Modules (69 modules)

Minimal, auditable edits only (API 23 shims, TLS/security backports, branding/OAuth decoupling, Compose decoupling) — every edit logged in `UPSTREAM_PATCHES.md`.

| Group | Modules | Notes |
| :--- | :--- | :--- |
| **Mail Protocols (`:mail:*`)** | `:mail:common`, `:mail:testing`, `:mail:protocols:imap`, `:mail:protocols:pop3`, `:mail:protocols:smtp` | Pure JVM mail protocols & TLS socket stack (`CertificateBlocklist` / `CVE-2026-111943` audit in Phase 2). |
| **Backends (`:backend:*`)** | `:backend:api`, `:backend:testing`, `:backend:imap`, `:backend:pop3`, `:backend:jmap` | Pure JVM mail backend implementations & push/sync contracts. |
| **Legacy Core & Storage (`:legacy:*`)** | `:legacy:logging`, `:legacy:common`, `:legacy:core`, `:legacy:crypto-openpgp`, `:legacy:di`, `:legacy:mailstore`, `:legacy:message`, `:legacy:storage` | Core K-9 engine, SQLite mailstore, IMAP IDLE, OpenPGP. **`:legacy:core` must decouple transitive UI/featureflag deps in Phase 8.** |
| **OpenPGP & Libraries** | `:plugins:openpgp-api-lib:openpgp-api`, `:library:html-cleaner`, `:library:token-auto-complete`, `:library:pii-safe:annotations`, `:library:pii-safe:compiler-plugin` | OpenKeychain AIDL/Intent API, HTML sanitizer, token chips, PII-safe compile plugin. |
| **Core Infrastructure (`:core:*`)** | `:core:architecture:api`, `:core:common`, `:core:configstore:api`, `:core:configstore:impl-backend`, `:core:configstore:testing`, `:core:file`, `:core:logging:api`, `:core:logging:internal`, `:core:mail:mailserver`, `:core:preference:api`, `:core:preference:impl`, `:core:testing`, `:core:validation` | Pure shared infrastructure, DI contracts, logging (PII-safe), preferences, config store. |
| **Core Android (`:core:android:*`)** | `:core:android:account`, `:core:android:account:fake`, `:core:android:common`, `:core:android:contact`, `:core:android:network`, `:core:android:permissions`, `:core:android:testing`, `:core:android:webkit` | Android platform wrappers (audit for API 23 shims & API 26–36+ gates in Phase 1). |
| **Autodiscovery** | `:feature:autodiscovery:api`, `:feature:autodiscovery:autoconfig`, `:feature:autodiscovery:service` | Pure JVM server auto-config lookup. |
| **Account Core & Storage** | `:feature:account:api`, `:feature:account:internal`, `:feature:account:core`, `:feature:account:fake`, `:feature:account:profile:api`, `:feature:account:storage:api`, `:feature:account:storage:legacy` | Non-Compose account store & repository layer. |
| **Mail Core & Export** | `:feature:mail:account:api`, `:feature:mail:account:fake`, `:feature:mail:folder:api`, `:feature:mail:message:api`, `:feature:mail:message:export:api`, `:feature:mail:message:export:impl-eml`, `:feature:mail:storage:global-db-migration:api`, `:feature:mail:storage:global-db-migration:internal` | Folder/message APIs, `.eml` export (for `v0.2` D5), DB migrations. |
| **Search & Telemetry No-Op** | `:feature:search:impl-legacy`, `:feature:telemetry:api`, `:feature:telemetry:noop` | Local search engine + zero-telemetry no-op binding. |
| **View Utilities (Non-Material)** | `:ui-utils:item-touch-helper`, `:ui-utils:linear-layout-manager` | Plain `RecyclerView` helper utilities. |
| **Decouple Compose in Phase 8** | `:core:featureflag`, `:feature:notification:api` | Referenced by `:legacy:core`; currently apply Compose plugin (`kmpCompose` / Compose deps) — decouple or replace with pure-JVM/plain contracts before Phase 8 hard-fail. |

### 4B. Temporary Upstream UI & App Shell Modules — Replace & Excise (59 modules)

Used only as reference/transitional scaffolding during Phases 0–7; unlinked from `:app-saker` and excluded from final build in Phase 8.

| Group | Modules | Reason / Phase 8 Disposition |
| :--- | :--- | :--- |
| **Upstream App Shells** | `:app-k9mail`, `:app-thunderbird`, `:app-common`, `:app-composition`, `:feature:launcher` | Replaced by `:app-saker` (`io.github.word_sys.saker`) and Saker DI wiring. |
| **Compose Account UI** | `:feature:account:avatar:api`, `:feature:account:avatar:impl`, `:feature:account:common`, `:feature:account:edit`, `:feature:account:oauth`, `:feature:account:settings:api`, `:feature:account:settings:impl`, `:feature:account:server:certificate`, `:feature:account:server:settings`, `:feature:account:server:validation`, `:feature:account:setup` | Compose / Material (`:feature:account:oauth` also uses Material & upstream OAuth IDs); replaced by plain-XML Account Wizard & Settings in Phase 7. |
| **Compose Mail UI** | `:feature:mail:message:composer:api`, `:feature:mail:message:composer:internal`, `:feature:mail:message:list:api`, `:feature:mail:message:list:internal`, `:feature:mail:message:reader:api`, `:feature:mail:message:reader:impl` | Replaced by plain-XML List (Phase 5), Viewer (Phase 6), and Compose (Phase 7). |
| **Drawer, Onboarding & Settings UI** | `:feature:navigation:drawer:api`, `:feature:navigation:drawer:dropdown`, `:feature:onboarding:main`, `:feature:onboarding:welcome`, `:feature:onboarding:permissions`, `:feature:onboarding:migration:api`, `:feature:onboarding:migration:thunderbird`, `:feature:onboarding:migration:noop`, `:feature:settings:import`, `:feature:changelog:api`, `:feature:changelog:internal`, `:feature:debug-settings` | Compose / upstream onboarding flows; replaced by plain-XML shell & settings. |
| **Notification Impl / Testing** | `:feature:notification:impl`, `:feature:notification:testing` | Currently apply Compose plugin; replace with plain NotificationCompat / API 26–33+ implementation inside `:app-saker` (or strip Compose). |
| **Widgets (Glance / Compose / Legacy)** | `:feature:widget:message-list`, `:feature:widget:message-list-glance`, `:feature:widget:shortcut`, `:feature:widget:unread` | `:message-list-glance` pulls Compose + Material; exclude from v1 `:app-saker` unless plain RemoteViews added later. |
| **Core UI (`:core:ui:*`)** | `:core:ui:contract`, `:core:ui:setting:api`, `:core:ui:setting:component`, `:core:ui:setting:impl-dialog`, `:core:ui:account`, `:core:ui:animation:manager`, `:core:ui:compose:common`, `:core:ui:compose:testing`, `:core:ui:legacy:designsystem`, `:core:ui:legacy:theme2:common`, `:core:ui:legacy:theme2:k9mail`, `:core:ui:legacy:theme2:thunderbird`, `:core:ui:navigation`, `:core:ui:theme:api`, `:core:ui:theme:manager` | Compose, Bolt, and Material-based legacy themes (`:theme2:common` uses Material); replaced by Saker's `0dp` Ultra-Sharp Design System (Phase 3). |
| **Legacy UI (`:legacy:ui:*`) & Sheet** | `:legacy:ui:base`, `:legacy:ui:folder`, `:legacy:ui:legacy`, `:ui-utils:toolbar-bottom-sheet` | `:legacy:ui:base` and `:toolbar-bottom-sheet` pull `com.google.android.material`; `:legacy:ui:legacy` pulls Compose; replaced by plain-XML `:app-saker`. |

### 4C. Excluded / Never-Wired Upstream Modules (26 modules)

Never linked into `:app-saker` (GMS, telemetry, Thunderbird-exclusive, camera/QR, demos, benchmarks, upstream CLI/quality tools).

| Group | Modules | Reason Excluded |
| :--- | :--- | :--- |
| **Funding / Play Billing** | `:feature:funding:api`, `:feature:funding:common`, `:feature:funding:googleplay`, `:feature:funding:link`, `:feature:funding:noop` | `:googleplay` pulls Play Billing (GMS); Saker Mail has zero donation/store nags or billing SDKs. |
| **Telemetry (Glean)** | `:feature:telemetry:glean` | Mozilla Glean telemetry — strictly forbidden in Saker Mail. |
| **Thunderbird-Only (`Thundermail`)** | `:feature:thundermail:api`, `:feature:thundermail:internal:common`, `:feature:thundermail:thunderbird`, `:feature:thundermail:k9mail` | Upstream Thunderbird/Thundermail services & branding. |
| **Migration / QR Camera** | `:feature:migration:provider`, `:feature:migration:qrcode`, `:feature:migration:launcher:api`, `:feature:migration:launcher:noop`, `:feature:migration:launcher:thunderbird` | Thunderbird migration & QR scanner (drops `androidx.camera` dependency). |
| **Demos & Benchmarks** | `:app-k9mail:benchmarks`, `:app-thunderbird:benchmarks`, `:benchmarks`, `:backend:demo`, `:feature:autodiscovery:demo` | Upstream demo backends & Macrobenchmark suites (not shipped in `:app-saker`). |
| **Upstream CLI & Konsist** | `:cli:autodiscovery-cli`, `:cli:html-cleaner-cli`, `:cli:resource-mover-cli`, `:cli:translation-cli`, `:cli:weblate-cli`, `:quality:konsist` | Upstream maintenance CLIs and Konsist checks for upstream conventions. |

---

## 5. Module Count Cross-Check

- **Zone A (Retained + Decouple):** `69` modules
- **Temporary Upstream UI (Excise Phase 8):** `59` modules
- **Excluded / Never Wired:** `26` modules
- **Total `include(...)` modules in `settings.gradle.kts`:** `69 + 59 + 26 = 154`
- **Composite builds (`includeBuild`):** `2` (`build-plugin`, `components`)
