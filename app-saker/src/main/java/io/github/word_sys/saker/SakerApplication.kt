/* SPDX-License-Identifier: Apache-2.0 */

package io.github.word_sys.saker

import android.app.Application
import io.github.word_sys.saker.auth.SakerOAuthConfigurationFactory
import net.thunderbird.core.common.oauth.OAuthConfigurationFactory
import org.koin.android.ext.koin.androidContext
import org.koin.core.context.startKoin
import org.koin.core.module.Module
import org.koin.dsl.module

/**
 * Root Application entrypoint for Saker Mail.
 *
 * Subsequent phases wire Zone A mail/backend modules (Phase 1–2), ThemeManager (Phase 3),
 * on-demand WorkManager configuration, and plain-XML shell controllers (Phase 4+).
 */
class SakerApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        startKoin {
            androidContext(this@SakerApplication)
            modules(sakerAppModule)
        }
    }
}

private val sakerAppModule: Module = module {
    single<OAuthConfigurationFactory> { SakerOAuthConfigurationFactory() }
    // Additional Zone B DI bindings will be registered here starting in Phase 1–4.
}
