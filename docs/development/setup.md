# Development Setup

Use this guide after cloning the repository. The commands below use PowerShell on Windows and start from the repository root, the folder containing `project.godot`.

## Development tools

| Tool | Version | Purpose |
| --- | --- | --- |
| [Git](./tools/git.md) | Current version | Clone the project and manage branches and commits. |
| [Godot Engine](./tools/godot.md) | 4.7.x | Open and validate the game project. This checkout was last checked with Godot 4.7.2. |
| [uv](./tools/uv.md) | Current version | Install and manage isolated development tools. |
| [GDScript Toolkit](./tools/gdtoolkit.md) | 4.5.0 | Run `gdlint` and `gdformat`, matching CI and Lefthook. |
| [Commitizen](./tools/commitizen.md) | 4.20.1, installed with uv | Create and check commit messages using `.cz.toml`. |
| [Lefthook](./tools/lefthook.md) | Current version | Install Git hooks that validate commit messages. |

See the [GitHub Actions workflow guide](../workflows/) for CI triggers, build artifacts, and publishing steps.

### Global installs and `PATH`

Install Git, Godot, uv, and Lefthook outside the repository. PowerShell must be able to find `git`, `uv`, and `lefthook` through `PATH`. On Windows, the Godot executable often has a versioned filename such as `Godot_v4.7.2-stable_win64.exe`, so `godot` may not be recognized even if its folder is on `PATH`. Set the `$GodotExe` variable to the executable's full path as shown in Step 1, then invoke it with `& $GodotExe`. The `uv tool install` commands install Commitizen and GDScript Toolkit into isolated, user-level tool environments; uv exposes `cz`, `gdlint`, and `gdformat` on `PATH`. Lefthook calls the uv-installed GDScript Toolkit commands directly. If commands installed with uv are not found, run `uv tool update-shell` and open a new PowerShell window. The `bls` command is loaded from your PowerShell profile by the project installer, so you do not add the repository or its `tools` folder to `PATH`.

JavaScript and TypeScript files under `features/puzzles/content/` are puzzle examples. They do not require Node.js or `package.json` for the current project.

## First-time setup

### 1. Install the system tools

Install Git and Godot Engine 4.7.x. Install uv with WinGet:

```powershell
winget install --id astral-sh.uv -e
```

Open a new PowerShell window after installation. In File Explorer, find the Godot application file whose name ends in `.exe` (do not select its containing folder). Right-click the file and choose **Copy as path**.

In PowerShell, assign that path to `$GodotExe`. Replace the example path below with the path you copied; keep the quote marks around it. Do not paste the whole code block into the clipboard:

```powershell
$GodotExe = 'C:\full\path\to\Godot_v4.7.2-stable_win64.exe'
if (-not (Test-Path -LiteralPath $GodotExe)) { throw "Godot executable not found: $GodotExe" }

git --version
& $GodotExe --version
uv --version
```

If the block reports that the Godot executable was not found, check that `$GodotExe` contains the full path to the `.exe` file, not its containing folder. Keep using the same PowerShell window for Godot commands. If you open a new window, assign `$GodotExe` again. You do not need Node.js for the puzzle examples.

### 2. Clone the repository

Clone the repository using its Git URL, then change into the cloned folder:

```powershell
git clone <repository-url>
Set-Location <repository-folder>
```

Replace both placeholders with the project's clone URL and the folder Git creates. Run the remaining setup commands from that folder.

### 3. Install the development tools

Install the project-pinned CLI tools with uv:

```powershell
uv tool install "gdtoolkit==4.5.0"
uv tool install "commitizen==4.20.1"
```

uv installs `gdlint`, `gdformat`, and `cz` as commands available on `PATH`. Lefthook uses the uv-installed GDScript Toolkit commands, so no separate Python package installation is needed for local GDScript checks. If uv reports that its tool directory is not on `PATH`, run `uv tool update-shell`, then open a new PowerShell window. No project environment needs to be activated.

### 4. Install the `bls` PowerShell command

From the repository root, run the project installer once:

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

Check that PowerShell can find the required programs. Run this in the same window where you set `$GodotExe`; if you opened a new window, assign `$GodotExe` again using Step 1.

```powershell
git --version
& $GodotExe --version
uv --version
uv tool list
gdlint --version
gdformat --version
cz version
lefthook --version
Get-Command bls
```

Godot should report 4.7.x. `uv tool list` should show `gdtoolkit` 4.5.0 and `commitizen` 4.20.1. `Get-Command bls` should identify `bls` as a function.

## Validate the Godot project

From the repository root, run the same headless editor import check used by CI. This uses `$GodotExe` set in Step 1; if you opened a new PowerShell window, assign `$GodotExe` again using Step 1.

```powershell
& $GodotExe --headless --editor --path . --quit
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
& $GodotExe --headless --path . `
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
