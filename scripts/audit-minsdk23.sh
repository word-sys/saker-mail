#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-minsdk23.sh — Verify minSdkVersion="23", zero tools:overrideLibrary
# across all source and merged manifests, and zero minSdk 24+ AARs in :app-saker.
#
# Usage:
#   ./scripts/audit-minsdk23.sh [--scaffold] [--manifest <path>]

set -eu

SCAFFOLD=0
MANIFEST_ARG=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --scaffold)
            SCAFFOLD=1
            shift
            ;;
        --manifest)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] --manifest requires a file path" >&2
                exit 1
            fi
            MANIFEST_ARG="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--scaffold] [--manifest <path>]"
            exit 0
            ;;
        *)
            echo "[FAIL] Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

FAIL=0

# Check 1: Zero tools:overrideLibrary across ALL source AndroidManifest.xml files (Zone A & Zone B)
OVERRIDE_HITS=""
for root_dir in app-saker core legacy mail backend feature library plugins ui-utils; do
    [ -d "$root_dir" ] || continue
    HITS=$(find "$root_dir" -path '*/build/*' -prune -o -name 'AndroidManifest.xml' -type f -exec grep -Hn 'tools:overrideLibrary' {} + 2>/dev/null || true)
    if [ -n "$HITS" ]; then
        OVERRIDE_HITS="${OVERRIDE_HITS}${HITS}\n"
    fi
done
if [ -n "$OVERRIDE_HITS" ]; then
    echo "[FAIL] tools:overrideLibrary found in source manifest(s):" >&2
    printf "%b" "$OVERRIDE_HITS" >&2
    FAIL=1
else
    echo "[PASS] Zero tools:overrideLibrary across all Zone A & Zone B source manifests"
fi

# Check 2: Gradle floor config (sdkMin = 23 and app-saker minSdk = 23)
PROJECT_CONFIG="build-plugin/plugin/src/main/kotlin/net/thunderbird/gradle/plugin/ProjectConfig.kt"
if [ -f "$PROJECT_CONFIG" ] && grep -qE 'const val sdkMin = 23\b' "$PROJECT_CONFIG"; then
    echo "[PASS] ProjectConfig.Android.sdkMin = 23"
else
    echo "[FAIL] Expected 'const val sdkMin = 23' in $PROJECT_CONFIG" >&2
    FAIL=1
fi

if [ -f "app-saker/build.gradle.kts" ] && grep -qE 'minSdk = 23\b' "app-saker/build.gradle.kts"; then
    echo "[PASS] app-saker/build.gradle.kts minSdk = 23"
else
    echo "[FAIL] Expected 'minSdk = 23' in app-saker/build.gradle.kts" >&2
    FAIL=1
fi

# Check 3: Merged AndroidManifest.xml (minSdkVersion="23" & zero tools:overrideLibrary)
MERGED_MANIFEST=""
if [ -n "$MANIFEST_ARG" ]; then
    MERGED_MANIFEST="$MANIFEST_ARG"
elif [ -d "app-saker/build/intermediates/merged_manifest" ]; then
    MERGED_MANIFEST=$(find app-saker/build/intermediates/merged_manifest -name "AndroidManifest.xml" -type f 2>/dev/null | head -n 1 || true)
fi

if [ -n "$MERGED_MANIFEST" ] && [ -f "$MERGED_MANIFEST" ]; then
    if grep -q 'android:minSdkVersion="23"' "$MERGED_MANIFEST"; then
        echo "[PASS] Merged manifest reports android:minSdkVersion=\"23\" ($MERGED_MANIFEST)"
    else
        ACTUAL=$(grep -o 'android:minSdkVersion="[0-9]*"' "$MERGED_MANIFEST" | head -n 1 || echo "missing")
        echo "[FAIL] Merged manifest minSdkVersion is $ACTUAL (expected 23): $MERGED_MANIFEST" >&2
        FAIL=1
    fi

    if grep -q "tools:overrideLibrary" "$MERGED_MANIFEST"; then
        echo "[FAIL] tools:overrideLibrary found in merged manifest: $MERGED_MANIFEST" >&2
        FAIL=1
    else
        echo "[PASS] Zero tools:overrideLibrary in merged manifest"
    fi
else
    if [ "$SCAFFOLD" -eq 1 ]; then
        echo "[INFO] Merged manifest not built yet (scaffold mode — skipping check)"
    else
        echo "[FAIL] Merged manifest not found (build :app-saker or pass --manifest <path>)" >&2
        FAIL=1
    fi
fi

# Check 4: Detect minSdk 24+ AAR entries in manifest merger reports / outputs
REPORT_FILES=""
if [ -d "app-saker/build/outputs/logs" ]; then
    REPORT_FILES=$(find app-saker/build/outputs/logs -name "manifest-merger-*-report.txt" -type f 2>/dev/null || true)
fi

if [ -n "$REPORT_FILES" ]; then
    BAD_AARS=$(echo "$REPORT_FILES" | while IFS= read -r rf; do
        [ -f "$rf" ] || continue
        grep -E 'uses-sdk.*minSdkVersion.*(2[4-9]|[3-9][0-9])' "$rf" 2>/dev/null || true
    done)
    if [ -n "$BAD_AARS" ]; then
        echo "[FAIL] Potential minSdk 24+ AAR detected in manifest merger report:" >&2
        echo "$BAD_AARS" >&2
        FAIL=1
    else
        echo "[PASS] Zero minSdk 24+ AARs detected in manifest merger reports"
    fi
elif [ "$SCAFFOLD" -eq 1 ]; then
    echo "[INFO] Manifest merger reports not generated yet (scaffold mode — skipping check)"
fi

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-minsdk23.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-minsdk23.sh completed"
exit 0
