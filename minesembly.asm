; ============================================================
;  Minesembly - Minecraft Launcher (MASM x64, Win32 API)
;  idea:horizon | dev:khangchamcomchamacong
;  Not affiliated with Mojang AB or Minecraft.
;  Build: xem build.bat
; ============================================================
option casemap:none

extrn GetModuleHandleA:proc
extrn ExitProcess:proc
extrn RegisterClassExA:proc
extrn CreateWindowExA:proc
extrn AdjustWindowRect:proc
extrn GetMessageA:proc
extrn TranslateMessage:proc
extrn DispatchMessageA:proc
extrn DefWindowProcA:proc
extrn PostQuitMessage:proc
extrn LoadCursorA:proc
extrn BeginPaint:proc
extrn EndPaint:proc
extrn InvalidateRect:proc
extrn ShowWindow:proc
extrn SendMessageA:proc
extrn FillRect:proc
extrn DrawTextA:proc
extrn MessageBoxA:proc
extrn GetWindowTextA:proc
extrn wsprintfA:proc
extrn CreateSolidBrush:proc
extrn CreateCompatibleDC:proc
extrn CreateCompatibleBitmap:proc
extrn SelectObject:proc
extrn DeleteObject:proc
extrn DeleteDC:proc
extrn BitBlt:proc
extrn RoundRect:proc
extrn GetStockObject:proc
extrn SetTextColor:proc
extrn SetBkColor:proc
extrn SetBkMode:proc
extrn TextOutA:proc
extrn CreateFontA:proc
extrn lstrlenA:proc
extrn lstrcpyA:proc
extrn CreateDirectoryA:proc
extrn GetFileAttributesA:proc
extrn GetPrivateProfileStringA:proc
extrn GetPrivateProfileIntA:proc
extrn WritePrivateProfileStringA:proc
extrn CreateProcessA:proc
extrn CloseHandle:proc
extrn ShellExecuteA:proc
extrn ExpandEnvironmentStringsA:proc
extrn GradientFill:proc
extrn SetTimer:proc
extrn URLDownloadToFileA:proc
extrn SetCurrentDirectoryA:proc
extrn GetLocalTime:proc
extrn CreateFileA:proc
extrn WriteFile:proc
extrn ReadFile:proc
extrn GetFileSize:proc
extrn SetFilePointer:proc
extrn MoveFileExA:proc
extrn DeleteFileA:proc
extrn LoadIconA:proc
extrn GetClientRect:proc
extrn GetSystemMetrics:proc
extrn StretchBlt:proc
extrn SetStretchBltMode:proc
extrn SetBrushOrgEx:proc
extrn SetProcessDPIAware:proc
extrn MultiByteToWideChar:proc
extrn TextOutW:proc
extrn DrawTextW:proc
extrn MoveWindow:proc
extrn SetMapMode:proc
extrn SetWindowExtEx:proc
extrn SetViewportExtEx:proc
extrn SetViewportOrgEx:proc
extrn GetModuleFileNameA:proc
extrn CopyFileA:proc

; ---- Bang mau (COLORREF = 00BBGGRR) ----
COL_BG    equ 0220A0Bh
COL_SIDE  equ 0381619h
COL_CARD  equ 050272Ah
COL_PANEL equ 03F1B1Eh
COL_HOVER equ 06A3336h
COL_SEL   equ 070383Bh
COL_TAN   equ 06AB2D8h
COL_ACCH  equ 0FF7A7Ah
COL_ACC   equ 0F55B5Bh
COL_ACC2  equ 0BFD42Dh
COL_TEXT  equ 0F2E8E8h
COL_MUTED equ 0C4989Ah
COL_RED   equ 07171F8h
COL_GRN   equ 080DE4Ah

BTN_COUNT equ 21
WSTYLE    equ 00CF0000h

; ---- Macro tro giup ve ----
SETRC macro pL,pT,pR,pB,pC
    mov gL, pL
    mov gTop, pT
    mov gR, pR
    mov gB, pB
    mov gCol, pC
endm

TXT macro pX,pY,pC,pS
    mov gX, pX
    mov gY, pY
    mov gTCol, pC
    lea rax, pS
    mov gStr, rax
    call DrawStr
endm

TXTAT macro pX,pY,pC
    mov gX, pX
    mov gY, pY
    mov gTCol, pC
    call DrawStr
endm

SETFONT macro pF
    mov rcx, gHdc
    mov rdx, pF
    call SelectObject
endm

TXTL macro pX,pY,pC,pE,pV
    mov gX, pX
    mov gY, pY
    mov gTCol, pC
    lea rax, pE
    lea rdx, pV
    cmp gLang, 0
    cmove rdx, rax
    mov gStr, rdx
    call DrawStr
endm

STATUS macro pS,pC
    lea rax, pS
    mov gStatus, rax
    mov gStatCol, pC
    lea rcx, pS
    mov edx, 'I'
    if pC eq COL_RED
    mov edx, 'E'
    endif
    call LogMsg
endm

.data
align 8
hInst       dq 0
gHwnd       dq 0
hEdit       dq 0
hFB         dq 0
hFM         dq 0
hFS         dq 0
hFX         dq 0
hFE         dq 0
hBrCard     dq 0
gHdc        dq 0
gStr        dq 0
gStatus     dq 0

gL          dd 0
gTop          dd 0
gR          dd 0
gB          dd 0
gCol        dd 0
gTCol       dd 0
gX          dd 0
gY          dd 0
gStatCol    dd 0

curTab      dd 0
gMode       dd 0
gCreateType dd 1
gSel        dd -1
gCount      dd 0
gCw         dd 1200
gCh         dd 700
gVw         dd 1040
gVh         dd 600
gOx         dd 0
gOy         dd 0
gNotice     dd 0
gLang       dd 0
gHideChk    dd 0
gLogOff     dd 0
gHover      dd 0
gBusy       dd 0

gBuf        db 256 dup(0)
gName       db 64 dup(0)
gType       db 32 dup(0)
gKey        db 64 dup(0)
gUser       db 64 dup(0)
gCmd        db 512 dup(0)
gMsg        db 256 dup(0)
gLog        db 4104 dup(0)
gWide       dw 520 dup(0)
gLogLn      db 1100 dup(0)
gLines      dq 16 dup(0)

sClass      db "MinesemblyWnd",0
sTitle      db "Minesembly",0
sFace       db "Segoe UI",0
sEdit       db "EDIT",0
sPlayer     db "Player",0
sEmpty      db 0
sIni        db ".\profiles.ini",0
sSession    db ".\session.ini",0
sSecProf    db "Profiles",0
sCount      db "Count",0
sSecSess    db "session",0
sKeyName    db "name",0
sMc1        db "%APPDATA%\.minecraft\versions\26.3\26.3.json",0
sMc2        db "%APPDATA%\.minecraft\versions\26.3\26.3.jar",0
sMc3        db "%APPDATA%\.minecraft\libraries",0
sMc4        db "%APPDATA%\.minecraft\assets",0
mcTbl       dq offset sMc1, offset sMc2, offset sMc3, offset sMc4
sInstances  db "instances",0
sOpen       db "open",0
sPS         db "powershell.exe",0
sPSArgs     db "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ms_login.ps1",0

fP          db "P%d",0
fT          db "T%d",0
fInt        db "%d",0
fNameFmt    db "%s_%d",0
fDir        db "instances\%s",0
fMods       db "instances\%s\mods",0
fCmd        db 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File launch.ps1 -Type "%s" -Mode "%s" -User "%s" -Prof "%s"',0
fProfInfo   db "Profile: %s  [%s]",0
fRow        db "%s    [%s]",0
fMsOn       db "Microsoft: signed in as %s",0

