$ErrorActionPreference = "Continue"
$gh = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GitHub.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\bin\gh.exe"
$deadline = (Get-Date).AddMinutes(20)

Write-Output "WAIT: awaiting device authorization"
$status = ""
do {
    Start-Sleep -Seconds 5
    $status = & $gh auth status 2>&1 | Out-String
    if ($status -match "Logged in to github.com") { break }
} while ((Get-Date) -lt $deadline)

if ($status -notmatch "Logged in to github.com") {
    Write-Output "TIMEOUT: not authenticated"
    Get-Content "C:\Users\mcha_al\AppData\Local\Real\scripts\login.err" -Raw -ErrorAction SilentlyContinue
    exit 1
}

Write-Output "AUTH: ok"
Set-Location "C:\Users\mcha_al\AppData\Local\Real\scripts"

$login = (& $gh api user --jq .login).Trim()
$email = (& $gh api user --jq .email).Trim()
if (-not $email -or $email -eq "null") { $email = "$login@users.noreply.github.com" }
Write-Output "USER: $login"

git config user.name $login
git config user.email $email
& $gh auth setup-git

if (-not (Test-Path ".git")) {
    git init | Out-Null
    git branch -M main
}
git add Fly_WASD_AllMaps_UI.lua Fly_WASD_AllMaps_UI.tests.lua 2>&1 | Out-Null
git commit -m "FlyUI v1.4.1 - fly, invis, god, esp" 2>&1 | Out-Null

$name = "fly-ui-4k7d"
& $gh repo create $name --source=. --push --public --description "FlyUI v1.4.1: fly, invis, god, ESP (Luau)" 2>&1
Write-Output "CREATE_EXIT: $LASTEXITCODE"

$raw = "https://raw.githubusercontent.com/$login/$name/main/Fly_WASD_AllMaps_UI.lua"
Write-Output "RAW: $raw"
Write-Output ('LOAD: loadstring(game:HttpGet("' + $raw + '"))()')

Start-Sleep -Seconds 3
& curl.exe -s -m 60 -o "$env:TEMP\gh_verify.lua" -w "VERIFY: http=%{http_code} bytes=%{size_download}`n" $raw
