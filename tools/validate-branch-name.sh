#!/bin/sh
set -eu

short_lived_pattern='^(feature|fix|bugfix|hotfix|refactor|perf|docs|test|chore|ci|art|level|ui|audio)/[A-Z][A-Z0-9]*-[0-9]+(-[A-Z][A-Z0-9]*-[0-9]+)*-[a-z0-9]+(-[a-z0-9]+){2,4}/[a-z0-9]+(-[a-z0-9]+)*$'
release_pattern='^release/[0-9]+\.[0-9]+\.[0-9]+$'

branch_name=${BRANCH_NAME:-$(git branch --show-current)}

if [ -z "$branch_name" ]; then
    printf 'Unable to determine the current branch name. Checkout a branch and retry.\n' >&2
    exit 1
fi

case "$branch_name" in
    main|develop)
        printf 'Branch name is an allowed long-lived branch.\n'
        exit 0
        ;;
esac

if printf '%s\n' "$branch_name" | grep -Eq "$release_pattern"; then
    printf 'Branch name is an allowed release branch.\n'
    exit 0
fi

if printf '%s\n' "$branch_name" | grep -Eq "$short_lived_pattern"; then
    printf 'Branch name follows the naming convention.\n'
    exit 0
fi

printf 'Invalid branch name: %s\n' "$branch_name" >&2
printf 'Expected: <type>/<JIRA-KEY>[-<JIRA-KEY>...]-<3-to-5-word-description>/<author>\n' >&2
printf 'Allowed long-lived branches: main, develop, release/<major>.<minor>.<patch>\n' >&2
exit 1