sLogo       db "Minesembly",0
sM          db "M",0
sOk         db "OK",0
sLangKey    db "lang",0
sLangEn     db "English",0
sLangVi     db "Tiếng Việt",0
sNtTitleV   db "Cần có Minecraft: Java Edition",0
sNt0V       db "Minesembly cần một trong hai thứ sau để chạy game:",0
sNt1V       db "1) Tài khoản Microsoft có bản quyền Minecraft Java",0
sNt1bV      db "    (tài khoản chưa có bản quyền sẽ chơi chế độ Demo)",0
sNt2V       db "2) File game có sẵn trong %APPDATA%\.minecraft",0
sNt2bV      db "    (assets, libraries và versions\26.3)",0
sNtChkV     db "Không hiện lại lần sau",0
sOne        db "1",0
sApp        db "app",0
sHideKey    db "hide_notice",0
sSettings   db ".\settings.ini",0
sNtTitle    db "Minecraft: Java Edition required",0
sNt0        db "Minesembly needs one of these to start the game:",0
sNt1        db "1) A Microsoft account that owns Minecraft Java",0
sNt1b       db "    (accounts without a license use Demo mode)",0
sNt2        db "2) Game files already in %APPDATA%\.minecraft",0
sNt2b       db "    (assets, libraries and versions\26.3)",0
sNtChk      db "Don't show this again",0
sLogsH      db "Logs",0
sNoLog      db "No log yet.",0
sLogsDir    db "logs",0
sLogPath    db "logs\latest.log",0
sLogPrev    db "logs\previous.log",0
fLogLn      db "[%02d:%02d:%02d] [%c] %s",0Dh,0Ah,0
sStartMsg   db "Minesembly 1.0 started",0
sPlayMsg    db "Play pressed",0
lbOpenFile  db "Open file",0
lbClear     db "Clear",0
lbSignOut   db "Sign out",0
lbSwitch    db "Switch account",0
sAccFile    db "msaccount.json",0
sSignedOut  db "Signed out.",0
sAppDir     db "%APPDATA%\Minesembly",0
sOwns       db "owns",0
sDemoNote   db "No Minecraft Java license on this account: Demo mode will be used.",0
sRepoBase   db "https://raw.githubusercontent.com/minesembly-dev/Minesembly/main/",0
fBootUrl    db "%sbootstrap.ps1",0
fBootCmd    db 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File bootstrap.ps1 -Base "%s"',0
sLaunchPs   db "launch.ps1",0
sMsLoginPs  db "ms_login.ps1",0
sAnalyzePs  db "analyze.ps1",0
sClientId   db "client_id.txt",0
scriptTbl   dq offset sLaunchPs, offset sMsLoginPs, offset sAnalyzePs, offset sClientId
sNoScript   db "Error: launch.ps1 is missing. Put the scripts next to Minesembly.exe (or push them to GitHub) and restart.",0
sBootFile   db "bootstrap.ps1",0
sBootStart  db "First run: downloading components from GitHub...",0
sBootFail   db "Error: cannot download from GitHub (push the scripts to the repo, or put them next to Minesembly.exe).",0
sInst       db "Instances",0
sVer        db "Minesembly 1.0",0
sPlay       db "Play",0
sVersion    db "Version",0
sRelease    db "Release 26.3",0
sOverview   db "Overview",0
sNoProfTitle db "No profile",0
sNoProfHint db "Press + in the sidebar to create your first profile.",0
sCreateH    db "Create a profile",0
sAccH       db "Account",0
sTy1        db "Assembly: runs engine\asmengine.exe (custom module).",0
sTy2        db "Java: vanilla 26.3 from .minecraft (Java path and RAM in settings.json).",0
sTy3        db "Fabric: loader plus Lithium, C2ME, ModernFix installed on Online launch.",0
sTy4        db "Profiles are listed in the sidebar (max 6). Click one to select it.",0
fSubFmt        db "Mode: %s     Account: %s     Game: %s",0
fRowSub     db "%s  -  26.3",0
sLA         db "A",0
sLJ         db "J",0
sLF         db "F",0
sMcRoot     db "%APPDATA%\.minecraft",0
sReady      db "READY TO PLAY",0
sCProf      db "PROFILE",0
sCAcc       db "ACCOUNT",0
sCGame      db "GAME",0
sNone       db "None selected",0
sNotSigned  db "Not signed in",0
sOffPlayer  db "Offline player",0
sGameName   db "Minecraft 26.3",0
sInstalled  db "Installed",0
sDlLaunch   db "Downloads on launch",0
sMissing    db "Files missing",0
sSect          db "s",0
sMsg        db "msg",0
sStarting   db "Starting...",0
sStartLogin db "Opening Microsoft login...",0
sStatusIni  db ".\status.ini",0
sPct        db "pct",0
sTag        db "Minecraft launcher",0
sIdea       db "idea:horizon",0
sDev        db "dev:khangchamcomchamacong",0
sDisc       db "Not affiliated with Mojang AB or Minecraft.",0

sTPlay      db "Play",0
sTProf      db "Profiles",0
sTAcc       db "Account",0
titles      dq offset sTPlay, offset sTProf, offset sTAcc

sNoProfSel  db "Profile: none selected (Profiles tab)",0
sModeOn     db "Account mode: Online (Microsoft)",0
sModeOff    db "Account mode: Offline",0
sHint1      db "Offline needs 26.3 in %APPDATA%\.minecraft (assets, libraries, versions).",0
sHint2      db "Online: Microsoft sign-in, missing game files download from Mojang.",0
sNewProf    db "Create a profile - pick its type:",0
sYour       db "Your profiles (click to select):",0
sAccMode    db "Account mode:",0
sMsOff      db "Microsoft: not signed in",0
sOffName    db "Offline player name:",0
s26ok       db "Game 26.3: found in .minecraft",0
s26no       db "Game 26.3: missing in %APPDATA%\.minecraft (assets/libraries/versions)",0

sNoProf     db "Select or create a profile first (Profiles tab).",0
sNoLogin    db "Online mode: sign in with Microsoft first (Account tab).",0
sOffBlock   db "Offline blocked: game version 26.3 not found.",0
sLaunch     db "Launching... a console window shows the game log.",0
sFail       db "Cannot start launch.cmd (keep it next to Minesembly.exe).",0
sCreated    db "Profile created in the instances folder.",0
sFull       db "Profile limit reached (6).",0
sMsStart    db "Follow the PowerShell window, then press Refresh.",0
sNeed26     db "Offline mode needs game 26.3 in %APPDATA%\.minecraft:",0Dh,0Ah,0Dh,0Ah
            db "  assets, libraries, versions\26.3 (json + jar)",0Dh,0Ah,0Dh,0Ah
            db "Use Online mode once to download it, or add it manually.",0
sOnl        db "Online",0
sOffl       db "Offline",0

sAsm        db "Assembly",0
sJava       db "Java",0
sFab        db "Fabric",0
typeTbl     dq offset sAsm, offset sJava, offset sFab

lbHome      db "Home",0
lbProf      db "Profiles",0
lbAcc       db "Account",0
lbMs        db "     Sign in with Microsoft",0
lbPlus      db "+",0
lbFolder    db "Folder",0
lbAsm       db "Assembly",0
lbJava      db "Java",0
lbFab       db "Fabric (3rd party)",0
lbCreate    db "+ Create profile",0
lbOn        db "Online",0
lbOff       db "Offline",0
lbLogs      db "Logs",0
sNotepad    db "notepad.exe",0
sLogFile    db "logs\latest.log",0
btnLbl      dq offset lbHome, offset lbProf, offset lbAcc, offset sEmpty, offset lbMs, offset lbPlus, offset sEmpty
            dq offset lbFolder, offset lbAsm, offset lbJava, offset lbFab, offset lbCreate, offset lbOn, offset lbOff, offset lbLogs
            dq offset lbLogs, offset lbOpenFile, offset lbFolder, offset lbClear
            dq offset lbSignOut, offset lbSwitch
btnTbl      dd 280,24,352,56,1,-1
            dd 356,24,436,56,2,-1
            dd 440,24,512,56,3,-1
            dd 600,16,780,64,44,-1
            dd 790,16,1024,64,42,-1
            dd 214,28,242,56,45,-1
            dd 272,262,472,330,10,0
            dd 716,262,784,330,11,0
            dd 296,150,466,194,20,1
            dd 478,150,648,194,21,1
            dd 660,150,830,194,22,1
            dd 296,206,496,250,23,1
            dd 296,150,476,194,40,2
            dd 488,150,668,194,41,2
            dd 796,262,864,330,12,0
            dd 516,24,580,56,4,-1
            dd 700,104,830,140,13,3
            dd 840,104,930,140,14,3
            dd 940,104,1010,140,15,3
            dd 700,160,830,196,16,2
            dd 840,160,990,196,17,2

gradV       dd 0,0
            dw 0B00h,0A00h,2200h,0
            dd 1040,600
            dw 3D00h,1D00h,5E00h,0
gradM       dd 0,1

.code

; ---- Tao 1 font: ecx = chieu cao (am), edx = do dam ----
MkFont proc frame
    sub rsp,78h
    .allocstack 78h
    .endprolog
    mov eax,edx
    mov [rsp+20h],rax
    mov qword ptr [rsp+28h],0
    mov qword ptr [rsp+30h],0
    mov qword ptr [rsp+38h],0
    mov qword ptr [rsp+40h],1
    mov qword ptr [rsp+48h],0
    mov qword ptr [rsp+50h],0
    mov qword ptr [rsp+58h],5
    mov qword ptr [rsp+60h],0
    lea rax,sFace
    mov [rsp+68h],rax
    xor edx,edx
    xor r8d,r8d
    xor r9d,r9d
    call CreateFontA
    add rsp,78h
    ret
MkFont endp

MkFonts proc frame
    sub rsp,28h
    .allocstack 28h
    .endprolog
    mov ecx,-28
    mov edx,700
    call MkFont
    mov hFB,rax
    mov ecx,-20
    mov edx,700
    call MkFont
    mov hFM,rax
    mov ecx,-16
    mov edx,400
    call MkFont
    mov hFS,rax
    mov ecx,-56
    mov edx,800
    call MkFont
    mov hFX,rax
    add rsp,28h
    ret
MkFonts endp

; ---- To mau hinh chu nhat (gL,gTop,gR,gB,gCol) ----
RectFill proc frame
    push rbx
    .pushreg rbx
    sub rsp,20h
    .allocstack 20h
    .endprolog
    mov ecx,gCol
    call CreateSolidBrush
    mov rbx,rax
    mov rcx,gHdc
    lea rdx,gL
    mov r8,rbx
    call FillRect
    mov rcx,rbx
    call DeleteObject
    add rsp,20h
    pop rbx
    ret
RectFill endp

