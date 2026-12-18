$LinuxDir = "linux"
if (-not (Test-Path -Path $LinuxDir)) {
    New-Item -ItemType Directory -Path $LinuxDir -Force | Out-Null
}

$LinuxAliases = @'
# Очистка экрана (совпадает с модулем Terminal в PowerShell)
alias c='clear'
alias с='clear'
alias сс='clear'
alias очистить='clear'

# Удобная навигация и список файлов
alias ll='ls -lah'
alias ..='cd ..'
'@

# Важно: сохраняем с окончаниями строк LF (`n), иначе bash на Linux выдаст ошибку \r
$LinuxAliases = $LinuxAliases -replace "`r`n", "`n"
[System.IO.File]::WriteAllText((Join-Path (Get-Location) "$LinuxDir\aliases.sh"), $LinuxAliases, [System.Text.UTF8Encoding]::new($false))
