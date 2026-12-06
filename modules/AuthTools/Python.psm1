using module ./ToolBase.psm1
using module ./OptionsBase.psm1
using module ./PythonOptions.psm1
using module ./Helpers.psm1

class PythonOptions : OptionsBase {
    [bool]$UseExtraUrl
}

class Python : ToolBase {
    Python() {
        $this.Name = 'Python'
        $this.Description = 'Python programming language'
    }

    [OptionsBase] NewOptions([hashtable]$opts) {
        if ($null -eq $opts) {
            throw 'NewOptions: opts cannot be null'
        }
        return [PythonOptions]$opts
    }

    [bool] ApplyAuth([OptionsBase]$authOptions) {
        if ($null -eq $authOptions) {
            throw 'authOptions cannot be null'
        }

        if (-not($authOptions -is [PythonOptions])) {
            return $false
        }

        $opts = [PythonOptions]$authOptions
        $pipConfigFile = $this.findPipConfig()
        if (-not(Test-Path $pipConfigFile)) {
            return $false
        }

        Write-Verbose "Read ${pipConfigFile}"
        $pipConfig = Import-Ini -Path $pipConfigFile -ErrorAction SilentlyContinue
        if (-not($?)) {
            return $false
        }

        $urlToCheck = ''
        if ($pipConfig['global']) {
            $urlToCheck = $pipConfig['global']['index-url']
            if ($opts.UseExtraUrl) {
                $urlToCheck = $pipConfig['global']['extra-index-url']
            }
            if ($null -eq $urlToCheck) {
                $urlToCheck = ''
            }
        } else {
            $pipConfig['global'] = @{}
        }

        $renderedUrl = [Helpers]::RenderUrl($authOptions.Url, $opts)
        if ($renderedUrl -eq $urlToCheck) {
            return $true
        }

        if ($opts.UseExtraUrl) {
            $pipConfig['global']['extra-index-url'] = $renderedUrl
        } else {
            $pipConfig['global']['index-url'] = $renderedUrl
        }

        if ($authOptions.Backup) {
            $backupFile = "${pipConfigFile}.$(Get-Date -Format FileDateTimeUniversal).bak"
            Write-Verbose "Backup ${pipConfigFile} to ${backupFile}"
            Copy-Item -Path $pipConfigFile -Destination $backupFile -Force -ErrorAction SilentlyContinue
        }

        Write-Verbose "Write ${pipConfigFile}"
        Export-Ini -Path $pipConfigFile -InputObject $pipConfig -ErrorAction SilentlyContinue
        return $?
    }

    [bool] RemoveAuth([OptionsBase]$authOptions) {
        if ($null -eq $authOptions) {
            throw 'authOptions cannot be null'
        }

        if (-not($authOptions -is [PythonOptions])) {
            return $false
        }

        $opts = [PythonOptions]$authOptions
        $pipConfigFile = $this.findPipConfig()
        if (-not(Test-Path $pipConfigFile)) {
            return $true
        }

        Write-Verbose "Read ${pipConfigFile}"
        $pipConfig = Import-Ini -Path $pipConfigFile -ErrorAction SilentlyContinue
        if (-not($?)) {
            return $false
        }

        if (-not($pipConfig['global'])) {
            return $true
        }

        if ($opts.UseExtraUrl) {
            $pipConfig['global'].Remove('extra-index-url')
        } else {
            $pipConfig['global'].Remove('index-url')
        }

        Write-Verbose "Write ${pipConfigFile}"
        Export-Ini -Path $pipConfigFile -InputObject $pipConfig -ErrorAction SilentlyContinue
        return $?
    }

    [string] pipConfigFileName() {
        if ($global:IsWindows) {
            return 'pip.ini'
        }
        return 'pip.conf'
    }

    [string] findPipConfig() {
        if ($global:IsWindows) {
            return "$env:USERPROFILE\AppData\Roaming\pip\$($this.pipConfigFileName())"
        }
        return "${env:HOME}/.pip/$($this.pipConfigFileName())"
    }
}

if ($global:AuthToolsToolRegistry -and -not($global:AuthToolsToolRegistry['Python'])) {
    $global:AuthToolsToolRegistry['Python'] = [Python]::new()
}
