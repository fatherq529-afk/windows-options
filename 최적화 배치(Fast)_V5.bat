@echo off		
title PC_최적화_5.0Ver	
echo. 백업 옵트 해제, 원드라이브 제거, 전원 옵션(수동) 해제 추가 
echo.		
echo. 		
echo [1] 시스템 ^> 알림 ^> 앱 알림 끄기 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" /v "ToastEnabled" /t REG_DWORD /d 0 /f
echo.		
echo [2] 시스템 ^> 고급 ^> 파일 탐색기 ^> 파일 확장자 이름 켜기 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "HideFileExt" /t REG_DWORD /d 0 /f	
echo.				
echo [3] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 사용자 지정
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v "VisualFXSetting" /t REG_DWORD /d 3 /f		
echo.
echo [4] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [창 아래에 그림자 표시] 체크
echo [5] 접근성 ^> 시각 효과 ^> [애니메이션 효과] 끔
reg add "HKCU\Control Panel\Desktop" /v "UserPreferencesMask" /t REG_BINARY /d 9012078010000000 /f 	
echo.
echo [6] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [Peek 사용] 해제
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" /v "EnableAeroPeek" /t REG_DWORD /d 0 /f
echo.	
echo [7] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [마우스로 끄는 동안 창 내용 표시] 해제 
reg add "HKEY_CURRENT_USER\Control Panel\Desktop" /v "Dragfullwindows" /t REG_SZ /d 0 /f
echo.
echo [8] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [작업 표시줄 애니메이션] 해제
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "TaskbarAnimations" /t REG_DWORD /d 0 /f
echo.
echo [9] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [작업 표시줄 축소판 그림 미리 보기 저장] 해제
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\DWM" /v "AlwaysHibernateThumbnails" /t REG_DWORD /d 0 /f
echo.
echo [10] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [창을 최소화, 최대화할 때 애니메이션] 해제
reg add "HKEY_CURRENT_USER\Control Panel\Desktop\WindowMetrics" /v "MinAnimate" /t REG_SZ /d 0 /f
echo.
echo [11] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [투명한 선택 사각형 표시] 해제
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewAlphaSelect /t REG_DWORD /d 0 /f
echo.		
echo [12] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [화면 글꼴 가장자리 다듬기] 체크 		
reg add "HKCU\Control Panel\Desktop" /v "FontSmoothing" /t REG_SZ /d 2 /f		
echo.		
echo [13] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과- [아이콘 대신 미리 보기로 표시] 체크 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "IconsOnly" /t REG_DWORD /d 0 /f	
echo.		
echo [14] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 성능-설정 ^> 시각 효과 - [바탕 화면의 아이콘 레이블에 그림자 사용] 체크 
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ListviewShadow" /t REG_DWORD /d 1 /f
echo.		
echo [15] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 시작 및 복구-설정 ^> 시스템 실패 - [시스템 로그에 이벤트 기록] 체크 해제 
reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\CrashControl" /v "LogEvent" /t REG_DWORD /d 0 /f	
echo. 		
echo [16] 시스템 ^> 정보 ^> 고급 시스템 설정 ^> 고급 ^> 시작 및 복구-설정 ^> 시스템 실패 - [자동으로 다시 시작] 체크 해제 	
reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\CrashControl" /v "AutoReboot" /t REG_DWORD /d 0 /f	
echo.		
echo [17] Bluetooth 및 장치 ^> 블루투스 끄기  (기능/UI 순)		
reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\BTHSERV" /v "Start" /t REG_DWORD /d 4 /f 		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\default\Connectivity\AllowBluetooth" /v "value" /t REG_DWORD /d 0 /f 		
echo.		
echo [18] 네트워크 및 인터넷 ^> WI-FI 끄기 		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WcmSvc\GroupPolicy" /v "fMinimizeConnections" /t REG_DWORD /d 1 /f		
netsh interface set interface "Wi-Fi" admin=disable		
echo.		
echo [19] 네트워크 및 인터넷 ^> VPN ^> 데이터를 통신 연결 ~ VPN 허용 		
reg add "HKLM\SYSTEM\CurrentControlSet\Services\RasMan\Parameters\Config\VpnCostedNetworkSettings" /v NoCostedNetwork /t REG_DWORD /d 1 /f	
echo.
echo [20] 네트워크 및 인터넷 ^> 프록시 ^> 자동으로 설정 검색 		
reg add "HKLM\SYSTEM\CurrentControlSet\Services\WinHttpAutoProxySvc" /v "Start" /t REG_DWORD /d 3 /f
echo.
echo [21] 네트워크 및 인터넷 ^> VPN ^> 로밍하는 동안 VPN 허용 끄기 		
reg add "HKLM\SYSTEM\CurrentControlSet\Services\RasMan\Parameters\Config\VpnCostedNetworkSettings" /v NoRoamingNetwork /t REG_DWORD /d 1 /f		
echo.		
echo [22] 개인 설정 ^> 작업 표시줄 ^> [검색] 아이콘 숨기기 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /t REG_DWORD /d 0 /f	
echo.		
echo [23] 개인 설정 ^> 작업 표시줄 ^> [작업 보기] 끄기 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /t REG_DWORD /d 0 /f
echo.		
echo [24] 개인 설정 ^> 작업 표시줄 ^> [위젯] 끄기  (UI 비활성화/기능)		
reg add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v "AllowNewsAndInterests" /t REG_DWORD /d 0 /f 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /t REG_DWORD /d 0 /f
echo.		
echo [25] 개인 설정 ^> 작업 표시줄 ^> 기타 시스템 트레이 아이콘 ^> [숨겨진 아이콘 메뉴] 켬 (별도로 프로그램들은 수동으로 꺼야함) 
reg add "HKEY_CURRENT_USER\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\TrayNotify" /v SystemTrayChevronVisibility /t REG_DWORD /d 1 /f		
echo.		
echo [26] 개인 설정 ^> 작업 표시줄 ^> 작업 표시줄 맞춤 [왼쪽] 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "TaskbarAl" /t REG_DWORD /d 0 /f
echo.		
echo [27] 개인 설정 ^> 작업 표시줄 ^> [작업 표시줄 자동 숨기기] 해제 		
powershell -Command "$p='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StuckRects3'; $v=(Get-ItemProperty $p).Settings; $v[8]=2; Set-ItemProperty $p Settings $v"		
echo.		
echo [28] 개인 설정 ^> 작업 표시줄 ^> [작업 표시줄 단추 합치기 및 레이블] 안 함 		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "TaskbarGlomLevel" /t REG_DWORD /d 2 /f		
echo.		
echo [29] 개인 설정 ^> 작업 표시줄 ^> [작업 표시줄 단추 합치기 및 다른 작업 표시줄의 레이블] 안 함 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "MMTaskbarGlomLevel" /t REG_DWORD /d 2 /f		
echo.		
echo [30] 개인 설정 ^> 작업 표시줄 ^> [더 작은 작업 표시줄 단추 표시] 안 함 		
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "IconSizePreference" /t REG_DWORD /d 1 /f
echo.		
echo [31] 앱 ^> 설치된 앱 ^> 기본 설치 프로그램 제거 		
powershell -NoProfile -Command "$apps = @('*Copilot*', '*Xbox*', '*Xbo*', '*MicrosoftEdge*', '*Clipchamp*', '*Microsoft.ToDo*', '*OutlookForWindows*', '*PowerAutomateDesktop*', '*SolitaireCollection*', '*BingWeather*', '*BingNews*', '*Teams*', '*QuickAssist*', '*RemoteDesktop*', '*family*', '*feedbackhub*'); foreach ($app in $apps) { Get-AppxPackage | Where-Object { $_.Name -like $app } | Remove-AppxPackage -ErrorAction SilentlyContinue; Get-AppxPackage -AllUsers | Where-Object { $_.Name -like $app } | Remove-AppxPackage -ErrorAction SilentlyContinue; Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like $app } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue }; taskkill /f /im OneDrive.exe 2>$null; if (Test-Path "$env:SystemRoot\SysWOW64\OneDriveSetup.exe") { & "$env:SystemRoot\SysWOW64\OneDriveSetup.exe" /uninstall } elseif (Test-Path "$env:SystemRoot\System32\OneDriveSetup.exe") { & "$env:SystemRoot\System32\OneDriveSetup.exe" /uninstall }"
echo.		
echo [32] 앱 ^> 시작 프로그램 ^> 시작 프로그램 정리하기 (일부 수동) 		
reg delete "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "SecurityHealth" /f		
echo.		
echo [33] 게임 ^> Game bar ^> 컨트롤러가 Game Bar를 열 수 있도록 허용 끄기 		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Gamebar" /v "UseNexusForGameBarEnabled" /t REG_DWORD /d 0 /f
echo.		
echo [34] 게임 ^> Game bar ^> 앱에서 가이드 단추로 사용 끄기 		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Gamebar" /v "GamepadNexusChordEnabled" /t REG_DWORD /d 0 /f		
echo.		
echo [35] 게임 ^> 게임 모드 ^> 게임 모드 끄기		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Gamebar" /v "AutoGameModeEnabled" /t REG_DWORD /d 0 /f		
echo.		
echo [36] 접근성 ^> 시각 효과 ^> 투명 효과 끄기 		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "EnableTransparency" /t REG_DWORD /d 0 /f				
echo.		
echo [37] 접근성 ^> 마우스 포인터 및 터치 ^> 마우스 포인터 스타일 변경 [1번 행정망], [2번 상용망]  (UI에서 적용시켜줘야함)		
:START
set /p choice="1번과 2번 중 선택하세요."	
if "%choice%"=="1" goto ONE		
if "%choice%"=="1번" goto ONE		
if "%choice%"=="2" goto TWO		
if "%choice%"=="2번" goto TWO	
echo 잘못된 입력입니다. 다시 입력하세요.
goto START
:ONE		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Accessibility" /v "CursorColor" /t REG_DWORD /d 0x00ffbf00 /f		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Accessibility" /v "CursorType" /t REG_DWORD /d 6 /f		
echo 1번 선택, 적용되었습니다. 접근성 ^> 마우스 포인터 및 터치에서 한 번 더 클릭하여 적용 부탁드립니다.		
 
