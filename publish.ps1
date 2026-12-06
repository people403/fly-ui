param(
    [string]$Name = "fly-ui",
    [switch]$Public
)

$ErrorActionPreference = "Stop"
Set-Location "C:\Users\mcha_al\AppData\Local\Real\scripts"

$gh = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GitHub.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\gh.exe"
& $gh auth status *> $null
if ($LASTEXITCODE -ne 0) { throw "Not logged in. Run: & '$gh' auth login --web" }

$login = (& $gh api user --jq .login).Trim()
$email = (& $gh api user --jq .email).Trim()
if (-not $email -or $email -eq "null") { $email = "$login@users.noreply.github.com" }

if (-not (Test-Path .git)) { git init -b main | Out-Null }
git config user.name $login
git config user.email $email
git add Fly_WASD_AllMaps_UI.lua Fly_WASD_AllMaps_UI.tests.lua
git commit -m "FlyUI v1.4.1 - fly, invis, god, esp" 2>$null

$vis = if ($Public) { "--public" } else { "--private" }
& $gh repo create $Name --source=. --push $vis --description "FlyUI: fly, invis, god, ESP (Luau)"

$raw = "https://raw.githubusercontent.com/$login/$Name/main/Fly_WASD_AllMaps_UI.lua"
Write-Host ""
Write-Host "Raw URL:" -ForegroundColor Green
Write-Host $raw
Write-Host ""
Write-Host "Executor:" -ForegroundColor Green
Write-Host ('loadstring(game:HttpGet("' + $raw + '"))()')
