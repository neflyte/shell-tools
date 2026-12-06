using module ./ToolBase.psm1
using module ./OptionsBase.psm1
using module ./Helpers.psm1

class NodeJsOptions : OptionsBase {
    [bool]$UseGlobalConfig
}

class NodeJs : ToolBase {
    NodeJs() {
        $this.Name = 'NodeJS'
        $this.Description = 'NodeJs NPM'
    }

    [bool] ApplyAuth([OptionsBase]$authOptions) {
        if ($null -eq $authOptions) {
            throw 'authOptions cannot be null'
        }

    }

    [bool] RemoveAuth([OptionsBase]$authOptions) {
        if ($null -eq $authOptions) {
            throw 'authOptions cannot be null'
        }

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
             throw "could not get npmrc file location; LASTEXITCODE=${LASTEXITCODE}"
         }
         return $npmrcFile.Trim()
    }
}

if ($global:AuthToolsToolRegistry -and -not($global:AuthToolsToolRegistry['NodeJS'])) {
    $global:AuthToolsToolRegistry['NodeJS'] = [NodeJs]::new()
}
