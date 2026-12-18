$RepoPath    = $PSScriptRoot
$ModulesPath = Join-Path $RepoPath "Modules"
$ProfileDir  = Split-Path -Parent $PROFILE

if (-not (Test-Path -Path $ProfileDir)) {
    New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
}

$InitCode = @"
`$Separator = [System.IO.Path]::PathSeparator
`$ModulesPath = "$ModulesPath"
if (`$env:PSModulePath -notlike "*`$ModulesPath*") {
    `$env:PSModulePath += "`$Separator`$ModulesPath"
}
Import-Module ProfileLoader -Force -Global
"@

Set-Content -Path $PROFILE -Value $InitCode -Encoding UTF8
Write-Host "Профиль настроен! Путь подключен: $ModulesPath" -ForegroundColor Green
. $PROFILE
