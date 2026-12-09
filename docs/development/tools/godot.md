# Godot Engine

The project uses Godot 4.7 features. The local setup for this guide was checked with Godot 4.7.2. Since Windows Godot downloads often have versioned executable names, set the executable path in PowerShell and invoke it with `&`.

```powershell
$GodotExe = 'C:\full\path\to\Godot_v4.7.2-stable_win64.exe'
if (-not (Test-Path -LiteralPath $GodotExe)) { throw "Godot executable not found: $GodotExe" }

& $GodotExe --version
```

Run the headless editor import check from the folder containing `project.godot`:

```powershell
& $GodotExe --headless --editor --path . --quit
```

Open the project in the Godot editor:

```powershell
& $GodotExe --editor --path .
```

The CI workflow currently pins Godot 4.2.2, while `project.godot` declares Godot 4.7 features. Local and CI results may therefore differ; see the [setup guide](../setup.md#version-note).