goto NS
:TWO		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Accessibility" /v "CursorColor" /t REG_DWORD /d 0x0000ffbf /f		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Accessibility" /v "CursorType" /t REG_DWORD /d 6 /f		
echo 2번 선택, 적용되었습니다. 접근성 ^> 마우스 포인터 및 터치에서 한 번 더 클릭하여 적용 부탁드립니다.		
 	
goto NS
:NS
echo. 		
echo [38] 개인 정보 및 보안 ^> 검색 ^> 기록 검색 끔		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsDeviceSearchHistoryEnabled" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [39] 개인 정보 및 보안 ^> 검색 ^> 검색 강조 표시 끔		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsDynamicSearchBoxEnabled" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [40] 개인 정보 및 보안 ^> 검색 ^> Microsoft 계정 끔		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsMSACloudSearchEnabled" /t REG_DWORD /d 0 /f		
 		
echo.	 	
echo [41] 개인 정보 및 보안 ^> 검색 ^> 회사 또는 학교 계정 끔		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsAADCloudSearchEnabled" /t REG_DWORD /d 0 /f		
 		
echo.	 
echo [42] 개인 정보 및 보안 ^> 일반 ^> 내 광고 ID를 사용하여 앱에서 개인 설정된 광고를 표시하도록 허용 끔		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v "Enabled" /t REG_DWORD /d 0 /f		
echo.		
echo [43] 개인 정보 및 보안 ^> 일반 ^> 웹 사이트에서 내 언어 목록에 액세스하여 관련 콘텐츠를 로컬로 표시하도록 허용 끔
reg add "HKEY_CURRENT_USER\Control Panel\International\User Profile" /v "HttpAcceptLanguageOptOut" /t REG_DWORD /d 1 /f
 		
