using module ./OptionsBase.psm1

class Helpers {
    static [string] RenderUrl([string]$url, [OptionsBase]$opts) {
        return $url.Replace('{Name}', $opts.Name).
            Replace('{Description}', $opts.Description).
            Replace('{Username}', $opts.Username).
            Replace('{Password}', (ConvertFrom-SecureString $opts.Password -AsPlainText))
    }

    static [string] EncodePassword([SecureString]$password) {
        return [Convert]::ToBase64String(
            [Text.Encoding]::UTF8.GetBytes(
                $(ConvertFrom-SecureString $password -AsPlainText)
            )
        )
    }
}