; ---- To mau hinh chu nhat bo goc (card / nut) ----
RoundFill proc frame
    push rbx
    .pushreg rbx
    sub rsp,50h
    .allocstack 50h
    .endprolog
    mov ecx,gCol
    call CreateSolidBrush
    mov rbx,rax
    mov rcx,gHdc
    mov rdx,rbx
    call SelectObject
    mov [rsp+38h],rax
    mov ecx,8
    call GetStockObject
    mov rcx,gHdc
    mov rdx,rax
    call SelectObject
    mov [rsp+40h],rax
    mov rcx,gHdc
    mov edx,gL
    mov r8d,gTop
    mov r9d,gR
    mov eax,gB
    mov [rsp+20h],rax
    mov qword ptr [rsp+28h],12
    mov qword ptr [rsp+30h],12
    call RoundRect
    mov rcx,gHdc
    mov rdx,[rsp+40h]
    call SelectObject
    mov rcx,gHdc
    mov rdx,[rsp+38h]
    call SelectObject
    mov rcx,rbx
    call DeleteObject
    add rsp,50h
    pop rbx
    ret
RoundFill endp

; ---- Ve chu tai (gX,gY) ----
DrawStr proc frame
    sub rsp,28h
    .allocstack 28h
    .endprolog
    mov rcx,gHdc
    mov edx,gTCol
    call SetTextColor
    mov rcx,gHdc
    mov edx,1
    call SetBkMode
    call Widen
    test eax,eax
    jnz dsOk
    mov eax,1
dsOk:
    dec eax
    mov rcx,gHdc
    mov edx,gX
    mov r8d,gY
    lea r9,gWide
    mov [rsp+20h],rax
    call TextOutW
    add rsp,28h
    ret
DrawStr endp

; ---- Ve chu can giua trong hinh chu nhat gL..gB ----
CenterTxt proc frame
    sub rsp,28h
    .allocstack 28h
    .endprolog
    mov rcx,gHdc
    mov edx,gTCol
    call SetTextColor
    mov rcx,gHdc
    mov edx,1
    call SetBkMode
    call Widen
    mov rcx,gHdc
    lea rdx,gWide
    mov r8d,-1
    lea r9,gL
    mov qword ptr [rsp+20h],25h
    call DrawTextW
    add rsp,28h
    ret
CenterTxt endp

; ---- Chon mau nut theo id (ecx) -> eax ----
BtnBase proc
    mov eax,COL_CARD
    cmp ecx,4
    jg bcN
    mov edx,ecx
    dec edx
    cmp edx,curTab
    jne bcPan
    mov eax,COL_SEL
    ret
bcPan:
    mov eax,COL_PANEL
    ret
bcN:
    cmp ecx,10
    je bcAcc
    cmp ecx,23
    je bcG
    cmp ecx,20
    jl bcM
    cmp ecx,22
    jg bcM
    mov edx,ecx
    sub edx,20
    cmp edx,gCreateType
    jne bcD
    jmp bcAcc
bcM:
    cmp ecx,40
    jl bcD
    cmp ecx,41
    jg bcD
    mov edx,ecx
    sub edx,40
    cmp edx,gMode
    jne bcD
bcAcc:
    mov eax,COL_ACC
    ret
bcG:
    mov eax,COL_ACC2
bcD:
    ret
BtnBase endp

BtnColor proc frame
    sub rsp,28h
    .allocstack 28h
    .endprolog
    mov [rsp+20h],ecx
    call BtnBase
    mov ecx,[rsp+20h]
    cmp ecx,gHover
    jne bwEnd
    cmp eax,COL_CARD
    je bwHov
    cmp eax,COL_PANEL
    je bwHov
    cmp eax,COL_ACC
    jne bwEnd
    mov eax,COL_ACCH
    jmp bwEnd
bwHov:
    mov eax,COL_HOVER
bwEnd:
    add rsp,28h
    ret
BtnColor endp

CheckMc proc frame
    push rbx
    .pushreg rbx
    sub rsp,20h
    .allocstack 20h
    .endprolog
    xor ebx,ebx
cmLoop:
    cmp ebx,4
    jge cmOk
    lea rdx,mcTbl
    mov rcx,[rdx+rbx*8]
    lea rdx,gCmd
    mov r8d,512
    call ExpandEnvironmentStringsA
    lea rcx,gCmd
    call GetFileAttributesA
    cmp eax,-1
    je cmNo
    inc ebx
    jmp cmLoop
cmNo:
    xor eax,eax
    jmp cmEnd
cmOk:
    mov eax,1
cmEnd:
    add rsp,20h
    pop rbx
    ret
CheckMc endp

; ---- Doc profile thu ecx: dien gName, gType; eax=1 neu co ----
GetProf proc frame
    sub rsp,48h
    .allocstack 48h
    .endprolog
    mov [rsp+30h],ecx
    mov gName,0
    mov gType,0
    test ecx,ecx
    js gpDone
    lea rcx,gKey
    lea rdx,fP
    mov r8d,[rsp+30h]
    call wsprintfA
    lea rcx,sSecProf
    lea rdx,gKey
    lea r8,sEmpty
    lea r9,gName
    mov qword ptr [rsp+20h],64
    lea rax,sIni
    mov [rsp+28h],rax
    call GetPrivateProfileStringA
    lea rcx,gKey
    lea rdx,fT
    mov r8d,[rsp+30h]
    call wsprintfA
    lea rcx,sSecProf
    lea rdx,gKey
    lea r8,sEmpty
    lea r9,gType
    mov qword ptr [rsp+20h],32
    lea rax,sIni
    mov [rsp+28h],rax
    call GetPrivateProfileStringA
gpDone:
    xor eax,eax
    cmp gName,0
    setne al
    add rsp,48h
    ret
GetProf endp

; ---- Tao profile moi (loai = gCreateType) ----
DoCreate proc frame
    sub rsp,58h
    .allocstack 58h
    .endprolog
    lea rcx,sSecProf
    lea rdx,sCount
    xor r8d,r8d
    lea r9,sIni
    call GetPrivateProfileIntA
    cmp eax,6
    jl dcOk
    STATUS sFull,COL_RED
    jmp dcEnd
dcOk:
    mov [rsp+30h],eax
    mov eax,gCreateType
    lea rdx,typeTbl
    mov rax,[rdx+rax*8]
    mov [rsp+38h],rax
    lea rcx,gName
    lea rdx,fNameFmt
    mov r8,rax
    mov r9d,[rsp+30h]
    inc r9d
    call wsprintfA
    lea rcx,sInstances
    xor edx,edx
    call CreateDirectoryA
    lea rcx,gKey
    lea rdx,fDir
    lea r8,gName
    call wsprintfA
    lea rcx,gKey
    xor edx,edx
    call CreateDirectoryA
    lea rcx,gKey
    lea rdx,fMods
    lea r8,gName
    call wsprintfA
    lea rcx,gKey
    xor edx,edx
    call CreateDirectoryA
    lea rcx,gKey
    lea rdx,fP
    mov r8d,[rsp+30h]
    call wsprintfA
    lea rcx,sSecProf
    lea rdx,gKey
    lea r8,gName
    lea r9,sIni
    call WritePrivateProfileStringA
    lea rcx,gKey
    lea rdx,fT
    mov r8d,[rsp+30h]
    call wsprintfA
    lea rcx,sSecProf
    lea rdx,gKey
    mov r8,[rsp+38h]
    lea r9,sIni
    call WritePrivateProfileStringA
    lea rcx,gBuf
    lea rdx,fInt
    mov r8d,[rsp+30h]
    inc r8d
    call wsprintfA
    lea rcx,sSecProf
    lea rdx,sCount
    lea r8,gBuf
    lea r9,sIni
    call WritePrivateProfileStringA
    mov eax,[rsp+30h]
    mov gSel,eax
    inc eax
    mov gCount,eax
    STATUS sCreated,COL_GRN
dcEnd:
    add rsp,58h
    ret
DoCreate endp

; ---- Kiem tra dieu kien roi chay launch.cmd ----
DoLaunch proc frame
    sub rsp,0D8h
    .allocstack 0D8h
    .endprolog
    mov gBusy,0
    lea rcx,sPlayMsg
    mov edx,'I'
    call LogMsg
    lea rcx,sLaunchPs
    call GetFileAttributesA
    cmp eax,-1
    jne lPsOk
    STATUS sNoScript,COL_RED
    jmp lEnd
lPsOk:
    mov ecx,gSel
    call GetProf
    test eax,eax
    jnz lHas
    STATUS sNoProf,COL_RED
    jmp lEnd
lHas:
    cmp gMode,1
    je lOff
    lea rcx,sSecSess
    lea rdx,sKeyName
    lea r8,sEmpty
    lea r9,gUser
    mov qword ptr [rsp+20h],64
    lea rax,sSession
    mov [rsp+28h],rax
    call GetPrivateProfileStringA
    cmp gUser,0
    jne lBuild
    STATUS sNoLogin,COL_RED
    jmp lEnd
lOff:
    call CheckMc
    test eax,eax
    jnz lOffOk
    mov rcx,gHwnd
    lea rdx,sNeed26
    lea r8,sTitle
    mov r9d,30h
    call MessageBoxA
    STATUS sOffBlock,COL_RED
    jmp lEnd
