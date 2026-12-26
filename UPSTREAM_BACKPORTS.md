# Saker Mail — Security, TLS & Backports Ledger (`UPSTREAM_BACKPORTS.md`)

> **Upstream baseline:** `thunderbird/thunderbird-android` tag `K9MAIL_26_1` (`070afee2da2edd363db422a7ea1ba2e2a2be77a5`)
> **Policy:** Because Google-free Android 6.0.1 devices do not receive OS/Play Services CA blocklists or modern BoringSSL updates, every security fix, CA/intermediate blocklist update, and TLS/auth regression check is tracked and verified here.

## Inherited `K9MAIL_26_1` Security & Stability Fixes

| Reference | Component / Scope | Summary | Verification Status |
| :--- | :--- | :--- | :--- |
| `CVE-2026-111943` / `GHSA-mm8q-8263-vjf4` (`cb68589` / `#11789`) | `CertificateBlocklist` / `DefaultTrustedSocketFactory` | Blocks compromised eMudhra intermediate CA certificates across IMAP, POP3, and SMTP TLS handshakes. | Pending Step 036–038 |
| `#11919` | Debug logging / Auth | Credential-leak fix preventing secrets in debug logs. | Pending Step 041 |
| `#11907` | Notifications | Notification-channel crash fix. | Pending Step 026 / 028 |
| `#12018` | Launch / Account Store | Blank account-name launch crash fix. | Pending Step 081 |
| `#10956` | Message rendering | Large-email crash fix. | Pending Step 109 / 120 |
| `#11869` | Message viewer | Message-view crash fix. | Pending Step 109 / 120 |
| `#11877` | HTML parsing | Malformed HTML parsing fix. | Pending Step 109 / 120 |

## Saker-Side Security Hardening & Future Backports

| ID | Advisory / Issue | Change / Test | Status |
| :--- | :--- | :--- | :--- |
| `SEC-001` | `#10760` | Legacy API ≤ 27 WebView >16,384 px tall-email cutoff mitigation + "Open HTML in Browser" / Corsac handoff. | Pending Step 114–115 |
| `SEC-002` | Conscrypt TLS 1.3 (API 23) | Benchmark optional `org.conscrypt:conscrypt-android` (API 23) with 16 KB ELF check on `arm64-v8a`. | Pending Step 043–046 |
