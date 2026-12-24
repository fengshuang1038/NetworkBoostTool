; ============================================================================
;  Network Boost Tool — NSIS 公共定义
;
;  本文件由 setup.nsi 与 portable.nsi 共同引用。
;
;  构建参数由 build/nsis/build-installers.ps1 生成到 generated-defines.nsh
;  （UTF-8 + BOM），不在命令行传入，避免非 ASCII 字符被命令行代码页破坏。
;
;  载荷采用 zip 归档，由 Windows 自带的 bsdtar（tar.exe）解压，
;  因此安装器不依赖任何第三方插件或外部二进制。
; ============================================================================

!include "LogicLib.nsh"

; ---- 默认值（未提供 generated-defines.nsh 时生效）----
!ifndef PRODUCT_NAME
  !define PRODUCT_NAME "Network Boost Tool"
!endif

!ifndef PRODUCT_VERSION
  !define PRODUCT_VERSION "0.0.0"
!endif

!ifndef PRODUCT_PUBLISHER
  !define PRODUCT_PUBLISHER "Network Boost Tool Contributors"
!endif

!ifndef PRODUCT_COPYRIGHT
  !define PRODUCT_COPYRIGHT "© Network Boost Tool Contributors. Based on SteamTools, original project copyright © 江苏蒸汽凡星科技有限公司."
!endif

!ifndef PRODUCT_EXE
  !define PRODUCT_EXE "${PRODUCT_NAME}.exe"
!endif

!ifndef INSTALL_ROOT
  !define INSTALL_ROOT "$LOCALAPPDATA\Programs"
!endif

!ifndef APP_ICON
  !define APP_ICON "icon.ico"
!endif

!ifndef PAYLOAD_ZIP
  !error "PAYLOAD_ZIP 未定义：请通过 build/nsis/build-installers.ps1 生成 generated-defines.nsh。"
!endif

!ifndef OUTPUT_EXE
  !error "OUTPUT_EXE 未定义：请通过 build/nsis/build-installers.ps1 生成 generated-defines.nsh。"
!endif

; ---- 派生常量 ----
!define APP_DIR "${INSTALL_ROOT}\${PRODUCT_NAME}"
!define APP_PORTABLE_DIR "${PRODUCT_NAME} Portable"
!define PAYLOAD_NAME "payload.zip"
!define UNINSTALL_REG_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${PRODUCT_NAME}"
!define APP_REG_KEY "Software\${PRODUCT_NAME}"

; ============================================================================
;  载荷解压
;
;  通过全局变量传递参数：Call 的参数在变量展开后会被按空格重新切分，
;  含空格的路径因此无法作为调用参数传递。
;
;  载荷已是 zip 归档，安装时用系统自带的 tar.exe 就地展开，
;  避免安装器再重复压缩一遍程序文件。
; ============================================================================
Var PAYLOAD_ARCHIVE
Var PAYLOAD_TARGET

Function ExtractPayload
  DetailPrint "正在解压程序文件..."

  IfFileExists "$SYSDIR\tar.exe" 0 tar_missing

  ClearErrors
  nsExec::ExecToLog '"$SYSDIR\tar.exe" -xf "$PAYLOAD_ARCHIVE" -C "$PAYLOAD_TARGET"'
  Pop $0
  ${If} $0 != 0
    MessageBox MB_OK|MB_ICONSTOP "解压程序文件失败（tar.exe 返回 $0）。请关闭正在运行的 ${PRODUCT_NAME} 后重试。"
    Abort
  ${EndIf}

  Delete "$PAYLOAD_ARCHIVE"
  Goto done

  tar_missing:
    MessageBox MB_OK|MB_ICONSTOP "未找到系统组件 tar.exe，无法解压程序文件。请关闭正在运行的 ${PRODUCT_NAME} 后重试。"
    Abort

  done:
FunctionEnd
