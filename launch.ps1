param([string]$Type, [string]$Mode, [string]$User, [string]$Prof)
$ErrorActionPreference = "Stop"
$t0 = [Diagnostics.Stopwatch]::StartNew()
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = "SilentlyContinue"
$V = "26.3"
$root = $PSScriptRoot
$mc = Join-Path $env:APPDATA ".minecraft"
$vdir = "$mc\versions\$V"
$online = $Mode -eq "Online"
$fetch = $online -or $Mode -eq "Prefetch"
$features = @{}
$mirror = ""
if (Test-Path "$root\mirror.txt") { $mirror = (Get-Content "$root\mirror.txt" -Raw).Trim() }
$cfg = @{ java = ""; ram = "2G"; jvm = @(); cds = $false }
if (Test-Path "$root\settings.json") {
    $s = Get-Content "$root\settings.json" -Raw | ConvertFrom-Json
    foreach ($k in "java", "ram", "jvm", "cds") { if ($s.$k) { $cfg[$k] = $s.$k } }
}

function Write-Log($m, $lv) {
    if (-not $lv) { $lv = "I"; if ($m -like "Error*") { $lv = "E" } elseif ($m -like "Warning*") { $lv = "W" } }
    New-Item -ItemType Directory -Force "$root\logs" | Out-Null
    Add-Content "$root\logs\latest.log" ("[{0}] [{1}] {2}" -f (Get-Date -Format HH:mm:ss), $lv, (($m -replace "[\r\n]+", " ")))
}
function Write-LogRaw($x) {
    New-Item -ItemType Directory -Force "$root\logs" | Out-Null
    Add-Content "$root\logs\latest.log" $x
}
function St($m) { Set-Content -Path "$root\status.ini" -Value "[s]`r`nmsg=$(($m -replace '[\r\n]+',' '))`r`npct=-1" -Encoding ASCII; Write-Log $m }
function StPct($m, $p) { Set-Content -Path "$root\status.ini" -Value "[s]`r`nmsg=$(($m -replace '[\r\n]+',' '))`r`npct=$p" -Encoding ASCII; Write-Log $m }
function Fail($m) { St "Error: $m"; exit 1 }
trap { St "Error: $($_.Exception.Message)"; Write-LogRaw $_.ScriptStackTrace; exit 1 }
function A($x) { if ($null -eq $x) { @() } else { @($x) } }

if ($Type -eq "Assembly") {
    $eng = "$root\engine\asmengine.exe"
    if (Test-Path $eng) { & $eng $User $Prof; exit }
}

function Get-File($url, $dest, $sha) {
    if ((Test-Path $dest) -and (-not $sha -or (Get-FileHash $dest -Algorithm SHA1).Hash -eq $sha)) { return }
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    Invoke-WebRequest $url -OutFile "$dest.part"
    Move-Item "$dest.part" $dest -Force
    if ($sha -and (Get-FileHash $dest -Algorithm SHA1).Hash -ne $sha) { Remove-Item $dest -Force; throw "Hash mismatch: $dest" }
}

function Get-Lib($l) {
    $dest = "$mc\libraries\$($l.path)"
    if ($mirror) { try { Get-File ($mirror + $l.path) $dest $l.sha; return } catch {} }
    Get-File $l.url $dest $l.sha
}

function Allowed($rules) {
    if (-not $rules) { return $true }
    $ok = $false
    foreach ($r in $rules) {
        $m = $true
        if ($r.os) {
            if ($r.os.name -and $r.os.name -ne "windows") { $m = $false }
            if ($r.os.arch -and $r.os.arch -ne "x86_64") { $m = $false }
        }
        if ($r.features) { foreach ($fp in $r.features.PSObject.Properties) { if ([bool]$features[$fp.Name] -ne [bool]$fp.Value) { $m = $false } } }
        if ($m) { $ok = ($r.action -eq "allow") }
    }
    $ok
}

function Get-Libs($list) {
    foreach ($l in $list) {
        if (-not (Allowed $l.rules)) { continue }
        if ($l.downloads.artifact) {
            $a = $l.downloads.artifact
            [pscustomobject]@{ path = $a.path; url = $a.url; sha = $a.sha1 }
        } elseif ($l.name) {
            $p = $l.name -split ":"
            $rel = ($p[0] -replace "\.", "/") + "/$($p[1])/$($p[2])/$($p[1])-$($p[2]).jar"
            $base = if ($l.url) { $l.url } else { "https://libraries.minecraft.net/" }
            [pscustomobject]@{ path = $rel; url = $base + $rel; sha = $null }
        }
    }
}

