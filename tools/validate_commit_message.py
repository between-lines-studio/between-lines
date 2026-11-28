"""Validate Between Lines commit messages from a hook or a Git revision range."""

import argparse
from pathlib import Path
import re
import subprocess
import sys


TYPES = (
    "feat", "fix", "refactor", "perf", "docs", "test", "chore", "ci", "art",
    "audio", "level", "ui",
)
HEADER = re.compile(
    r"([a-z]+)\([a-z0-9][a-z0-9_-]*\)!?: BLS-[1-9][0-9]* (\S(?:.*\S)?)"
)
FOOTER = re.compile(
    r"(?:BREAKING[ -]CHANGE|[A-Za-z0-9]+(?:-[A-Za-z0-9]+)+):\s+\S"
    r"|(?:close[sd]?|fix(?:es|ed)?|resolve[sd]?|refs?)\s+#\d+\b",
    re.IGNORECASE,
)


def validate_message(message: str) -> str | None:
    lines = message.strip("\n").split("\n")
    match = HEADER.fullmatch(lines[0])
    if match is None:
        return "Expected format: type(scope): BLS-123 imperative summary"

    commit_type, summary = match.groups()
    if commit_type not in TYPES:
        return f"Allowed types: {', '.join(TYPES)}"
    # Keep the previous JavaScript validator's character counting rule.
    if len(summary.encode("utf-16-le")) // 2 >= 72:
        return "Summary must be under 72 characters."
    if summary.endswith("."):
        return "Summary must not end with a period."
    if len(lines) > 1 and lines[1].strip():
        return "Leave a blank line after the header."
    footer_start = next(
        (index for index, line in enumerate(lines[2:], start=2) if FOOTER.match(line)),
        None,
    )
    if footer_start is not None and lines[footer_start - 1].strip():
        return "Leave a blank line before the footer."
    return None


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("message_file", nargs="?", type=Path)
    source.add_argument("--range", dest="revision_range", metavar="BASE..HEAD")
    args = parser.parse_args()

    try:
        if args.revision_range:
            log = subprocess.check_output(
                [
                    "git", "log", "-z", "--encoding=UTF-8", "--format=%h%x00%B",
                    "--end-of-options", args.revision_range, "--",
                ],
                encoding="utf-8",
            )
            fields = log.split("\0")[:-1]
            messages = zip(fields[::2], fields[1::2], strict=True)
        else:
            messages = [("commit message", args.message_file.read_text(encoding="utf-8"))]
    except (OSError, UnicodeError, subprocess.CalledProcessError) as error:
        print(f"Could not read commit messages: {error}", file=sys.stderr)
        return 1

    failed = False
    for label, message in messages:
        error = validate_message(message.replace("\r\n", "\n"))
        if error:
            print(f"{label}: {error}", file=sys.stderr)
            failed = True
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
