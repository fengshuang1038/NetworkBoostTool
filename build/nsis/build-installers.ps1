<#
.SYNOPSIS
    生成 Network Boost Tool 的安装版与便携版可执行文件。

.DESCRIPTION
    基于已发布到 PublishDirectory 的程序文件，编译两个 NSIS 可执行文件：

      * 安装版（Setup）   —— 安装到当前用户目录，含开始菜单/桌面快捷方式、
                            卸载程序与卸载登记项；
      * 便携版（Portable）—— 双击即用，解压到程序所在目录后启动。

    载荷以 zip 形式嵌入，解压依赖 Windows 自带的 bsdtar（tar.exe），
    因此不需要任何第三方插件或外部二进制。

.PARAMETER PublishDirectory
    已发布程序的目录（通常是 src/BD.WTTS.Client.Avalonia.App/bin/Release/Publish）。

.PARAMETER OutputDirectory
    可执行文件的输出目录，默认为 PublishDirectory。

.PARAMETER Version
    发行版本号；省略时从 PublishDirectory 中的归档文件名解析。

.PARAMETER Rids
    需要生成的运行时标识，例如 win-x64、win-arm64。

.PARAMETER MakensisPath
    makensis.exe 的路径；省略时自动查找 PATH 与常见安装位置。

.EXAMPLE
    ./build/nsis/build-installers.ps1 -PublishDirectory ./publish -Rids win-x64
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $PublishDirectory,

    [string] $OutputDirectory,

    [string] $Version,

    [string[]] $Rids = @('win-x64'),

    [string] $MakensisPath
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = (Resolve-Path (Join-Path $scriptRoot '..\..')).Path

$productName = 'Network Boost Tool'
$productPublisher = 'Network Boost Tool Contributors'
$productCopyright = '© Network Boost Tool Contributors. Based on SteamTools, original project copyright © 江苏蒸汽凡星科技有限公司.'
$appExeName = "$productName.exe"

