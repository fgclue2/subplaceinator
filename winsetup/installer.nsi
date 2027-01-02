; Subplaceinator Installer
; Thanks: Joost Verburg
;          (created the MUI example script)
;         idleberg (NSIS for VSCode)

;---------------------;
;       Imports       ;
;---------------------;

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"

;---------------------;
;         Main        ;
;---------------------;

!define APP_VERSION "1.0.0.0"

; Add/Remove programs details
!define APP_NAME "Subplaceinator"
!define UNINSTALL_FILENAME "SubplaceinatorUninstaller.exe"
!define PRODUCT_NAME "Subplaceinator"
!define VERSION "${APP_VERSION}"
!define PROGEXE "icon.ico"
!define COMPANY_NAME "fgclue"
!define URL_INFO_ABOUT "https://github.com/fgclue2/subplaceinator"
!define URL_UPDATE_INFO "https://github.com/fgclue2/subplaceinator/releases"

; Setup configuration
Name "Subplaceinator"
OutFile "..\dist\SubplaceinatorSetup.exe"
Unicode True
InstallDir "$PROGRAMFILES\Subplaceinator"

;---------------------;
;          UI         ;
;---------------------;

; Configure MUI2
!define MUI_ABORTWARNING
!define MUI_WELCOMEFINISHPAGE_BITMAP "..\banner.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "..\banner.bmp"
!define MUI_ICON "..\icon.ico"
!define MUI_UNICON "..\icon.ico"
; im getting more lazy every second im writing this

; Installer pages
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "../LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

; Uninstaller pages  
!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

;---------------------;
;         Init        ;
;---------------------;

Function .onInit
  ; Prevent 32-bit machines from installing
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "The Subplaceinator requires a 64-bit version of Windows. Sorry!" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
FunctionEnd


;---------------------;
;      Languages      ;
;---------------------;

!insertmacro MUI_LANGUAGE "English"

; SubplaceinatorSetup.exe program properties
VIProductVersion "${APP_VERSION}"
VIFileVersion "${APP_VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileDescription" "Setup for Subplaceinator: A tool that allows you to join ROBLOX subplaces via the terminal (or the extension)"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductName" "Subplaceinator Setup"
VIAddVersionKey /LANG=${LANG_ENGLISH} "LegalCopyright" "(c) 2026 fgclue"

;---------------------;
;      Installer      ;
;---------------------;

!define UNINSTALL_REG_KEY_PATH "Software\Microsoft\Windows\CurrentVersion\Uninstall\Subplaceinator"
!define INSTALL_REG_KEY_PATH "Software\Subplaceinator" ; full path to registry key where InstallLocation is stored

Section "Subplaceinator (required)" SecMain
  SetOutPath "$INSTDIR"
  
  File "..\dist\Subplaceinator.exe"
  File "..\icon.ico"

  WriteUninstaller "$INSTDIR\SubplaceinatorUninstaller.exe"
  WriteRegStr HKLM "${INSTALL_REG_KEY_PATH}" "InstallLocation" "$INSTDIR" ; "InstallLocation"
  WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "DisplayName" "Subplaceinator ${APP_VERSION}"
	WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "UninstallString" '"$INSTDIR\${UNINSTALL_FILENAME}" /allusers'
	WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "QuietUninstallString" '"$INSTDIR\${UNINSTALL_FILENAME}" /allusers /S'

  WriteRegStr HKCR "subplaceinator" "" "URL: Subplaceinator"
  WriteRegStr HKCR "subplaceinator" "URL Protocol" ""
  WriteRegStr HKCR "subplaceinator\DefaultIcon" "" "$INSTDIR\icon.ico"
  WriteRegStr HKCR "subplaceinator\shell\open\command" "" '$INSTDIR\Subplaceinator.exe "%1"'

  WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "DisplayVersion" "${VERSION}"
	WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "DisplayIcon" "$INSTDIR\${PROGEXE},0"

	WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "Publisher" "${COMPANY_NAME}"
	WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "URLInfoAbout" "${URL_INFO_ABOUT}"
	WriteRegStr HKLM "${UNINSTALL_REG_KEY_PATH}" "URLUpdateInfo" "${URL_UPDATE_INFO}"

	WriteRegDWORD HKLM "${UNINSTALL_REG_KEY_PATH}" "NoModify" 1
	WriteRegDWORD HKLM "${UNINSTALL_REG_KEY_PATH}" "NoRepair" 1

	; Write InstallDate string value in 'YYYYMMDD' format.
	; Without it, Windows gets the date from the registry key metadata, which might be inaccurate.
	System::Call /NOUNLOAD "*(&i2,&i2,&i2,&i2,&i2,&i2,&i2,&i2) i .r4"
	System::Call /NOUNLOAD "kernel32::GetLocalTime(i)i(r4)"
	System::Call /NOUNLOAD "*$4(&i2,&i2,&i2,&i2,&i2,&i2,&i2,&i2)i(.r1,.r2,,.r3,,,,)"

  CreateDirectory "$SMPROGRAMS\Subplaceinator"
  CreateShortcut "$SMPROGRAMS\Subplaceinator\Subplaceinator.lnk" "$INSTDIR\Subplaceinator.exe"
SectionEnd

;---------------------;
;     Uninstaller     ;
;---------------------;

Section "Uninstall"
  Delete "$INSTDIR\icon.ico"
  Delete "$INSTDIR\Subplaceinator.exe"
  Delete "$INSTDIR\SubplaceinatorUninstaller.exe"
  RMDir "$INSTDIR"

  Delete "$SMPROGRAMS\Subplaceinator\*.lnk"
  RMDir "$SMPROGRAMS\Subplaceinator"
  DeleteRegKey HKCR "subplaceinator"
  
  DeleteRegKey HKLM "${INSTALL_REG_KEY_PATH}"
  DeleteRegKey HKLM "${UNINSTALL_REG_KEY_PATH}"
SectionEnd