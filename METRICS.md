# Saker Mail — Dual-Era Footprint, Performance & Sign-Off Metrics (`METRICS.md`)

> **Packaging Policy Targets:**
> - **Without Conscrypt (pure JVM/Kotlin):** Single compact universal APK **`≤ 12 MB`** (covers 32-bit Note 4 & 64-bit-only phones).
> - **With Conscrypt enabled:** Per-ABI splits (`armeabi-v7a` + `arm64-v8a`) **`≤ 15 MB` per ABI**, with mandatory **16 KB ELF page-size alignment** (`LOAD` align `>= 0x4000` via `llvm-readelf -l`) on `arm64-v8a` `libconscrypt_jni.so`.
>
> **Reference Hardware:**
> - **Device A (Legacy):** Samsung Galaxy Note 4 (`SM-N910C`, `armeabi-v7a`, Android 6.0.1 / API 23, 3 GB RAM, 1440p Super AMOLED, Google-free)
> - **Device B (Modern):** Samsung Galaxy S10+ (`SM-G975F`, `arm64-v8a`, Android 12 / API 31, One UI 4.1, dual punch-hole cutout)
> - **API 33–36+ Gate:** Emulator or newer device (Android 13–16+, 64-bit-only check)

---

## 1. Per-Phase APK Size, DEX Count & Alignment

| Phase / Tag | Variant / Packaging Mode | Universal / `armeabi-v7a` | `arm64-v8a` | DEX Count / Methods | 16 KB Align (`arm64-v8a`) | Notes |
| :--- | :--- | ---: | ---: | :--- | :--- | :--- |
| Phase 1 Baseline (`Step 035`) | Pending | — | — | — | — | — |
| Phase 2 TLS (`Step 051`) | Pending | — | — | — | — | — |
| Phase 8 Post-Excision (`Step 150`) | Pending | — | — | — | — | — |
| `26.1-saker.1` Release (`Step 168`) | Pending | — | — | — | — | — |

## 2. Conscrypt vs. Non-Conscrypt Benchmark (`Step 044`)

| Variant | `armeabi-v7a` Size | `arm64-v8a` Size | Note 4 Cold Start (`am start -W`) | Note 4 Idle PSS | TLS 1.3 Negotiated | Decision |
| :--- | ---: | ---: | ---: | ---: | :--- | :--- |
| `noConscrypt` | Pending | Pending | Pending | Pending | Pending | Pending |
| `withConscrypt` | Pending | Pending | Pending | Pending | Pending | Pending |

## 3. Dual-Era Runtime Performance (`am start -W`, `dumpsys meminfo`)

| Release / Step | Device | Cold Start (`TotalTime`) | Idle PSS | Loaded PSS (20 msgs + 3 HTML) | `RUNNING_CRITICAL` Recovery | Logcat Clean |
| :--- | :--- | ---: | ---: | ---: | :--- | :--- |
| Pending `Step 170` | Note 4 (`SM-N910C`, API 23) | — | — | — | — | — |
| Pending `Step 172` | S10+ (`SM-G975F`, API 31) | — | — | — | — | — |

## 4. `26.1-saker.1` Dual-Era Release Sign-Off Matrix

| Area | Target | Check Summary | Status |
| :--- | :--- | :--- | :--- |
| **Device A** | Note 4 (`SM-N910C`, API 23) | Mail, IDLE + overnight battery, TLS + `CVE-2026-111943`, `#10760`, sharp square mipmaps, themes | Pending |
| **Device B** | S10+ (`SM-G975F`, API 31) | `exported`/`PendingIntent`, dual punch-hole cutout insets, `WebSettingsCompat` dark, One UI IDLE, `arm64-v8a` | Pending |
| **API 33–36+** | Emulator / Newer Phone | `POST_NOTIFICATIONS`, predictive back, edge-to-edge `WindowInsetsCompat`, `RECEIVER_NOT_EXPORTED`, `dataSync` timeout, 16 KB ELF align | Pending |
| **D1** | Note 4 & S10+ | Tracking-param stripping, `Reply-To`/punycode cue, basic `Authentication-Results`, one-tap `List-Unsubscribe` | Pending |
| **D2** | Note 4 & S10+ | Corsac handoff (when installed) + Custom Tabs / system browser fallback (incl. `#10760`) | Pending |
| **D3** | Note 4 & S10+ | Switchable Top / Bottom action bar, configurable swipe actions, AMOLED Pure Black | Pending |
| **D4** | Note 4 & S10+ | IMAP IDLE & Battery Health Diagnostics screen (live socket, heartbeat, Doze, One UI guidance) | Pending |