lOffOk:
    mov rcx,hEdit
    lea rdx,gUser
    mov r8d,32
    call GetWindowTextA
    cmp gUser,0
    jne lBuild
    lea rcx,gUser
    lea rdx,sPlayer
    call lstrcpyA
lBuild:
    lea r9,sOffl
    lea rax,sOnl
    cmp gMode,0
    cmove r9,rax
    lea rcx,gCmd
    lea rdx,fCmd
    lea r8,gType
    lea rax,gUser
    mov [rsp+20h],rax
    lea rax,gName
    mov [rsp+28h],rax
    call wsprintfA
    lea rdx,[rsp+50h]
    mov ecx,16
    xor eax,eax
lZero:
    mov [rdx],rax
    add rdx,8
    dec ecx
    jnz lZero
    mov dword ptr [rsp+50h],104
    xor ecx,ecx
    lea rdx,gCmd
    xor r8d,r8d
    xor r9d,r9d
    mov qword ptr [rsp+20h],0
    mov qword ptr [rsp+28h],08000000h
    mov qword ptr [rsp+30h],0
    mov qword ptr [rsp+38h],0
    lea rax,[rsp+50h]
    mov [rsp+40h],rax
    lea rax,[rsp+0B8h]
    mov [rsp+48h],rax
    call CreateProcessA
    test eax,eax
    jz lFail
    mov rcx,[rsp+0B8h]
    call CloseHandle
    mov rcx,[rsp+0C0h]
    call CloseHandle
    lea rcx,sSect
    lea rdx,sMsg
    lea r8,sStarting
    lea r9,sStatusIni
    call WritePrivateProfileStringA
    mov gBusy,1
    jmp lEnd
lFail:
    STATUS sFail,COL_RED
lEnd:
    add rsp,0D8h
    ret
DoLaunch endp

; ---- Xu ly hanh dong theo id nut (ecx) ----
Action proc frame
    sub rsp,38h
    .allocstack 38h
    .endprolog
    cmp ecx,4
    jle aTab
    cmp ecx,10
    je aLaunch
    cmp ecx,11
    je aFolder
    cmp ecx,12
    je aLogsTab
    cmp ecx,13
    je aLogOpen
    cmp ecx,14
    je aLogDir
    cmp ecx,15
    je aLogClr
    cmp ecx,16
    je aSignOut
    cmp ecx,17
    je aSwitch
    cmp ecx,23
    je aCreate
    cmp ecx,22
    jle aType
    cmp ecx,41
    jle aMode
    cmp ecx,42
    je aMs
    cmp ecx,44
    je aToggle
    cmp ecx,45
    je aPlus
    cmp ecx,100
    jge aRow
    jmp aEnd
aTab:
    lea eax,[rcx-1]
    mov curTab,eax
    xor edx,edx
    cmp eax,2
    jne aTab1
    mov edx,5
aTab1:
    mov rcx,hEdit
    call ShowWindow
    mov gStatus,0
    jmp aEnd
aLaunch:
    call DoLaunch
    jmp aEnd
aCreate:
    call DoCreate
    jmp aEnd
aType:
    lea eax,[rcx-20]
    mov gCreateType,eax
    jmp aEnd
aMode:
    lea eax,[rcx-40]
    mov gMode,eax
    mov gStatus,0
    mov gBusy,0
    jmp aEnd
aRow:
    lea eax,[rcx-100]
    mov gSel,eax
    jmp aEnd
aMs:
    xor ecx,ecx
    lea rdx,sOpen
    lea r8,sPS
    lea r9,sPSArgs
    mov qword ptr [rsp+20h],0
    mov qword ptr [rsp+28h],0
    call ShellExecuteA
    lea rcx,sStartLogin
    mov edx,'I'
    call LogMsg
    lea rcx,sSect
    lea rdx,sMsg
    lea r8,sStartLogin
    lea r9,sStatusIni
    call WritePrivateProfileStringA
    mov gBusy,1
aPlus:
    mov ecx,2
    jmp aTab
aToggle:
    mov eax,gMode
    xor eax,1
    mov gMode,eax
    mov gBusy,0
    jmp aEnd
aLogsTab:
    mov ecx,4
    jmp aTab
aLogOpen:
    xor ecx,ecx
    lea rdx,sOpen
    lea r8,sNotepad
    lea r9,sLogFile
    mov qword ptr [rsp+20h],0
    mov qword ptr [rsp+28h],5
    call ShellExecuteA
    jmp aEnd
aLogDir:
    xor ecx,ecx
    lea rdx,sOpen
    lea r8,sLogsDir
    xor r9d,r9d
    mov qword ptr [rsp+20h],0
    mov qword ptr [rsp+28h],5
    call ShellExecuteA
    jmp aEnd
aLogClr:
    lea rcx,sLogPath
    call DeleteFileA
    jmp aEnd
aSignOut:
    lea rcx,sSession
    call DeleteFileA
    lea rcx,sAccFile
    call DeleteFileA
    mov gUser,0
    STATUS sSignedOut,COL_ACC2
    jmp aEnd
aSwitch:
    lea rcx,sAccFile
    call DeleteFileA
    jmp aMs
aFolder:
    lea rcx,sMcRoot
    lea rdx,gCmd
    mov r8d,512
    call ExpandEnvironmentStringsA
    lea rcx,gCmd
    xor edx,edx
    call CreateDirectoryA
    xor ecx,ecx
    lea rdx,sOpen
    lea r8,gCmd
    xor r9d,r9d
    mov qword ptr [rsp+20h],0
    mov qword ptr [rsp+28h],5
    call ShellExecuteA
aEnd:
    add rsp,38h
    ret
Action endp

; ---- Hit test: ecx=x, edx=y -> eax=id (0 neu khong trung) ----
HitTest proc
    xor r8d,r8d
htLoop:
    cmp r8d,BTN_COUNT
    jge htRows
    imul eax,r8d,24
    lea r9,btnTbl
    add r9,rax
    mov eax,[r9+20]
    cmp eax,-1
    je htChk
    cmp eax,curTab
    jne htNext
htChk:
    cmp ecx,[r9]
    jl htNext
    cmp ecx,[r9+8]
    jge htNext
    cmp edx,[r9+4]
    jl htNext
    cmp edx,[r9+12]
    jge htNext
    mov eax,[r9+16]
    ret
htNext:
    inc r8d
    jmp htLoop
htRows:
    cmp ecx,28
    jl htNone
    cmp ecx,244
    jge htNone
    xor r8d,r8d
htRl:
    cmp r8d,gCount
    jge htNone
    imul eax,r8d,64
    add eax,76
    cmp edx,eax
    jl htRn
    add eax,56
    cmp edx,eax
    jge htRn
    lea eax,[r8+100]
    ret
htRn:
    inc r8d
    jmp htRl
htNone:
    xor eax,eax
    ret
HitTest endp

; ---- Ve toan bo giao dien vao gHdc ----
WrapTxt proc frame
    sub rsp,28h
    .allocstack 28h
    .endprolog
    mov rcx,gHdc
    mov edx,gTCol
    call SetTextColor
    mov rcx,gHdc
    mov edx,1
    call SetBkMode
    call Widen
    mov rcx,gHdc
    lea rdx,gWide
    mov r8d,-1
    lea r9,gL
    mov qword ptr [rsp+20h],10h
    call DrawTextW
    add rsp,28h
    ret
WrapTxt endp

DrawAll proc frame
    push rbx
    .pushreg rbx
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,50h
    .allocstack 50h
    .endprolog

    xor r12d,r12d
dGr:
    cmp r12d,60
    jge dGrEnd
    imul eax,r12d,50
    cdq
    mov ecx,59
    idiv ecx
    add eax,0Bh
    mov r13d,eax
    imul eax,r12d,19
    cdq
    idiv ecx
    add eax,0Ah
    shl eax,8
    or r13d,eax
    imul eax,r12d,60
    cdq
    idiv ecx
    add eax,22h
    shl eax,16
    or r13d,eax
    imul eax,r12d,10
    mov gTop,eax
    add eax,10
    mov gB,eax
    mov gL,0
    mov gR,1040
    mov gCol,r13d
    call RectFill
    inc r12d
    jmp dGr
dGrEnd:

    lea rcx,sSecProf
    lea rdx,sCount
    xor r8d,r8d
    lea r9,sIni
    call GetPrivateProfileIntA
    mov gCount,eax

    SETRC 16,16,256,584,COL_SIDE
    call RoundFill
    SETFONT hFM
    TXT 36,32,COL_TEXT,sInst
    SETFONT hFS
    TXT 36,470,COL_ACC2,sIdea
    TXT 36,494,COL_TEXT,sDev
    TXT 36,520,COL_MUTED,sVer
    TXT 272,573,COL_MUTED,sDisc

    xor r12d,r12d
dRow:
    cmp r12d,gCount
    jge dRowEnd
    imul r13d,r12d,64
    add r13d,76
    mov gTop,r13d
    lea eax,[r13+56]
    mov gB,eax
    mov gL,28
    mov gR,244
    mov eax,COL_SIDE
    lea edx,[r12+100]
    cmp edx,gHover
    jne dRa
    mov eax,COL_HOVER
dRa:
    cmp r12d,gSel
    jne dRb
    mov eax,COL_SEL
