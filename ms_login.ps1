$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
function Write-Log($m, $lv) {
    if (-not $lv) { $lv = "I"; if ($m -like "Error*") { $lv = "E" } elseif ($m -like "Warning*") { $lv = "W" } }
    New-Item -ItemType Directory -Force "$root\logs" | Out-Null
    Add-Content "$root\logs\latest.log" ("[{0}] [{1}] {2}" -f (Get-Date -Format HH:mm:ss), $lv, (($m -replace "[\r\n]+", " ")))
}
function St($m) { Set-Content -Path "$root\status.ini" -Value "[s]`r`nmsg=$(($m -replace '[\r\n]+',' '))" -Encoding ASCII; Write-Log $m }
trap { St "Error: $($_.Exception.Message)"; Write-Log $_.ScriptStackTrace "E"; exit 1 }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = "SilentlyContinue"

$ClientId = if ($env:MINESEMBLY_CLIENT_ID) { $env:MINESEMBLY_CLIENT_ID } elseif (Test-Path "$root\client_id.txt") { (Get-Content "$root\client_id.txt" -Raw).Trim() } else { "" }
if (-not $ClientId) { St "Error: This build has no Microsoft sign-in (no client_id.txt / MINESEMBLY_CLIENT_ID set)."; exit 1 }
$accFile = "$root\msaccount.json"
$base = "https://login.microsoftonline.com/consumers/oauth2/v2.0"

function Show-CodeBox($url, $code) {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $f = New-Object Windows.Forms.Form
    $f.Text = "Minesembly - Sign in with Microsoft"
    $f.Width = 440; $f.Height = 260
    $f.StartPosition = "CenterScreen"
    $f.TopMost = $true
    $f.FormBorderStyle = "FixedDialog"
    $f.MaximizeBox = $false
    $l1 = New-Object Windows.Forms.Label
    $l1.Text = "Trang dang mo: $url`nNhap ma duoi day de dang nhap:"
    $l1.SetBounds(15, 15, 400, 45)
    $tb = New-Object Windows.Forms.TextBox
    $tb.Text = $code
    $tb.ReadOnly = $true
    $tb.TextAlign = "Center"
    $tb.Font = New-Object Drawing.Font("Segoe UI", 22, [Drawing.FontStyle]::Bold)
    $tb.SetBounds(15, 70, 400, 50)
    $btnCopy = New-Object Windows.Forms.Button
    $btnCopy.Text = "Copy ma"
    $btnCopy.SetBounds(15, 135, 190, 36)
    $btnCopy.Add_Click({ [Windows.Forms.Clipboard]::SetText($code) }.GetNewClosure())
    $btnOpen = New-Object Windows.Forms.Button
    $btnOpen.Text = "Mo trinh duyet"
    $btnOpen.SetBounds(225, 135, 190, 36)
    $btnOpen.Add_Click({ Start-Process $url }.GetNewClosure())
    $l2 = New-Object Windows.Forms.Label
    $l2.Text = "Cua so nay se tu dong dong sau khi dang nhap xong."
    $l2.ForeColor = [Drawing.Color]::Gray
    $l2.SetBounds(15, 185, 400, 30)
    $f.Controls.AddRange(@($l1, $tb, $btnCopy, $btnOpen, $l2))
    $f.Show()
    [Windows.Forms.Application]::DoEvents()
    try { [Windows.Forms.Clipboard]::SetText($code) } catch {}
    return $f
}

function Invoke-Retry($script, $tries) {
    for ($i = 1; $i -le $tries; $i++) {
        try { return & $script }
        catch { if ($i -eq $tries) { throw }; Start-Sleep -Seconds 1 }
    }
}

function Get-TokenByRefresh($rt) {
    $body = @{ client_id = $ClientId; refresh_token = $rt; grant_type = "refresh_token"; scope = "XboxLive.signin offline_access" }
    Invoke-RestMethod -Method Post -Uri "$base/token" -Body $body
}

function Get-XblToken($msAccessToken) {
    $payload = @{
        Properties = @{ AuthMethod = "RPS"; SiteName = "user.auth.xboxlive.com"; RpsTicket = "d=$msAccessToken" }
        RelyingParty = "http://auth.xboxlive.com"
        TokenType = "JWT"
    } | ConvertTo-Json -Depth 5
    Invoke-Retry { Invoke-RestMethod -Method Post -Uri "https://user.auth.xboxlive.com/user/authenticate" -ContentType "application/json" -Body $payload } 2
}

function Get-XstsReason($code) {
    switch ("$code") {
        "2148916233" { "Tai khoan Microsoft nay chua co ho so Xbox. Tao ho so tai https://www.xbox.com/live roi thu lai." }
        "2148916235" { "Xbox Live khong kha dung o quoc gia/khu vuc nay." }
        "2148916236" { "Tai khoan can xac minh do tuoi nguoi lon (South Korea)." }
        "2148916237" { "Tai khoan can xac minh do tuoi nguoi lon." }
        "2148916238" { "Day la tai khoan tre em va chua duoc nguoi lon them vao nhom Gia dinh Microsoft (Family). Hay nho nguoi lon them tai khoan nay vao Family tai account.microsoft.com/family." }
        default { "Xbox Live tu choi dang nhap (ma loi $code)." }
    }
}

