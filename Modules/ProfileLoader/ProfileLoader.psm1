function Initialize-MyProfile {
    [CmdletBinding()]
    param()

    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

    # Определяем папку Modules относительно самого ProfileLoader (работает на любой ОС и диске)
    $ModulesDir = Split-Path -Parent $PSScriptRoot

    Import-Module (Join-Path $ModulesDir "Terminal") -Global -ErrorAction SilentlyContinue
    Import-Module (Join-Path $ModulesDir "SshAliases") -Global -ErrorAction SilentlyContinue
}

Initialize-MyProfile
Export-ModuleMember -Function * -Alias *