echo.		
echo [44] 개인 정보 및 보안 ^> 일반 ^> Windows에서 앱 시작을 추적해서 시작 및 검색 결과를 개선할 수 있게 해 주세요. 끔
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_TrackProgs /t REG_DWORD /d 0 /f
 		
echo.		
echo [45] 개인 정보 및 보안 ^> 일반 ^> 앱 설정 시 제안되는 내용 표시 끔		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v "SubscribedContent-338393Enabled" /t REG_DWORD /d 0 /f		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v "SubscribedContent-353694Enabled" /t REG_DWORD /d 0 /f		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v "SubscribedContent-353696Enabled" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [46] 개인 정보 및 보안 ^> 일반 ^> 설정 앱에서 알림 표시		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications" /v "EnableAccountNotifications" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [47] 윈도우 업데이트 ^> 최신 업데이트가 제공되는 즉시 받기 끔 		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "IsContinuousInnovationOptedIn" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [48] 윈도우 업데이트 ^> 업데이트 일시 중지 		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f		
sc stop wuauserv		
sc config wuauserv start=disabled		
 		
echo.		
echo [49] 윈도우 업데이트 ^> 고급 옵션 ^> 기타 Microsoft 제품에 대한 업데이트 받기 끔		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "AllowMUUpdatesService" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [50] 윈도우 업데이트 ^> 고급 옵션 ^> 최신 정보 받기 끔		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "Isexpedited" /t REG_DWORD /d 0 /f
 		
