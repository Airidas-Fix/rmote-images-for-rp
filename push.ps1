$ErrorActionPreference = 'Stop'

$app = Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'GitHubDesktop') -Directory -Filter 'app-*' | Sort-Object Name -Descending | Select-Object -First 1
$git = Join-Path $app.FullName 'resources\app\git\cmd\git.exe'
$repo = $PSScriptRoot
$source = 'C:\Users\Gaming\Desktop\roleplay-server\resources\[standalone]\scully_emotemenu\previews'
$target = Join-Path $repo 'emotes'

New-Item -ItemType Directory -Force -Path $target | Out-Null
$files = Get-ChildItem -LiteralPath $source -File -Filter '*.webp'
$files | Copy-Item -Destination $target -Force
Write-Host "Copied $($files.Count) images"

& $git -C $repo add emotes
& $git -C $repo diff --cached --quiet

if ($LASTEXITCODE -ne 0) {
    & $git -C $repo commit -m "Update emote previews ($($files.Count) images)"
} else {
    Write-Host 'No new or changed images'
}

& $git -C $repo push -u origin main
