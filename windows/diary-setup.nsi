; 일기장 윈도우 설치 프로그램
; 윈도우에 기본으로 있는 엣지(없으면 크롬)를 "앱 창"으로 열어 일기장을 실행한다.
; 관리자 권한 없이, 이 사용자에게만 설치된다.
Unicode true
!include "MUI2.nsh"

!define APPNAME "일기장"
!define APPID "JunDiary"
!define APPURL "https://jundoohee.github.io/diary-app/"
!define VERSION "1.0.0"

Name "${APPNAME}"
OutFile "diary-setup.exe"
InstallDir "$LOCALAPPDATA\Programs\${APPID}"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "Jun Doohee · 일기장"

VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=1042 "ProductName" "${APPNAME}"
VIAddVersionKey /LANG=1042 "FileDescription" "${APPNAME} 설치"
VIAddVersionKey /LANG=1042 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1042 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=1042 "CompanyName" "Jun Doohee"
VIAddVersionKey /LANG=1042 "LegalCopyright" "Jun Doohee"

!define MUI_ICON "diary.ico"
!define MUI_UNICON "diary.ico"
!define MUI_WELCOMEPAGE_TITLE "일기장 설치"
!define MUI_WELCOMEPAGE_TEXT "나만 쓰는 일기장을 이 컴퓨터에 설치해요.$\r$\n$\r$\n• 시작 메뉴와 바탕화면에 '일기장' 아이콘이 생겨요.$\r$\n• 아이패드·맥과 같은 일기장이에요. (⋯ 메뉴 → 기기 연동으로 이어 쓰기)$\r$\n• 일기는 이 컴퓨터 안에 암호로 잠겨 저장돼요.$\r$\n$\r$\n'다음'을 눌러 주세요."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "지금 일기장 열기"
!define MUI_FINISHPAGE_RUN_FUNCTION RunApp

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Korean"

Var Browser
Var Args

; 엣지 → 크롬 순서로 찾는다. 둘 다 없으면 기본 브라우저로 연다.
Function FindBrowser
  StrCpy $Args '--app=${APPURL}'
  ReadRegStr $Browser HKCU "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" ""
  StrCmp $Browser "" 0 found
  ReadRegStr $Browser HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" ""
  StrCmp $Browser "" 0 found
  IfFileExists "$PROGRAMFILES32\Microsoft\Edge\Application\msedge.exe" 0 +3
    StrCpy $Browser "$PROGRAMFILES32\Microsoft\Edge\Application\msedge.exe"
    Goto found
  ReadRegStr $Browser HKCU "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" ""
  StrCmp $Browser "" 0 found
  ReadRegStr $Browser HKLM "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe" ""
  StrCmp $Browser "" 0 found
  StrCpy $Browser "$WINDIR\explorer.exe"
  StrCpy $Args '"${APPURL}"'
  found:
  ; 레지스트리 값에 따옴표가 붙어 있으면 뗀다
  StrCpy $0 $Browser 1
  StrCmp $0 '"' 0 +2
    StrCpy $Browser $Browser -1 1
FunctionEnd

Function RunApp
  Call FindBrowser
  Exec '"$Browser" $Args'
FunctionEnd

Section "install"
  SetOutPath "$INSTDIR"
  File "diary.ico"
  Call FindBrowser
  CreateShortCut "$SMPROGRAMS\${APPNAME}.lnk" "$Browser" "$Args" "$INSTDIR\diary.ico" 0 SW_SHOWNORMAL "" "${APPNAME}"
  CreateShortCut "$DESKTOP\${APPNAME}.lnk" "$Browser" "$Args" "$INSTDIR\diary.ico" 0 SW_SHOWNORMAL "" "${APPNAME}"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  !define UKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}"
  WriteRegStr HKCU "${UKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "${UKEY}" "DisplayIcon" "$INSTDIR\diary.ico"
  WriteRegStr HKCU "${UKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UKEY}" "Publisher" "Jun Doohee"
  WriteRegStr HKCU "${UKEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "${UKEY}" "InstallLocation" "$INSTDIR"
  WriteRegDWORD HKCU "${UKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UKEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  ; 일기는 브라우저 저장소에 있어서 여기서 지워지지 않는다 (실수로 지워지는 것 방지)
  Delete "$SMPROGRAMS\${APPNAME}.lnk"
  Delete "$DESKTOP\${APPNAME}.lnk"
  Delete "$INSTDIR\diary.ico"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}"
SectionEnd