function Install-Vanilla {
    StPct "Checking game files for $V..." 5
    $m = Invoke-RestMethod "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"
    $e = $m.versions | Where-Object { $_.id -eq $V } | Select-Object -First 1
    if (-not $e) { Fail "Version $V not found on Mojang servers." }
    New-Item -ItemType Directory -Force $vdir | Out-Null
    Get-File $e.url "$vdir\$V.json" $e.sha1
    $j = Get-Content "$vdir\$V.json" -Raw | ConvertFrom-Json
    Get-File $j.downloads.client.url "$vdir\$V.jar" $j.downloads.client.sha1
    StPct "Downloading libraries..." 25
    foreach ($l in (Get-Libs $j.libraries)) { Get-Lib $l }
    $ai = $j.assetIndex
    Get-File $ai.url "$mc\assets\indexes\$($ai.id).json" $ai.sha1
    $idx = Get-Content "$mc\assets\indexes\$($ai.id).json" -Raw | ConvertFrom-Json
    $pool = [runspacefactory]::CreateRunspacePool(1, 16)
    $pool.Open()
    $jobs = @()
    foreach ($o in $idx.objects.PSObject.Properties) {
        $h = $o.Value.hash
        $p = $h.Substring(0, 2)
        $d = "$mc\assets\objects\$p\$h"
        if (Test-Path $d) { continue }
        $ps = [powershell]::Create()
        $ps.RunspacePool = $pool
        [void]$ps.AddScript({
            param($u, $d)
            New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null
            (New-Object Net.WebClient).DownloadFile($u, "$d.part")
            Move-Item "$d.part" $d -Force
        }).AddArgument("https://resources.download.minecraft.net/$p/$h").AddArgument($d)
        $jobs += [pscustomobject]@{ ps = $ps; h = $ps.BeginInvoke() }
    }
    StPct "Downloading $($jobs.Count) asset files (first run takes a few minutes)..." 55
    foreach ($x in $jobs) { [void]$x.ps.EndInvoke($x.h); $x.ps.Dispose() }
    $pool.Close()
}

function Test-Game {
    (Test-Path "$vdir\$V.json") -and (Test-Path "$vdir\$V.jar") -and (Test-Path "$mc\libraries") -and (Test-Path "$mc\assets")
}

$marker = "$root\ready_$V.stamp"
$fresh = (Test-Path $marker) -and ((Get-Item $marker).LastWriteTime -gt (Get-Date).AddDays(-7)) -and (Test-Game)
if ($Mode -eq "Prefetch" -or ($online -and -not $fresh)) { Install-Vanilla; Set-Content $marker (Get-Date -Format s) -Encoding ASCII }
elseif (-not (Test-Game)) { Fail "Offline needs $V in $mc (assets, libraries, versions\$V)." }

$j = Get-Content "$vdir\$V.json" -Raw | ConvertFrom-Json
$libs = @(Get-Libs $j.libraries)
Write-Log "version.json libraries: $($j.libraries.Count) raw, $($libs.Count) usable"
if ($libs.Count -eq 0) {
    Write-Log "version.json has 0 usable libraries, re-downloading it" "W"
    try {
        $m2 = Invoke-RestMethod "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"
        $e2 = $m2.versions | Where-Object { $_.id -eq $V } | Select-Object -First 1
        if ($e2) {
            Remove-Item "$vdir\$V.json" -Force -ErrorAction SilentlyContinue
            Get-File $e2.url "$vdir\$V.json" $e2.sha1
            $j = Get-Content "$vdir\$V.json" -Raw | ConvertFrom-Json
            $libs = @(Get-Libs $j.libraries)
            Write-Log "after re-download: $($libs.Count) usable libraries"
        }
    } catch { Write-Log "Could not re-download version.json: $($_.Exception.Message)" "E" }
    if ($libs.Count -eq 0) { Fail "versions\$V\$V.json has no libraries listed (file corrupted). Xoa thu muc versions\$V trong .minecraft roi chay Online lai." }
}
$main = $j.mainClass
$jvmArgs = A $j.arguments.jvm
$gameArgs = A $j.arguments.game

