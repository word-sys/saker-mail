#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# audit-sharp-ui.sh — Enforce Saker Mail's Ultra-Sharp 0dp design system:
#   - Zero rounded vector strokes (strokeLineCap/strokeLineJoin="round")
#   - Zero non-zero corner radii
#   - Zero selectableItemBackgroundBorderless circular halos
#   - Zero hardcoded #hex colors in layouts or Kotlin/Java UI code
#   - Exact legacy res/mipmap-* launcher PNG presence & dimensions (Phase 3+)
#
# Usage:
#   ./scripts/audit-sharp-ui.sh [--scaffold]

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

RES_DIR="app-saker/src/main/res"
MAIN_DIR="app-saker/src/main"
FAIL=0

if [ ! -d "$RES_DIR" ]; then
    echo "[FAIL] Resource directory not found: $RES_DIR" >&2
    exit 1
fi

# Check 1: Zero rounded vector strokes
ROUND_STROKE_HITS=$(grep -rnE 'strokeLine(Cap|Join)="round"' "$RES_DIR" 2>/dev/null || true)
if [ -n "$ROUND_STROKE_HITS" ]; then
    echo "[FAIL] Rounded vector stroke(s) found:" >&2
    echo "$ROUND_STROKE_HITS" >&2
    FAIL=1
else
    echo "[PASS] Zero rounded vector strokes in $RES_DIR"
fi

# Check 2: Zero non-zero corner radii
RADIUS_HITS=$(grep -rnE '(android:radius|cornerRadius|topLeftRadius|topRightRadius|bottomLeftRadius|bottomRightRadius)="([1-9][0-9]*(\.[0-9]+)?|0\.[0-9]*[1-9][0-9]*)(dp|dip|px)"' "$RES_DIR" 2>/dev/null || true)
if [ -n "$RADIUS_HITS" ]; then
    echo "[FAIL] Non-zero corner radius found:" >&2
    echo "$RADIUS_HITS" >&2
    FAIL=1
else
    echo "[PASS] Zero non-zero corner radii in $RES_DIR"
fi

# Check 3: Zero borderless circular touch halos
BORDERLESS_HITS=$(grep -rn "selectableItemBackgroundBorderless" "$MAIN_DIR" 2>/dev/null || true)
if [ -n "$BORDERLESS_HITS" ]; then
    echo "[FAIL] selectableItemBackgroundBorderless found:" >&2
    echo "$BORDERLESS_HITS" >&2
    FAIL=1
else
    echo "[PASS] Zero selectableItemBackgroundBorderless in $MAIN_DIR"
fi

# Check 4: Zero hardcoded #hex colors in layouts or Kotlin/Java UI code
HEX_HITS=""
for ldir in "$RES_DIR"/layout*; do
    [ -d "$ldir" ] || continue
    H=$(grep -rnE '#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?' "$ldir" 2>/dev/null || true)
    if [ -n "$H" ]; then
        HEX_HITS="${HEX_HITS}${H}\n"
    fi
done
for sdir in "$MAIN_DIR/java" "$MAIN_DIR/kotlin"; do
    [ -d "$sdir" ] || continue
    H=$(grep -rnE '#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?' "$sdir" 2>/dev/null || true)
    if [ -n "$H" ]; then
        HEX_HITS="${HEX_HITS}${H}\n"
    fi
done
if [ -n "$HEX_HITS" ]; then
    echo "[FAIL] Hardcoded #hex color found in layouts or UI code:" >&2
    printf "%b" "$HEX_HITS" >&2
    FAIL=1
else
    echo "[PASS] Zero hardcoded #hex colors in layouts and UI code"
fi

# Check 5: Legacy res/mipmap-* launcher PNG presence & exact pixel dimensions
check_mipmap() {
    density="$1"
    expected="$2"
    img="$RES_DIR/mipmap-${density}/ic_launcher.png"
    if [ ! -f "$img" ]; then
        if [ "$SCAFFOLD" -eq 1 ]; then
            echo "[INFO] Missing $img (scaffold mode — generated in Phase 3 Step 065)"
            return 0
        else
            echo "[FAIL] Missing legacy launcher mipmap: $img" >&2
            FAIL=1
            return 0
        fi
    fi

    if command -v python3 >/dev/null 2>&1; then
        dims=$(python3 - "$img" <<'PY'
import struct, sys
with open(sys.argv[1], "rb") as f:
    sig = f.read(8)
    if sig != b"\x89PNG\r\n\x1a\n":
        print("NOT_PNG")
        raise SystemExit(0)
    f.read(8)
    w, h = struct.unpack(">II", f.read(8))
    print(f"{w}x{h}")
PY
)
        if [ "$dims" = "${expected}x${expected}" ]; then
            echo "[PASS] $img ($dims)"
        else
            echo "[FAIL] $img has dimensions $dims (expected ${expected}x${expected})" >&2
            FAIL=1
        fi
    else
        echo "[PASS] $img present (python3 unavailable for dimension check)"
    fi
}

check_mipmap "mdpi"    "48"
check_mipmap "hdpi"    "72"
check_mipmap "xhdpi"   "96"
check_mipmap "xxhdpi"  "144"
check_mipmap "xxxhdpi" "192"

if [ "$FAIL" -ne 0 ]; then
    echo "[FAIL] audit-sharp-ui.sh failed" >&2
    exit 1
fi

echo "[PASS] audit-sharp-ui.sh completed"
exit 0
