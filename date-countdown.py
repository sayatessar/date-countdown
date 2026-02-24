#!/usr/bin/env python3

# ============================================================
#  countdown.py - Count days from today to a target date
#  Usage: python countdown.py <DDMMYYYY>
#  Example: python countdown.py 24052026
# ============================================================

import sys
from datetime import date, datetime


def parse_date(input_str: str) -> date | None:
    """Parse a DDMMYYYY string into a date object, or return None if invalid."""
    if len(input_str) != 8 or not input_str.isdigit():
        return None
    try:
        return datetime.strptime(input_str, "%d%m%Y").date()
    except ValueError:
        return None


def prompt_date() -> date:
    """Interactively prompt the user until a valid date is entered."""
    print()
    print("  ┌─────────────────────────────────────────────┐")
    print("  │           📅  Day Countdown Calculator        │")
    print("  └─────────────────────────────────────────────┘")
    print()
    print("  No date provided. Please enter your target date.")
    print("  Format : DDMMYYYY  (e.g. 24052026 for May 24, 2026)")
    print()

    while True:
        raw = input("  👉  Enter target date (DDMMYYYY): ").strip()
        result = parse_date(raw)
        if result:
            return result
        print("  ⚠️   Invalid input — must be a valid date in DDMMYYYY format. Try again.")
        print()


def display_result(today: date, target: date) -> None:
    """Print the countdown result."""
    today_display   = today.strftime("%A, %B %d %Y")
    target_display  = target.strftime("%A, %B %d %Y")
    delta           = (target - today).days

    print()
    print("  ┌─────────────────────────────────────────────┐")
    print("  │           📅  Day Countdown Calculator        │")
    print("  └─────────────────────────────────────────────┘")
    print()
    print(f"  Today       : {today_display}")
    print(f"  Target date : {target_display}")
    print()

    if delta > 0:
        weeks, remaining = divmod(delta, 7)
        months = delta // 30
        print(f"  ⏳  {delta} days remaining")
        print()
        print("  That's roughly:")
        print(f"    • {weeks} week(s) and {remaining} day(s)")
        print(f"    • ~{months} month(s)")

    elif delta == 0:
        print("  🎉  Today IS the target date! Happy day!")

    else:
        print(f"  ⚠️   The target date was {abs(delta)} day(s) AGO.")

    print()


def main():
    args = sys.argv[1:]

    if len(args) > 1:
        print("❌  Error: too many arguments.")
        print(f"  Usage  : python {sys.argv[0]} <DDMMYYYY>")
        print(f"  Example: python {sys.argv[0]} 24052026")
        sys.exit(1)

    elif len(args) == 1:
        target = parse_date(args[0])
        if not target:
            print("❌  Error: date must be a valid date in DDMMYYYY format.")
            print(f"  Usage  : python {sys.argv[0]} <DDMMYYYY>")
            print(f"  Example: python {sys.argv[0]} 24052026")
            sys.exit(1)

    else:
        # No argument — go interactive
        target = prompt_date()

    display_result(date.today(), target)


if __name__ == "__main__":
    main()
