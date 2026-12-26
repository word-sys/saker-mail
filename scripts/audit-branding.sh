#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-branding.sh — Verify zero leftover upstream application IDs, redirect
# schemes, trademarks in user-facing UI, store/support URLs, or hardcoded
# OAuth2 client IDs in :app-saker and active root config.
#
# Usage:
#   ./scripts/audit-branding.sh [--scaffold] [--apk <path>]

set -eu

APK_FILE=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --scaffold)
            shift
            ;;
        --apk)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] --apk requires a file path" >&2
                exit 1
            fi
            APK_FILE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--scaffold] [--apk <path>]"
            exit 0
            ;;
        *)
            echo "[FAIL] Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

FAIL=0

# Check 1: Gradle & Manifest IDs / schemes
for target in app-saker/build.gradle.kts app-saker/src/main/AndroidManifest.xml; do
    if [ ! -f "$target" ]; then
        echo "[FAIL] Missing $target" >&2
        FAIL=1
        continue
    fi
    if ! grep -q "io.github.word_sys.saker" "$target"; then
        echo "[FAIL] Expected io.github.word_sys.saker in $target" >&2
        FAIL=1
    fi
    HITS=$(grep -nE 'com\.fsck\.k9|net\.thunderbird|apps\.googleusercontent\.com|play\.google\.com|support\.mozilla\.org|thunderbird\.github\.io' "$target" 2>/dev/null || true)
    if [ -n "$HITS" ]; then
        echo "[FAIL] Upstream ID/URL found in $target:" >&2
        echo "$HITS" >&2
        FAIL=1
    else
        echo "[PASS] Branding & IDs clean in $target"
    fi
done

# Check 2: User-facing resources (strip XML comment lines)
if [ -d "app-saker/src/main/res" ]; then
    RES_HITS=$(find app-saker/src/main/res -type f -name '*.xml' 2>/dev/null | while IFS= read -r rf; do
        grep -vnE '^[[:space:]]*<!--.*-->[[:space:]]*$' "$rf" \
            | grep -E 'Mozilla|Thunderbird|K-9|k9mail|com\.fsck\.k9|net\.thunderbird|play\.google\.com|support\.mozilla\.org' \
            | sed "s|^|${rf}:|" || true
    done)
    if [ -n "$RES_HITS" ]; then
        echo "[FAIL] Upstream trademark/URL in app-saker resources:" >&2
        echo "$RES_HITS" >&2
        FAIL=1
    else
        echo "[PASS] Zero upstream trademarks/URLs in app-saker/src/main/res/"
    fi
fi

# Check 3: OAuth2 client IDs, redirect schemes & support URLs in Saker code
# (legitimate Kotlin imports of Zone A net.thunderbird.* / com.fsck.k9.* are allowed)
CODE_HITS=""
for sdir in app-saker/src/main/java app-saker/src/main/kotlin; do
    [ -d "$sdir" ] || continue
    H=$(grep -rnE 'apps\.googleusercontent\.com|com\.fsck\.k9://|net\.thunderbird://|play\.google\.com|support\.mozilla\.org|thunderbird\.github\.io' "$sdir" 2>/dev/null || true)
    if [ -n "$H" ]; then
        CODE_HITS="${CODE_HITS}${H}\n"
    fi
done
if [ -n "$CODE_HITS" ]; then
    echo "[FAIL] Upstream OAuth/URL/scheme found in app-saker code:" >&2
    printf "%b" "$CODE_HITS" >&2
    FAIL=1
else
    echo "[PASS] Zero upstream OAuth2 IDs/redirect schemes/URLs in app-saker code"
fi

# Check 4: Root config (gradle.properties)
if [ -f "gradle.properties" ]; then
    GP_HITS=$(grep -nE 'thunderbird\.github\.io' gradle.properties 2>/dev/null || true)
    if [ -n "$GP_HITS" ]; then
        echo "[FAIL] Upstream remote URL found in gradle.properties:" >&2
        echo "$GP_HITS" >&2
        FAIL=1
    else
        echo "[PASS] Zero thunderbird.github.io URLs in gradle.properties"
    fi
fi

# Check 5: Optional APK inspection
if [ -n "$APK_FILE" ]; then
    if [ ! -f "$APK_FILE" ]; then
        echo "[FAIL] APK not found: $APK_FILE" >&2
        FAIL=1
    else
        if command -v aapt2 >/dev/null 2>&1; then
            PKG=$(aapt2 dump badging "$APK_FILE" 2>/dev/null | sed -n "s/^package: name='\([^']*\)'.*/\1/p" | head -n 1 || true)
            case "$PKG" in
                io.github.word_sys.saker|io.github.word_sys.saker.debug)
                    echo "[PASS] APK package name: $PKG"
                    ;;
                *)
                    echo "[FAIL] Unexpected APK package name: $PKG" >&2
                    FAIL=1
                    ;;
            esac
        else
            echo "[INFO] aapt2 unavailable — skipping APK package name check"
        fi
        if command -v unzip >/dev/null 2>&1 && command -v strings >/dev/null 2>&1; then
            DEX_HITS=$(unzip -Z1 "$APK_FILE" | grep -E '^classes[0-9]*\.dex$' | while IFS= read -r dex; do
                unzip -p "$APK_FILE" "$dex" | strings | grep -E 'com\.fsck\.k9://oauth2redirect|apps\.googleusercontent\.com' | head -n 3 || true
            done)
            if [ -n "$DEX_HITS" ]; then
                echo "[FAIL] Upstream OAuth/redirect found in APK DEX:" >&2
                echo "$DEX_HITS" >&2
                FAIL=1
            else
                echo "[PASS] Zero upstream OAuth/redirect strings in APK DEX"
            fi
        fi
    fi
fi

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-branding.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-branding.sh completed"
exit 0