echo.		
echo [51] 윈도우 업데이트 ^> 고급 옵션 ^> 데이터 통신 연결을 통해 업데이트 다운로드 끔		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "AllowAutoWindowsUpdateDownloadOverMeteredNetwork" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [52] 윈도우 업데이트 ^> 고급 옵션 ^> 업데이트를 완료하기 위해 다시 시작해야 할 때 알림 끔		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "RestartNotificationsAllowed2" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [53] 윈도우 업데이트 ^> 고급 옵션 ^> 다운로드 최적화 ^> 다른 장치에서 다운로드 허용 끔 		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v "DODownloadMode" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [54] 윈도우 업데이트 ^> 고급 옵션 ^> 다운로드 최적화 ^> 다운로드 옵션 ^> 대역폭 제한 		
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v "DOMaxBackgroundDownloadBandwidth" /t REG_DWORD /d 0 /f		
 		
echo.		
echo [55] 인터넷 속성 ^> 고급 ^> 부드러운 화면 이동 사용 해제 		
reg add "HKEY_CURRENT_USER\Software\Microsoft\Internet Explorer\Main" /v "SmoothScroll" /t REG_DWORD /d 0 /f
 		
echo.		
echo [56] 키보드 속성 ^> 재입력 시간 짧게, 반복 속도 빠르게  (재부팅)		
reg add "HKEY_CURRENT_USER\Control Panel\Keyboard" /v "KeyboardDelay" /t REG_SZ /d "0" /f		
reg add "HKEY_CURRENT_USER\Control Panel\Keyboard" /v "KeyboardSpeed" /t REG_SZ /d "31" /f
 		
echo. 		
echo [57] 서비스 ^> Windows Search 사용 안 함, 중지 		
sc stop WSearch		
sc config WSearch start= disabled		
reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\WSearch" /v "Start" /t REG_DWORD /d 4 /f	
 