dRb:
    mov gCol,eax
    call RoundFill
    mov ecx,r12d
    call GetProf
    movzx edx,byte ptr gType
    mov eax,COL_ACC
    lea rcx,sLA
    cmp dl,'J'
    jne dI1
    mov eax,COL_GRN
    lea rcx,sLJ
dI1:
    cmp dl,'F'
    jne dI2
    mov eax,COL_TAN
    lea rcx,sLF
dI2:
    mov gCol,eax
    mov gStr,rcx
    mov gL,36
    mov gR,76
    lea eax,[r13+8]
    mov gTop,eax
    add eax,40
    mov gB,eax
    call RoundFill
    mov gTCol,COL_TEXT
    SETFONT hFM
    call CenterTxt
    lea rax,gName
    mov gStr,rax
    mov gX,88
    lea eax,[r13+8]
    mov gY,eax
    mov gTCol,COL_TEXT
    call DrawStr
    SETFONT hFS
    lea rcx,gBuf
    lea rdx,fRowSub
    lea r8,gType
    call wsprintfA
    lea rax,gBuf
    mov gStr,rax
    mov gX,88
    lea eax,[r13+34]
    mov gY,eax
    mov gTCol,COL_MUTED
    call DrawStr
    inc r12d
    jmp dRow
dRowEnd:

    SETRC 272,16,588,64,COL_PANEL
    call RoundFill
    cmp curTab,0
    jne dCardBig
    SETRC 272,400,1024,568,COL_PANEL
    call RoundFill
    jmp dCardDone
dCardBig:
    SETRC 272,88,1024,568,COL_PANEL
    call RoundFill
dCardDone:

    SETFONT hFS
    xor r12d,r12d
dBtn:
    cmp r12d,BTN_COUNT
    jge dBtnEnd
    imul eax,r12d,24
    lea rdx,btnTbl
    lea r13,[rdx+rax]
    mov eax,[r13+20]
    cmp eax,-1
    je dVis
    cmp eax,curTab
    jne dNext
dVis:
    mov eax,[r13]
    mov gL,eax
    mov eax,[r13+4]
    mov gTop,eax
    mov eax,[r13+8]
    mov gR,eax
    mov eax,[r13+12]
    mov gB,eax
    mov ecx,[r13+16]
    call BtnColor
    mov gCol,eax
    call RoundFill
    mov gTCol,COL_TEXT
    cmp gCol,COL_ACC2
    jne dTxt
    mov gTCol,COL_BG
dTxt:
    lea rdx,btnLbl
    mov rax,[rdx+r12*8]
    mov gStr,rax
    call CenterTxt
dNext:
    inc r12d
    jmp dBtn
dBtnEnd:

    SETRC 806,28,815,37,02250F2h
    call RectFill
    SETRC 817,28,826,37,000BA7Fh
    call RectFill
    SETRC 806,39,815,48,0EFA400h
    call RectFill
    SETRC 817,39,826,48,000B9FFh
    call RectFill

    SETRC 608,24,636,56,COL_SEL
    call RoundFill
    cmp gMode,1
    je dPoName
    lea rcx,sSecSess
    lea rdx,sKeyName
    lea r8,sEmpty
    lea r9,gUser
    mov qword ptr [rsp+20h],64
    lea rax,sSession
    mov [rsp+28h],rax
    call GetPrivateProfileStringA
    cmp gUser,0
    jne dPn
    lea rcx,gUser
    lea rdx,sNotSigned
    call lstrcpyA
    jmp dPn
dPoName:
    mov rcx,hEdit
    lea rdx,gUser
    mov r8d,32
    call GetWindowTextA
    cmp gUser,0
    jne dPn
    lea rcx,gUser
    lea rdx,sPlayer
    call lstrcpyA
dPn:
    SETFONT hFM
    SETRC 646,20,672,46,COL_CARD
    call Avatar
    SETFONT hFS
    lea rax,gUser
    mov gStr,rax
    TXTAT 680,22,COL_TEXT
    lea rax,sOffl
    lea rdx,sOnl
    cmp gMode,0
    cmove rax,rdx
    mov gStr,rax
    TXTAT 680,40,COL_MUTED

    cmp curTab,0
    jne dT1
    mov ecx,gSel
    call GetProf
    mov ebx,eax
    call CheckMc
    lea r13,sInstalled
    test eax,eax
    jnz dS2
    lea r13,sMissing
    cmp gMode,0
    jne dS2
    lea r13,sDlLaunch
dS2:
    test ebx,ebx
    jz dN0
    SETRC 272,92,372,124,COL_PANEL
    call RoundFill
    lea rax,gType
    mov gStr,rax
    TXTAT 288,99,COL_ACC2
    TXT 384,99,COL_MUTED,sGameName
    SETFONT hFX
    lea rax,gName
    mov gStr,rax
    TXTAT 272,132,COL_TEXT
    SETFONT hFS
    lea r8,sOffl
    lea rdx,sOnl
    cmp gMode,0
    cmove r8,rdx
    lea rcx,gBuf
    lea rdx,fSubFmt
    lea r9,gUser
    mov [rsp+20h],r13
    call wsprintfA
    lea rax,gBuf
    mov gStr,rax
    TXTAT 272,228,COL_MUTED
    jmp dHero
dN0:
    SETFONT hFX
    TXT 272,132,COL_TEXT,sNoProfTitle
    SETFONT hFS
    TXT 272,228,COL_MUTED,sNoProfHint
dHero:
    SETRC 272,262,472,330,COL_ACC
    SETFONT hFM
    mov gTCol,COL_TEXT
    lea rax,sPlay
    mov gStr,rax
    call CenterTxt
    SETRC 484,262,704,330,COL_CARD
    call RoundFill
    SETFONT hFS
    TXT 504,274,COL_MUTED,sVersion
    SETFONT hFM
    TXT 504,296,COL_TEXT,sRelease
    SETFONT hFM
    TXT 296,414,COL_TEXT,sOverview
    SETFONT hFS
    SETRC 296,448,484,548,COL_CARD
    call RoundFill
    SETRC 496,448,684,548,COL_CARD
    call RoundFill
    SETRC 696,448,1000,548,COL_CARD
    call RoundFill
    TXT 312,460,COL_MUTED,sCProf
    TXT 512,460,COL_MUTED,sCAcc
    TXT 712,460,COL_MUTED,sCGame
    cmp gName,0
    je dC0
    lea rax,gName
    mov gStr,rax
    TXTAT 312,486,COL_TEXT
    lea rax,gType
    mov gStr,rax
    TXTAT 312,514,COL_ACC2
    jmp dC1
dC0:
    TXT 312,486,COL_RED,sNone
dC1:
    lea rax,gUser
    mov gStr,rax
    TXTAT 512,486,COL_TEXT
    lea rax,sOffl
    lea rdx,sOnl
    cmp gMode,0
    cmove rax,rdx
    mov gStr,rax
    TXTAT 512,514,COL_ACC2
    TXT 712,486,COL_TEXT,sGameName
    mov gStr,r13
    TXTAT 712,514,COL_ACC2
    jmp dStatus

dT1:
    cmp curTab,1
    jne dTx
    SETFONT hFM
    TXT 296,108,COL_TEXT,sCreateH
    SETFONT hFS
    TXT 296,270,COL_MUTED,sTy1
    TXT 296,296,COL_MUTED,sTy2
    TXT 296,322,COL_MUTED,sTy3
    TXT 296,372,COL_MUTED,sTy4
    jmp dStatus

dTx:
    cmp curTab,3
    jne dT2
    SETFONT hFM
    TXT 296,108,COL_TEXT,sLogsH
    SETFONT hFS
    SETRC 296,148,1000,552,COL_BG
    call RoundFill
    call ReadLogTail
    lea rbx,gLog
    xor r12d,r12d
    cmp gLogOff,0
    je dLn
dSkip:
    movzx eax,byte ptr [rbx]
    test al,al
    jz dLdone
    inc rbx
    cmp al,10
    jne dSkip
dLn:
    cmp byte ptr [rbx],0
    je dLdone
    mov eax,r12d
    and eax,15
    lea rdx,gLines
    mov [rdx+rax*8],rbx
    inc r12d
dLe:
    movzx eax,byte ptr [rbx]
    test al,al
    jz dLdone
    inc rbx
    cmp al,10
    je dLn1
    cmp al,13
    jne dLe
    mov byte ptr [rbx-1],0
    jmp dLe
dLn1:
    mov byte ptr [rbx-1],0
    jmp dLn
dLdone:
    test r12d,r12d
    jnz dLhas
    TXT 308,158,COL_MUTED,sNoLog
    jmp dStatus
dLhas:
    mov eax,r12d
    cmp eax,15
    jle dLn15
    mov eax,15
dLn15:
    mov [rsp+34h],eax
    mov edx,r12d
    sub edx,eax
    mov [rsp+30h],edx
    xor r13d,r13d
dLdraw:
    cmp r13d,[rsp+34h]
    jge dStatus
    mov eax,[rsp+30h]
    add eax,r13d
    and eax,15
    lea rdx,gLines
    mov rcx,[rdx+rax*8]
    xor edx,edx
dTr:
    cmp edx,90
    jge dTrCut
    cmp byte ptr [rcx+rdx],0
    je dTrDone
    inc edx
    jmp dTr