function Write-Step {
    param([string] $Message)
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Resolve-Makensis {
    param([string] $Explicit)

    if ($Explicit) {
        if (-not (Test-Path -LiteralPath $Explicit)) {
            throw "找不到 makensis：$Explicit"
        }
        return (Resolve-Path -LiteralPath $Explicit).Path
    }

    $onPath = Get-Command makensis.exe -ErrorAction SilentlyContinue
    if ($onPath) { return $onPath.Source }

    $candidates = @(
        (Join-Path ${env:ProgramFiles(x86)} 'NSIS\makensis.exe'),
        (Join-Path $env:ProgramFiles 'NSIS\makensis.exe'),
        'C:\NSIS\makensis.exe'
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
    }

    throw '未找到 makensis.exe。请安装 NSIS 3.x，或用 -MakensisPath 指定其路径。'
}

function Resolve-Version {
    param([string] $Directory)

    $archive = Get-ChildItem -LiteralPath $Directory -File |
        Where-Object { $_.Extension -in @('.zip', '.7z', '.tgz') } |
        Select-Object -First 1
    if ($archive) {
        $match = [regex]::Match($archive.Name, '_v(?<version>\d+\.\d+\.\d+)_')
        if ($match.Success) { return $match.Groups['version'].Value }
    }

    $constants = Join-Path $repoRoot 'src\AssemblyInfo.Constants.cs'
    if (Test-Path -LiteralPath $constants) {
        $text = Get-Content -LiteralPath $constants -Raw
        $major = [regex]::Match($text, 'Version2\s*=\s*"(?<v>[\d\.]+)"')
        $build = [regex]::Match($text, 'VersionBuild\s*=\s*"(?<v>\d+)"')
        if ($major.Success -and $build.Success) {
            return "$($major.Groups['v'].Value).$($build.Groups['v'].Value)"
        }
    }

    throw '无法确定发行版本号，请用 -Version 显式指定。'
}

function Get-ExistingArchive {
    param([string] $Directory, [string] $Rid)

    $token = $Rid.Replace('-', '_')
    # 发布目录中可能同时存在 JIT 与 Native AOT 两个归档，优先选用 AOT 包。
    $candidates = Get-ChildItem -LiteralPath $Directory -File -Filter "*_${token}_*.zip" -ErrorAction SilentlyContinue |
        Where-Object { $_.Length -gt 0 } |
        Sort-Object LastWriteTime -Descending
    $aot = $candidates | Where-Object { $_.Name -like '*Native AOT*' } | Select-Object -First 1
    if ($aot) { return $aot }
    return $candidates | Select-Object -First 1
}

function New-PayloadArchive {
    param([string] $Directory, [string] $Destination)

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    if (Test-Path -LiteralPath $Destination) {
        Remove-Item -LiteralPath $Destination -Force
    }

    # 归档文件本身不应进入载荷
    $excluded = @('.zip', '.7z', '.tgz', '.tar', '.gz', '.xz')
    $root = (Resolve-Path -LiteralPath $Directory).Path.TrimEnd('\')

    $archive = [System.IO.Compression.ZipFile]::Open($Destination, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -File) {
            if ($excluded -contains $file.Extension.ToLowerInvariant()) { continue }
            $entryName = $file.FullName.Substring($root.Length).TrimStart('\', '/').Replace('\', '/')
            [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $file.FullName, $entryName, [System.IO.Compression.CompressionLevel]::Optimal)
        }
    }
    finally {
        $archive.Dispose()
    }
}

function Invoke-Makensis {
    param(
        [string] $Compiler,
        [string] $Script,
        [string] $Payload,
        [string] $Output,
        [string] $Icon,
        [string] $ProductVersion,
        [string] $DefinesPath
    )

    # 构建参数写入 UTF-8 定义文件而不是用 makensis 的 /D 开关：
    # 命令行参数会按 ANSI 代码页转换，版权符号与中文路径会被破坏。
    $defines = @(
        '; 由 build-installers.ps1 自动生成，请勿手工修改。',
        "!define PRODUCT_NAME `"$productName`"",
        "!define PRODUCT_VERSION `"$ProductVersion`"",
        "!define PRODUCT_PUBLISHER `"$productPublisher`"",
        "!define PRODUCT_COPYRIGHT `"$productCopyright`"",
        "!define PRODUCT_EXE `"$appExeName`"",
        "!define PAYLOAD_ZIP `"$Payload`"",
        "!define OUTPUT_EXE `"$Output`"",
        "!define APP_ICON `"$Icon`""
    )
    [System.IO.File]::WriteAllText(
        $DefinesPath, (($defines -join "`r`n") + "`r`n"), [System.Text.UTF8Encoding]::new($true))

    & $Compiler $Script
    if ($LASTEXITCODE -ne 0) {
        throw "makensis 编译失败（退出码 $LASTEXITCODE）：$Script"
    }
}

# ---------------------------------------------------------------------------

if (-not (Test-Path -LiteralPath $PublishDirectory)) {
    throw "发布目录不存在：$PublishDirectory"
}
$publishDir = (Resolve-Path -LiteralPath $PublishDirectory).Path

if (-not $OutputDirectory) { $OutputDirectory = $publishDir }
if (-not (Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
}
$outputDir = (Resolve-Path -LiteralPath $OutputDirectory).Path

if (-not $Version) { $Version = Resolve-Version -Directory $publishDir }

$makensis = Resolve-Makensis -Explicit $MakensisPath
$iconPath = Join-Path $repoRoot 'res\icons\app\v3\Icon.ico'
if (-not (Test-Path -LiteralPath $iconPath)) {
    throw "找不到应用图标：$iconPath"
}

Write-Step "版本 $Version"
Write-Step "makensis: $makensis"

$definesPath = Join-Path $scriptRoot 'generated-defines.nsh'
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("nbt-nsis-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

$results = @()
try {
    foreach ($rid in $Rids) {
        Write-Step "处理 $rid"

        $payload = Join-Path $tempRoot "payload-$($rid.Replace('-', '_')).zip"

        $existing = Get-ExistingArchive -Directory $publishDir -Rid $rid
        if ($existing) {
            Write-Step "复用现成归档：$($existing.Name)"
            Copy-Item -LiteralPath $existing.FullName -Destination $payload -Force
        }
        else {
            Write-Step '未找到现成 zip 归档，正在从发布目录生成载荷...'
            New-PayloadArchive -Directory $publishDir -Destination $payload
        }

        $payloadSize = [math]::Round((Get-Item -LiteralPath $payload).Length / 1MB, 2)
        Write-Step "载荷大小：$payloadSize MB"

        foreach ($kind in @('Setup', 'Portable')) {
            $outputExe = Join-Path $outputDir "NetworkBoostTool_v${Version}_${rid}_${kind}.exe"
            $script = Join-Path $scriptRoot ("{0}.nsi" -f $kind.ToLowerInvariant())

            Write-Step "编译 $kind"
            Invoke-Makensis -Compiler $makensis -Script $script -Payload $payload `
                -Output $outputExe -Icon $iconPath -ProductVersion $Version -DefinesPath $definesPath

            $size = [math]::Round((Get-Item -LiteralPath $outputExe).Length / 1MB, 2)
            Write-Host ("    -> {0} ({1} MB)" -f (Split-Path -Leaf $outputExe), $size) -ForegroundColor Green
            $results += [pscustomobject]@{
                Rid = $rid
                Kind = $kind
                File = $outputExe
                SizeMB = $size
            }
        }
    }
}
finally {
    Remove-Item -LiteralPath $definesPath -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Step '生成完成'
$results | Format-Table -AutoSize | Out-String | Write-Host
