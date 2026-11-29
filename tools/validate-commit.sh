#!/bin/sh

types='feat|fix|refactor|perf|docs|test|chore|ci|art|audio|level|ui'
format='type(scope): BLS-123 summary'
example='feat(player): BLS-132 add double jump mechanic'

reject() {
    printf '\n❌ Commit message rejected\n\n' >&2
    printf '💬 Message: %s\n' "$header" >&2
    printf '⚠️  Reason: %s\n' "$1" >&2
    printf '📌 Format:  %s\n' "$format" >&2
    exit 1
}

message_file=${1:-}
if [ ! -f "$message_file" ] || [ ! -r "$message_file" ]; then
    printf '❌ Commit message file is missing or unreadable.\n' >&2
    exit 1
fi

carriage_return=$(printf '\r')
{
    header=''
    second_line=''
    IFS= read -r header
    IFS= read -r second_line
} < "$message_file"
header=${header%"$carriage_return"}
second_line=${second_line%"$carriage_return"}

pattern="^($types)\([a-z0-9][a-z0-9_-]*\)!?: BLS-[1-9][0-9]* [^[:space:]](.*[^[:space:]])?$"
if ! printf '%s\n' "$header" | grep -Eq "$pattern"; then
    reject 'Invalid commit type, scope, Jira key, or summary format.'
fi

summary=${header#*: BLS-* }
if [ "${#summary}" -gt 71 ]; then
    reject "Summary is too long (${#summary}/71 characters)."
fi

case "$summary" in
    *.) reject 'Summary must not end with a period.' ;;
esac

if [ -n "$second_line" ]; then
    reject 'Leave a blank line after the commit header.'
fi

printf '✅ Commit message validated successfully!\n'
