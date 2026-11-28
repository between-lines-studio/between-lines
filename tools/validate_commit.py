import argparse
from pathlib import Path
import re
import subprocess
import sys


# Configuration
TYPES = (
    "feat", "fix", "refactor", "perf", "docs", "test",
    "chore", "ci", "art", "audio", "level", "ui"
)

MAX_SUMMARY_LENGTH = 71

EXPECTED_FORMAT = "type(scope): BLS-123 summary"

HEADER = re.compile(
    r"([^():!]*)(?:\(([^()]*)\))?!?:(?: (.*))?"
)

SCOPE = re.compile(r"[a-z0-9][a-z0-9_-]*")
ISSUE_KEY = re.compile(r"BLS-[1-9][0-9]*")

ISSUE_KEY_PREFIX = re.compile(
    r"(?:BLS(?:-|$)|[A-Z][A-Z0-9]*-[0-9])",
    re.IGNORECASE,
)

FOOTER = re.compile(
    r"(?:BREAKING[ -]CHANGE|[A-Za-z0-9]+(?:-[A-Za-z0-9]+)+):\s+\S"
    r"|(?:close[sd]?|fix(?:es|ed)?|resolve[sd]?|refs?)\s+#\d+\b",
    re.IGNORECASE,
)


# Validate commit header
def validate_header(header: str) -> str | None:
    if not header.strip():
        return "Commit message cannot be empty."

    match = HEADER.fullmatch(header)

    if match is None:
        return "Missing commit type or invalid format."

    commit_type, scope, subject = match.groups()

    if not commit_type.strip():
        return "Missing commit type (e.g., feat, fix, chore)."

    if commit_type not in TYPES:
        return f"Invalid type '{commit_type}'.\n   Allowed: {', '.join(TYPES)}"

    if not scope or not scope.strip():
        return "Missing scope. Example: feat(player)."

    if SCOPE.fullmatch(scope) is None:
        return "Scope must use lowercase letters, digits, hyphens or underscores."

    if not subject or not subject.strip():
        return "Missing Jira issue key and summary."

    if subject[0].isspace():
        return "Use exactly one space after the colon."

    issue_key, _, summary = subject.partition(" ")

    if not ISSUE_KEY_PREFIX.match(issue_key):
        return "Missing Jira issue key. Example: BLS-42."

    if ISSUE_KEY.fullmatch(issue_key) is None:
        return f"Invalid Jira key '{issue_key}'. Use BLS-123."

    if not summary.strip():
        return "Missing commit summary."

    if summary != summary.strip():
        return "Remove extra spaces before or after the summary."

    # Preserve UTF-16 character counting
    length = len(summary.encode("utf-16-le")) // 2

    if length > MAX_SUMMARY_LENGTH:
        return (
            f"Summary is too long ({length}/{MAX_SUMMARY_LENGTH} characters)."
        )

    if summary.endswith("."):
        return "Remove the period at the end of the summary."

    return None


# Validate complete commit message
def validate_message(message: str) -> str | None:
    lines = message.strip("\n").split("\n")

    error = validate_header(lines[0])

    if error:
        return error

    if len(lines) > 1 and lines[1].strip():
        return "Add a blank line after the commit header."

    footer_start = next(
        (
            index
            for index, line in enumerate(lines[2:], start=2)
            if FOOTER.match(line)
        ),
        None,
    )

    if footer_start is not None and lines[footer_start - 1].strip():
        return "Add a blank line before the footer."

    return None


# Display validation feedback
def print_error(label: str, message: str, error: str) -> None:
    header = message.split("\n", 1)[0] or "(empty)"

    print(
        f"\n"
        f"❌ Commit message rejected ({label})\n"
        f"\n"
        f"💬 Message: {header}\n"
        f"⚠️  Reason: {error}\n"
        f"📌 Format:  {EXPECTED_FORMAT}\n"
        f"\n"
        f"Please fix your commit message and try again.\n",
        file=sys.stderr,
    )


# Entry point
def main() -> int:
    # Support Unicode output in Windows terminals.
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")

    parser = argparse.ArgumentParser(description=__doc__)

    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("message_file", nargs="?", type=Path)
    source.add_argument(
        "--range",
        dest="revision_range",
        metavar="BASE..HEAD",
    )

    args = parser.parse_args()

    try:
        if args.revision_range:
            log = subprocess.check_output(
                [
                    "git",
                    "log",
                    "-z",
                    "--encoding=UTF-8",
                    "--format=%h%x00%B",
                    "--end-of-options",
                    args.revision_range,
                    "--",
                ],
                encoding="utf-8",
            )

            fields = log.split("\0")[:-1]

            messages = list(
                zip(fields[::2], fields[1::2], strict=True)
            )

        else:
            messages = [
                (
                    "local commit",
                    args.message_file.read_text(encoding="utf-8"),
                )
            ]

    except (
        OSError,
        UnicodeError,
        ValueError,
        subprocess.CalledProcessError,
    ) as error:
        print(
            f"\n❌ Unable to read commit messages.\n"
            f"⚠️  Reason: {error}\n",
            file=sys.stderr,
        )
        return 1

    failed = 0

    for label, message in messages:
        message = message.replace("\r\n", "\n")
        error = validate_message(message)

        if error:
            print_error(label, message, error)
            failed += 1

    total = len(messages)

    if args.revision_range:
        passed = total - failed

        print(f"\n📊 Commit Validation Summary")
        print(f"   Total:  {total}")
        print(f"   Passed: {passed}")
        print(f"   Failed: {failed}")

        if failed:
            print("\n❌ Commit validation failed.")
        else:
            print("\n✅ All commit messages are valid!")

    elif not failed:
        print("✅ Commit message validated successfully!")

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
