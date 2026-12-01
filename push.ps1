$ErrorActionPreference = 'Stop'

$app = Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'GitHubDesktop') -Directory -Filter 'app-*' | Sort-Object Name -Descending | Select-Object -First 1
$git = Join-Path $app.FullName 'resources\app\git\cmd\git.exe'
$repo = $PSScriptRoot
$resource = 'C:\Users\Gaming\Desktop\roleplay-server\resources\[standalone]\scully_emotemenu'
$source = Join-Path $resource 'previews'
$config = Join-Path $resource 'shared\data\config.lua'
$target = Join-Path $repo 'emotes'
$cdn = 'https://cdn.jsdelivr.net/gh/Airidas-Fix/rmote-images-for-rp'

New-Item -ItemType Directory -Force -Path $target | Out-Null
$files = Get-ChildItem -LiteralPath $source -File -Filter '*.webp'
$files | Copy-Item -Destination $target -Force
Write-Host "Copied $($files.Count) images"

& $git -C $repo add emotes
& $git -C $repo diff --cached --quiet

if ($LASTEXITCODE -eq 0) {
    Write-Host 'No new or changed images, nothing to push'
    exit 0
}

& $git -C $repo commit -m "Update emote previews ($($files.Count) images)"
& $git -C $repo push -u origin main

$tag = 'v' + (Get-Date -Format 'yyyyMMdd-HHmm')
& $git -C $repo tag $tag
& $git -C $repo push origin $tag

$url = "$cdn@$tag/emotes"
$text = [IO.File]::ReadAllText($config)
$text = [regex]::Replace($text, "previewCdn\s*=\s*'[^']*'", "previewCdn = '$url'")
[IO.File]::WriteAllText($config, $text, (New-Object Text.UTF8Encoding $false))

Write-Host "Pushed $tag"
Write-Host "config.lua previewCdn -> $url"
Write-Host 'Restart scully_emotemenu to use the new images'
