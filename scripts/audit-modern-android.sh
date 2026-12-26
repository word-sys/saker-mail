#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-modern-android.sh — Verify dual-era modern Android compatibility gates
# (API 26–36+):
#   1. API 31+ explicit android:exported on intent-filter components
#   2. API 31+ PendingIntent FLAG_IMMUTABLE / FLAG_MUTABLE
#   3. API 33+ POST_NOTIFICATIONS manifest declaration
#   4. API 34+ foregroundServiceType (+ API 35+ dataSync timeout flag)
#   5. API 34+ RECEIVER_NOT_EXPORTED on dynamic broadcast receivers
#   6. API 35+ WindowInsetsCompat & layoutInDisplayCutoutMode (values-v28+)
#   7. API 35+ 16 KB ELF page-size alignment (LOAD >= 0x4000) on arm64-v8a .so
#
# Usage:
#   ./scripts/audit-modern-android.sh [--scaffold] [--phase=<n>] [--manifest <path>] [--apk <path>|--check-16kb <path>]

set -eu

SCAFFOLD=0
PHASE=99
MANIFEST_ARG=""
APK_ARG=""

while [ "$#" -gt 0 ]; do
    case "$1" in
        --scaffold)
            SCAFFOLD=1
            shift
            ;;
        --phase=*)
            PHASE="${1#--phase=}"
            shift
            ;;
        --phase)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] --phase requires a number" >&2
                exit 1
            fi
            PHASE="$2"
            shift 2
            ;;
        --manifest)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] --manifest requires a file path" >&2
                exit 1
            fi
            MANIFEST_ARG="$2"
            shift 2
            ;;
        --apk|--check-16kb)
            if [ "$#" -lt 2 ]; then
                echo "[FAIL] $1 requires an APK path" >&2
                exit 1
            fi
            APK_ARG="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--scaffold] [--phase=<n>] [--manifest <path>] [--apk <path>|--check-16kb <path>]"
            exit 0
            ;;
        *)
            echo "[FAIL] Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

FAIL=0

MANIFEST=""
if [ -n "$MANIFEST_ARG" ]; then
    MANIFEST="$MANIFEST_ARG"
elif [ -d "app-saker/build/intermediates/merged_manifest" ]; then
    MANIFEST=$(find app-saker/build/intermediates/merged_manifest -name "AndroidManifest.xml" -type f 2>/dev/null | head -n 1 || true)
fi
if [ -z "$MANIFEST" ] && [ -f "app-saker/src/main/AndroidManifest.xml" ]; then
    MANIFEST="app-saker/src/main/AndroidManifest.xml"
fi

# Check 1, 3, 4: Manifest XML checks (exported, POST_NOTIFICATIONS, foregroundServiceType)
if [ -n "$MANIFEST" ] && [ -f "$MANIFEST" ]; then
    if command -v python3 >/dev/null 2>&1; then
        MANIFEST_OUT=$(python3 - "$MANIFEST" "$SCAFFOLD" <<'PY'
import sys, xml.etree.ElementTree as ET

path, scaffold = sys.argv[1], sys.argv[2] == "1"
ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
tree = ET.parse(path)
root = tree.getroot()
fail = 0

# Check 1: android:exported
missing_exported = []
for tag in ("activity", "activity-alias", "service", "receiver"):
    for el in root.iter(tag):
        if el.find("intent-filter") is not None:
            exp = el.get(ANDROID_NS + "exported")
            if exp not in ("true", "false"):
                missing_exported.append(f"{tag}:{el.get(ANDROID_NS + 'name', '?')}")
if missing_exported:
    print(f"[FAIL] Components with intent-filter missing explicit android:exported: {', '.join(missing_exported)}")
    fail = 1
else:
    print(f"[PASS] Explicit android:exported verified in {path}")

# Check 3: POST_NOTIFICATIONS
has_post_notif = any(
    el.get(ANDROID_NS + "name") == "android.permission.POST_NOTIFICATIONS"
    for el in root.findall("uses-permission")
)
if has_post_notif:
    print("[PASS] POST_NOTIFICATIONS permission declared")
elif scaffold:
    print("[INFO] POST_NOTIFICATIONS not declared yet (scaffold mode — added in Phase 1 Step 031)")
else:
    print("[FAIL] POST_NOTIFICATIONS permission missing from manifest")
    fail = 1

# Check 4: foregroundServiceType + API 35+ dataSync flag
for svc in root.iter("service"):
    name = svc.get(ANDROID_NS + "name", "?")
    fst = svc.get(ANDROID_NS + "foregroundServiceType")
    if fst and "dataSync" in fst:
        print(f"[INFO] Service {name} uses foregroundServiceType={fst} — ensure API 35+ onTimeout() recovery")
print("[PASS] foregroundServiceType scan complete")

sys.exit(fail)
PY
) || FAIL=1
        echo "$MANIFEST_OUT"
    else
        echo "[INFO] python3 unavailable — skipping XML manifest AST checks"
    fi
else
    echo "[FAIL] No manifest found to audit" >&2
    FAIL=1
fi

# Check 2: PendingIntent mutability flags in app-saker code
PI_BAD=""
for sdir in app-saker/src/main/java app-saker/src/main/kotlin; do
    [ -d "$sdir" ] || continue
    H=$(grep -rnE 'PendingIntent\.get(Activity|Service|Broadcast|ForegroundService)\(' "$sdir" 2>/dev/null | grep -vE 'FLAG_IMMUTABLE|FLAG_MUTABLE' || true)
    if [ -n "$H" ]; then
        PI_BAD="${PI_BAD}${H}\n"
    fi
