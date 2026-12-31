# Windows PowerShell 5.1 or later. Run with: powershell -ExecutionPolicy Bypass -File .\Adobe-Genuine-Manager-Windows.ps1
param([ValidateSet('menu','download','drive','cleaner','install','status','undo')][string]$Mode = 'menu')
$ErrorActionPreference = 'Stop'
$root = Join-Path ${env:ProgramFiles(x86)} 'Common Files\Adobe'
$client = Join-Path $root 'AdobeGCClient'
$marker = Join-Path $root '.skymac-ags-block'
$serviceNames = @('AGMService', 'AGSService')
$taskName = 'AdobeGCInvoker-1.0'
$everyone = New-Object System.Security.Principal.SecurityIdentifier('S-1-1-0')
$rights = [System.Security.AccessControl.FileSystemRights]::Write -bor [System.Security.AccessControl.FileSystemRights]::Delete -bor [System.Security.AccessControl.FileSystemRights]::DeleteSubdirectoriesAndFiles
$inheritance = [System.Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [System.Security.AccessControl.InheritanceFlags]::ObjectInherit
$denyRule = New-Object System.Security.AccessControl.FileSystemAccessRule($everyone, $rights, $inheritance, [System.Security.AccessControl.PropagationFlags]::None, [System.Security.AccessControl.AccessControlType]::Deny)
function Require-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Hay mo PowerShell bang Run as administrator roi chay lai.'
    }
}
function Remove-OwnRule {
    if ((Test-Path -LiteralPath $marker) -and (Test-Path -LiteralPath $client)) {
        $acl = Get-Acl -LiteralPath $client
        $null = $acl.RemoveAccessRuleSpecific($denyRule)
        Set-Acl -LiteralPath $client -AclObject $acl
    }
}
function Show-Status {
    $issues = @()
    foreach ($name in $serviceNames) { if (Get-Service -Name $name -ErrorAction SilentlyContinue) { $issues += "Con service: $name" } }
    if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) { $issues += "Con task: $taskName" }
    foreach ($name in @('AdobeGCClient','AGMService','AGSService')) { if (Get-Process -Name $name -ErrorAction SilentlyContinue) { $issues += "Con tien trinh: $name" } }
    if ((Test-Path -LiteralPath $marker) -and (Test-Path -LiteralPath $client)) {
        $acl = Get-Acl -LiteralPath $client
        $matching = $acl.Access | Where-Object { $_.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value -eq 'S-1-1-0' -and $_.AccessControlType -eq 'Deny' -and (($_.FileSystemRights -band $rights) -eq $rights) }
        if (-not $matching) { $issues += 'Khong tim thay ACL chan nhu du kien.' }
    } else { $issues += 'Khong tim thay thu muc va dau danh dau chan.' }
    if ($issues.Count) { $issues | ForEach-Object { Write-Host "CAN KIEM TRA: $_" }; return $false }
    Write-Host 'OK: Khong phat hien AGS theo ten da biet, ACL chan hien dien.'
    Write-Host 'Trinh cai co quyen quan tri van co the thay doi ACL hoac cai lai AGS.'
    return $true
}
if ($Mode -eq 'menu') {
    Write-Host "=== Adobe Download Manager ===`n1. Tai va mo bo cai Creative Cloud`n2. Chan Adobe Genuine Service`n3. Kiem tra AGS`n4. Go chan AGS`n5. Tai app`n6. Adobe Creative Cloud Cleaner`n0. Thoat"
    $choice = Read-Host 'Chon'
    switch ($choice) { '1' {$Mode='download'} '2' {$Mode='install'} '3' {$Mode='status'} '4' {$Mode='undo'} '5' {$Mode='drive'} '6' {$Mode='cleaner'} '0' {exit 0} default {throw 'Lua chon khong hop le.'} }
}
if ($Mode -eq 'cleaner') {
    Write-Host 'Dang tai Adobe Creative Cloud Cleaner chinh thuc cho Windows...'
    Write-Host 'Cong cu co the go ung dung va cau hinh Adobe. Hay sao luu va kiem tra ky lua chon.'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $dest = Join-Path $env:TEMP ('AdobeCreativeCloudCleanerTool-' + [guid]::NewGuid().ToString() + '.exe')
    try {
        Invoke-WebRequest -Uri 'https://swupmf.adobe.com/webfeed/CleanerTool/win/AdobeCreativeCloudCleanerTool.exe' -OutFile $dest -UseBasicParsing
        $sig = Get-AuthenticodeSignature -FilePath $dest
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch '(?i)\bAdobe\b') {
            throw 'Khong xac minh duoc chu ky Adobe. Da dung.'
        }
        Write-Host 'Da xac minh chu ky Adobe. Hay tu chon thao tac trong Cleaner.'
        $process = Start-Process -FilePath $dest -Verb RunAs -Wait -PassThru
        Write-Host "Cleaner da dong (ma thoat: $($process.ExitCode))."
    } finally {
        if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue }
    }
    # Preserve the actual Cleaner exit code; nonzero must not appear successful.
    exit $process.ExitCode
}
if ($Mode -eq 'drive') {
    Write-Host "=== Tai app ===`n1. Photoshop 2026 v27.8.0.13`n2. After Effects 2026 v26.0.0.67 x64`n3. InDesign 2026 21.4.1.004 x64`n4. Illustrator 2026 v30.1.0.136 x64`n5. Media Encoder 2026 v26.0.0 x64`n6. Premiere Pro 2026 v26.3.0.93 x64`n7. Acrobat 2026 v26.3.22182 x64`n8. Lightroom Classic 2026 15.5.1 x64`n10. Nhap link Google Drive khac`n0. Thoat"
    $appChoice = Read-Host 'Chon app'
    switch ($appChoice) {
        '1' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1pf1x6u-3oApWn_9gZSxAK3UxJt8nWF68' }
        '2' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1unqRTYQAnLi_0estDywQ6V858Lj3t6jN' }
        '3' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1BygvWDo4NoSzNN-FRDmZiR6K7IFpLw0q' }
        '4' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1chzfkV29dz_qA8NhPk1OoQSZcbLvgN2N' }
        '5' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1dlS0GHFtu0d5Vb94h-m7mGPXYc4FRibK' }
        '6' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1mZDkeLxCnpPas2GBv8MbMOcWuwnfYam9' }
        '7' { $driveUrl = 'https://drive.google.com/uc?export=download&id=13XGD_T1Tl8JobFHtSaqYf392Z2tj7WeF' }
        '8' { $driveUrl = 'https://drive.google.com/uc?export=download&id=1FpZisdzFse0IHFXXOdmLk2wrpApLCYA5' }
        '10' {
            $driveUrl = Read-Host 'Dan link chia se Google Drive'
            if ($driveUrl -notmatch '^https://drive\.google\.com/file/d/[A-Za-z0-9_-]+/view(\?[A-Za-z0-9_=&%-]*)?$') { throw 'Link Google Drive khong hop le.' }
        }
        '0' { exit 0 }
        default { throw 'Lua chon khong hop le.' }
    }
    Write-Host 'Dang mo Google Drive. Dang nhap va xac nhan tai neu duoc yeu cau.'
    Start-Process $driveUrl
    exit 0
}
if ($Mode -eq 'download') {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $url = 'https://ccmdls.adobe.com/AdobeProducts/KCCC/1/win32/CreativeCloudSet-Up.exe'
    $dest = Join-Path ([Environment]::GetFolderPath('UserProfile')) ('Downloads\CreativeCloudSet-Up-' + [guid]::NewGuid().ToString() + '.exe')
    try {
        Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing
        $sig = Get-AuthenticodeSignature -FilePath $dest
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'Adobe') { throw 'Khong xac minh duoc chu ky Adobe. Khong mo file.' }
        Write-Host "Da tai: $dest"
        Start-Process -FilePath $dest
        Write-Host 'Hay dang nhap va lam theo huong dan cua Adobe de hoan tat cai dat.'
    } catch {
        if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Force }
        throw
    }
    exit 0
}
Require-Admin
if ($Mode -eq 'status') { if (Show-Status) { exit 0 } else { exit 1 } }
if ($Mode -eq 'undo') {
    Remove-OwnRule
    if (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker -Force }
    if ((Test-Path -LiteralPath $client) -and -not (Get-ChildItem -LiteralPath $client -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $client -Force }
    Write-Host 'Da go ACL do script tao. Neu can, cai lai AGS bang trinh cai Adobe.'
    exit 0
}
Write-Host 'Canh bao: chan AGS co the lam Creative Cloud cai dat/cap nhat that bai. Khong dam bao chan vinh vien.'
foreach ($name in $serviceNames) {
    $service = Get-Service -Name $name -ErrorAction SilentlyContinue
    if ($service) {
        Stop-Service -Name $name -Force -ErrorAction Stop
        & sc.exe delete $name | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Khong xoa duoc service: $name" }
    }
}
if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction Stop
}
foreach ($name in @('AdobeGCClient','AGMService','AGSService')) {
    Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction Stop
}
New-Item -ItemType Directory -Path $root -Force | Out-Null
Remove-OwnRule
if (Test-Path -LiteralPath $client) {
    $item = Get-Item -LiteralPath $client -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Tu choi thu muc AGS la lien ket.' }
    Remove-Item -LiteralPath $client -Recurse -Force
}
New-Item -ItemType Directory -Path $client -Force | Out-Null
New-Item -ItemType File -Path $marker -Force | Out-Null
$acl = Get-Acl -LiteralPath $client
$acl.AddAccessRule($denyRule)
Set-Acl -LiteralPath $client -AclObject $acl
if (-not (Show-Status)) { exit 1 }
Write-Host 'Sau khi khoi dong lai, chay lai script va chon 3 de kiem tra.'
