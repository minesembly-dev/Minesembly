$mc = Join-Path $env:APPDATA ".minecraft"
$jar = "$mc\versions\26.3\26.3.jar"
if (-not (Test-Path $jar)) { Write-Host "26.3.jar not found. Launch the game Online once first."; pause; exit 1 }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z = [IO.Compression.ZipFile]::OpenRead($jar)
$pat = "Noise|Perlin|Simplex|DensityFunction|ChunkGenerator|ChunkStatus|RegionFile|LightEngine|BitStorage|Palette"
$rows = $z.Entries | Where-Object { $_.FullName -like "*.class" -and $_.FullName -match $pat } | Sort-Object FullName | ForEach-Object { "{0}`t{1}" -f $_.FullName, $_.Length }
$vj = $z.GetEntry("version.json")
$head = ""
if ($vj) { $r = New-Object IO.StreamReader($vj.Open()); $head = $r.ReadToEnd(); $r.Close() }
$z.Dispose()
$out = "$PSScriptRoot\report.txt"
@("version.json:", $head, "", "classes:") + $rows | Set-Content $out -Encoding UTF8
Write-Host "Wrote $out ($($rows.Count) classes). Send this file."
pause
