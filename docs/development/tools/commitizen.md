# Commitizen

The repository configures Commitizen through `.cz.toml`. It prompts for commit type, scope, Jira issue number, and summary. The accepted format is:

```text
<type>(<scope>): BLS-<number> <description>
```

Example:

```text
ci(workflows): BLS-8 document tool setup
```

## Create and check commit messages

Run the interactive prompt after staging the files to commit:

```powershell
git add .\path\to\file
bls commit
```

Check a message without creating a commit:

```powershell
bls check --message "ci(workflows): BLS-8 document tool setup"
```

Check commit messages on the current branch that are not on `main`:

```powershell
git fetch origin main
bls check --rev-range origin/main..HEAD
```

`bls` forwards its arguments to `cz`. Install Commitizen with [uv](./uv.md) and install the PowerShell helper as described in the [setup guide](../setup.md#4-install-the-bls-powershell-command). Lefthook also validates each new commit message; see [Lefthook](./lefthook.md).