dTrCut:
    mov byte ptr [rcx+90],0
dTrDone:
    movzx eax,byte ptr [rcx+12]
    mov edx,COL_TEXT
    cmp al,'E'
    jne dLc1
    mov edx,COL_RED
dLc1:
    cmp al,'W'
    jne dLc2
    mov edx,COL_TAN
dLc2:
    mov gStr,rcx
    mov gTCol,edx
    mov gX,308
    imul eax,r13d,25
    add eax,158
    mov gY,eax
    call DrawStr
    inc r13d
    jmp dLdraw

dT2:
    SETFONT hFM
    TXT 296,108,COL_TEXT,sAccH
    SETFONT hFS
    lea rcx,sSecSess
    lea rdx,sKeyName
    lea r8,sEmpty
    lea r9,gMsg
    mov qword ptr [rsp+20h],64
    lea rax,sSession
    mov [rsp+28h],rax
    call GetPrivateProfileStringA
    SETFONT hFM
    SETRC 296,150,344,198,COL_CARD
    call Avatar
    SETFONT hFS
    cmp gMsg,0
    je dMsOff
    lea rcx,gBuf
    lea rdx,fMsOn
    lea r8,gMsg
    call wsprintfA
    lea rax,gBuf
    mov gStr,rax
    TXTAT 360,165,COL_GRN
    jmp dMsDone
dMsOff:
    TXT 360,165,COL_RED,sMsOff
dMsDone:
    lea rcx,sSect
    lea rdx,sOwns
    mov r8d,1
    lea r9,sSession
    call GetPrivateProfileIntA
    test eax,eax
    jnz dOwnOk
    TXT 296,246,COL_ACC2,sDemoNote
dOwnOk:
    TXT 296,270,COL_MUTED,sOffName
    call CheckMc
    test eax,eax
    jz d26no
    TXT 296,350,COL_GRN,s26ok
    jmp d26d
d26no:
    TXT 296,350,COL_RED,s26no
d26d:
    TXT 296,410,COL_MUTED,sHint1
    TXT 296,432,COL_MUTED,sHint2

dStatus:
    mov eax,338
    cmp curTab,0
    je dSy
    mov eax,556
dSy:
    mov [rsp+34h],eax
    cmp gBusy,0
    je dNoBusy
    lea rcx,sSect
    lea rdx,sMsg
    lea r8,sEmpty
    lea r9,gMsg
    mov qword ptr [rsp+20h],200
    lea rax,sStatusIni
    mov [rsp+28h],rax
    call GetPrivateProfileStringA
    cmp curTab,0
    jne dNp
    lea rcx,sSect
    lea rdx,sPct
    mov r8d,-1
    lea r9,sStatusIni
    call GetPrivateProfileIntA
    cmp eax,0
    jl dNp
    cmp eax,100
    jle dPv
    mov eax,100
dPv:
    mov [rsp+30h],eax
    mov gL,272
    mov eax,[rsp+34h]
    mov gTop,eax
    mov gR,920
    add eax,10
    mov gB,eax
    mov gCol,COL_CARD
    call RoundFill
    mov eax,[rsp+30h]
    imul eax,648
    cdq
    mov ecx,100
    idiv ecx
    add eax,272
    mov gR,eax
    mov gCol,COL_ACC
    call RoundFill
    mov eax,[rsp+34h]
    add eax,20
    mov [rsp+34h],eax
dNp:
    lea rax,gMsg
    mov gStr,rax
    mov edx,COL_ACC2
    movzx eax,byte ptr gMsg
    cmp al,'E'
    jne dB1
    mov edx,COL_RED
dB1:
    cmp al,'D'
    jne dB2
    mov edx,COL_GRN
dB2:
    mov gTCol,edx
    mov gL,272
    mov eax,[rsp+34h]
    mov gTop,eax
    mov gR,920
    add eax,60
    mov gB,eax
    call WrapTxt
    jmp dEnd
dNoBusy:
    cmp gStatus,0
    je dEnd
    mov rax,gStatus
    mov gStr,rax
    mov eax,gStatCol
    mov gTCol,eax
    mov gL,272
    mov eax,[rsp+34h]
    mov gTop,eax
    mov gR,920
    add eax,60
    mov gB,eax
    call WrapTxt
dEnd:
    cmp gNotice,0
    je dEnd2
    SETRC 272,136,768,464,COL_ACC
    call RoundFill
    SETRC 276,140,764,460,COL_PANEL
    call RoundFill
    SETFONT hFM
    TXTL 300,160,COL_TEXT,sNtTitle,sNtTitleV
    SETFONT hFS
    TXTL 300,204,COL_MUTED,sNt0,sNt0V
    TXTL 300,240,COL_TEXT,sNt1,sNt1V
    TXTL 300,266,COL_MUTED,sNt1b,sNt1bV
    TXTL 300,302,COL_TEXT,sNt2,sNt2V
    TXTL 300,328,COL_MUTED,sNt2b,sNt2bV
    SETRC 300,352,390,384,COL_CARD
    cmp gLang,0
    jne dLg1
    mov gCol,COL_ACC
dLg1:
    call RoundFill
    mov gTCol,COL_TEXT
    lea rax,sLangEn
    mov gStr,rax
    call CenterTxt
    SETRC 398,352,500,384,COL_CARD
    cmp gLang,1
    jne dLg2
    mov gCol,COL_ACC
dLg2:
    call RoundFill
    mov gTCol,COL_TEXT
    lea rax,sLangVi
    mov gStr,rax
    call CenterTxt
    SETRC 300,396,320,416,COL_CARD
    call RoundFill
    cmp gHideChk,0
    je dNoChk
    SETRC 304,400,316,412,COL_ACC2
    call RoundFill
dNoChk:
    TXTL 330,396,COL_TEXT,sNtChk,sNtChkV
    SETRC 620,388,740,432,COL_ACC
    call RoundFill
    mov gTCol,COL_TEXT
    lea rax,sOk
    mov gStr,rax
    call CenterTxt
dEnd2:
    add rsp,50h
    pop r13
    pop r12
    pop rbx
    ret
DrawAll endp

Avatar proc frame
    sub rsp,38h
    .allocstack 38h
    .endprolog
    mov r9d,gB
    mov r8d,gR
    mov edx,gTop
    mov ecx,gL
    mov eax,gCol
    mov gCol,COL_ACC
    call RoundFill
    mov gCol,eax
    movzx eax,byte ptr gUser
    test al,al
    jnz avHave
    mov al,'?'
avHave:
    and eax,0DFh
    mov gKey,al
    mov byte ptr [gKey+1],0
    mov eax,gL
    add eax,gR
    sar eax,1
    sub eax,7
    mov gX,eax
    mov eax,gTop
    add eax,gB
    sar eax,1
    sub eax,10
    mov gY,eax
    mov gTCol,COL_TEXT
    lea rax,gKey
    mov gStr,rax
    call DrawStr
    add rsp,38h
    ret
Avatar endp

; ---- Window procedure ----
WndProc proc frame
    sub rsp,0E8h
    .allocstack 0E8h
    .endprolog
    mov [rsp+0F0h],rcx
    mov [rsp+0F8h],rdx
    mov [rsp+100h],r8
    mov [rsp+108h],r9
    cmp edx,1
    je wmCreate
    cmp edx,5
    je wmSize
    cmp edx,0Fh
    je wmPaint
    cmp edx,201h
    je wmClick
    cmp edx,200h
    je wmMove
    cmp edx,113h
    je wmTimer
    cmp edx,14h
    je wmErase
    cmp edx,133h
    je wmCtl
    cmp edx,2
    je wmDestroy
    jmp wmDef

wmCreate:
    mov rax,[rsp+0F0h]
    mov gHwnd,rax
    call MkFonts
    mov ecx,COL_CARD
    call CreateSolidBrush
    mov hBrCard,rax
    xor ecx,ecx
    lea rdx,sEdit
    lea r8,sPlayer
    mov r9d,40800080h
    mov qword ptr [rsp+20h],296
    mov qword ptr [rsp+28h],296
    mov qword ptr [rsp+30h],260
    mov qword ptr [rsp+38h],30
    mov rax,gHwnd
    mov [rsp+40h],rax
    mov qword ptr [rsp+48h],1001
    mov rax,hInst
    mov [rsp+50h],rax
    mov qword ptr [rsp+58h],0
    call CreateWindowExA
    mov hEdit,rax
    mov rcx,rax
    mov edx,30h
    mov r8,hFS
    mov r9d,1
    call SendMessageA
    mov rcx,gHwnd
    mov edx,1
    mov r8d,500
    xor r9d,r9d
    call SetTimer
    call Layout
    xor eax,eax
    jmp wndRet

