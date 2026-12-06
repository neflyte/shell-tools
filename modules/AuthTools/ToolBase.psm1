using module ./OptionsBase.psm1

class ToolBase {
    [string]$Name
    [string]$Description

    [OptionsBase] NewOptions([hashtable]$opts) {
        if ($null -eq $opts) {
            throw 'NewOptions: opts cannot be null'
        }
        return [OptionsBase]$opts
    }

    [bool] ApplyAuth([OptionsBase]$authOptions) {
        return $false # should be overridden
    }

    [bool] RemoveAuth([OptionsBase]$authOptions) {
        return $false # should be overridden
    }
}
