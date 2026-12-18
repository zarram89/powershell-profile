function loc  { ssh loc @args }
function loc2 { ssh loc2 @args }

Set-Alias -Name l  -Value loc
Set-Alias -Name l2 -Value loc2

Export-ModuleMember -Function * -Alias *
