@echo off
setlocal DisableDelayedExpansion
set "PROFILE_RENAME_BAT=%~f0"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PS=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
"%PS%" -NoLogo -NoProfile -Command "$p=$env:PROFILE_RENAME_BAT; $admin=([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator); if(-not $admin){$q=$p.Replace([string][char]39,([string][char]39+[string][char]39)); $cmd='$p='+[char]39+$q+[char]39+'; $raw=[IO.File]::ReadAllText($p); $m=[regex]::Match($raw,''(?m)^# POWERSHELL_PAYLOAD\r?$''); if(-not $m.Success){throw ''Missing script''}; $payload=$raw.Substring($m.Index+$m.Length); & ([scriptblock]::Create($payload)) -LauncherPath $p -Payload $payload'; $enc=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd)); Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -Verb RunAs -ArgumentList @('-NoLogo','-NoProfile','-EncodedCommand',$enc) -ErrorAction Stop; exit}; $raw=[IO.File]::ReadAllText($p); $m=[regex]::Match($raw,'(?m)^# POWERSHELL_PAYLOAD\r?$'); if(-not $m.Success){throw 'Missing script'}; $payload=$raw.Substring($m.Index+$m.Length); & ([scriptblock]::Create($payload)) -LauncherPath $p -Payload $payload"
if errorlevel 1 pause
exit /b
# POWERSHELL_PAYLOAD
param([ValidateSet('Setup','Worker')][string]$Mode='Setup',[string]$LauncherPath,[string]$WorkDir,[string]$Payload)
$ErrorActionPreference='Stop'
Set-StrictMode -Version 2
$prefix='ProfileFolderRename_'
$profileRoot='C:\Users'
$regBase='SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList'
$utf8=New-Object System.Text.UTF8Encoding($true)
$psExe=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
function Is-Admin { ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) }
function Check-Platform {
    if (-not [Environment]::Is64BitProcess) { throw '64-bit Windows PowerShell is required.' }
    if ($env:SystemDrive -ne 'C:') { throw 'Only Windows installed on C: is supported.' }
    $os=Get-CimInstance Win32_OperatingSystem
    if ([int]$os.BuildNumber -lt 22000 -or $os.ProductType -ne 1 -or $os.Caption -notmatch '\bWindows 11\b') { throw 'Windows 11 client only.' }
    if ((Get-Item -LiteralPath $profileRoot -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'C:\Users is a reparse point.' }
    if ((Get-CimInstance Win32_ComputerSystem).PartOfDomain) { throw 'Domain-joined PCs are excluded.' }
    Import-Module Microsoft.PowerShell.LocalAccounts -ErrorAction Stop
    Import-Module ScheduledTasks -ErrorAction Stop
}
function Get-LocalAccount([string]$Sid) { Get-LocalUser -SID ([Security.Principal.SecurityIdentifier]$Sid) -ErrorAction Stop }
function Get-RecoveryAdmins([string]$Sid) {
    $group=Get-LocalGroup -SID ([Security.Principal.SecurityIdentifier]'S-1-5-32-544')
    $members=@(Get-LocalGroupMember -Group $group.Name | ForEach-Object { $_.SID.Value })
    @(Get-LocalUser | Where-Object { $_.Enabled -and $_.SID.Value -ne $Sid -and [string]$_.PrincipalSource -eq 'Local' -and $members -contains $_.SID.Value })
}
function Get-Profile([string]$Sid) {
    $profiles=@(Get-CimInstance Win32_UserProfile -Filter "SID='$Sid'")
    if ($profiles.Count -ne 1 -or $profiles[0].Special -or [int]$profiles[0].Status -ne 0 -or $profiles[0].RoamingConfigured) { throw 'Profile missing, special, roaming, temporary or damaged.' }
    $profiles[0]
}
function Assert-Unloaded([string]$Sid) {
    # During rollback the provider may report a missing/corrupt path; check load state, not profile health.
    $loaded=@(Get-CimInstance Win32_UserProfile -Filter "SID='$Sid'" | Where-Object { $_.Loaded -or [int]$_.RefCount -gt 0 })
    if ($loaded.Count -gt 0 -or (Test-Path -LiteralPath "Registry::HKEY_USERS\$Sid") -or (Test-Path -LiteralPath "Registry::HKEY_USERS\${Sid}_Classes")) { throw 'Target profile is still loaded. Sign out fully and retry.' }
}
function Get-PathValue([string]$Sid) {
    $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$regBase\$Sid")
    if ($null -eq $k) { throw 'ProfileList SID key missing.' }
    try {
        $kind=$k.GetValueKind('ProfileImagePath')
        if ($kind -notin @([Microsoft.Win32.RegistryValueKind]::String,[Microsoft.Win32.RegistryValueKind]::ExpandString)) { throw 'Invalid registry value type.' }
        $raw=[string]$k.GetValue('ProfileImagePath',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        [pscustomobject]@{ Raw=$raw; Kind=$kind.ToString(); Expanded=[Environment]::ExpandEnvironmentVariables($raw) }
    } finally { $k.Dispose() }
}
function Set-PathValue([string]$Sid,[string]$Raw,[string]$Kind) {
    $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$regBase\$Sid",$true)
    if ($null -eq $k) { throw 'ProfileList SID key missing.' }
    try { $k.SetValue('ProfileImagePath',$Raw,[Microsoft.Win32.RegistryValueKind]$Kind); $k.Flush() } finally { $k.Dispose() }
}
function Get-Entry([string]$Path) {
    $name=[IO.Path]::GetFileName($Path)
    $found=@(Get-ChildItem -LiteralPath $profileRoot -Force | Where-Object { $_.Name -ieq $name })
    if ($found.Count -gt 1) { throw "Ambiguous path: $Path" }
    if ($found.Count -eq 1) { return $found[0] }
    return $null
}
function Assert-Directory([string]$Path) {
    $entry=Get-Entry $Path
    if ($null -eq $entry -or -not $entry.PSIsContainer -or ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Not a regular directory: $Path" }
    $hive=Get-Item -LiteralPath (Join-Path $Path 'NTUSER.DAT') -Force
    if ($hive.PSIsContainer -or ($hive.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Invalid NTUSER.DAT: $Path" }
}
function Assert-Plan($plan) {
    if ($plan.Sid -notmatch '^S-1-5-21-\d+-\d+-\d+-\d+$') { throw 'Invalid local SID.' }
    if ($plan.Old -notmatch '^C:\\Users\\[^\\/:*?"<>|]+$' -or $plan.New -notmatch '^C:\\Users\\[a-zA-Z0-9][a-zA-Z0-9_-]{0,31}$' -or $plan.Old -ieq $plan.New) { throw 'Invalid or identical paths.' }
    if ([IO.Path]::GetFileName($plan.New) -match '^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9]|Default|Public|All Users|Default User|defaultuser0|WDAGUtilityAccount)$') { throw 'Reserved destination name.' }
    $u=Get-LocalAccount $plan.Sid
    if ([string]$u.PrincipalSource -ne 'Local') { throw 'Only local accounts are supported.' }
    if ($plan.RawKind -notin @('String','ExpandString') -or [Environment]::ExpandEnvironmentVariables([string]$plan.OldRaw) -ine $plan.Old) { throw 'Unexpected original registry value.' }
}
function Assert-Initial($plan) {
    Assert-Plan $plan
    $u=Get-LocalAccount $plan.Sid
    if (-not $u.Enabled) { throw 'Target account is disabled.' }
    if (@(Get-RecoveryAdmins $plan.Sid).Count -lt 1) { throw 'No separate enabled local administrator for recovery.' }
    $profile=Get-Profile $plan.Sid
    if ($profile.LocalPath -ine $plan.Old) { throw 'CIM profile path changed.' }
    $v=Get-PathValue $plan.Sid
    if ($v.Raw -cne $plan.OldRaw -or $v.Kind -ne $plan.RawKind) { throw 'Registry path changed after preparation.' }
    if (Test-Path -LiteralPath "HKLM:\$regBase\$($plan.Sid).bak") { throw 'A ProfileList .bak entry exists. Manual repair required.' }
    Assert-Directory $plan.Old
    if ($null -ne (Get-Entry $plan.New)) { throw 'Destination already exists.' }
    foreach ($other in @(Get-CimInstance Win32_UserProfile)) { if ($other.LocalPath -ieq $plan.New) { throw 'Destination belongs to a registered profile.' } }
}
function Write-Log([string]$Message) {
    $line='[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'),$Message
    Write-Host $line
    if ($WorkDir) { [IO.File]::AppendAllText((Join-Path $WorkDir 'operation.log'),$line+[Environment]::NewLine,$utf8) }
}
function Mark([string]$Name) { [IO.File]::WriteAllText((Join-Path $WorkDir $Name),(Get-Date).ToString('o'),$utf8) }
function Has-Mark([string]$Name) { Test-Path -LiteralPath (Join-Path $WorkDir $Name) }
function Assert-Final($plan,[bool]$Success) {
    $expected=if ($Success) { $plan.New } else { $plan.Old }
    $absent=if ($Success) { $plan.Old } else { $plan.New }
    $expectedRaw=if ($Success) { $plan.New } else { $plan.OldRaw }
    Assert-Directory $expected
    if ($null -ne (Get-Entry $absent)) { throw "Unexpected directory at $absent" }
    $value=Get-PathValue $plan.Sid
    if ($value.Raw -cne $expectedRaw -or $value.Kind -ne $plan.RawKind) { throw 'Registry verification failed.' }
}
function Finish($plan,[bool]$Success) {
    Assert-Final $plan $Success
    # The marker is written BEFORE restoring sign-in so an interrupted job can finish on the next boot.
    if ($Success) { Mark 'success.flag' } else { Mark 'restored.flag' }
    if (-not (Get-LocalAccount $plan.Sid).Enabled) { Enable-LocalUser -SID ([Security.Principal.SecurityIdentifier]$plan.Sid) }
    if (-not (Get-LocalAccount $plan.Sid).Enabled) { throw 'Could not re-enable the target account.' }
    if ($Success) { Write-Log 'SUCCESS: folder and ProfileImagePath changed; account enabled.' } else { Write-Log 'ROLLED BACK: original path restored; account enabled.' }
    Unregister-ScheduledTask -TaskName $plan.Task -Confirm:$false -ErrorAction Stop
}
function Restore-Original($plan) {
    Assert-Plan $plan
    $value=Get-PathValue $plan.Sid
    if ($value.Expanded -ine $plan.Old -and $value.Expanded -ine $plan.New) { throw 'Registry has an unexpected path; refusing to overwrite.' }
    $old=Get-Entry $plan.Old; $new=Get-Entry $plan.New
    if ($null -ne $old -and $null -eq $new -and $value.Raw -ceq $plan.OldRaw -and $value.Kind -eq $plan.RawKind) { Finish $plan $false; return }
    if ($null -ne $old -and $null -ne $new) { throw 'Both paths exist; neither will be removed.' }
    if ($null -eq $old -and $null -eq $new) { throw 'Neither path exists; refusing to proceed.' }
    # Rollback never renames or edits a loaded profile. Disable sign-in during recovery.
    if ((Get-LocalAccount $plan.Sid).Enabled) { Disable-LocalUser -SID ([Security.Principal.SecurityIdentifier]$plan.Sid) }
    Assert-Unloaded $plan.Sid
    if ($null -ne $new) { Assert-Directory $plan.New; [IO.Directory]::Move($plan.New,$plan.Old) }
    Set-PathValue $plan.Sid $plan.OldRaw $plan.RawKind
    Finish $plan $false
}
function Run-Worker {
    $plan=$null
    try {
        if ([Security.Principal.WindowsIdentity]::GetCurrent().User.Value -ne 'S-1-5-18') { throw 'Worker must run as SYSTEM.' }
        Check-Platform
        $candidate=Get-Content -LiteralPath (Join-Path $WorkDir 'plan.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($candidate.Task -cne (Split-Path $WorkDir -Leaf) -or $candidate.Task -notmatch '^ProfileFolderRename_[a-f0-9]{32}$') { throw 'Invalid task identity.' }
        Assert-Plan $candidate
        $plan=$candidate
        Write-Log 'Worker started.'
        if (Has-Mark 'success.flag') { Finish $plan $true; return }
        if (Has-Mark 'restored.flag') { Finish $plan $false; return }
        if (Has-Mark 'started.flag') { Write-Log 'Previous operation interrupted; restoring original path.'; Restore-Original $plan; return }
        Assert-Initial $plan
        Assert-Unloaded $plan.Sid
        Mark 'started.flag'
        Disable-LocalUser -SID ([Security.Principal.SecurityIdentifier]$plan.Sid)
        if ((Get-LocalAccount $plan.Sid).Enabled) { throw 'Could not block target sign-in.' }
        Start-Sleep -Seconds 3
        Assert-Unloaded $plan.Sid
        Assert-Directory $plan.Old
        if ($null -ne (Get-Entry $plan.New)) { throw 'Destination appeared.' }
        Write-Log ('Renaming {0} -> {1}' -f $plan.Old,$plan.New)
        [IO.Directory]::Move($plan.Old,$plan.New)
        Assert-Unloaded $plan.Sid
        Set-PathValue $plan.Sid $plan.New $plan.RawKind
        Assert-Unloaded $plan.Sid
        Finish $plan $true
    } catch {
        Write-Log ('ERROR: '+$_.Exception.Message)
        if ($null -eq $plan) { Write-Log 'Plan unavailable. No profile modification attempted in this run.'; exit 1 }
        try {
            if (Has-Mark 'success.flag') { Finish $plan $true }
            elseif (Has-Mark 'restored.flag') { Finish $plan $false }
            elseif (Has-Mark 'started.flag') { Restore-Original $plan }
            else { Write-Log 'STOPPED: no changes were made.'; Unregister-ScheduledTask -TaskName $plan.Task -Confirm:$false -ErrorAction Stop }
        } catch { Write-Log ('MANUAL RECOVERY NEEDED: '+$_.Exception.Message); Write-Log 'Use separate administrator. Task retained for recovery; do not log in to target until checked.'; exit 2 }
        exit 1
    }
}
function New-ProtectedDirectory([string]$Path) {
    $acl=[Security.AccessControl.DirectorySecurity]::new()
    $acl.SetAccessRuleProtection($true,$false)
    foreach ($id in @('S-1-5-18','S-1-5-32-544')) {
        $sid=[Security.Principal.SecurityIdentifier]$id
        $rule=[Security.AccessControl.FileSystemAccessRule]::new($sid,[Security.AccessControl.FileSystemRights]::FullControl,([Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [Security.AccessControl.InheritanceFlags]::ObjectInherit),[Security.AccessControl.PropagationFlags]::None,[Security.AccessControl.AccessControlType]::Allow)
        $acl.AddAccessRule($rule)
    }
    $acl.SetOwner([Security.Principal.SecurityIdentifier]'S-1-5-32-544')
    [void][IO.Directory]::CreateDirectory($Path,$acl)
}
function Run-Setup {
    if (-not (Is-Admin)) { throw 'Run this BAT as administrator.' }
    Check-Platform
    $winlogon=Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
    foreach ($property in @('AutoAdminLogon','ForceAutoLogon')) { if ($winlogon.PSObject.Properties[$property] -and [string]$winlogon.$property -eq '1') { throw 'Automatic sign-in is enabled. Disable it and retry using manual sign-in.' } }
    if (@(Get-ScheduledTask -TaskPath '\' | Where-Object { $_.TaskName -like "$prefix*" }).Count -gt 0) { throw 'An existing rename task is pending. Review its logs before retrying.' }
    $rows=@()
    foreach ($u in @(Get-LocalUser | Where-Object {$_.Enabled -and [string]$_.PrincipalSource -eq 'Local'})) {
        try {
            $p=Get-Profile $u.SID.Value
            $v=Get-PathValue $u.SID.Value
            if ($p.LocalPath -ine $v.Expanded -or $p.LocalPath -notmatch '^C:\\Users\\[^\\/:*?"<>|]+$') { continue }
            Assert-Directory $p.LocalPath
            $rows+= [pscustomobject]@{User=$u.Name; Sid=$u.SID.Value; Folder=$p.LocalPath; Loaded=$p.Loaded; Raw=$v.Raw; Kind=$v.Kind}
        } catch { continue }
    }
    if ($rows.Count -eq 0) { throw 'No eligible local user profile found.' }
    Write-Host '=== Windows 11 User Profile Folder Rename ===' -ForegroundColor Cyan
    for ($i=0; $i -lt $rows.Count; $i++) { Write-Host ('{0}. {1}   {2}   Loaded={3}' -f ($i+1),$rows[$i].User,$rows[$i].Folder,$rows[$i].Loaded) }
    $choice=Read-Host 'Select target number (0 = cancel)'
    $n=0
    if (-not [int]::TryParse($choice,[ref]$n) -or $n -lt 0 -or $n -gt $rows.Count) { throw 'Invalid selection.' }
    if ($n -eq 0) { return }
    $target=$rows[$n-1]
    $newName=Read-Host 'New folder name (English letters, numbers, _ or -, max 32)'
    if ($newName -notmatch '^[a-zA-Z0-9][a-zA-Z0-9_-]{0,31}$') { throw 'Invalid name.' }
    $task=$prefix+[guid]::NewGuid().ToString('N')
    $plan=[pscustomobject]@{Task=$task; Sid=$target.Sid; Old=$target.Folder; New=(Join-Path $profileRoot $newName); OldRaw=$target.Raw; RawKind=$target.Kind; User=$target.User}
    Assert-Initial $plan
    $admins=@(Get-RecoveryAdmins $plan.Sid)
    Write-Host ('Recovery admin(s): '+($admins.Name -join ', ')) -ForegroundColor Yellow
    Write-Host ('Account remains: '+$target.User)
    Write-Host ('Folder: '+$plan.Old+' -> '+$plan.New)
    Write-Host 'UNSUPPORTED on Windows 11; apps/settings using old absolute paths may break.' -ForegroundColor Yellow
    Write-Host 'Save work, take a system backup, verify recovery admin password.'
    Write-Host 'PC will reboot. Do NOT sign in for at least 2 minutes; then use recovery admin to check log first.'
    if ((Read-Host 'Type YES to confirm backup and restart') -cne 'YES') { Write-Host 'Cancelled.'; return }
    $pd=Get-Item -LiteralPath $env:ProgramData -Force
    if ($pd.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'ProgramData is a reparse point.' }
    $WorkDir=Join-Path $pd.FullName $task
    if (Test-Path -LiteralPath $WorkDir) { throw 'Work directory already exists.' }
    New-ProtectedDirectory $WorkDir
    Write-Log ('Prepared '+$plan.Old+' -> '+$plan.New+' SID '+$plan.Sid)
    [IO.File]::WriteAllText((Join-Path $WorkDir 'plan.json'),($plan | ConvertTo-Json -Depth 4),$utf8)
    & (Join-Path $env:SystemRoot 'System32\reg.exe') export "HKLM\$regBase\$($plan.Sid)" (Join-Path $WorkDir 'profile-backup.reg') /y
    if ($LASTEXITCODE -ne 0) { throw 'Registry export failed. No task registered.' }
    if ([string]::IsNullOrWhiteSpace($Payload)) { throw 'Embedded script payload missing.' }
    $worker=Join-Path $WorkDir 'worker.ps1'
    [IO.File]::WriteAllText($worker,$Payload,$utf8)
    $action=New-ScheduledTaskAction -Execute $psExe -Argument ('-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{0}" -Mode Worker -WorkDir "{1}"' -f $worker,$WorkDir) -WorkingDirectory $WorkDir
    $trigger=New-ScheduledTaskTrigger -AtStartup
    $principal=New-ScheduledTaskPrincipal -UserId 'S-1-5-18' -LogonType ServiceAccount -RunLevel Highest
    $settings=New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 15)
    Register-ScheduledTask -TaskName $task -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description 'One-time local profile folder rename and recovery' | Out-Null
    Write-Log 'Startup task registered. Restarting.'
    Write-Host ('Task: '+$task) -ForegroundColor Cyan
    Write-Host ('Log: '+(Join-Path $WorkDir 'operation.log')) -ForegroundColor Cyan
    & (Join-Path $env:SystemRoot 'System32\shutdown.exe') /r /t 0
    if ($LASTEXITCODE -ne 0) { Unregister-ScheduledTask -TaskName $task -Confirm:$false; throw 'Restart failed; task cancelled.' }
}
if ($Mode -eq 'Worker') { Run-Worker; exit }
try { Run-Setup } catch { Write-Host ('ERROR: '+$_.Exception.Message) -ForegroundColor Red }
[void](Read-Host 'Press Enter to close (if restart was requested, leave PC alone)')
