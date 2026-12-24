; ============================================================================
;  Network Boost Tool — 便携版 (NSIS)
;
;  双击即用：把载荷解压到程序所在目录（不可写时回退到用户目录），
;  随后启动主程序。不写注册表，不创建快捷方式。
; ============================================================================
Unicode true

Var EXTRACT_DIR

; 载荷已是压缩过的 zip，用最快的算法（对已压缩数据几乎无额外收益）。
; 注意：SetCompressor 必须在任何 include 之前调用——被包含脚本中的插件
; 调用参数会在解析期被压缩，include 之后再设置压缩器会失败。
SetCompressor zlib

!include /NONFATAL "generated-defines.nsh"
!include "common.nsh"
!include "MUI2.nsh"

!define MUI_ICON "${APP_ICON}"

Name "${PRODUCT_NAME} ${PRODUCT_VERSION} 便携版"
OutFile "${OUTPUT_EXE}"
RequestExecutionLevel user

VIProductVersion "${PRODUCT_VERSION}.0"
VIAddVersionKey "ProductName" "${PRODUCT_NAME}"
VIAddVersionKey "CompanyName" "${PRODUCT_PUBLISHER}"
VIAddVersionKey "FileVersion" "${PRODUCT_VERSION}"
VIAddVersionKey "ProductVersion" "${PRODUCT_VERSION}"
VIAddVersionKey "FileDescription" "${PRODUCT_NAME} 便携版"
VIAddVersionKey "LegalCopyright" "${PRODUCT_COPYRIGHT}"

!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_LANGUAGE "SimpChinese"

Section
  ; 优先解压到便携版自身所在目录，便于随 U 盘携带；
  ; 目录不可写时回退到用户目录。
  ;
  ; 注意：不能用 IfFileExists 检查目录——路径末尾的反斜杠与引号组合
  ; 会被 NSIS 当成转义序列，导致检查永远失败。这里直接用写文件来探测。
  StrCpy $EXTRACT_DIR "$EXEDIR\${APP_PORTABLE_DIR}"

  ClearErrors
  CreateDirectory "$EXTRACT_DIR"
  ClearErrors
  FileOpen $0 "$EXTRACT_DIR\.write_test" "w"
  ${If} ${Errors}
    DetailPrint "程序所在目录不可写，改用用户目录。"
    StrCpy $EXTRACT_DIR "$LOCALAPPDATA\${APP_PORTABLE_DIR}"

    ClearErrors
    CreateDirectory "$EXTRACT_DIR"
    ClearErrors
    FileOpen $0 "$EXTRACT_DIR\.write_test" "w"
    ${If} ${Errors}
      MessageBox MB_OK|MB_ICONSTOP "无法创建解压目录，请检查目录权限。"
      Abort
    ${EndIf}
  ${EndIf}
  FileClose $0
  Delete "$EXTRACT_DIR\.write_test"

  DetailPrint "解压目录：$EXTRACT_DIR"

  ; 清空上一版本的残留，避免升级后新旧文件混用
  RMDir /r "$EXTRACT_DIR"

  SetOutPath "$EXTRACT_DIR"
  File /oname=${PAYLOAD_NAME} "${PAYLOAD_ZIP}"

  StrCpy $PAYLOAD_ARCHIVE "$EXTRACT_DIR\${PAYLOAD_NAME}"
  StrCpy $PAYLOAD_TARGET "$EXTRACT_DIR"
  Call ExtractPayload

  ; 启动主程序。ExecShell 成功时返回空字符串，失败时返回错误描述。
  ClearErrors
  ExecShell "open" "$EXTRACT_DIR\${PRODUCT_EXE}"
  Pop $0
  ${If} $0 != ""
    MessageBox MB_OK|MB_ICONEXCLAMATION "无法自动启动程序（$0）。请手动运行：$EXTRACT_DIR\${PRODUCT_EXE}"
  ${EndIf}

  ; 程序已启动，直接结束安装器，不再显示完成页
  ClearErrors
  Quit
SectionEnd
