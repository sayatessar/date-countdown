#!/bin/bash

# ============================================================
#  countdown.sh - Count days from today to a target date
#  Usage: ./countdown.sh <DDMMYYYY>
#  Example: ./countdown.sh 24052026
# ============================================================

usage() {
    echo ""
    echo "  Usage  : $0 <DDMMYYYY>"
    echo "  Example: $0 24052026"
    echo ""
    exit 1
}

# ── Get input (argument or interactive prompt) ───────────────
if [[ $# -eq 1 ]]; then
    INPUT="$1"
elif [[ $# -eq 0 ]]; then
    echo ""
    echo "  ┌─────────────────────────────────────────────┐"
    echo "  │           📅  Day Countdown Calculator        │"
    echo "  └─────────────────────────────────────────────┘"
    echo ""
    echo "  No date provided. Please enter your target date."
    echo "  Format : DDMMYYYY  (e.g. 24052026 for May 24, 2026)"
    echo ""
    while true; do
        read -rp "  👉  Enter target date (DDMMYYYY): " INPUT
        INPUT="${INPUT// /}"   # strip accidental spaces
        if [[ "$INPUT" =~ ^[0-9]{8}$ ]]; then
            break
        else
            echo "  ⚠️   Invalid input — must be exactly 8 digits. Try again."
            echo ""
        fi
    done
else
    echo "❌  Error: too many arguments."
    usage
fi

# Must be exactly 8 digits (only reached when argument was passed directly)
if ! [[ "$INPUT" =~ ^[0-9]{8}$ ]]; then
    echo "❌  Error: date must be exactly 8 digits in DDMMYYYY format."
    usage
fi

# Parse DD MM YYYY
DD="${INPUT:0:2}"
MM="${INPUT:2:2}"
YYYY="${INPUT:4:4}"

# Validate ranges (basic)
if (( 10#$MM < 1 || 10#$MM > 12 )); then
    echo "❌  Error: month '$MM' is invalid (01–12)."
    exit 1
fi

if (( 10#$DD < 1 || 10#$DD > 31 )); then
    echo "❌  Error: day '$DD' is invalid (01–31)."
    exit 1
fi

if (( 10#$YYYY < 1970 )); then
    echo "❌  Error: year must be 1970 or later."
    exit 1
fi

TARGET_DATE="${YYYY}-${MM}-${DD}"

# ── Detect OS and calculate dates ───────────────────────────
OS="$(uname -s)"

if [[ "$OS" == "Darwin" ]]; then
    # macOS uses BSD date
    TODAY=$(date +%Y-%m-%d)
    TODAY_TS=$(date -j -f "%Y-%m-%d" "$TODAY" "+%s" 2>/dev/null)
    TARGET_TS=$(date -j -f "%Y-%m-%d" "$TARGET_DATE" "+%s" 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        echo "❌  Error: '$TARGET_DATE' is not a valid calendar date."
        exit 1
    fi
    TODAY_DISPLAY=$(date -j -f "%Y-%m-%d" "$TODAY" "+%A, %B %d %Y")
    TARGET_DISPLAY=$(date -j -f "%Y-%m-%d" "$TARGET_DATE" "+%A, %B %d %Y")
else
    # Linux uses GNU date
    TODAY=$(date +%Y-%m-%d)
    TODAY_TS=$(date -d "$TODAY" "+%s" 2>/dev/null)
    TARGET_TS=$(date -d "$TARGET_DATE" "+%s" 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        echo "❌  Error: '$TARGET_DATE' is not a valid calendar date."
        exit 1
    fi
    TODAY_DISPLAY=$(date -d "$TODAY" "+%A, %B %d %Y")
    TARGET_DISPLAY=$(date -d "$TARGET_DATE" "+%A, %B %d %Y")
fi

# ── Calculate difference ─────────────────────────────────────
DIFF_SECONDS=$(( TARGET_TS - TODAY_TS ))
DIFF_DAYS=$(( DIFF_SECONDS / 86400 ))

# ── Pretty output ────────────────────────────────────────────
echo ""
echo "  ┌─────────────────────────────────────────────┐"
echo "  │           📅  Day Countdown Calculator        │"
echo "  └─────────────────────────────────────────────┘"
echo ""
echo "  Today       : $TODAY_DISPLAY"
echo "  Target date : $TARGET_DISPLAY"
echo ""

if (( DIFF_DAYS > 0 )); then
    WEEKS=$(( DIFF_DAYS / 7 ))
    REMAINING_DAYS=$(( DIFF_DAYS % 7 ))
    MONTHS=$(( DIFF_DAYS / 30 ))

    echo "  ⏳  $DIFF_DAYS days remaining"
    echo ""
    echo "  That's roughly:"
    echo "    • $WEEKS week(s) and $REMAINING_DAYS day(s)"
    echo "    • ~$MONTHS month(s)"

elif (( DIFF_DAYS == 0 )); then
    echo "  🎉  Today IS the target date! Happy day!"

else
    ABS_DAYS=$(( DIFF_DAYS * -1 ))
    echo "  ⚠️   The target date was $ABS_DAYS day(s) AGO."
fi

echo ""