if ($Type -eq "Fabric") {
    $fd0 = Get-ChildItem "$mc\versions" -Directory -Filter "fabric-loader-*-$V" -ErrorAction SilentlyContinue | Select-Object -First 1
    $netF = $online -and (-not $fresh -or -not $fd0)
    if ($netF) {
        $lv = (Invoke-RestMethod "https://meta.fabricmc.net/v2/versions/loader/$V" | Where-Object { $_.loader.stable } | Select-Object -First 1).loader.version
        if (-not $lv) { Fail "No stable Fabric loader found for $V." }
        $fn = "fabric-loader-$lv-$V"
        New-Item -ItemType Directory -Force "$mc\versions\$fn" | Out-Null
        Invoke-WebRequest "https://meta.fabricmc.net/v2/versions/loader/$V/$lv/profile/json" -OutFile "$mc\versions\$fn\$fn.json"
    }
    $fd = Get-ChildItem "$mc\versions" -Directory -Filter "fabric-loader-*-$V" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
    if (-not $fd) { Fail "Fabric profile for $V not installed (needs Online once)." }
    $f = Get-Content "$($fd.FullName)\$($fd.Name).json" -Raw | ConvertFrom-Json
    $fl = @(Get-Libs $f.libraries)
    if ($netF) { foreach ($l in $fl) { Get-File $l.url "$mc\libraries\$($l.path)" $l.sha } }
    $libs = $fl + $libs
    $main = $f.mainClass
    $jvmArgs += A $f.arguments.jvm
    $gameArgs += A $f.arguments.game
    if ($netF) {
        St "Updating performance mods..."
        $mods = "$root\instances\$Prof\mods"
        New-Item -ItemType Directory -Force $mods | Out-Null
        foreach ($slug in "lithium", "c2me-fabric", "modernfix", "spark") {
            try {
                $q = "https://api.modrinth.com/v2/project/$slug/version?game_versions=" + [uri]::EscapeDataString("[`"$V`"]") + "&loaders=" + [uri]::EscapeDataString('["fabric"]')
                $vs = Invoke-RestMethod $q -Headers @{ "User-Agent" = "Minesembly/1.0 (dsmwgd)" }
                $mf = @($vs)[0].files | Select-Object -First 1
                if ($mf) { Get-File $mf.url "$mods\$($mf.filename)" $mf.hashes.sha1 }
            } catch {}
        }
    }
}

$token = "0"
$utype = "legacy"
$md5 = [Security.Cryptography.MD5]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes("OfflinePlayer:$User"))
$md5[6] = ($md5[6] -band 0x0f) -bor 0x30
$md5[8] = ($md5[8] -band 0x3f) -bor 0x80
$uuid = ($md5 | ForEach-Object { $_.ToString("x2") }) -join ""
if ($online) {
    $s = @{}
    Get-Content "$root\session.ini" | Where-Object { $_ -match "=" } | ForEach-Object { $sk, $sv = $_ -split "=", 2; $s[$sk] = $sv }
    if (-not $s.token) { Fail "Sign in with Microsoft first." }
    $token = $s.token
    $uuid = $s.uuid
    $utype = "msa"
    if ($s.owns -eq "0") { $features["is_demo_user"] = $true }
}

$gameDir = "$root\instances\$Prof"
$natDir = "$vdir\natives"
New-Item -ItemType Directory -Force $gameDir, $natDir | Out-Null

function New-TextBmp($w, $h, $text) {
    $bm = New-Object Drawing.Bitmap($w, $h)
    $g = [Drawing.Graphics]::FromImage($bm)
    $g.SmoothingMode = "AntiAlias"
    $g.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $size = [single]($h * 0.6)
    $font = New-Object Drawing.Font("Segoe UI Black", $size, [Drawing.FontStyle]::Regular, [Drawing.GraphicsUnit]::Pixel)
    $m = $g.MeasureString($text, $font)
    if ($m.Width -gt $w * 0.9) {
        $size = [single]($size * ($w * 0.9) / $m.Width)
        $font = New-Object Drawing.Font("Segoe UI Black", $size, [Drawing.FontStyle]::Regular, [Drawing.GraphicsUnit]::Pixel)
        $m = $g.MeasureString($text, $font)
    }
    $g.DrawString($text, $font, [Drawing.Brushes]::White, [single](($w - $m.Width) / 2), [single](($h - $m.Height) / 2))
    $g.Dispose()
    $bm
}

function Build-Pack {
    Add-Type -AssemblyName System.Drawing
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $jar = [IO.Compression.ZipFile]::OpenRead("$vdir\$V.jar")
    $dims = @{}
    foreach ($n in "mojangstudios", "edition") {
        $e = $jar.GetEntry("assets/minecraft/textures/gui/title/$n.png")
        if ($e) { $st = $e.Open(); $im = [Drawing.Image]::FromStream($st); $dims[$n] = @($im.Width, $im.Height); $im.Dispose(); $st.Close() }
    }
    $vj = $null
    $e = $jar.GetEntry("version.json")
    if ($e) { $r = New-Object IO.StreamReader($e.Open()); $vj = $r.ReadToEnd() | ConvertFrom-Json; $r.Close() }
    $jar.Dispose()

    $pv = $vj.pack_version
    if ($pv.resource_major) { $n = [int]$pv.resource_major; $pk = @{ description = "Minesembly"; pack_format = $n; min_format = $n; max_format = $n } }
    elseif ($pv.resource) { $pk = @{ description = "Minesembly"; pack_format = [int]$pv.resource } }
    else { $pk = @{ description = "Minesembly"; pack_format = [int]$pv } }

    New-Item -ItemType Directory -Force "$gameDir\resourcepacks" | Out-Null
    $zipPath = "$gameDir\resourcepacks\Minesembly.zip"
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    $z = [IO.Compression.ZipFile]::Open($zipPath, "Create")
    function Add-Bytes($name, [byte[]]$bytes) { $en = $z.CreateEntry($name); $o = $en.Open(); $o.Write($bytes, 0, $bytes.Length); $o.Close() }
    function Png($bm) { $ms = New-Object IO.MemoryStream; $bm.Save($ms, [Drawing.Imaging.ImageFormat]::Png); , $ms.ToArray() }

    if ($dims["mojangstudios"]) {
        $W = $dims["mojangstudios"][0]; $H = $dims["mojangstudios"][1]; $hh = [int]($H / 2)
        $logo = New-TextBmp ($W * 2) $hh "MINESEMBLY"
        $out = New-Object Drawing.Bitmap($W, $H)
        $g = [Drawing.Graphics]::FromImage($out)
        $g.DrawImage($logo, (New-Object Drawing.Rectangle(0, 0, $W, $hh)), (New-Object Drawing.Rectangle(0, 0, $W, $hh)), [Drawing.GraphicsUnit]::Pixel)
        $g.DrawImage($logo, (New-Object Drawing.Rectangle(0, $hh, $W, $hh)), (New-Object Drawing.Rectangle($W, 0, $W, $hh)), [Drawing.GraphicsUnit]::Pixel)
        $g.Dispose()
        Add-Bytes "assets/minecraft/textures/gui/title/mojangstudios.png" (Png $out)
    }
    if ($dims["edition"]) {
        $ed = New-TextBmp $dims["edition"][0] $dims["edition"][1] "ASSEMBLY EDITION"
        Add-Bytes "assets/minecraft/textures/gui/title/edition.png" (Png $ed)
    }
    $lang = '{"title.credits":"Minecraft Assembly - Not affiliated with Mojang AB or Minecraft."}'
    Add-Bytes "assets/minecraft/lang/en_us.json" ([Text.Encoding]::UTF8.GetBytes($lang))
    Add-Bytes "assets/minecraft/lang/vi_vn.json" ([Text.Encoding]::UTF8.GetBytes($lang))
    Add-Bytes "pack.mcmeta" ([Text.Encoding]::UTF8.GetBytes((@{ pack = $pk } | ConvertTo-Json -Depth 4)))
    $z.Dispose()
}

function Add-Pack {
    $f = "$gameDir\options.txt"
    $lines = @("renderDistance:8", "simulationDistance:6")
    if (Test-Path $f) { $lines = @(Get-Content $f) }
    $idx = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -like "resourcePacks:*") { $idx = $i } }
    $packs = @("vanilla")
    if ($idx -ge 0) { $packs = @($lines[$idx].Substring(14) | ConvertFrom-Json) }
    if ($packs -notcontains "file/Minesembly.zip") { $packs += "file/Minesembly.zip" }
    $line = "resourcePacks:" + (ConvertTo-Json -Compress -InputObject @($packs))
    if ($idx -ge 0) { $lines[$idx] = $line } else { $lines += $line }
    Set-Content -Path $f -Value $lines -Encoding ASCII
}

if ($Type -eq "Assembly") {
    $verFile = "$root\settings.ini"
    Add-Type -Name Ini -Namespace Win32Ini -MemberDefinition '[DllImport("kernel32.dll")] public static extern int GetPrivateProfileInt(string s, string k, int def, string path); [DllImport("kernel32.dll")] public static extern bool WritePrivateProfileString(string s, string k, string v, string path);'
    $asked = ([Win32Ini.Ini]::GetPrivateProfileInt("app", "asm_version_ok", 0, $verFile) -eq 1)
    if (-not $asked) {
        Add-Type -AssemblyName System.Windows.Forms
        $r = [Windows.Forms.MessageBox]::Show("Tai phien ban moi nhat cua Minecraft Assembly? Khong tai se khong choi duoc Assembly.", "Minesembly - Version", "YesNo", "Question")
        if ($r -ne "Yes") { Fail "Da huy tai Minecraft Assembly. Chon Yes o hop thoai Version de choi che do Assembly." }
        [void][Win32Ini.Ini]::WritePrivateProfileString("app", "asm_version_ok", "1", $verFile)
    }
    StPct "Preparing Minesembly resources..." 90
    try {
        $zp = "$gameDir\resourcepacks\Minesembly.zip"
        if (-not (Test-Path $zp) -or (Get-Item $zp).LastWriteTime -lt (Get-Item $PSCommandPath).LastWriteTime) { Build-Pack }
        Add-Pack
    } catch {}
}
$missing = @($libs | Where-Object { $_.path -and -not (Test-Path "$mc\libraries\$($_.path)" -PathType Leaf) })
if ($missing.Count -gt 0) {
    St "Downloading $($missing.Count) missing libraries..."
    foreach ($l in $missing) {
        $ok = $false
        for ($try = 1; $try -le 2 -and -not $ok; $try++) {
            try { Get-Lib $l; $ok = $true } catch { Write-Log "Download attempt $try failed for $($l.path): $($_.Exception.Message)" "W" }
        }
    }
}
$still = @($libs | Where-Object { $_.path -and -not (Test-Path "$mc\libraries\$($_.path)" -PathType Leaf) })
if ($still.Count -gt 0) { Write-Log ("Missing libraries: " + (($still | ForEach-Object { $_.path }) -join ", ")) "E" }
$libStamp = "$root\libs_ok_$V.stamp"
if (-not (Test-Path $libStamp)) {
    St "Verifying libraries..."
    $bad = @()
    foreach ($l in $libs) {
        if ($l.path -and $l.sha) {
            $f = "$mc\libraries\$($l.path)"
            if ((Test-Path $f -PathType Leaf) -and ((Get-FileHash $f -Algorithm SHA1).Hash -ne $l.sha)) { $bad += $l }
        }
    }
    if ($bad.Count -gt 0) {
        St "Repairing $($bad.Count) corrupted libraries..."
        foreach ($l in $bad) {
            Remove-Item "$mc\libraries\$($l.path)" -Force
            try { Get-Lib $l } catch { Write-Log "Repair failed $($l.path): $($_.Exception.Message)" "E" }
        }
    }
    if ($still.Count -eq 0) { Set-Content $libStamp (Get-Date -Format s) -Encoding ASCII }
}
$aiPath = "$mc\assets\indexes\$($j.assetIndex.id).json"
if (-not (Test-Path $aiPath)) { St "Downloading asset index..."; Get-File $j.assetIndex.url $aiPath $j.assetIndex.sha1 }
$cpList = @($libs | Where-Object { $_.path } | ForEach-Object { "$mc\libraries\$($_.path)" } | Where-Object { Test-Path $_ -PathType Leaf } | Select-Object -Unique)
$cp = ($cpList + "$vdir\$V.jar") -join ";"
Write-Log "classpath: $($cpList.Count) libraries, $($cp.Length) chars"
$jo = @($libs | Where-Object { $_.path -like "*jopt*" })
if ($jo.Count -eq 0) { Write-Log "jopt-simple is not listed in the version JSON" "W" }
foreach ($x in $jo) {
    $fp = "$mc\libraries\$($x.path)"
    $sz = 0
    if (Test-Path $fp) { $sz = (Get-Item $fp).Length }
    Write-Log "jopt-simple: $fp exists=$(Test-Path $fp) size=$sz"
}

$vars = @{
    auth_player_name = $User; version_name = $V; game_directory = $gameDir
    assets_root = "$mc\assets"; assets_index_name = $j.assetIndex.id
    auth_uuid = $uuid; auth_access_token = $token; clientid = ""; auth_xuid = ""
    user_type = $utype; version_type = $j.type; natives_directory = $natDir
    launcher_name = "MinecraftAssembly"; launcher_version = "1.0"; classpath = $cp
}

function Expand($s) {
    foreach ($k in $vars.Keys) { $s = $s.Replace('${' + $k + '}', [string]$vars[$k]) }
    $s
}

function Build($items) {
    foreach ($a in $items) {
        if ($a -is [string]) { Expand $a }
        elseif (Allowed $a.rules) { foreach ($v in (A $a.value)) { Expand $v } }
    }
}

function Get-JavaMajor($exe) {
    $eap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $o = (& $exe -version 2>&1 | ForEach-Object { "$_" }) -join " "
        if ($o -match 'version "(\d+)(\.(\d+))?') {
            if ($Matches[1] -eq "1") { return [int]$Matches[3] } else { return [int]$Matches[1] }
        }
    } catch {} finally { $ErrorActionPreference = $eap }
    return 0
}

function Install-Java($major) {
    $dest = "$mc\runtime\minesembly-java$major"
    if (Test-Path "$dest\bin\java.exe") { return "$dest\bin\java.exe" }
    St "Downloading Java $major runtime..."
    $zip = "$env:TEMP\minesembly-java$major.zip"
    $tmp = "$env:TEMP\minesembly-java$major"
    $got = $false
    if ($mirror) { try { Invoke-WebRequest "${mirror}java/jre-$major.zip" -OutFile $zip; $got = $true } catch {} }
    if (-not $got) { Invoke-WebRequest "https://api.adoptium.net/v3/binary/latest/$major/ga/windows/x64/jre/hotspot/normal/eclipse" -OutFile $zip }
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    Expand-Archive $zip $tmp -Force
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Move-Item $inner.FullName $dest
    Remove-Item $zip -Force
    "$dest\bin\java.exe"
}

$jmajor = if ($j.javaVersion.majorVersion) { [int]$j.javaVersion.majorVersion } else { 25 }
$java = $cfg.java
$jcache = "$root\java_path_$jmajor.txt"
if (-not $java -and (Test-Path $jcache)) { $c = (Get-Content $jcache -Raw).Trim(); if (Test-Path $c) { $java = $c } }
if (-not $java) {
    $rt = $null
    if ($j.javaVersion.component) { $rt = Get-ChildItem "$mc\runtime\$($j.javaVersion.component)" -Recurse -Filter java.exe -ErrorAction SilentlyContinue | Select-Object -First 1 }
    if ($rt) { $java = $rt.FullName }
    elseif (Test-Path "$mc\runtime\minesembly-java$jmajor\bin\java.exe") { $java = "$mc\runtime\minesembly-java$jmajor\bin\java.exe" }
    else {
        $cands = @("java")
        if ($env:JAVA_HOME) { $cands = @("$env:JAVA_HOME\bin\java.exe") + $cands }
        foreach ($cand in $cands) { if ((Get-JavaMajor $cand) -ge $jmajor) { $java = $cand; break } }
        if (-not $java) { Write-Log "Java $jmajor not found on this PC, downloading it" "W"; $java = Install-Java $jmajor }
    }
    if ($java -ne "java") { Set-Content $jcache $java -Encoding ASCII }
}
$jfound = Get-JavaMajor $java
Write-Log "Java candidate: $java (major $jfound, need $jmajor)"
if ($jfound -lt $jmajor) {
    Write-Log "Java at $java is too old, downloading Java $jmajor" "W"
    $java = Install-Java $jmajor
    if ((Get-JavaMajor $java) -lt $jmajor) { Fail "Java $jmajor is required but could not be installed." }
    Set-Content $jcache $java -Encoding ASCII
}

if ($Mode -eq "Prefetch") { Remove-Item $gameDir -Recurse -Force -ErrorAction SilentlyContinue; St "Done: libraries and Java are ready."; exit }
New-Item -ItemType Directory -Force "$root\cache" | Out-Null
$cdsArgs = @()
if ($cfg.cds) { $cdsArgs = @("-XX:+AutoCreateSharedArchive", "-XX:SharedArchiveFile=$root\cache\$Type.jsa") }
$all = @("-XX:+IgnoreUnrecognizedVMOptions", "-Xmx$($cfg.ram)", "-Xms512M", "-XX:-UsePerfData", "-Xlog:gc:file=jvm_gc.log:time") + $cdsArgs + @($cfg.jvm) + @(Build $jvmArgs) + $main + @(Build $gameArgs)
StPct "Launching Minecraft $V..." 95
$jw = $java -replace "java\.exe$", "javaw.exe"
if (Test-Path $jw) { $java = $jw }
$argStr = ($all | ForEach-Object { if ("$_" -match '[\s"]') { '"' + ("$_" -replace '"', '\"') + '"' } else { "$_" } }) -join " "
$outLog = "$root\logs\game.log"
$errLog = "$root\logs\game_error.log"
"$java $argStr" | Set-Content "$root\logs\last_command.txt" -Encoding UTF8
$prep = $t0.Elapsed.TotalSeconds
Write-LogRaw "type=$Type mode=$Mode user=$User prof=$Prof java=$java"
$jv = $java -replace "javaw\.exe$", "java.exe"
$eap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try { Write-LogRaw ((& $jv -version 2>&1 | ForEach-Object { "$_" }) -join " | ") } catch { Write-LogRaw "java -version failed: $_" }
$ErrorActionPreference = $eap
$proc = Start-Process -FilePath $java -ArgumentList $argStr -WorkingDirectory $gameDir -RedirectStandardOutput $outLog -RedirectStandardError $errLog -NoNewWindow -PassThru
$null = $proc.Handle
St "Launching... waiting for the game window"
$memberDef = @'
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern bool SetWindowText(IntPtr h, string t);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int MessageBox(IntPtr h, string t, string c, uint f);
[DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
[DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
[DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
delegate bool EnumProc(IntPtr h, IntPtr l);
public static IntPtr FindWin(uint pid) {
    IntPtr r = IntPtr.Zero;
    EnumWindows(delegate(IntPtr h, IntPtr l) {
        uint p; GetWindowThreadProcessId(h, out p);
        if (p == pid && IsWindowVisible(h)) { r = h; return false; }
        return true;
    }, IntPtr.Zero);
    return r;
}
'@
Add-Type -Namespace M -Name W -MemberDefinition $memberDef
$title = "MinecraftAssembly - Not affiliated with Mojang or Minecraft"
function Install-Mods($slugs) {
    $mods = "$gameDir\mods"
    New-Item -ItemType Directory -Force $mods | Out-Null
    foreach ($slug in $slugs) {
        try {
            $q = "https://api.modrinth.com/v2/project/$slug/version?game_versions=" + [uri]::EscapeDataString("[`"$V`"]") + "&loaders=" + [uri]::EscapeDataString('["fabric"]')
            $vs = Invoke-RestMethod $q -Headers @{ "User-Agent" = "Minesembly/1.0 (dsmwgd)" }
            $mf = @($vs)[0].files | Select-Object -First 1
            if ($mf) { Get-File $mf.url "$mods\$($mf.filename)" $mf.hashes.sha1 }
        } catch {}
    }
}

function Ask-Mods($fps) {
    if ($Type -ne "Fabric") {
        [void][M.W]::MessageBox([IntPtr]::Zero, "FPS is low (~$([int]$fps)). Performance mods need a Fabric profile: create one in Minesembly (Profiles tab).", "Minesembly", 327744)
        return
    }
    $r = [M.W]::MessageBox([IntPtr]::Zero, "FPS is low (~$([int]$fps)). Download performance mods (Sodium, Lithium, FerriteCore, ModernFix, C2ME)? Restart the game afterwards.", "Minesembly", 327716)
    if ($r -eq 6) {
        Install-Mods "sodium", "lithium", "ferrite-core", "modernfix", "c2me-fabric"
        [void][M.W]::MessageBox([IntPtr]::Zero, "Mods downloaded. Restart the game to apply.", "Minesembly", 327744)
    }
}

$fpsFile = "$gameDir\minesembly_fps.txt"
$tick = 0
$low = 0
$asked = $false
$sw = [Diagnostics.Stopwatch]::StartNew()
$logged = $false
$warned = $false
while (-not $proc.HasExited) {
    $hw = [M.W]::FindWin([uint32]$proc.Id)
    if ($hw -ne [IntPtr]::Zero) {
        [void][M.W]::SetWindowText($hw, $title)
        if (-not $logged) {
            $logged = $true
            St "Done: Minecraft window opened (MinecraftAssembly)"
            Add-Content "$root\benchmark.csv" ("{0},{1},{2},prep={4:N1},window={3:N1}" -f (Get-Date -Format s), $Type, $Mode, $sw.Elapsed.TotalSeconds, $prep)
        }
    }
    $tick++
    if (-not $logged -and $tick % 15 -eq 0) {
        $proc.Refresh()
        $gl = "$gameDir\logs\latest.log"
        $tailG = "(no game log yet)"
        if (Test-Path $gl) { $tailG = (@(Get-Content $gl -Tail 3 -ErrorAction SilentlyContinue) -join " | ") }
        $tailJ = ""
        if (Test-Path "$gameDir\jvm_gc.log") { $tailJ = (@(Get-Content "$gameDir\jvm_gc.log" -Tail 2 -ErrorAction SilentlyContinue) -join " | ") }
        Write-Log ("java alive: cpu={0:N1}s mem={1}MB threads={2} | jvm: {3} | game log: {4} | user={5:N1}s kernel={6:N1}s" -f $proc.TotalProcessorTime.TotalSeconds, [int]($proc.WorkingSet64 / 1MB), $proc.Threads.Count, $tailJ, $tailG, $proc.UserProcessorTime.TotalSeconds, $proc.PrivilegedProcessorTime.TotalSeconds)
    }
    if (-not $logged -and -not $warned -and $sw.Elapsed.TotalSeconds -gt 90) {
        $warned = $true
        Write-LogRaw (@("--- game latest.log ---") + @(Get-Content "$gameDir\logs\latest.log" -Tail 40 -ErrorAction SilentlyContinue))
        St "Warning: no game window after 90s. Press Logs to see details."
        Write-LogRaw (@("--- game_error.log ---") + @(Get-Content $errLog -ErrorAction SilentlyContinue) + @("--- game_output.log (tail) ---") + @(Get-Content $outLog -Tail 60 -ErrorAction SilentlyContinue))
    }
    if (-not $asked -and $tick % 5 -eq 0 -and (Test-Path $fpsFile)) {
        $fps = 0.0
        $txt = (Get-Content $fpsFile -Raw).Trim()
        [void][double]::TryParse($txt, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$fps)
        if ($fps -gt 0 -and $fps -lt 15) { $low++ } else { $low = 0 }
        if ($low -ge 6) { $asked = $true; Ask-Mods $fps }
    }
    Start-Sleep -Seconds 1
}
if (-not $logged) {
    Remove-Item "$root\libs_ok_$V.stamp" -Force -ErrorAction SilentlyContinue
    Write-LogRaw (@("--- game latest.log ---") + @(Get-Content "$gameDir\logs\latest.log" -Tail 40 -ErrorAction SilentlyContinue))
    Write-LogRaw (@("--- game_error.log ---") + @(Get-Content $errLog -ErrorAction SilentlyContinue) + @("--- game_output.log (tail) ---") + @(Get-Content $outLog -Tail 60 -ErrorAction SilentlyContinue))
    $tail = @(Get-Content $errLog -Tail 4 -ErrorAction SilentlyContinue) + @(Get-Content $outLog -Tail 4 -ErrorAction SilentlyContinue)
    St ("Error: game closed (code $($proc.ExitCode)), see game_error.log. " + ($tail -join " | "))
}
