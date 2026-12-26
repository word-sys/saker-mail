#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-no-compose.sh — Track Compose / Material 3 references in Phases 0–7
# (--report) and hard-fail on classpath/DEX contamination in Phase 8+ (--strict).
#
# Usage:
#   ./scripts/audit-no-compose.sh [--report|--strict] [--classpath <file>] [--gradle] [--apk <path>]

set -eu

MODE="report"
RUN_GRADLE=0
CLASSPATH_FILE=""
APK_FILE=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --report)
            MODE="report"
            shift
            ;;
        --strict)
            MODE="strict"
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
        --apk)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] --apk requires a file path" >&2
                exit 1
            fi
            APK_FILE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--report|--strict] [--classpath <file>] [--gradle] [--apk <path>]"
            exit 0
            ;;
        *)
            echo "[FAIL] Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

FORBIDDEN_SRC_RE='androidx\.compose|org\.jetbrains\.compose|com\.google\.android\.material|Theme\.Material|MaterialComponents|Material3|androidCompose|kmpCompose|net\.thunderbird\.components\.ui\.bolt'
FORBIDDEN_CP_RE='androidx\.compose|org\.jetbrains\.compose|com\.google\.android\.material|net\.thunderbird\.components\.ui\.bolt'
FORBIDDEN_DEX_RE='Landroidx/compose/|Lorg/jetbrains/compose/|Lcom/google/android/material/'

FAIL=0

# Check 1: Always strict on Zone B (:app-saker)
if [ -d "app-saker" ]; then
    SAKER_HITS=$(grep -rnE "$FORBIDDEN_SRC_RE" app-saker/build.gradle.kts app-saker/src/ 2>/dev/null || true)
    if [ -n "$SAKER_HITS" ]; then
        echo "[FAIL] Compose/Material reference found in app-saker/:" >&2
        echo "$SAKER_HITS" >&2
        FAIL=1
    else
        echo "[PASS] Zero Compose/Material 3 references in app-saker/"
    fi
else
    echo "[FAIL] app-saker directory not found" >&2
    FAIL=1
fi

# Check 2: Repo-wide module inventory (informational in --report mode)
if [ -f "settings.gradle.kts" ]; then
    MOD_COUNT=$(awk '
        /include\(/ { in_inc = 1 }
        in_inc {
            s = $0
            while (match(s, /":[a-zA-Z0-9_:-]+"/)) {
                m = substr(s, RSTART+2, RLENGTH-3)
                print m
                s = substr(s, RSTART+RLENGTH)
            }
        }
        /\)/ && in_inc { in_inc = 0 }
    ' settings.gradle.kts | while IFS= read -r mod; do
        [ "$mod" = "app-saker" ] && continue
        bf=$(echo "$mod" | tr ':' '/')/build.gradle.kts
        if [ -f "$bf" ] && grep -qE "$FORBIDDEN_SRC_RE" "$bf" 2>/dev/null; then
            echo "$mod"
        fi
    done | wc -l | tr -d ' ')
    echo "[INFO] Upstream modules still referencing Compose/M3 in build.gradle.kts: $MOD_COUNT"
fi

# Check 3: Classpath check
if [ -n "$CLASSPATH_FILE" ]; then
    if [ ! -f "$CLASSPATH_FILE" ]; then
        echo "[FAIL] Classpath file not found: $CLASSPATH_FILE" >&2
        FAIL=1
    else
        CP_HITS=$(grep -E "$FORBIDDEN_CP_RE" "$CLASSPATH_FILE" 2>/dev/null || true)
        if [ -n "$CP_HITS" ]; then
            if [ "$MODE" = "strict" ]; then
                echo "[FAIL] Forbidden Compose/Material artifact in $CLASSPATH_FILE:" >&2
                echo "$CP_HITS" >&2
                FAIL=1
            else
                echo "[WARN] Compose/Material artifact(s) present in $CLASSPATH_FILE (report mode)"
            fi
        else
            echo "[PASS] Zero Compose/Material artifacts in $CLASSPATH_FILE"
        fi
    fi
elif [ "$RUN_GRADLE" -eq 1 ]; then
    TMP_CP=$(mktemp)
    trap 'rm -f "$TMP_CP"' EXIT
    ./gradlew :app-saker:dependencies --configuration releaseRuntimeClasspath --console=plain > "$TMP_CP"
    CP_HITS=$(grep -E "$FORBIDDEN_CP_RE" "$TMP_CP" 2>/dev/null || true)
    if [ -n "$CP_HITS" ]; then
        if [ "$MODE" = "strict" ]; then
            echo "[FAIL] Forbidden Compose/Material artifact in releaseRuntimeClasspath:" >&2
            echo "$CP_HITS" >&2
            FAIL=1
        else
            echo "[WARN] Compose/Material artifact(s) present in releaseRuntimeClasspath (report mode)"
        fi
    else
        echo "[PASS] Zero Compose/Material artifacts in releaseRuntimeClasspath"
    fi
elif [ "$MODE" = "strict" ]; then
    echo "[INFO] Strict mode: pass --gradle, --classpath <file>, and/or --apk <path> for full verification"
fi

# Check 4: Merged APK / DEX scan
if [ -n "$APK_FILE" ]; then
    if [ ! -f "$APK_FILE" ]; then
        echo "[FAIL] APK not found: $APK_FILE" >&2
        FAIL=1
    elif ! command -v unzip >/dev/null 2>&1; then
        echo "[FAIL] unzip is required to inspect APK DEX entries" >&2
        FAIL=1
    else
        DEX_LIST=$(unzip -Z1 "$APK_FILE" | grep -E '^classes[0-9]*\.dex$' || true)
        if [ -z "$DEX_LIST" ]; then
            echo "[FAIL] No classes*.dex found inside $APK_FILE" >&2
            FAIL=1
        else
            DEX_FOUND=0
            for dex in $DEX_LIST; do
                if command -v strings >/dev/null 2>&1; then
                    HITS=$(unzip -p "$APK_FILE" "$dex" | strings | grep -E "$FORBIDDEN_DEX_RE" | head -n 5 || true)
                else
                    HITS=$(unzip -p "$APK_FILE" "$dex" | grep -aE "$FORBIDDEN_DEX_RE" | head -n 5 || true)
                fi
                if [ -n "$HITS" ]; then
                    DEX_FOUND=1
                    if [ "$MODE" = "strict" ]; then
                        echo "[FAIL] Forbidden Compose/Material class in $APK_FILE ($dex):" >&2
                        echo "$HITS" >&2
                    else
                        echo "[WARN] Compose/Material class in $APK_FILE ($dex) (report mode)"
                    fi
                fi
            done
            if [ "$DEX_FOUND" -eq 0 ]; then
                echo "[PASS] Zero Compose/Material classes in DEX entries of $APK_FILE"
            elif [ "$MODE" = "strict" ]; then
                FAIL=1
            fi
        fi
    fi
fi

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-no-compose.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-no-compose.sh ($MODE mode) completed"
exit 0