wmPaint:
    call Layout
    mov rcx,[rsp+0F0h]
    lea rdx,[rsp+60h]
    call BeginPaint
    mov [rsp+0B0h],rax
    mov rcx,rax
    call CreateCompatibleDC
    mov [rsp+0B8h],rax
    mov rcx,[rsp+0B0h]
    mov edx,1040
    mov r8d,600
    call CreateCompatibleBitmap
    mov [rsp+0C0h],rax
    mov rcx,[rsp+0B8h]
    mov rdx,rax
    call SelectObject
    mov [rsp+0C8h],rax
    mov rax,[rsp+0B8h]
    mov gHdc,rax
    call DrawAll
    mov rax,[rsp+0B0h]
    mov gHdc,rax
    mov gCol,COL_BG
    mov gL,0
    mov gTop,0
    mov eax,gOx
    mov gR,eax
    mov eax,gCh
    mov gB,eax
    call RectFill
    mov eax,gOx
    add eax,gVw
    mov gL,eax
    mov eax,gCw
    mov gR,eax
    mov gTop,0
    mov eax,gCh
    mov gB,eax
    call RectFill
    mov eax,gOx
    mov gL,eax
    add eax,gVw
    mov gR,eax
    mov gTop,0
    mov eax,gOy
    mov gB,eax
    call RectFill
    mov eax,gOx
    mov gL,eax
    add eax,gVw
    mov gR,eax
    mov eax,gOy
    add eax,gVh
    mov gTop,eax
    mov eax,gCh
    mov gB,eax
    call RectFill
    mov rcx,[rsp+0B0h]
    mov edx,4
    call SetStretchBltMode
    mov rcx,[rsp+0B0h]
    xor edx,edx
    xor r8d,r8d
    xor r9d,r9d
    call SetBrushOrgEx
    mov rcx,[rsp+0B0h]
    mov edx,gOx
    mov r8d,gOy
    mov r9d,gVw
    mov eax,gVh
    mov [rsp+20h],rax
    mov rax,[rsp+0B8h]
    mov [rsp+28h],rax
    mov qword ptr [rsp+30h],0
    mov qword ptr [rsp+38h],0
    mov qword ptr [rsp+40h],1040
    mov qword ptr [rsp+48h],600
    mov qword ptr [rsp+50h],0CC0020h
    call StretchBlt
    mov rcx,[rsp+0B8h]
    mov rdx,[rsp+0C8h]
    call SelectObject
    mov rcx,[rsp+0C0h]
    call DeleteObject
    mov rcx,[rsp+0B8h]
    call DeleteDC
    mov rcx,[rsp+0F0h]
    lea rdx,[rsp+60h]
    call EndPaint
    xor eax,eax
    jmp wndRet

wmClick:
    mov rax,[rsp+108h]
    movzx ecx,ax
    shr rax,16
    movzx edx,ax
    call ToLogical
    cmp gNotice,0
    je wmClkNorm
    cmp ecx,620
    jl wmNtChk
    cmp ecx,740
    jge wmNtChk
    cmp edx,388
    jl wmNtChk
    cmp edx,432
    jge wmNtChk
    cmp gHideChk,0
    je wmNtClose
    lea rcx,sApp
    lea rdx,sHideKey
    lea r8,sOne
    lea r9,sSettings
    call WritePrivateProfileStringA
wmNtClose:
    mov gNotice,0
    jmp wmNtInv
wmNtChk:
    cmp edx,352
    jl wmNtCb
    cmp edx,384
    jge wmNtCb
    cmp ecx,300
    jl wmNtCb
    cmp ecx,390
    jl wmNtEn
    cmp ecx,398
    jl wmClkEnd
    cmp ecx,500
    jge wmClkEnd
    mov gLang,1
    jmp wmNtLg
wmNtEn:
    mov gLang,0
wmNtLg:
    mov eax,gLang
    add eax,30h
    lea r8,gKey
    mov [r8],al
    mov byte ptr [r8+1],0
    lea rcx,sApp
    lea rdx,sLangKey
    lea r9,sSettings
    call WritePrivateProfileStringA
    jmp wmNtInv
wmNtCb:
    cmp ecx,300
    jl wmClkEnd
    cmp ecx,500
    jge wmClkEnd
    cmp edx,392
    jl wmClkEnd
    cmp edx,420
    jge wmClkEnd
    xor gHideChk,1
wmNtInv:
    mov rcx,[rsp+0F0h]
    xor edx,edx
    xor r8d,r8d
    call InvalidateRect
    jmp wmClkEnd
wmClkNorm:
    call HitTest
    test eax,eax
    jz wmClkEnd
    mov ecx,eax
    call Action
    mov rcx,[rsp+0F0h]
    xor edx,edx
    xor r8d,r8d
    call InvalidateRect
wmClkEnd:
    xor eax,eax
    jmp wndRet

wmMove:
    mov rax,[rsp+108h]
    movzx ecx,ax
    shr rax,16
    movzx edx,ax
    call ToLogical
    call HitTest
    cmp eax,gHover
    je wmMvEnd
    mov gHover,eax
    mov rcx,[rsp+0F0h]
    xor edx,edx
    xor r8d,r8d
    call InvalidateRect
wmMvEnd:
    xor eax,eax
    jmp wndRet

wmSize:
    call Layout
    mov rcx,[rsp+0F0h]
    xor edx,edx
    xor r8d,r8d
    call InvalidateRect
    xor eax,eax
    jmp wndRet

wmTimer:
    cmp gBusy,0
    je wmTmEnd
    mov rcx,[rsp+0F0h]
    xor edx,edx
    xor r8d,r8d
    call InvalidateRect
wmTmEnd:
    xor eax,eax
    jmp wndRet

wmErase:
    mov eax,1
    jmp wndRet

wmCtl:
    mov rcx,[rsp+100h]
    mov edx,COL_TEXT
    call SetTextColor
    mov rcx,[rsp+100h]
    mov edx,COL_CARD
    call SetBkColor
    mov rax,hBrCard
    jmp wndRet

wmDestroy:
    xor ecx,ecx
    call PostQuitMessage
    xor eax,eax
    jmp wndRet

wmDef:
    mov rcx,[rsp+0F0h]
    mov rdx,[rsp+0F8h]
    mov r8,[rsp+100h]
    mov r9,[rsp+108h]
    call DefWindowProcA
wndRet:
    add rsp,0E8h
    ret
WndProc endp

CopyLocal proc frame
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,28h
    .allocstack 28h
    .endprolog
    xor ecx,ecx
    lea rdx,gCmd
    mov r8d,400
    call GetModuleFileNameA
    lea rbx,gCmd
    add rbx,rax
cpBack:
    cmp byte ptr [rbx-1],'\'
    je cpGo
    dec rbx
    jmp cpBack
cpGo:
    xor esi,esi
cpLoop:
    cmp esi,4
    jge cpEnd
    lea rdx,scriptTbl
    mov rdx,[rdx+rsi*8]
    mov rcx,rbx
    call lstrcpyA
    lea rcx,gCmd
    lea rdx,scriptTbl
    mov rdx,[rdx+rsi*8]
    xor r8d,r8d
    call CopyFileA
    inc esi
    jmp cpLoop
cpEnd:
    add rsp,28h
    pop rsi
    pop rbx
    ret
CopyLocal endp

FirstRun proc frame
    sub rsp,0D8h
    .allocstack 0D8h
    .endprolog
    call CopyLocal
    lea rcx,sLaunchPs
    call GetFileAttributesA
    cmp eax,-1
    jne frEnd
    call CopyLocal
    lea rcx,sLaunchPs
    call GetFileAttributesA
    cmp eax,-1
    jne frEnd
    lea rcx,gBuf
    lea rdx,fBootUrl
    lea r8,sRepoBase
    call wsprintfA
    xor ecx,ecx
    lea rdx,gBuf
    lea r8,sBootFile
    xor r9d,r9d
    mov qword ptr [rsp+20h],0
    call URLDownloadToFileA
    test eax,eax
    jnz frFail
    lea rcx,gCmd
    lea rdx,fBootCmd
    lea r8,sRepoBase
    call wsprintfA
    lea rdx,[rsp+50h]
    mov ecx,16
    xor eax,eax
frZ:
    mov [rdx],rax
    add rdx,8
    dec ecx
    jnz frZ
    mov dword ptr [rsp+50h],104
    xor ecx,ecx
    lea rdx,gCmd
    xor r8d,r8d
    xor r9d,r9d
    mov qword ptr [rsp+20h],0
    mov qword ptr [rsp+28h],08000000h
    mov qword ptr [rsp+30h],0
    mov qword ptr [rsp+38h],0
    lea rax,[rsp+50h]
    mov [rsp+40h],rax
    lea rax,[rsp+0B8h]
    mov [rsp+48h],rax
    call CreateProcessA
    test eax,eax
    jz frFail
    mov rcx,[rsp+0B8h]
    call CloseHandle
    mov rcx,[rsp+0C0h]
    call CloseHandle
    lea rcx,sSect
    lea rdx,sMsg
    lea r8,sBootStart
    lea r9,sStatusIni
    call WritePrivateProfileStringA
    mov gBusy,1
    jmp frEnd
frFail:
    STATUS sBootFail,COL_RED
frEnd:
    add rsp,0D8h
    ret
FirstRun endp

ReadLogTail proc frame
    push rbx
    .pushreg rbx
    sub rsp,60h
    .allocstack 60h
    .endprolog
    mov gLogOff,0
    mov gLog,0
    lea rcx,sLogPath
    mov edx,80000000h
    mov r8d,3
    xor r9d,r9d
    mov qword ptr [rsp+20h],3
    mov qword ptr [rsp+28h],80h
    mov qword ptr [rsp+30h],0
    call CreateFileA
    cmp rax,-1
    je rlEnd
    mov rbx,rax
    mov rcx,rbx
    xor edx,edx
    call GetFileSize
    xor edx,edx
    cmp eax,4000
    jbe rlRd
    lea edx,[rax-4000]
    mov gLogOff,1