echo.		
echo [58] 서비스 ^> Sysmain 사용 안 함, 중지 		
sc stop SysMain		
sc config SysMain start= disabled		
reg add "HKLM\SYSTEM\CurrentControlSet\Services\SysMain" /v "Start" /t REG_DWORD /d 4 /f 		
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v "EnablePrefetcher" /t REG_DWORD /d 0 /f 		
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v "EnableSuperfetch" /t REG_DWORD /d 0 /f	
 	
echo.		
echo [59] 서비스 ^> Windows Update 사용 안 함, 중지 		
sc stop wuauserv		
sc config wuauserv start= disabled		
reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\wuauserv" /v "Start" /t REG_DWORD /d 4 /f	
echo.

echo.		
echo [61] [수동] 방해 금지 모드는 수동으로 설정해주시길 바랍니다. 아무 키를 누르시면 해당 창이 열립니다.
pause > nul
start ms-settings:notifications
pause > nul
echo.		
echo [62] [수동] 마우스 커서 변경은 수동으로 설정해주시길 바랍니다. 아무 키를 누르시면 해당 창이 열립니다.
pause > nul
start ms-settings:easeofaccess-mousepointer
pause > nul
echo.		
echo [63] [수동] 앱 ^> 설치된 앱 ^> 기본 설치 프로그램 제거는 수동으로 진행해주시길 바랍니다. 아무 키를 누르시면 해당 창이 열립니다.
pause > nul
start ms-settings:appsfeatures
pause > nul
echo.
echo [64] [수동] 앱 ^> 시작프로그램 ^> 시작프로그램은 수동으로 진행해주시길 바랍니다. 아무 키를 누르시면 해당 창이 열립니다.
pause > nul
start ms-settings:startupapps
pause > nul
echo.
echo [65] [수동] 윈도우 업데이트 ^> 업데이트 일시 중지 기간 설정은 수동으로 설정 바랍니다. (5주 or 최대 기간)
pause > nul
start ms-settings:windowsupdate
pause > nul
echo.
echo [66] [수동] 전원 옵션 ^> 고급 설정 > 배터리 사용 및 전원 사용 0분, 사용안함 설정은 수동으로 설정 바랍니다.
pause > nul
control powercfg.cpl,,3
pause > nul
echo.
echo 행정망과 상용망을 확인 중입니다.
echo.
if "%choice%"=="1" (    
    goto N1
)

if "%choice%"=="2" (
    goto N2
)

:N2
echo.	
echo [67] [상용망] 한컴 오피스 휴먼명조 폰트 삭제
del /s /f "c:\Program Files (x86)\Hnc\hmkmm.ttf"
echo.
echo [68] [상용망] 부팅 시 백업옵트 화면 끄기
powershell -NoProfile -ExecutionPolicy Bypass -Command "$User=(Get-CimInstance Win32_ComputerSystem).UserName; if($User){$Sid=(New-Object System.Security.Principal.NTAccount($User)).Translate([System.Security.Principal.SecurityIdentifier]).Value; $Key=[Microsoft.Win32.Registry]::Users.CreateSubKey($Sid+'\Software\Microsoft\Windows\CurrentVersion\PushNotifications'); $Key.SetValue('ToastEnabled',0,[Microsoft.Win32.RegistryValueKind]::DWord); $Key.Close()}"
echo.
echo [69] [상용망] [수동] 한컴 최초 실행 이 후 사용성 데이터 수집 및 처리 방침 동의 안 함
pause > nul
echo.
echo [70] [상용망] [수동] 시작 화면 또는 템플릿 선택 화면에서 좌하단 또는 우하단에 '다시 표시 안 함' 혹은 '시작 화면 표시 안 함' 체크
pause > nul
echo.
echo [71] [상용망] [수동] 한컴 입력기 제거
pause > nul
start ms-settings:regionlanguage
pause > nul
echo.
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
pause > nul
exit

:N1
echo.
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
echo ※ 재부팅을 반드시 진행해주시길 바랍니다. ※
pause > nul
exit