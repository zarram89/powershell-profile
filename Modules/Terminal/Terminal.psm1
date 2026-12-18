Set-Alias -Name c -Value Clear-Host
Set-Alias -Name с -Value Clear-Host
Set-Alias -Name сс -Value Clear-Host
Set-Alias -Name очистить -Value Clear-Host

# Список файлов (аналог ll / ls -la в Linux)
function ll { Get-ChildItem -Force @args }

Export-ModuleMember -Function * -Alias *
