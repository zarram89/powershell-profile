## Создание модуля `SshAliases`

Выполните этот скрипт из корня репозитория в PowerShell, чтобы создать новый модуль `SshAliases` (с командами `l`, `loc`, `l2` и `loc2` для подключения к `ssh loc` и `ssh loc2`) и сразу подключить его в `ProfileLoader`:

```powershell
# 1. Создаем модуль SshAliases относительно текущей папки
\$ModuleName  = "SshAliases"
\$ModulesRoot = Join-Path (Get-Location) "Modules"
BasePath = Join-Path ModulesRoot \(ModuleName\)Psm1Path    = Join-Path BasePath "ModuleName.psm1"
\$Psd1Path    = Join-Path BasePath "ModuleName.psd1"

if (-not (Test-Path -Path \$BasePath)) {
    New-Item -ItemType Directory -Path \$BasePath -Force | Out-Null
}

# В PowerShell Set-Alias не принимает аргументы, поэтому используем функции + алиасы
\$SshCode = @'
function loc  { ssh loc @args }
function loc2 { ssh loc2 @args }

Set-Alias -Name l  -Value loc
Set-Alias -Name l2 -Value loc2

Export-ModuleMember -Function * -Alias *
'@

Set-Content -Path Psm1Path -Value SshCode -Encoding UTF8

New-ModuleManifest -Path \$Psd1Path `
    -RootModule "$ModuleName.psm1" `
    -ModuleVersion "1.0.0" `
    -Author $env:USERNAME `
    -Description "Алиасы и функции для быстрых SSH-подключений" `
    -FunctionsToExport @('*') `
    -AliasesToExport @('*')

# 2. Обновляем кроссплатформенный ProfileLoader
LoaderPsm1 = Join-Path ModulesRoot "ProfileLoader\ProfileLoader.psm1"
\$LoaderCode = @'
function Initialize-MyProfile {
    [CmdletBinding()]
    param()

    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    ModulesDir = Split-Path -Parent PSScriptRoot

    Import-Module (Join-Path \$ModulesDir "Terminal") -Global -ErrorAction SilentlyContinue
    Import-Module (Join-Path \$ModulesDir "SshAliases") -Global -ErrorAction SilentlyContinue
}

Initialize-MyProfile
Export-ModuleMember -Function * -Alias *
'@

Set-Content -Path LoaderPsm1 -Value LoaderCode -Encoding UTF8

# 3. Применяем изменения в текущей сессии
Import-Module (Join-Path \$ModulesRoot "ProfileLoader") -Force -Global
```

> **Примечание:** Конструкция `@args` внутри функций позволяет передавать дополнительные флаги при необходимости (например, `l2 -v` выполнит `ssh loc2 -v`).
