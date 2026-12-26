# Saker Mail — Summary of Modifications (`CHANGES.md`)

> In accordance with the **Apache License, Version 2.0** (Section 4b), this file records prominent changes made by **Saker Mail** (`io.github.word_sys.saker`) relative to the upstream fork baseline.

## Fork Baseline

- **Upstream repository:** `thunderbird/thunderbird-android`
- **Upstream tag:** `K9MAIL_26_1` (`Release: K-9 Mail 26.1`)
- **Upstream SHA-1 commit:** `070afee2da2edd363db422a7ea1ba2e2a2be77a5`
- **License:** `Apache-2.0` (see [LICENSE](LICENSE) and [NOTICE](NOTICE))

## Apache-2.0 Compliance & Attribution Policy

- Upstream `LICENSE`, `NOTICE` (`Copyright 2008-2016, K-9 Mail Developers`; `Copyright 2005-2016, The Android Open Source Project`), and copyright headers across retained upstream files are preserved unaltered.
- **Non-affiliation & trademark removal:** Mozilla, Thunderbird, and K-9 Mail trademarks, logos, store/support URLs, and hardcoded upstream OAuth2 client IDs/redirect schemes are stripped from Saker Mail's presentation layer and active configuration. Saker Mail is not affiliated with, endorsed by, or maintained by Mozilla, Thunderbird, or K-9 Mail.
- **SPDX header convention for new standalone Saker Mail files:**
  - Kotlin / Java: `/* SPDX-License-Identifier: Apache-2.0 */`
  - POSIX shell scripts: `# SPDX-License-Identifier: Apache-2.0`
  - XML resources (standalone Saker files): `<!-- SPDX-License-Identifier: Apache-2.0 -->`

## Modifications — `26.1-saker.1` (In Progress)

- **Baseline import:** Imported `K9MAIL_26_1` (`070afee2da2edd363db422a7ea1ba2e2a2be77a5`) excluding upstream `.idea/`, preserving Saker Mail's `LICENSE`, `README.md`, and `.gitignore`.
- **Architecture audit (`ARCHITECTURE.md`):** Mapped all 154 `include(...)` modules and 2 `includeBuild(...)` composite builds into Zone A (retained mail/backend/protocol/core), Temporary Upstream UI (Phase 8 excision), and Excluded modules, and flagged the upstream JDK 21+ build requirement.
- **Workstation Gradle hygiene (`gradle.properties`):** Reduced `org.gradle.jvmargs` and `kotlin.daemon.jvmargs` from `-Xmx10g` to `-Xmx2048m` and disabled parallel Gradle/configuration-cache/tooling spikes (`org.gradle.workers.max=2`) for 16 GB RAM hosts.
- **IDE-agnostic `.gitignore`:** Removed upstream `!.idea/` negation rules so `.idea/` remains unconditionally ignored alongside local editor/signing files.
