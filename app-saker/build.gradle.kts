/* SPDX-License-Identifier: Apache-2.0 */

plugins {
    id(ThunderbirdPlugins.App.android)
}

android {
    namespace = "io.github.word_sys.saker"

    defaultConfig {
        applicationId = "io.github.word_sys.saker"
        testApplicationId = "io.github.word_sys.saker.tests"

        versionCode = 1
        versionName = "26.1-saker.1"

        buildConfigField("String", "CLIENT_INFO_APP_NAME", "\"Saker Mail\"")
        buildConfigField("String", "DEEP_LINK_SCHEME", "\"io.github.word_sys.saker\"")
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            isMinifyEnabled = false
        }

        release {
            // R8 minification & resource shrinking are enabled in Phase 10 (Step 166).
            isMinifyEnabled = false
        }
    }
}

dependencies {
    // Zone A non-Compose mail, protocol, backend, and core infrastructure
    implementation(projects.mail.common)
    implementation(projects.mail.protocols.imap)
    implementation(projects.mail.protocols.pop3)
    implementation(projects.mail.protocols.smtp)
    implementation(projects.backend.api)
    implementation(projects.backend.imap)
    implementation(projects.backend.pop3)
    implementation(projects.core.common)
    implementation(projects.core.logging.api)
    implementation(projects.core.logging.internal)
    implementation(projects.feature.telemetry.api)
    implementation(projects.feature.telemetry.noop)

    // Plain AndroidX & DI (zero Compose, zero Material 3, zero GMS)
    implementation(libs.androidx.appcompat)
    implementation(libs.androidx.work.runtime)
    implementation(libs.koin.android)
}
