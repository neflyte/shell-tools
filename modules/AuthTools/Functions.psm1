function Get-ToolAuthTools {
    [OutputType([string[]])]
    param()
    if (-not($global:AuthToolsToolRegistry)) {
        return @()
    }

    return $global:AuthToolsToolRegistry.Keys
}

function Set-ToolAuth {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string[]]$Tools,
        [Parameter(Mandatory)][string]$Name,
        [string]$Description,
        [Parameter(Mandatory)][string]$Url,
        [string]$Username,
        [SecureString]$Password
    )
}

Export-ModuleMember -Function Get-ToolAuthTools, Set-ToolAuth
