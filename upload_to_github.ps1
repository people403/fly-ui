param(
    [Parameter(Mandatory = $true)][string]$User,
    [Parameter(Mandatory = $true)][string]$Repo,
    [string]$Branch = "main"
)

$ErrorActionPreference = "Stop"
Set-Location "C:\Users\mcha_al\AppData\Local\Real\scripts"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is not installed. Install Git for Windows, then re-run."
}

if (-not (Test-Path ".git")) {
    git init | Out-Null
    git branch -M $Branch
}

git add "Fly_WASD_AllMaps_UI.lua"
git add "Fly_WASD_AllMaps_UI.tests.lua"
git commit -m "FlyUI v1.4.1 (fly, invis, god, esp)" 2>$null

$remotes = git remote
if (-not $remotes) {
    git remote add origin "https://github.com/$User/$Repo.git"
}

git push -u origin $Branch

$raw = "https://raw.githubusercontent.com/$User/$Repo/$Branch/Fly_WASD_AllMaps_UI.lua"
Write-Host ""
Write-Host "Raw URL:" -ForegroundColor Green
Write-Host $raw
Write-Host ""
Write-Host "Executor line:" -ForegroundColor Green
Write-Host ('loadstring(game:HttpGet("' + $raw + '"))()')
