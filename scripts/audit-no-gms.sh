#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-no-gms.sh — Verify zero Google Play Services, Firebase, Play Billing,
# Glean telemetry, or crash/analytics SDKs in :app-saker.
#
# Usage:
#   ./scripts/audit-no-gms.sh [--scaffold] [--classpath <file>] [--gradle]

set -eu

SCAFFOLD=0
RUN_GRADLE=0
CLASSPATH_FILE=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --scaffold)
            SCAFFOLD=1
            shift
            ;;
        --gradle)
            RUN_GRADLE=1
            shift
            ;;
        --classpath)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] --classpath requires a file path" >&2
                exit 1
            fi
            CLASSPATH_FILE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--scaffold] [--classpath <file>] [--gradle]"
            exit 0
            ;;
        *)
            echo "[FAIL] Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

FORBIDDEN_RE='com\.google\.android\.gms|com\.google\.firebase|com\.android\.billingclient|mozilla\.telemetry\.glean|org\.mozilla\.telemetry|feature\.telemetry\.glean|feature\.funding\.googleplay|com\.crashlytics|io\.sentry|com\.bugsnag|com\.microsoft\.appcenter|com\.mixpanel|com\.amplitude|com\.appsflyer|com\.adjust\.sdk'

FAIL=0

# Check 1: Static scan of :app-saker Gradle file and sources
if [ -d "app-saker" ]; then
    SRC_HITS=$(grep -rnE "$FORBIDDEN_RE" app-saker/build.gradle.kts app-saker/src/ 2>/dev/null || true)
    if [ -n "$SRC_HITS" ]; then
        echo "[FAIL] Forbidden GMS/telemetry reference in app-saker/:" >&2
        echo "$SRC_HITS" >&2
        FAIL=1
    else
        echo "[PASS] Zero GMS/Firebase/billing/telemetry references in app-saker/"
    fi
else
    echo "[FAIL] app-saker directory not found" >&2
    FAIL=1
fi

# Check 2: Resolved release runtime classpath
if [ -n "$CLASSPATH_FILE" ]; then
    if [ ! -f "$CLASSPATH_FILE" ]; then
        echo "[FAIL] Classpath file not found: $CLASSPATH_FILE" >&2
        FAIL=1
    else
        CP_HITS=$(grep -E "$FORBIDDEN_RE" "$CLASSPATH_FILE" 2>/dev/null || true)
        if [ -n "$CP_HITS" ]; then
            echo "[FAIL] Forbidden GMS/telemetry artifact in $CLASSPATH_FILE:" >&2
            echo "$CP_HITS" >&2
            FAIL=1
        else
            echo "[PASS] Zero GMS/telemetry artifacts in $CLASSPATH_FILE"
        fi
    fi
elif [ "$RUN_GRADLE" -eq 1 ]; then
    TMP_CP=$(mktemp)
    trap 'rm -f "$TMP_CP"' EXIT
    ./gradlew :app-saker:dependencies --configuration releaseRuntimeClasspath --console=plain > "$TMP_CP"
    CP_HITS=$(grep -E "$FORBIDDEN_RE" "$TMP_CP" 2>/dev/null || true)
    if [ -n "$CP_HITS" ]; then
        echo "[FAIL] Forbidden GMS/telemetry artifact in releaseRuntimeClasspath:" >&2
        echo "$CP_HITS" >&2
        FAIL=1
    else
        echo "[PASS] Zero GMS/telemetry artifacts in releaseRuntimeClasspath"
    fi
elif [ "$SCAFFOLD" -eq 1 ]; then
    echo "[INFO] Skipping live Gradle classpath check (pass --gradle or --classpath <file> in Phase 1+)"
else
    echo "[INFO] Classpath check not requested (pass --gradle or --classpath <file> for full release check)"
fi

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-no-gms.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-no-gms.sh completed"
exit 0
