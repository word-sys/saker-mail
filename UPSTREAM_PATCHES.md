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

## Documented Protocol-Functional Exceptions (Unmodified)

- `mail/protocols/smtp/.../SmtpTransport.kt`: `SMTP_HELLO_NAME = "ehlo.thunderbird.net"` (privacy-preserving SMTP EHLO hostname per upstream spec).
- `feature/autodiscovery/autoconfig/.../IspDbAutoconfigUrlProvider.kt`: `https://autoconfig.thunderbird.net/v1.1/` (public ISPDB autodiscovery endpoint).
- Upstream hardcoded OAuth2 client IDs and `com.fsck.k9://oauth2redirect` live solely inside unlinked `app-k9mail/` and `app-thunderbird/` shells (scheduled for Phase 8 excision); `:app-saker` binds `SakerOAuthConfigurationFactory` returning `emptyMap()`.

## Pending API 24+ Shim Catalog (Populated in Phase 1 — `Step 024`)

| File / Module | API Level | Call Site | Planned API 23 Fallback | Status |
| :--- | :--- | :--- | :--- | :--- |
| _Pending Step 024 Lint `NewApi`/`InlinedApi` scan_ | — | — | — | Pending |