rlRd:
    mov rcx,rbx
    xor r8d,r8d
    xor r9d,r9d
    call SetFilePointer
    mov rcx,rbx
    lea rdx,gLog
    mov r8d,4000
    lea r9,[rsp+44h]
    mov qword ptr [rsp+20h],0
    call ReadFile
    mov eax,[rsp+44h]
    lea rdx,gLog
    mov byte ptr [rdx+rax],0
    mov rcx,rbx
    call CloseHandle
rlEnd:
    add rsp,60h
    pop rbx
    ret
ReadLogTail endp

LogMsg proc frame
    push rbx
    .pushreg rbx
    sub rsp,70h
    .allocstack 70h
    .endprolog
    mov rbx,rcx
    mov [rsp+68h],edx
    lea rcx,[rsp+48h]
    call GetLocalTime
    movzx r8d,word ptr [rsp+50h]
    movzx r9d,word ptr [rsp+52h]
    movzx eax,word ptr [rsp+54h]
    mov [rsp+20h],rax
    mov eax,[rsp+68h]
    mov [rsp+28h],rax
    mov [rsp+30h],rbx
    lea rcx,gLogLn
    lea rdx,fLogLn
    call wsprintfA
    mov [rsp+60h],eax
    lea rcx,sLogPath
    mov edx,4
    mov r8d,3
    xor r9d,r9d
    mov qword ptr [rsp+20h],4
    mov qword ptr [rsp+28h],80h
    mov qword ptr [rsp+30h],0
    call CreateFileA
    cmp rax,-1
    je lgEnd
    mov rbx,rax
    mov rcx,rbx
    lea rdx,gLogLn
    mov r8d,[rsp+60h]
    lea r9,[rsp+58h]
    mov qword ptr [rsp+20h],0
    call WriteFile
    mov rcx,rbx
    call CloseHandle
lgEnd:
    add rsp,70h
    pop rbx
    ret
LogMsg endp

ToLogical proc
    mov r8d,edx
    mov eax,ecx
    sub eax,gOx
    imul eax,1040
    cdq
    idiv dword ptr gVw
    mov r9d,eax
    mov eax,r8d
    sub eax,gOy
    imul eax,600
    cdq
    idiv dword ptr gVh
    mov edx,eax
    mov ecx,r9d
    ret
ToLogical endp

Layout proc frame
    push rbx
    .pushreg rbx
    sub rsp,70h
    .allocstack 70h
    .endprolog
    mov eax,gCw
    mov [rsp+50h],eax
    mov eax,gCh
    mov [rsp+54h],eax
    mov rcx,gHwnd
    lea rdx,[rsp+30h]
    call GetClientRect
    mov eax,[rsp+38h]
    cmp eax,1
    jge lyW
    mov eax,1
lyW:
    mov gCw,eax
    mov eax,[rsp+3Ch]
    cmp eax,1
    jge lyH1
    mov eax,1
lyH1:
    mov gCh,eax
    mov eax,gCw
    mov gVw,eax
    mov eax,gCh
    mov gVh,eax
    mov gOx,0
    mov gOy,0
    mov eax,gCw
    cmp eax,[rsp+50h]
    jne lyDo
    mov eax,gCh
    cmp eax,[rsp+54h]
    jne lyDo
    cmp hFE,0
    jne lyEnd
lyDo:
    cmp hEdit,0
    je lyEnd
    mov eax,gVw
    imul eax,296
    cdq
    mov ecx,1040
    idiv ecx
    add eax,gOx
    mov [rsp+40h],eax
    mov eax,gVh
    imul eax,296
    cdq
    mov ecx,600
    idiv ecx
    add eax,gOy
    mov [rsp+44h],eax
    mov eax,gVw
    imul eax,260
    cdq
    mov ecx,1040
    idiv ecx
    mov [rsp+48h],eax
    mov eax,gVh
    imul eax,30
    cdq
    mov ecx,600
    idiv ecx
    mov [rsp+4Ch],eax
    mov rcx,hEdit
    mov edx,[rsp+40h]
    mov r8d,[rsp+44h]
    mov r9d,[rsp+48h]
    mov eax,[rsp+4Ch]
    mov [rsp+20h],rax
    mov qword ptr [rsp+28h],1
    call MoveWindow
    mov eax,gVw
    imul eax,16
    cdq
    mov ecx,1040
    idiv ecx
    neg eax
    mov ecx,eax
    mov edx,400
    call MkFont
    mov rbx,rax
    mov rcx,hEdit
    mov edx,30h
    mov r8,rbx
    mov r9d,1
    call SendMessageA
    mov rcx,hFE
    test rcx,rcx
    jz lySet
    call DeleteObject
lySet:
    mov hFE,rbx
lyEnd:
    add rsp,70h
    pop rbx
    ret
Layout endp

Widen proc frame
    sub rsp,38h
    .allocstack 38h
    .endprolog
    mov ecx,65001
    xor edx,edx
    mov r8,gStr
    mov r9d,-1
    lea rax,gWide
    mov [rsp+20h],rax
    mov qword ptr [rsp+28h],512
    call MultiByteToWideChar
    add rsp,38h
    ret
Widen endp

; ---- Entry point ----
WinMain proc frame
    sub rsp,0F8h
    .allocstack 0F8h
    .endprolog
    call SetProcessDPIAware
    xor ecx,ecx
    call GetModuleHandleA
    mov hInst,rax
    lea rcx,sAppDir
    lea rdx,gCmd
    mov r8d,512
    call ExpandEnvironmentStringsA
    lea rcx,gCmd
    xor edx,edx
    call CreateDirectoryA
    lea rcx,gCmd
    call SetCurrentDirectoryA
    lea rcx,sLogsDir
    xor edx,edx
    call CreateDirectoryA
    lea rcx,sLogPath
    lea rdx,sLogPrev
    mov r8d,1
    call MoveFileExA
    lea rcx,sStartMsg
    mov edx,'I'
    call LogMsg
    lea rcx,sApp
    lea rdx,sHideKey
    xor r8d,r8d
    lea r9,sSettings
    call GetPrivateProfileIntA
    test eax,eax
    jnz wnNoNt
    mov gNotice,1
wnNoNt:
    lea rcx,sApp
    lea rdx,sLangKey
    xor r8d,r8d
    lea r9,sSettings
    call GetPrivateProfileIntA
    mov gLang,eax

    lea rdx,[rsp+60h]
    mov ecx,10
    xor eax,eax
wZero:
    mov [rdx],rax
    add rdx,8
    dec ecx
    jnz wZero
    mov dword ptr [rsp+60h],80
    lea rax,WndProc
    mov [rsp+68h],rax
    mov rax,hInst
    mov [rsp+78h],rax
    mov rcx,hInst
    mov edx,101
    call LoadIconA
    mov [rsp+80h],rax
    mov [rsp+0A8h],rax
    xor ecx,ecx
    mov edx,32512
    call LoadCursorA
    mov [rsp+88h],rax
    mov ecx,COL_BG
    call CreateSolidBrush
    mov [rsp+90h],rax
    lea rax,sClass
    mov [rsp+0A0h],rax
    lea rcx,[rsp+60h]
    call RegisterClassExA

    mov dword ptr [rsp+0E0h],0
    mov dword ptr [rsp+0E4h],0
    xor ecx,ecx
    call GetSystemMetrics
    imul eax,80
    cdq
    mov ecx,100
    idiv ecx
    mov [rsp+0E8h],eax
    mov ecx,1
    call GetSystemMetrics
    imul eax,78
    cdq
    mov ecx,100
    idiv ecx
    mov [rsp+0ECh],eax
    lea rcx,[rsp+0E0h]
    mov edx,WSTYLE
    xor r8d,r8d
    call AdjustWindowRect
    mov eax,[rsp+0E8h]
    sub eax,[rsp+0E0h]
    mov [rsp+0F0h],eax
    mov eax,[rsp+0ECh]
    sub eax,[rsp+0E4h]
    mov [rsp+0F4h],eax

    xor ecx,ecx
    lea rdx,sClass
    lea r8,sTitle
    mov r9d,10CF0000h
    mov eax,80000000h
    mov [rsp+20h],rax
    mov [rsp+28h],rax
    mov eax,[rsp+0F0h]
    mov [rsp+30h],rax
    mov eax,[rsp+0F4h]
    mov [rsp+38h],rax
    mov qword ptr [rsp+40h],0
    mov qword ptr [rsp+48h],0
    mov rax,hInst
    mov [rsp+50h],rax
    mov qword ptr [rsp+58h],0
    call CreateWindowExA
    call FirstRun

msgLoop:
    lea rcx,[rsp+0B0h]
    xor edx,edx
    xor r8d,r8d
    xor r9d,r9d
    call GetMessageA
    test eax,eax
    jle wQuit
    lea rcx,[rsp+0B0h]
    call TranslateMessage
    lea rcx,[rsp+0B0h]
    call DispatchMessageA
    jmp msgLoop
wQuit:
    xor ecx,ecx
    call ExitProcess
WinMain endp

end
