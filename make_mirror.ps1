$mc = Join-Path $env:APPDATA ".minecraft"
$j = Get-Content "$mc\versions\26.3\26.3.json" -Raw | ConvertFrom-Json
$out = "$PSScriptRoot\mirror"
$n = 0
foreach ($l in $j.libraries) {
    $a = $l.downloads.artifact
    if (-not $a) { continue }
    if ($a.path -like "com/mojang/*" -or $a.path -like "net/minecraft/*") { continue }
    $src = "$mc\libraries\$($a.path)"
    if (-not (Test-Path $src)) { continue }
    $dst = "$out\$($a.path)"
    New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
    Copy-Item $src $dst -Force
    $n++
}
Write-Host "Copied $n libraries to $out. Push the mirror folder to your GitHub repo."
pause
