using module ./ToolBase.psm1
using module ./OptionsBase.psm1
using module ./Helpers.psm1

class MavenOptions : OptionsBase {

}

class Maven : ToolBase {

}

if ($global:AuthToolsToolRegistry -and -not($global:AuthToolsToolRegistry['Maven'])) {
    $global:AuthToolsToolRegistry['Maven'] = [Maven]::new()
}
