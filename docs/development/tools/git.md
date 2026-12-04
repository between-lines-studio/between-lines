# Git

Git is used to clone the repository, manage branches, and stage changes. Run these commands from the repository root in PowerShell.

## Check repository state

```powershell
git --version
git status --short
git diff
```

## Stage and inspect changes

Stage only the files you intend to include, then review the staged diff:

```powershell
git add .\path\to\file
git diff --cached
git diff --cached --check
```

The local pre-commit hook runs when you commit. Use [`bls commit`](./commitizen.md) to start the project's Commitizen prompt and validate the commit message.

For commit-message checks across the branch, see [Commitizen](./commitizen.md).
