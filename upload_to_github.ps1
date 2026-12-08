param(
    [string]$Branch = "main"
)

$ErrorActionPreference = "Stop"
Set-Location "C:\Users\mcha_al\AppData\Local\Real\scripts"

$ErrorActionPreference = "Continue"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is not installed. Install Git for Windows, then re-run."
}

$Version = (Get-Content ".\VERSION" -Raw).Trim()
$Tag = "v$Version"

if (-not (Test-Path ".git")) {
    git init | Out-Null
    git branch -M $Branch
}

git add -- Fly_WASD_AllMaps_UI.lua Fly_WASD_AllMaps_UI.readable.lua Fly_WASD_AllMaps_UI.tests.lua main.lua loader_mirror.lua loader/Real.lua README.md VERSION .gitignore
git commit -m "chore(release): $Tag" 2>$null

$remotes = git remote
if (-not $remotes) {
    git remote add origin "https://github.com/people403/fly-ui.git"
}

git push -u origin $Branch
git push origin $Tag 2>$null

$raw = "https://raw.githubusercontent.com/people403/fly-ui/$Branch/Fly_WASD_AllMaps_UI.lua"
Write-Host ""
Write-Host "Raw URL:" -ForegroundColor Green
Write-Host $raw
Write-Host ""
Write-Host "Executor line:" -ForegroundColor Green
Write-Host ('loadstring(game:HttpGet("https://raw.githubusercontent.com/people403/fly-ui/main/main.lua"))()')