function Get-XstsToken($xblToken) {
    $payload = @{
        Properties = @{ SandboxId = "RETAIL"; UserTokens = @($xblToken) }
        RelyingParty = "rp://api.minecraftservices.com/"
        TokenType = "JWT"
    } | ConvertTo-Json -Depth 5
    try {
        return Invoke-RestMethod -Method Post -Uri "https://xsts.auth.xboxlive.com/xsts/authorize" -ContentType "application/json" -Body $payload
    } catch {
        $raw = $null
        try { $raw = (New-Object IO.StreamReader($_.Exception.Response.GetResponseStream())).ReadToEnd() } catch {}
        $xerr = $null
        if ($raw) { try { $xerr = ($raw | ConvertFrom-Json).XErr } catch {} }
        if ($xerr) { throw (Get-XstsReason $xerr) }
        throw "Loi Xbox Live (XSTS): $($_.Exception.Message)"
    }
}

function Get-McToken($uhs, $xstsToken) {
    $payload = @{ identityToken = "XBL3.0 x=$uhs;$xstsToken" } | ConvertTo-Json
    try {
        return Invoke-Retry { Invoke-RestMethod -Method Post -Uri "https://api.minecraftservices.com/authentication/login_with_xbox" -ContentType "application/json" -Body $payload } 2
    } catch {
        if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 403) {
            throw "Ung dung nay chua duoc Mojang duyet (403 Forbidden). Gui xin duyet tai aka.ms/mce-reviewappid roi thu lai sau."
        }
        throw
    }
}

function Get-McProfile($mcAccessToken) {
    $owns = 1
    $pname = "Player"
    $puuid = "00000000000000000000000000000000"
    try {
        $p = Invoke-RestMethod -Uri "https://api.minecraftservices.com/minecraft/profile" -Headers @{ Authorization = "Bearer $mcAccessToken" }
        $pname = $p.name
        $puuid = $p.id
    } catch {
        if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404) { $owns = 0 } else { throw }
    }
    [pscustomobject]@{ owns = $owns; name = $pname; uuid = $puuid }
}

St "Checking saved Microsoft session..."
$acc = $null
if (Test-Path $accFile) { try { $acc = Get-Content $accFile -Raw | ConvertFrom-Json } catch {} }

$tok = $null
if ($acc -and $acc.refresh_token) {
    try {
        St "Refreshing Microsoft session..."
        $tok = Get-TokenByRefresh $acc.refresh_token
    } catch {
        Write-Log "Refresh token failed, falling back to device code login: $($_.Exception.Message)" "W"
        $tok = $null
    }
}

if (-not $tok) {
    St "Opening Microsoft device login..."
    $dc = Invoke-RestMethod -Method Post -Uri "$base/devicecode" -Body @{ client_id = $ClientId; scope = "XboxLive.signin offline_access" }
    St "Nhap ma dang nhap trong cua so vua mo"
    Start-Process $dc.verification_uri
    $codeForm = Show-CodeBox $dc.verification_uri $dc.user_code
    $deadline = (Get-Date).AddSeconds($dc.expires_in)
    while (-not $tok -and (Get-Date) -lt $deadline) {
        for ($w = 0; $w -lt $dc.interval * 2; $w++) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 500 }
        try {
            $tok = Invoke-RestMethod -Method Post -Uri "$base/token" -Body @{
                grant_type = "urn:ietf:params:oauth:grant-type:device_code"
                client_id = $ClientId
                device_code = $dc.device_code
            }
        } catch {}
    }
    try { $codeForm.Close() } catch {}
    if (-not $tok) { St "Error: Dang nhap qua han"; exit 1 }
}

St "Authenticating with Xbox Live..."
$xbl = Get-XblToken $tok.access_token
St "Getting Xbox security token..."
$xsts = Get-XstsToken $xbl.Token
$uhs = $xsts.DisplayClaims.xui[0].uhs

St "Signing in to Minecraft..."
$mc = Get-McToken $uhs $xsts.Token
$profile = Get-McProfile $mc.access_token

$acc = @{
    refresh_token = $tok.refresh_token
    expires_at = (Get-Date).AddSeconds([int]$tok.expires_in).ToString("o")
    name = $profile.name
    uuid = $profile.uuid
    owns = $profile.owns
}
$acc | ConvertTo-Json | Set-Content -Path $accFile -Encoding UTF8
"[session]`nname=$($profile.name)`nuuid=$($profile.uuid)`ntoken=$($mc.access_token)`nowns=$($profile.owns)" | Set-Content -Path "$root\session.ini"

if ($profile.owns -eq 1) { St "Done: signed in as $($profile.name)" }
else { St "Done: signed in, but no Minecraft Java license found. Demo mode will be used." }
