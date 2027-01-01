; CoffeBean kurulumu (tasarım belgesi "Kurulum ve kendiliğinden güncelleme (Windows)").
; Derleme: makensis -DSURUM=0.34 kurulum.nsi  (CoffeBean.exe bu klasörde olmalı)
; Sessiz güncelleme: CoffeBean_Kurulum.exe /S /BASLAT  → eski sürümün üstüne kurar, oyunu açar.
Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"
!include "FileFunc.nsh"
!ifndef SURUM
  !define SURUM "0.0"
!endif
Name "CoffeBean"
OutFile "CoffeBean_Kurulum.exe"
InstallDir "$LOCALAPPDATA\Programs\CoffeBean"
InstallDirRegKey HKCU "Software\CoffeBean" "Klasor"
RequestExecutionLevel user
VIProductVersion "${SURUM}.0.0"
VIAddVersionKey "ProductName" "CoffeBean"
VIAddVersionKey "FileVersion" "${SURUM}"
VIAddVersionKey "ProductVersion" "${SURUM}"
VIAddVersionKey "FileDescription" "CoffeBean kurulumu"
VIAddVersionKey "LegalCopyright" "CoffeBean"
!define MUI_ICON "ikon.ico"
!define MUI_UNICON "ikon.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\CoffeBean.exe"
!define MUI_FINISHPAGE_RUN_TEXT "CoffeBean'i şimdi başlat"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Turkish"

Function .onInit
  ; güncellemede oyunun kapanmasını bekle
  IfSilent 0 +2
    Sleep 2000
FunctionEnd

Section "Oyun"
  SetOutPath "$INSTDIR"
  ; eski exe hâlâ açıksa birkaç kez dene
  StrCpy $0 0
  dene:
    ClearErrors
    Delete "$INSTDIR\CoffeBean.exe"
    IfErrors 0 sil_tamam
    IntOp $0 $0 + 1
    IntCmp $0 20 sil_tamam
    Sleep 500
    Goto dene
  sil_tamam:
  File "CoffeBean.exe"
  File "ikon.ico"
  WriteUninstaller "$INSTDIR\Kaldir.exe"
  CreateShortcut "$DESKTOP\CoffeBean.lnk" "$INSTDIR\CoffeBean.exe" "" "$INSTDIR\ikon.ico"
  CreateDirectory "$SMPROGRAMS\CoffeBean"
  CreateShortcut "$SMPROGRAMS\CoffeBean\CoffeBean.lnk" "$INSTDIR\CoffeBean.exe" "" "$INSTDIR\ikon.ico"
  CreateShortcut "$SMPROGRAMS\CoffeBean\CoffeBean'i kaldır.lnk" "$INSTDIR\Kaldir.exe"
  WriteRegStr HKCU "Software\CoffeBean" "Klasor" "$INSTDIR"
  WriteRegStr HKCU "Software\CoffeBean" "Surum" "${SURUM}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean" "DisplayName" "CoffeBean"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean" "DisplayVersion" "${SURUM}"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean" "DisplayIcon" "$INSTDIR\ikon.ico"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean" "UninstallString" "$\"$INSTDIR\Kaldir.exe$\""
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean" "NoRepair" 1
SectionEnd

Function .onInstSuccess
  ${GetParameters} $1
  ClearErrors
  ${GetOptions} $1 "/BASLAT" $2
  IfErrors +2 0
    Exec '"$INSTDIR\CoffeBean.exe"'
FunctionEnd

Section "Uninstall"
  Delete "$INSTDIR\CoffeBean.exe"
  Delete "$INSTDIR\ikon.ico"
  Delete "$INSTDIR\Kaldir.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\CoffeBean.lnk"
  RMDir /r "$SMPROGRAMS\CoffeBean"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\CoffeBean"
  DeleteRegKey HKCU "Software\CoffeBean"
SectionEnd
