function Find-DuplicateFiles {
    param(
        [Parameter(Position = 0)][string]$Path = "${PWD}"
    )
    if (-not(Test-Path $Path)) {
        throw "invalid path: ${Path}"
    }
    $fileMap = @{}
    foreach ($dir in (Get-ChildItem $Path -Directory)) {
        $files = (Get-ChildItem $dir -File).Where{ $_.Extension -match '(mp3|m4a|flac|aiff|wav)$' }
        foreach ($file in $files) {
            $entry = $fileMap[$file]
            if ($null -eq $entry) {
                $fileMap[$file] = @()
            }
            $fileMap[$file] += $dir.Name
        }
    }
    Write-Host "$($fileMap.Keys.Count) files"
    $duplicateFiles = $fileMap.Where{ $_.Value.Count -gt 1 }
    Write-Host "$($duplicateFiles.count) duplicates"
    foreach ($duplicateFile in $duplicateFiles.Keys) {
        Write-Host "${duplicateFile}: $($duplicateFiles[$duplicateFile] -join ',')"
    }
    Write-Host 'done.'
}

Export-ModuleMember -Function 'Find-DuplicateFiles'
