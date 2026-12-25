# COOLVIM PowerShell profile.
# WezTerm launches pwsh with: -NoProfile -NoExit -Command ". $env:COOLVIM_HOME\conf\pwsh\profile.ps1"
# STARSHIP_CONFIG, STARSHIP_CACHE, XDG_* and PATH are exported by wezterm.lua.

if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
}

Set-PSReadLineOption -Colors @{
    Command   = '#FFD866'
    Parameter = '#FFD866'
    Operator  = '#FFFFFF'
    Number    = '#FFD866'
    String    = '#7FDBCA'
    Comment   = '#7F848E'
    Variable  = '#98C379'
}
