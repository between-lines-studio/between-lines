# Development Setup

Use this guide after cloning the repository. The commands below use PowerShell on Windows and start from the repository root, the folder containing `project.godot`.

## Required tools

| Tool | Version | Purpose |
| --- | --- | --- |
| Git | Current version | Clone the project and manage branches and commits. |
| Godot Engine | 4.7.x | Open and validate the game project. This checkout was last checked with Godot 4.7.2. |
| uv | Current version | Install and manage isolated development tools. |
| GDScript Toolkit | 4.5.0, installed with uv | Run `gdlint` and `gdformat`, matching CI. |
| Commitizen | 4.20.1, installed with uv | Create and check commit messages using `.cz.toml`. |
| Lefthook | Current version | Install Git hooks that validate commit messages. |

### Global installs and `PATH`

Install Git, Godot, uv, and Lefthook outside the repository so they are available to your user. PowerShell must be able to find `git`, `godot`, `uv`, and `lefthook` through `PATH`. The `uv tool install` commands install Commitizen and GDScript Toolkit into isolated, user-level tool environments; uv exposes `cz`, `gdlint`, and `gdformat` on `PATH`. If those commands are not found after installation, run `uv tool update-shell` and open a new PowerShell window. The `bls` command is loaded from your PowerShell profile by the project installer, so you do not add the repository or its `tools` folder to `PATH`.

JavaScript and TypeScript files under `features/puzzles/content/` are puzzle examples. They do not require Node.js or `package.json` for the current project.

## First-time setup

### 1. Install the system tools

Install Git and Godot Engine 4.7.x, and make sure PowerShell can find them through `PATH`. Install uv with WinGet:

```powershell
winget install --id astral-sh.uv -e
```

Open a new PowerShell window after installation, then check `git --version`, `godot --version`, and `uv --version`. You do not need Node.js for the puzzle examples.

### 2. Clone the repository

Clone the repository using its Git URL, then change into the cloned folder:

```powershell
git clone <repository-url>
Set-Location <repository-folder>
```

Replace both placeholders with the project's clone URL and the folder Git creates. Run the remaining setup commands from that folder.

### 3. Install the development tools with uv

Install the project-pinned versions globally and not in the between lines PATH `C:\Users\\..`:

```powershell
uv tool install "gdtoolkit==4.5.0"
uv tool install "commitizen==4.20.1"
```

uv installs `gdlint`, `gdformat`, and `cz` as commands available on `PATH`. If uv reports that its tool directory is not on `PATH`, run `uv tool update-shell`, then open a new PowerShell window. These tools are managed outside the repository, so there is no project environment to activate.

### 4. Install the `bls` PowerShell command

Run the project installer once in the PATH `..\between-lines>`:

```powershell
& .\tools\install-bls.ps1
```

This adds a line to your PowerShell profile that loads the project helper. It is available in the current session and future PowerShell sessions. If you move the repository, run the installer again to update the helper path.

### 5. Install Lefthook and enable the commit hook

Install Lefthook with WinGet.

```powershell
winget install --id evilmartians.lefthook -e
```

Open a new PowerShell window and return to the repository root. Verify that PowerShell can find Lefthook, then install the repository's Git hooks.

```powershell
lefthook --version
lefthook install
```

When you create a commit, the `commit-msg` hook runs `tools/validate-commit.sh` using the shell included with Git for Windows.

### 6. Verify the tools

Check that PowerShell can find the required programs:

```powershell
git --version
godot --version
uv --version
uv tool list
gdlint --version
gdformat --version
cz --version
lefthook --version
Get-Command bls
```

Godot should report 4.7.x. `uv tool list` should show `gdtoolkit` 4.5.0 and `commitizen` 4.20.1. `Get-Command bls` should identify `bls` as a function.

## Validate the Godot project

This runs the same headless editor import check used by CI:

```powershell
godot --headless --editor --path . --quit
```

## Lint and format-check GDScript

The CI check uses `gdlint` for lint rules and `gdformat --check` to verify formatting. Run the equivalent commands in PowerShell:

```powershell
$gdFiles = Get-ChildItem -Recurse -File -Filter *.gd |
  Where-Object { $_.FullName -notmatch '[\\/](\.git|\.godot|addons|build|exports)[\\/]' } |
  ForEach-Object FullName

if ($gdFiles) {
  gdlint @gdFiles
  if ($LASTEXITCODE -ne 0) { throw "gdlint failed." }

  gdformat --check @gdFiles
  if ($LASTEXITCODE -ne 0) { throw "gdformat check failed." }
} else {
  Write-Host "No GDScript files found; skipping lint and format checks."
}
```

To apply formatting after reviewing lint results, run `gdformat` on the files you want to format. CI only checks formatting; it does not change files.

This checkout currently has no `.gd` files, so the lint and format checks will skip until GDScript files are added.

## Run GUT tests

CI runs GUT only when both the add-on and GDScript test files exist. The add-on is expected at `addons/gut/gut_cmdln.gd`, and puzzle tests belong under `features/puzzles/tests/gd/`.

When GUT and tests are installed, run:

```powershell
godot --headless --path . `
  -s addons/gut/gut_cmdln.gd `
  -gdir=res://features/puzzles/tests/gd `
  -ginclude_subdirs `
  -gexit
```

GUT is not currently present under `addons/`, so this project has no GUT tests to run yet.

## Create and validate commit messages

After you enable Lefthook in Step 5, the `commit-msg` hook validates new commit messages automatically. Use `bls check` to validate a message manually before committing.

`.cz.toml` defines this format:

```text
<type>(<scope>): <JIRA-KEY> <description>
```

For example:

```text
feat(puzzles): BLS-12 add variable tracing puzzle
```

Stage the files you want to commit, then use the interactive Commitizen prompt. Replace `path/to/your/file` with an actual file path:

```powershell
git add path/to/your/file
bls commit
```

The helper forwards all arguments to Commitizen, so commands such as `bls check --message "feat(puzzles): BLS-12 add variable tracing puzzle"` work as well.

To check a message without creating a commit:

```powershell
bls check --message "feat(puzzles): BLS-12 add variable tracing puzzle"
```

To check commits on the current branch that are not on `main`:

```powershell
git fetch origin main
bls check --rev-range origin/main..HEAD
```

## Version note

`project.godot` declares Godot 4.7 features, and the local installation checked for this guide is Godot 4.7.2. The current `.github/workflows/ci.yml` still pins Godot 4.2.2. Keep this difference in mind when comparing local and CI results; the CI version should be aligned with the project version by the maintainers.
