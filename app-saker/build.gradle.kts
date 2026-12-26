/* SPDX-License-Identifier: Apache-2.0 */

plugins {
    id(ThunderbirdPlugins.App.android)
}

android {
    namespace = "io.github.word_sys.saker"

    defaultConfig {
        applicationId = "io.github.word_sys.saker"
        testApplicationId = "io.github.word_sys.saker.tests"
        minSdk = 23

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
    implementation(libs.androidx.webkit)
    implementation(libs.androidx.work.runtime)
    implementation(libs.koin.android)
}

configurations.matching {
    it.name in setOf(
        "debugRuntimeClasspath",
        "releaseRuntimeClasspath",
        "debugCompileClasspath",
        "releaseCompileClasspath",
    )
}.configureEach {
    resolutionStrategy.activateDependencyLocking()
}

configurations.configureEach {
    exclude(group = "androidx.camera")
    exclude(group = "androidx.navigation")
    resolutionStrategy.eachDependency {
        when (requested.group) {
            "androidx.webkit" -> useVersion("1.15.0")
            "androidx.lifecycle" -> useVersion("2.10.0")
            "androidx.work" -> useVersion("2.11.2")
            "androidx.activity" -> if (requested.name in setOf("activity", "activity-ktx")) {
                useVersion("1.13.0")
            }
            "androidx.core" -> if (requested.name in setOf("core", "core-ktx")) {
                useVersion("1.18.0")
            }
            "androidx.datastore" -> useVersion("1.2.1")
            "androidx.coordinatorlayout" -> useVersion("1.3.0")
            "com.squareup.okhttp3" -> useVersion("4.12.1")
        }
    }
}
