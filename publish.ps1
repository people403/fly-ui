param(
    [string]$Message = ""
)

$ErrorActionPreference = "Stop"
Set-Location "C:\Users\mcha_al\AppData\Local\Real\scripts"

$Version = (Get-Content ".\VERSION" -Raw).Trim()
$Tag = "v$Version"
if (-not $Message) { $Message = "chore(release): $Tag" }

$gh = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GitHub.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\gh.exe"
if (-not (Test-Path $gh)) { $gh = "gh" }

& $gh auth status *> $null
if ($LASTEXITCODE -ne 0) { throw "Not logged in. Run: gh auth login --web" }

$login = (& $gh api user --jq .login).Trim()
$email = (& $gh api user --jq .email).Trim()
if (-not $email -or $email -eq "null") { $email = "$login@users.noreply.github.com" }
git config user.name $login
git config user.email $email

$ship = @(
    "Fly_WASD_AllMaps_UI.lua",
    "Fly_WASD_AllMaps_UI.readable.lua",
    "Fly_WASD_AllMaps_UI.tests.lua",
    "main.lua",
    "loader_mirror.lua",
    "loader/Real.lua",
    "README.md",
    "VERSION",
    ".gitignore"
)
git add -- $ship
if (git diff --cached --name-only) {
    git commit -m $Message
}

$existing = git tag --list $Tag
if (-not $existing) {
    git tag -a $Tag -m "FlyUI $Tag"
}

$branch = git rev-parse --abbrev-ref HEAD
git push origin $branch
git push origin $Tag

$raw = "https://raw.githubusercontent.com/people403/fly-ui/$Tag/Fly_WASD_AllMaps_UI.lua"
& curl.exe -s -m 60 -o "$env:TEMP\flyui_verify.lua" -w "VERIFY: http=%{http_code} bytes=%{size_download}`n" $raw

Write-Host ""
Write-Host "Raw build: $raw"
Write-Host ('Load: loadstring(game:HttpGet("https://raw.githubusercontent.com/people403/fly-ui/main/main.lua"))()')
