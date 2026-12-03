# GDScript Toolkit

GDScript Toolkit 4.5.0 provides the `gdlint` linter and `gdformat` formatter used by CI and local development. Install the CLI commands with [uv](./uv.md); Lefthook runs these commands directly for staged GDScript files.

## Check one GDScript file

```powershell
gdlint .\features\example\example.gd
gdformat --check .\features\example\example.gd
```

Apply formatting only after reviewing the file:

```powershell
gdformat .\features\example\example.gd
```

`gdformat --check` reports whether a file would change; it does not modify it. For the project-wide PowerShell checks, use the commands in [setup](../setup.md#lint-and-format-check-gdscript).

To run the same checks as the pre-commit hook on staged files, see [Lefthook](./lefthook.md).
