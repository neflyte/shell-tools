using module ./OptionsBase.psm1
using module ./ToolBase.psm1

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
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string[]]$Tools,
        [Parameter(Mandatory)][string]$Name,
        [string]$Description,
        [Parameter(Mandatory)][string]$Url,
        [string]$Username,
        [SecureString]$Password,
        [switch]$Backup,
        [hashtable]$ToolOptions = @{}
    )
    $authOptions = [OptionsBase]::new()
    $authOptions.Name = $Name
    $authOptions.Description = $Description
    $authOptions.Url = $Url
    $authOptions.Username = $Username
    $authOptions.Password = $Password
    $authOptions.Backup = $Backup

    foreach ($tool in $Tools) {
        if (-not($global:AuthToolsToolRegistry.ContainsKey($tool))) {
            Write-Error "Tool ${tool} not found"
            continue
        }
        if (-not($global:AuthToolsToolRegistry[$tool] -is [ToolBase])) {
            Write-Error "Tool ${tool} is not a valid tool"
            continue
        }
        Write-Verbose "Set auth for tool ${tool}"
        $toolObj = $global:AuthToolsToolRegistry[$tool]
        $toolOpts = $authOptions.Clone()
        if ($ToolOptions[$tool]) {
            foreach ($toolOpt in $ToolOptions[$tool].Keys) {
                $toolOpts[$toolOps] = $ToolOptions[$tool][$toolOpt]
            }
        }
        $toolOptsObj = $toolObj.NewOptions($toolOpts)
        $success = $toolObj.SetAuth($toolOptsObj)
        if (-not($success)) {
            Write-Error "Failed to set auth for tool ${tool}"
        }
    }
}

Export-ModuleMember -Function Get-ToolAuthTools, Set-ToolAuth
