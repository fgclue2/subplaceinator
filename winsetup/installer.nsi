; Subplaceinator Installer
; Thanks: Joost Verburg
;          (created the MUI example script
;           and the original MultiUser.nsh)
;         idleberg (NSIS for VSCode)
;         Rick Drizin (NsisMultiUser, https://github.com/Drizin/NsisMultiUser)

;---------------------;
;       Imports       ;
;---------------------;

!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "x64.nsh"

; Multiuser
!addplugindir /x86-ansi ".\NsisMultiUser\Plugins\x86-ansi\"
!addplugindir /x86-unicode ".\NsisMultiUser\Plugins\x86-unicode\"
!addincludedir ".\NsisMultiUser\Include\"
!include "NsisMultiUser.nsh"

;---------------------;
;         Main        ;
;---------------------;

!define APP_VERSION "1.0.0.0"

; Add/Remove programs details
!define APP_NAME "Subplaceinator"
!define UNINSTALL_FILENAME "Subplaceinator.exe"
!define PRODUCT_NAME "Subplaceinator"
!define VERSION "${APP_VERSION}"
!define PROGEXE "icon.ico"
!define COMPANY_NAME "fgclue"
!define URL_INFO_ABOUT "https://github.com/fgclue2/subplaceinator"
!define URL_UPDATE_INFO "https://github.com/fgclue2/subplaceinator/releases"

; Configure multiuser
!define MULTIUSER_INSTALLMODE_ALLOW_ELEVATION
!define MULTIUSER_MUI
!define MULTIUSER_INSTALLMODE_COMMANDLINE
!define MULTIUSER_INSTALLMODE_DEFAULT_CURRENTUSER 1
!define MULTIUSER_INSTALLMODEPAGE_SHOWUSERNAME
!define MULTIUSER_INSTALLMODE_64_BIT 1
!define MULTIUSER_INSTALLMODE_INSTDIR "${APP_NAME}"
!define MULTIUSER_INSTALLMODE_INSTALL_REGISTRY_KEY "${APP_NAME}"
!define MULTIUSER_INSTALLMODE_UNINSTALL_REGISTRY_KEY "${APP_NAME}"
!define MULTIUSER_INSTALLMODE_DEFAULT_REGISTRY_VALUENAME "UninstallString"
!define MULTIUSER_INSTALLMODE_INSTDIR_REGISTRY_VALUENAME "InstallLocation"

; Setup configuration
Name "Subplaceinator"
OutFile "..\dist\SubplaceinatorSetup.exe"
Unicode True

;---------------------;
;          UI         ;
;---------------------;

; Configure MUI2
!define MUI_ABORTWARNING
!define MUI_WELCOMEFINISHPAGE_BITMAP "banner.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "banner.bmp"
!define MUI_ICON "..\icon.ico"
!define MUI_UNICON "..\icon.ico"
; im getting more lazy every second im writing this

; Installer pages
!insertmacro MUI_PAGE_WELCOME
!insertmacro MULTIUSER_PAGE_INSTALLMODE
!insertmacro MUI_PAGE_LICENSE "../LICENSE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN
!insertmacro MUI_PAGE_FINISH

; Uninstaller pages  
!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MULTIUSER_UNPAGE_INSTALLMODE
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
  !insertmacro MULTIUSER_INIT
FunctionEnd

Function un.onInit
  !insertmacro MULTIUSER_UNINIT
FunctionEnd

;---------------------;
;      Languages      ;
;---------------------;

!insertmacro MUI_LANGUAGE "English"
!include "NsisMultiUserLang.nsh"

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

!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Subplaceinator"

Section "Subplaceinator (required)" SecMain
  SetOutPath "$INSTDIR"
  
  File "..\dist\Subplaceinator.exe"
  File "..\icon.ico"

  WriteUninstaller "$INSTDIR\SubplaceinatorUninstaller.exe"
  !insertmacro MULTIUSER_RegistryAddInstallInfo

  WriteRegStr HKCR "subplaceinator" "" "URL: Subplaceinator"
  WriteRegStr HKCR "subplaceinator" "URL Protocol" ""
  WriteRegStr HKCR "subplaceinator\DefaultIcon" "" "$INSTDIR\icon.ico"
  WriteRegStr HKCR "subplaceinator\shell\open\command" "" '$INSTDIR\Subplaceinator.exe "%1"'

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

  !insertmacro MULTIUSER_RegistryRemoveInstallInfo
SectionEnd

!delfile "${VERSIONFILE}"
!delfile "${UNINSTALL_NSH}"
!undef UNINSTALL_NSH
!undef VERSIONFILE