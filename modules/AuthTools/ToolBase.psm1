using module ./OptionsBase.psm1

class ToolBase {
    static [OptionsBase] NewOptions() {
        return [OptionsBase]::new()
    }

    [string]$Name
    [string]$Description

    [bool] ApplyAuth([OptionsBase]$authOptions) {
        return $false # should be overridden
    }

    [bool] RemoveAuth([OptionsBase]$authOptions) {
        return $false # should be overridden
    }
}
