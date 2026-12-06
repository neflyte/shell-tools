using module ./ToolBase.psm1
using module ./OptionsBase.psm1
using module ./Helpers.psm1

class NodeJsOptions : OptionsBase {
    [bool]$UseGlobalConfig
    [string]$EmailAddress
}

class NodeJs : ToolBase {
    NodeJs() {
        $this.Name = 'NodeJS'
        $this.Description = 'NodeJS NPM'
    }

    [bool] ApplyAuth([OptionsBase]$authOptions) {
        if ($null -eq $authOptions) {
            throw 'authOptions cannot be null'
        }

        if (-not($authOptions -is [NodeJsOptions])) {
            return $false
        }

        $opts = [NodeJsOptions]$authOptions
        $npmrcFile = $this.NpmrcFileName($opts.UseGlobalConfig)
        if ($null -eq $npmrcFile) {
            return $false
        }

        Write-Verbose "Read ${npmrcFile}"
        $npmrc = Import-Ini -Path $npmrcFile -ErrorAction 'Continue'
        if (-not($?)) {
            return $false
        }

        $registryUrl = ''
        if ($npmrc['registry']) {
            $registryUrl = $npmrc['registry']
        }

        $renderedUrl = [Helpers]::RenderUrl($authOptions.Url, $opts)
        if ($registryUrl -ne $renderedUrl) {
            $npmrc['registry'] = $renderedUrl
        }

        $registryOptPrefix = $renderedUrl -replace '^[a-zA-Z]+:',''
        $npmRegistryUsernameKey = "${registryOptPrefix}:username"
        $npmRegistryPasswordKey = "${registryOptPrefix}:_password"
        $npmRegistryEmailKey = "${registryOptPrefix}:email"
        if ($npmrc[$npmRegistryUsernameKey] -ne $authOptions.Username) {
            $npmrc[$npmRegistryUsernameKey] = $authOptions.Username
        }
        $b64Password = [Helpers]::EncodePassword($authOptions.Password)
        if ($npmrc[$npmRegistryPasswordKey] -ne $b64Password) {
            $npmrc[$npmRegistryPasswordKey] = $b64Password
        }
        $emailAddress = $opts.EmailAddress
        if ([string]::IsNullOrEmpty($emailAddress)) {
            $emailAddress = 'foo@bar.baz'
        }
        if ($npmrc[$npmRegistryEmailKey] -ne $emailAddress) {
            $npmrc[$npmRegistryEmailKey] = $emailAddress
        }

        $optPrefix = $registryOptPrefix -replace 'registry\/',''
        $npmUsernameKey = "${optPrefix}:username"
        $npmPasswordKey = "${optPrefix}:_password"
        $npmEmailKey = "${optPrefix}:email"
        if ($npmrc[$npmUsernameKey] -ne $authOptions.Username) {
            $npmrc[$npmUsernameKey] = $authOptions.Username
        }
        if ($npmrc[$npmPasswordKey] -ne $b64Password) {
            $npmrc[$npmPasswordKey] = $b64Password
        }
        if ($npmrc[$npmEmailKey] -ne $emailAddress) {
            $npmrc[$npmEmailKey] = $emailAddress
        }

        if ($authOptions.Backup) {
            $backupFile = $this.NpmrcFileName($authOptions.UseGlobalConfig)
            $backupFile = "${backupFile}.$(Get-Date -Format FileDateTimeUniversal).bak"
            Write-Verbose "Backup ${npmrcFile} to ${backupFile}"
            Copy-Item -Path $npmrcFile -Destination $backupFile -Force -ErrorAction SilentlyContinue
        }

        Write-Verbose "Write ${npmrcFile}"
        Export-Ini -Path $npmrcFile -InputObject $npmrc -ErrorAction SilentlyContinue
        return $?
    }

    [bool] RemoveAuth([OptionsBase]$authOptions) {
        if ($null -eq $authOptions) {
            throw 'authOptions cannot be null'
        }

        if (-not($authOptions -is [NodeJsOptions])) {
            return $false
        }

        $opts = [NodeJsOptions]$authOptions
        $npmrcFile = $this.NpmrcFileName($opts.UseGlobalConfig)
        if ($null -eq $npmrcFile) {
            return $false
        }

        Write-Verbose "Read ${npmrcFile}"
        $npmrc = Import-Ini -Path $npmrcFile -ErrorAction 'Continue'
        if (-not($?)) {
            return $false
        }

        $registryUrl = ''
        if ($npmrc['registry']) {
            $registryUrl = $npmrc['registry']
        }

        $renderedUrl = [Helpers]::RenderUrl($authOptions.Url, $opts)
        if ($registryUrl -eq $renderedUrl) {
            $npmrc.Remove('registry')
        }

        $registryOptPrefix = $renderedUrl -replace '^[a-zA-Z]+:',''
        $npmRegistryUsernameKey = "${registryOptPrefix}:username"
        $npmRegistryPasswordKey = "${registryOptPrefix}:_password"
        $npmRegistryEmailKey = "${registryOptPrefix}:email"
        if ($npmrc[$npmRegistryUsernameKey]) {
            $npmrc.Remove($npmRegistryUsernameKey)
        }
        if ($npmrc[$npmRegistryPasswordKey]) {
            $npmrc.Remove($npmRegistryPasswordKey)
        }
        if ($npmrc[$npmRegistryEmailKey]) {
            $npmrc.Remove($npmRegistryEmailKey)
        }

        $optPrefix = $registryOptPrefix -replace 'registry\/',''
        $npmUsernameKey = "${optPrefix}:username"
        $npmPasswordKey = "${optPrefix}:_password"
        $npmEmailKey = "${optPrefix}:email"
        if ($npmrc[$npmUsernameKey]) {
            $npmrc.Remove($npmUsernameKey)
        }
        if ($npmrc[$npmPasswordKey]) {
            $npmrc.Remove($npmPasswordKey)
        }
        if ($npmrc[$npmEmailKey]) {
            $npmrc.Remove($npmEmailKey)
        }

        Write-Verbose "Write ${npmrcFile}"
        Export-Ini -Path $npmrcFile -InputObject $npmrc -ErrorAction SilentlyContinue
        return $?
    }

    [string] NpmrcFileName([bool]$useGlobalConfig) {
         $npmArgs = 'config','get'
         if ($useGlobalConfig) {
             $npmArgs += 'globalconfig'
         } else {
             $npmArgs += 'userconfig'
         }
         $npmrcFile = npm @npmArgs 2>&1
         if ($LASTEXITCODE -ne 0) {
             Write-Error "could not get npmrc file location; LASTEXITCODE=${LASTEXITCODE}"
             return $null
         }
         return $npmrcFile.Trim()
    }
}

if ($global:AuthToolsToolRegistry -and -not($global:AuthToolsToolRegistry['NodeJS'])) {
    $global:AuthToolsToolRegistry['NodeJS'] = [NodeJs]::new()
}
