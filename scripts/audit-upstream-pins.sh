#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-upstream-pins.sh — Verify API 23 dependency version pins in
# gradle/libs.versions.toml and lockfiles match UPSTREAM_PINS.md.
#
# Usage:
#   ./scripts/audit-upstream-pins.sh [--scaffold]

set -eu

SCAFFOLD=0
while [ "$#" -gt 0 ]; do
    case "$1" in
        --scaffold)
            SCAFFOLD=1
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--scaffold]"
            exit 0
            ;;
        *)
            echo "[FAIL] Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

TOML="gradle/libs.versions.toml"
PINS="UPSTREAM_PINS.md"

if [ ! -s "$TOML" ]; then
    echo "[FAIL] Missing or empty $TOML" >&2
    exit 1
fi
if [ ! -s "$PINS" ]; then
    echo "[FAIL] Missing or empty $PINS" >&2
    exit 1
fi

FAIL=0

report_drift() {
    if [ "$SCAFFOLD" -eq 1 ]; then
        echo "[WARN] $1"
    else
        echo "[FAIL] $1" >&2
        FAIL=1
    fi
}

get_version() {
    key="$1"
    awk -F'=' -v k="$key" '
        /^\[versions\]/ { in_v = 1; next }
        /^\[/ { in_v = 0 }
        in_v {
            lhs = $1
            gsub(/[[:space:]]/, "", lhs)
            if (lhs == k) {
                rhs = $2
                gsub(/["[:space:]]/, "", rhs)
                print rhs
                exit
            }
        }
    ' "$TOML"
}

# Compare stripped numeric X.Y.Z versions: returns 0 if (v <= max) when mode="le", or (v < max) when mode="lt"
ver_ok() {
    v="$1"
    max="$2"
    mode="$3"
    awk -v v="$v" -v m="$max" -v mode="$mode" '
        function num(s,   a) {
            sub(/[-+].*$/, "", s)
            split(s, a, ".")
            return (a[1]+0)*1000000 + (a[2]+0)*1000 + (a[3]+0)
        }
        BEGIN {
            vn = num(v); mn = num(m)
            if (mode == "le") exit (vn <= mn ? 0 : 1)
            exit (vn < mn ? 0 : 1)
        }
    '
}

check_pin() {
    key="$1"
    limit="$2"
    mode="$3"
    optional="$4"
    val=$(get_version "$key" || true)

    if [ -z "$val" ]; then
        if [ "$optional" -eq 1 ]; then
            echo "[PASS] $key removed/absent"
        else
            report_drift "$key missing from $TOML"
        fi
        return
    fi

    if ver_ok "$val" "$limit" "$mode"; then
        echo "[PASS] $key=$val ($mode $limit)"
    else
        report_drift "$key=$val exceeds API 23 ceiling ($mode $limit)"
    fi
}

check_pin "androidxWebkit"            "1.15.0" "le" 0
check_pin "androidxLifecycle"         "2.10.0" "le" 0
check_pin "androidxNavigation"        "2.9.8"  "le" 1
check_pin "androidxWork"              "2.11.2" "le" 0
check_pin "androidxActivity"          "1.13.0" "le" 0
check_pin "androidxDatastore"         "1.2.1"  "le" 1
check_pin "androidxCamera"            "1.6.1"  "le" 1
check_pin "androidxCore"              "1.20.0" "lt" 0
check_pin "androidxCoordinatorLayout" "1.4.0"  "lt" 1
check_pin "okhttp"                    "5.0.0"  "lt" 0

# Lockfile guard (strictly required once app-saker/gradle.lockfile is created in Step 022)
LOCKFILE="app-saker/gradle.lockfile"
if [ -f "$LOCKFILE" ]; then
    DRIFT=$(grep -E 'com\.squareup\.okhttp3:okhttp:5\.|androidx\.webkit:webkit:1\.(1[6-9]|[2-9][0-9])|androidx\.core:core(-ktx)?:1\.[2-9][0-9]|androidx\.lifecycle:[^:]+:2\.(1[1-9]|[2-9][0-9])|androidx\.work:[^:]+:2\.(1[2-9]|[2-9][0-9])|androidx\.camera:|androidx\.navigation:' "$LOCKFILE" 2>/dev/null || true)
    if [ -n "$DRIFT" ]; then
        report_drift "Lockfile drift / forbidden artifact in $LOCKFILE: $DRIFT"
    else
        echo "[PASS] Zero forbidden/over-ceiling entries in $LOCKFILE"
    fi
    for req in 'com.squareup.okhttp3:okhttp:4.12.1' 'androidx.webkit:webkit:1.15.0'; do
        if grep -qF "$req" "$LOCKFILE"; then
            echo "[PASS] Lockfile confirms $req"
        else
            report_drift "Lockfile missing expected pin: $req"
        fi
    done
else
    report_drift "Missing required lockfile: $LOCKFILE"
fi

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-upstream-pins.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-upstream-pins.sh completed"
exit 0
