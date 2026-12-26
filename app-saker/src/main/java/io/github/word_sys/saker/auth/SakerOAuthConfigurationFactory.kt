/* SPDX-License-Identifier: Apache-2.0 */

package io.github.word_sys.saker.auth

import net.thunderbird.core.common.oauth.OAuthConfiguration
import net.thunderbird.core.common.oauth.OAuthConfigurationFactory

/**
 * Zero-secret OAuth configuration factory for Saker Mail.
 *
 * All upstream K-9 Mail / Thunderbird OAuth2 client IDs and redirect URIs are excluded.
 * Optional disabled-by-default BYO-OAuth support is added in Phase 2 (Step 042).
 */
class SakerOAuthConfigurationFactory : OAuthConfigurationFactory {
    override fun createConfigurations(): Map<List<String>, OAuthConfiguration> = emptyMap()
}
