$helperPath = Join-Path $PSScriptRoot "bls.ps1"
$profilePath = $PROFILE.CurrentUserAllHosts
$profileDirectory = Split-Path -Parent $profilePath
$profileMarker = "# Between Lines bls command"
$helperSource = ". '$($helperPath.Replace("'", "''"))'"

if (-not (Test-Path -LiteralPath $profileDirectory)) {
    New-Item -ItemType Directory -Path $profileDirectory -Force | Out-Null
}

$profileContent = if (Test-Path -LiteralPath $profilePath) {
    Get-Content -LiteralPath $profilePath -Raw
} else {
    ""
}

if ($profileContent -notmatch [regex]::Escape($profileMarker)) {
    Add-Content -LiteralPath $profilePath -Value "`n$profileMarker`n$helperSource" -Encoding utf8
}

. $helperPath
Write-Host "Installed bls for future PowerShell sessions."