done
if [ -n "$PI_BAD" ]; then
    echo "[FAIL] PendingIntent call(s) missing explicit FLAG_IMMUTABLE/FLAG_MUTABLE on same line:" >&2
    printf "%b" "$PI_BAD" >&2
    FAIL=1
else
    echo "[PASS] PendingIntent mutability check clean in app-saker/"
fi

# Check 5: Dynamic registerReceiver -> ContextCompat.registerReceiver / RECEIVER_NOT_EXPORTED
REG_BAD=""
for sdir in app-saker/src/main/java app-saker/src/main/kotlin; do
    [ -d "$sdir" ] || continue
    H=$(grep -rnE '(^|[^a-zA-Z0-9_.])registerReceiver\(' "$sdir" 2>/dev/null | grep -vE 'ContextCompat\.registerReceiver|RECEIVER_NOT_EXPORTED|RECEIVER_EXPORTED' || true)
    if [ -n "$H" ]; then
        REG_BAD="${REG_BAD}${H}\n"
    fi
done
if [ -n "$REG_BAD" ]; then
    echo "[FAIL] Bare registerReceiver() call(s) missing RECEIVER_NOT_EXPORTED/RECEIVER_EXPORTED:" >&2
    printf "%b" "$REG_BAD" >&2
    FAIL=1
else
    echo "[PASS] Dynamic broadcast receiver registration check clean in app-saker/"
fi

# Check 6: WindowInsetsCompat & layoutInDisplayCutoutMode (enforced Phase 3+)
if [ "$SCAFFOLD" -eq 1 ] || [ "$PHASE" -lt 3 ]; then
    echo "[INFO] WindowInsetsCompat & cutout check deferred until Phase 3 (Steps 059–060)"
else
    INSETS_OK=0
    if grep -rq "WindowInsetsCompat" app-saker/src/main/ 2>/dev/null; then
        echo "[PASS] WindowInsetsCompat wiring present in app-saker/"
        INSETS_OK=1
    else
        echo "[FAIL] Missing WindowInsetsCompat edge-to-edge wiring in app-saker/" >&2
        FAIL=1
    fi

    CUTOUT_OK=0
    for vdir in app-saker/src/main/res/values-v28*; do
        [ -d "$vdir" ] || continue
        if grep -rq "layoutInDisplayCutoutMode" "$vdir" 2>/dev/null; then
            CUTOUT_OK=1
        fi
    done
    if [ "$CUTOUT_OK" -eq 1 ]; then
        echo "[PASS] layoutInDisplayCutoutMode configured under values-v28+"
    else
        echo "[FAIL] Missing layoutInDisplayCutoutMode under app-saker/src/main/res/values-v28*/" >&2
        FAIL=1
    fi
fi

# Check 7: 16 KB ELF page-size alignment on arm64-v8a .so files (when --apk / --check-16kb given)
if [ -n "$APK_ARG" ]; then
    if [ ! -f "$APK_ARG" ]; then
        echo "[FAIL] APK not found: $APK_ARG" >&2
        FAIL=1
    elif ! command -v unzip >/dev/null 2>&1; then
        echo "[FAIL] unzip is required for 16 KB ELF alignment check" >&2
        FAIL=1
    else
        SO_LIST=$(unzip -Z1 "$APK_ARG" | grep -E '^lib/arm64-v8a/.*\.so$' || true)
        if [ -z "$SO_LIST" ]; then
            echo "[PASS] Zero arm64-v8a native .so files in $APK_ARG (pure JVM — 16 KB compliant)"
        else
            READELF=""
            if command -v llvm-readelf >/dev/null 2>&1; then
                READELF="llvm-readelf"
            elif command -v readelf >/dev/null 2>&1; then
                READELF="readelf"
            fi
            if [ -z "$READELF" ]; then
                echo "[FAIL] llvm-readelf (or readelf) required to check 16 KB alignment on: $SO_LIST" >&2
                FAIL=1
            else
                TMP_DIR=$(mktemp -d)
                trap 'rm -rf "$TMP_DIR"' EXIT
                for so in $SO_LIST; do
                    unzip -q -o "$APK_ARG" "$so" -d "$TMP_DIR"
                    BAD_ALIGN=$($READELF -l "$TMP_DIR/$so" | awk '
                        $1 == "LOAD" {
                            # Parse last token (align hex, e.g. 0x1000 or 0x4000)
                            a = $NF
                            if (substr(a, 1, 2) == "0x") {
                                cmd = "printf \"%d\" " a
                                cmd | getline dec
                                close(cmd)
                                if (dec < 16384) print a
                            }
                        }
                    ' || true)
                    if [ -n "$BAD_ALIGN" ]; then
                        echo "[FAIL] $so has LOAD segment alignment < 0x4000 (16 KB): $BAD_ALIGN" >&2
                        FAIL=1
                    else
                        echo "[PASS] $so LOAD alignment >= 0x4000 (16 KB compliant)"
                    fi
                done
            fi
        fi
    fi
elif [ "$SCAFFOLD" -eq 1 ]; then
    echo "[INFO] 16 KB ELF alignment check skipped (pass --check-16kb <apk> once APK is built)"
fi

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-modern-android.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-modern-android.sh completed"
exit 0
