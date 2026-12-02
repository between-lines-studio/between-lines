
#!/bin/sh

types='feat|fix|refactor|perf|docs|test|chore|ci|art|audio|level|ui'
allowed_types='feat, fix, refactor, perf, docs, test, chore, ci, art, audio, level, ui'

format='type(scope): BLS-123 summary'
example='feat(player): BLS-132 add double jump mechanic'
max_length=71

reject() {
    printf '\n❌ Commit message rejected\n\n' >&2
    printf '💬 Message: %s\n' "$header" >&2
    printf '⚠️  Reason: %s\n' "$1" >&2
    printf '📌 Format:  %s\n' "$format" >&2
    exit 1
}

# Read commit message file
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

# 1. Validate empty commit message
if ! printf '%s\n' "$header" | grep -q '[^[:space:]]'; then
    reject 'Commit message cannot be empty.'
fi

# 2. Validate commit type
commit_type=$(printf '%s\n' "$header" |
    sed -E 's/[(:!].*$//')

if [ -z "$commit_type" ]; then
    reject 'Missing commit type. Add a type such as feat, fix, or chore.'
fi

if ! printf '%s\n' "$commit_type" | grep -Eq "^($types)$"; then
    reject "Invalid commit type '$commit_type'. Allowed: $allowed_types."
fi

# 3. Validate scope
case "$header" in
    "$commit_type("*) ;;
    *) reject 'Missing scope. Use parentheses after the commit type, e.g., feat(player).' ;;
esac

scope_part=${header#*(}

case "$scope_part" in
    *')'*) ;;
    *) reject 'Unclosed scope. Add a closing parenthesis.' ;;
esac

scope=${scope_part%%)*}

if [ -z "$scope" ]; then
    reject 'Scope cannot be empty. Example: feat(player).'
fi

if printf '%s\n' "$scope" | grep -q '[[:space:]]'; then
    reject "Scope '$scope' contains spaces. Use hyphens instead, e.g., folder-structure."
fi

if printf '%s\n' "$scope" | grep -q '[A-Z]'; then
    reject "Scope '$scope' must be lowercase."
fi

if ! printf '%s\n' "$scope" | grep -Eq '^[a-z0-9][a-z0-9_-]*$'; then
    reject 'Scope must start with a lowercase letter or digit and contain only letters, digits, hyphens, or underscores.'
fi

# 4. Validate separator and breaking-change marker
remainder=${scope_part#*)}

case "$remainder" in
    '!'*) remainder=${remainder#'!'} ;;
esac

case "$remainder" in
    :*) remainder=${remainder#:} ;;
    *) reject "Missing colon after the scope. Example: feat(player):" ;;
esac

case "$remainder" in
    '') reject 'Missing Jira issue key and commit summary.' ;;
    ' '*) subject=${remainder# } ;;
    *) reject 'Add one space after the colon.' ;;
esac

if [ -z "$subject" ]; then
    reject 'Missing Jira issue key and commit summary.'
fi

if printf '%s\n' "$subject" | grep -q '^[[:space:]]'; then
    reject 'Use exactly one space after the colon.'
fi

# 5. Validate Jira issue key
jira_key=${subject%% *}

case "$jira_key" in
    BLS-*)
        if ! printf '%s\n' "$jira_key" | grep -Eq '^BLS-[1-9][0-9]*$'; then
            reject "Invalid Jira key '$jira_key'. Use a positive issue number, e.g., BLS-123."
        fi
        ;;
    *)
        if printf '%s\n' "$jira_key" | grep -Eiq '^[a-z][a-z0-9]*-[0-9]'; then
            reject "Invalid Jira key '$jira_key'. Use the uppercase BLS project key, e.g., BLS-123."
        fi

        reject 'Missing or invalid Jira issue key. Add a key like BLS-123 before the summary.'
        ;;
esac

# 6. Validate summary
case "$subject" in
    *' '*) summary=${subject#* } ;;
    *) reject 'Missing commit summary. Describe what changed.' ;;
esac

if ! printf '%s\n' "$summary" | grep -q '[^[:space:]]'; then
    reject 'Commit summary cannot be empty.'
fi

if printf '%s\n' "$summary" | grep -Eq '^[[:space:]]|[[:space:]]$'; then
    reject 'Remove extra spaces before or after the summary.'
fi

if [ "${#summary}" -gt "$max_length" ]; then
    reject "Summary is too long (${#summary}/${max_length} characters)."
fi

case "$summary" in
    *.) reject 'Summary must not end with a period.' ;;
esac

# 7. Validate optional commit body
if [ -n "$second_line" ]; then
    reject 'Leave a blank line between the commit header and body.'
fi

# Validation passed
printf '✅ Commit message validated successfully!\n'
exit 0
