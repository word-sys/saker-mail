# Saker Mail

**Saker Mail** (`io.github.word_sys.saker`) is an independent, ultra-sharp, zero-Material-3, zero-Compose, Google-free Android email client spanning **Android 6.0 (API 23) through modern Android 12–16+ (including 64-bit-only phones)**. It is forked from **`K9MAIL_26_1`** (`thunderbird/thunderbird-android`) and maintained on a monthly upstream stable cadence (`<upstream-tag>-saker.<n>`, initial target `26.1-saker.1`).

## Key Pillars

- **Dual-Era Compatibility (API 23–36+):** Shimmed cleanly back to `minSdk = 23` with zero `tools:overrideLibrary` hacks while enforcing modern Android 12–16+ platform gates (`android:exported`, `PendingIntent` mutability, `POST_NOTIFICATIONS`, predictive back via `OnBackPressedDispatcher`, `foregroundServiceType` and Android 15+ `dataSync` timeout handling, `RECEIVER_NOT_EXPORTED`, edge-to-edge `WindowInsetsCompat`, display cutout handling, and 16 KB ELF page-size alignment when native libraries are bundled).
- **Ultra-Sharp Plain-XML UI:** Zero Jetpack Compose and zero Material 3 (`com.google.android.material`) in the final build. Strict `0dp` corners, `0dp` elevation, `1dp` dividers, bounded rectangular touch feedback, `miter`/`square` vector icons, a sharp square launcher icon with regenerated legacy mipmaps, Light / Dark / AMOLED Pure Black / Follow System themes, Deep Amber accent (`#C05600` light / `#F08A24` dark & AMOLED), classic dense K-9 layout, and a switchable Top / Bottom action bar.
- **Privacy, Anti-Tracking & Zero-GMS Reliability:** Zero Google Play Services, Firebase, crash SDKs, or telemetry (push via **IMAP IDLE** + `WorkManager` polling). Includes zero-config URL tracking-parameter stripping, `Reply-To` vs. `From` mismatch and punycode/IDN cues, basic expandable `Authentication-Results` (`SPF`/`DKIM`/`DMARC`) summary, one-tap `List-Unsubscribe`, hardened Android System `WebView` (JavaScript unconditionally off, remote images blocked by default), OpenPGP/OpenKeychain `Intent` integration, and an IMAP IDLE & Battery Health Diagnostics screen.
- **Corsac Ecosystem Parity:** Shares the Ultra-Sharp `0dp` plain-XML design family with **Corsac** (`io.github.word_sys.corsac`) and supports optional tracking-stripped link and heavy-HTML handoff to Corsac (falling back cleanly to Custom Tabs or the system browser), without bundling GeckoView.

## License & Non-Affiliation

Saker Mail is licensed under **Apache-2.0** (see [LICENSE](LICENSE)). It is an independent fork of `thunderbird/thunderbird-android` (`K9MAIL_26_1`) and is not affiliated with, endorsed by, or maintained by Mozilla, Thunderbird, or K-9 Mail.
