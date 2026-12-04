# uv

uv installs command-line development tools in isolated environments outside the repository. In this project it provides `gdlint`, `gdformat`, and `cz`.

## Install the project-pinned tools

```powershell
uv --version
uv tool install "gdtoolkit==4.5.0"
uv tool install "commitizen==4.20.1"
```

List installed tools:

```powershell
uv tool list
```

If PowerShell cannot find a newly installed command, update the shell `PATH` and open a new PowerShell window:

```powershell
uv tool update-shell
```

Lefthook uses the uv-installed `gdlint` and `gdformat` commands directly, so no additional Python package installation is needed for local GDScript checks.
