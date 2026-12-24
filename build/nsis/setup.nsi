; ============================================================================
;  Network Boost Tool — 安装版 (NSIS)
;
;  安装到当前用户的 %LOCALAPPDATA%\Programs\Network Boost Tool，
;  不需要管理员权限；提供开始菜单与桌面快捷方式、卸载程序与卸载登记项。
; ============================================================================
Unicode true

; 载荷已是压缩过的 zip，用最快的算法（对已压缩数据几乎无额外收益）。
; 注意：SetCompressor 必须在任何 include 之前调用——被包含脚本中的插件
; 调用参数会在解析期被压缩，include 之后再设置压缩器会失败。
SetCompressor zlib

!include /NONFATAL "generated-defines.nsh"
!include "common.nsh"
!include "MUI2.nsh"

!define MUI_ABORTWARNING
!define MUI_ICON "${APP_ICON}"
!define MUI_UNICON "${APP_ICON}"
!define MUI_FINISHPAGE_RUN "$INSTDIR\${PRODUCT_EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "启动 ${PRODUCT_NAME}"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!define MUI_UNPAGE_CONFIRM_TEXT "确定要卸载 ${PRODUCT_NAME} 吗？`n`n用户配置（位于用户目录）不会被删除。"

Name "${PRODUCT_NAME} ${PRODUCT_VERSION} 安装程序"
OutFile "${OUTPUT_EXE}"
InstallDir "${APP_DIR}"
InstallDirRegKey HKCU "${APP_REG_KEY}" "InstallLocation"
RequestExecutionLevel user

VIProductVersion "${PRODUCT_VERSION}.0"
VIAddVersionKey "ProductName" "${PRODUCT_NAME}"
VIAddVersionKey "CompanyName" "${PRODUCT_PUBLISHER}"
VIAddVersionKey "FileVersion" "${PRODUCT_VERSION}"
VIAddVersionKey "ProductVersion" "${PRODUCT_VERSION}"
VIAddVersionKey "FileDescription" "${PRODUCT_NAME} 安装程序"
VIAddVersionKey "LegalCopyright" "${PRODUCT_COPYRIGHT}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "SimpChinese"

; ---------------------------------------------------------------------------
;  组件
; ---------------------------------------------------------------------------
Section "核心程序（必需）" SEC_CORE
  SectionIn RO

  SetOutPath "$INSTDIR"
  File /oname=${PAYLOAD_NAME} "${PAYLOAD_ZIP}"
  StrCpy $PAYLOAD_ARCHIVE "$INSTDIR\${PAYLOAD_NAME}"
  StrCpy $PAYLOAD_TARGET "$INSTDIR"
  Call ExtractPayload

  WriteUninstaller "$INSTDIR\uninstall.exe"

  ; 安装登记，便于在“应用和功能”中卸载
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "DisplayName" "${PRODUCT_NAME}"
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "DisplayIcon" "$INSTDIR\${PRODUCT_EXE}"
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "NoModify" "1"
  WriteRegStr HKCU "${UNINSTALL_REG_KEY}" "NoRepair" "1"
  WriteRegDWORD HKCU "${UNINSTALL_REG_KEY}" "EstimatedSize" "0"

  ; 记录安装位置，便于后续升级时复用
  WriteRegStr HKCU "${APP_REG_KEY}" "InstallLocation" "$INSTDIR"
SectionEnd

Section "开始菜单快捷方式" SEC_STARTMENU
  CreateShortCut "$SMPROGRAMS\${PRODUCT_NAME}.lnk" "$INSTDIR\${PRODUCT_EXE}"
  CreateDirectory "$SMPROGRAMS\${PRODUCT_NAME}"
  CreateShortCut "$SMPROGRAMS\${PRODUCT_NAME}\卸载 ${PRODUCT_NAME}.lnk" "$INSTDIR\uninstall.exe"
SectionEnd

Section "桌面快捷方式" SEC_DESKTOP
  CreateShortCut "$DESKTOP\${PRODUCT_NAME}.lnk" "$INSTDIR\${PRODUCT_EXE}"
SectionEnd

; ---------------------------------------------------------------------------
;  卸载
; ---------------------------------------------------------------------------
Section "Uninstall"
  Delete "$INSTDIR\uninstall.exe"
  Delete "$INSTDIR\${PRODUCT_EXE}"
  RMDir /r "$INSTDIR"

  Delete "$DESKTOP\${PRODUCT_NAME}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT_NAME}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT_NAME}\卸载 ${PRODUCT_NAME}.lnk"
  RMDir "$SMPROGRAMS\${PRODUCT_NAME}"

  DeleteRegKey HKCU "${UNINSTALL_REG_KEY}"
  DeleteRegKey HKCU "${APP_REG_KEY}"
SectionEnd

; ---------------------------------------------------------------------------
;  初始化
; ---------------------------------------------------------------------------
Function .onInit
  ; 目标目录中已存在主程序时，提示用户这是升级安装
  IfFileExists "$INSTDIR\${PRODUCT_EXE}" 0 +2
    MessageBox MB_OK|MB_ICONINFORMATION "检测到已安装的 ${PRODUCT_NAME}，本次安装将覆盖原版本。"
FunctionEnd
