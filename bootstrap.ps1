param([string]$Base)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
function St($m) { Set-Content -Path "$root\status.ini" -Value "[s]`r`nmsg=$(($m -replace '[\r\n]+',' '))" -Encoding ASCII; New-Item -ItemType Directory -Force "$root\logs" | Out-Null; Add-Content "$root\logs\latest.log" ("[{0}] [{1}] {2}" -f (Get-Date -Format HH:mm:ss), $(if ($m -like "Error*") { "E" } else { "I" }), $m) }
trap { St "Error: $($_.Exception.Message)"; exit 1 }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = "SilentlyContinue"
St "Downloading component list..."
$text = (Invoke-WebRequest "${Base}manifest.txt" -UseBasicParsing).Content
$list = $text -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") }
foreach ($f in $list) {
    St "Downloading $f..."
    $d = Join-Path $root $f
    New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null
    Invoke-WebRequest "$Base$f" -OutFile $d -UseBasicParsing
}
Set-Content -Path "$root\mirror.txt" -Value "${Base}mirror/" -Encoding ASCII
St "Downloading Minecraft libraries and Java..."
& "$root\launch.ps1" -Type Java -Mode Prefetch -User Prefetch -Prof "_prefetch"
if ($LASTEXITCODE -ne 0) { exit 1 }
St "Done: all components ready. You can press Play."
