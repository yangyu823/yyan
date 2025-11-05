#!/usr/bin/env python3
"""
Quick trial countdown calculator - no API calls, pure local calculation.
"""

import os
import json
from datetime import datetime, timezone


# ANSI color codes
COLOR_GREEN = '\033[32m'
COLOR_YELLOW = '\033[33m'
COLOR_RED = '\033[31m'
COLOR_RESET = '\033[0m'

# GCP Free Trial end date (hardcoded)
TRIAL_END_DATE = "2025-12-05"


def main():
    trial_end_date = TRIAL_END_DATE

    # Read project ID and SA info from SA key
    sa_key_path = os.path.expanduser("~/.gcp/gcp-terraform-sa.json")
    try:
        with open(sa_key_path, 'r') as f:
            sa_data = json.load(f)
            project_id = sa_data.get('project_id', 'Unknown')
            service_account = sa_data.get('client_email', 'Unknown')
    except Exception:
        project_id = 'Unknown'
        service_account = 'Unknown'

    # Calculate countdown
    trial_end = datetime.strptime(trial_end_date, "%Y-%m-%d").replace(tzinfo=timezone.utc)
    now = datetime.now(timezone.utc)
    delta = trial_end - now
    days_remaining = delta.days

    def get_display_width(text):
        """Calculate display width accounting for emoji (2 chars each)."""
        import unicodedata
        width = 0
        for char in text:
            # Emoji and wide characters take 2 columns
            if unicodedata.east_asian_width(char) in ('F', 'W'):
                width += 2
            # Emoji presentation (usually 2 width)
            elif ord(char) > 0x1F300:  # Emoji range
                width += 2
            else:
                width += 1
        return width

    # Prepare all lines
    lines = [
        f"📋 Project ID: {project_id}",
        f"🔑 Service Account: {service_account}",
        f"📁 SA Json Path: {sa_key_path}",
    ]

    if days_remaining < 0:
        lines.append(f"❌ Trial EXPIRED on {trial_end_date}")
        lines.append(f"   Expired {abs(days_remaining)} days ago")
    else:
        lines.append(f"📅 Trial End Date: {trial_end_date}")
        lines.append(f"⏳ Days Remaining: {days_remaining} days")

        if days_remaining <= 7:
            lines.append(f"⚠️  WARNING: Less than 7 days remaining!")
        elif days_remaining <= 14:
            lines.append(f"⚠️  NOTICE: Less than 2 weeks remaining")

    # Calculate max width needed
    max_width = max(get_display_width(line) for line in lines)
    box_width = max_width + 2  # Width of the === bar

    # Generate box borders
    box_top = "╔" + "═" * box_width + "╗"
    box_bottom = "╚" + "═" * box_width + "╝"

    def format_line(text, color=COLOR_GREEN):
        """Format a line with box borders and correct padding."""
        display_width = get_display_width(text)
        padding = max_width - display_width
        return f"║ {color}{text}{COLOR_RESET}{' ' * padding} ║"

    # Print box
    print(box_top)

    # Print each line with appropriate color
    for i, line in enumerate(lines):
        if days_remaining < 0 and i >= 3:
            color = COLOR_RED
        elif "WARNING" in line or "NOTICE" in line:
            color = COLOR_YELLOW
        else:
            color = COLOR_GREEN
        print(format_line(line, color))

    print(box_bottom)

    return 0


if __name__ == "__main__":
    exit(main())
