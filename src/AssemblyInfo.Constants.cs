namespace BD.WTTS;

/// <summary>
/// 提供用来获取应用程序信息（如版本号、说明、加载的程序集等）的属性。
/// </summary>
public static partial class AssemblyInfo
{
    const string Version2 = "3.5";

    /// <summary>
    /// 语义化应用程序版本
    /// https://semver.org/lang/zh-CN/
    /// </summary>
    public const string Version = $"{Version2}.{VersionBuild}";

    const string VersionBuild = "0"; // 1~99

    //const string VersionBuild2 = $"{VersionBuild}0"; // VersionBuild为1位时，补0，两位

    ///// <summary>
    ///// 预览版本号，范围 1~9，只增不减
    ///// </summary>
    //const string ver_for_preview = "0";

    ///// <summary>
    ///// RC 版本号，范围 0~9，只增不减
    ///// </summary>
    //const string ver_for_rc = "0";

    //public const string FileVersion = $"{Version2}.{VersionBuild2}{ver_for_rc}0{ver_for_preview}.0"; // msix 需要保持第四位为0
    public const string FileVersion = $"{Version2}.{VersionBuild}.0"; // msix 需要保持第四位为0

    public const string InformationalVersion = Version;
    //public const string InformationalVersion = $"{Version}-preview.{ver_for_preview}";
    //public const string InformationalVersion = $"{Version}-rc.{ver_for_rc}";

#if !APP_HOST
    /// <summary>
    /// 当前应用程序是否为预览版本(Preview)
    /// </summary>
    public static bool IsPreview { get; } = InformationalVersion.Contains("preview", StringComparison.OrdinalIgnoreCase);

    /// <summary>
    /// 当前应用程序是否为候选版本(RC)
    /// </summary>
    public static bool IsReleaseCandidate { get; } = !IsPreview && InformationalVersion.Contains("rc", StringComparison.OrdinalIgnoreCase);

    /// <summary>
    /// 当前应用程序是否为正式版本(GA)
    /// </summary>
    public static bool IsGeneralAvailability { get; } = !IsPreview && !IsReleaseCandidate;
#endif

    /// <summary>
    /// 与应用程序关联的产品名称。
    /// </summary>
    public const string Trademark = "Network Boost Tool";

    /// <summary>
    /// 应用在文件系统中的名称（不含扩展名），用于配置目录、缓存目录等。
    /// 与官方版 Watt Toolkit 完全隔离，避免互相覆盖配置。
    /// </summary>
    public const string APP_DIRECTORY_NAME = "Network Boost Tool";

    /// <summary>
    /// 主程序可执行文件名。
    /// </summary>
    public const string APP_EXE_NAME = $"{APP_DIRECTORY_NAME}.exe";

    /// <summary>
    /// 加速反代子进程可执行文件名。
    /// </summary>
    public const string APP_ACCELERATOR_EXE_NAME = $"{APP_DIRECTORY_NAME}.Accelerator.exe";

    /// <summary>
    /// 自定义 URL 协议名，与官方版的 spp:// 隔离，避免注册表项互相覆盖。
    /// </summary>
    public const string CUSTOM_URL_SCHEME_NAME = "nbt";

    /// <inheritdoc cref="CUSTOM_URL_SCHEME_NAME"/>
    public const string CUSTOM_URL_SCHEME = $"{CUSTOM_URL_SCHEME_NAME}://";

    /// <summary>
    /// 程序集加载上下文 / 互斥体等内部标识，不含空格，与官方版隔离。
    /// </summary>
    public const string APP_ALC_NAME = "NetworkBoostTool";

    public const string Title =
#if DEBUG
        $"[Debug] {Trademark}";
#else
        Trademark;
#endif

    /// <summary>
    /// 与应用程序关联的产品名称。
    /// </summary>
    public const string Product = Trademark;

    public const string Product_APP_REVERSE_PROXY = $"{Product} - Accelerator module sub-process";

    /// <summary>
    /// 与该应用程序关联的公司名称。
    /// </summary>
    public const string Description = $"「{Trademark}」是基于 SteamTools 二次开发的纯网络加速工具。";

    /// <summary>
    /// 与该应用程序关联的公司名称。
    /// <para></para>
    /// 二改版不使用原厂公司名，避免误导。
    /// </summary>
    public const string Company = "Network Boost Tool Contributors";

    /// <summary>
    /// 与应用程序关联的版权声明。
    /// <para></para>
    /// 原项目版权归原厂所有，二改版仅声明自身部分的版权。
    /// </summary>
    public const string Copyright = $"©️ {Company}. Based on SteamTools, original project copyright © 江苏蒸汽凡星科技有限公司.";

    /// <summary>
    /// 简体中文的区域性名称。
    /// </summary>
    public const string CultureName_SimplifiedChinese = "zh-Hans";
    public const string CultureName_PRC = "zh-CN";
    public const string CultureName_TraditionalChinese = "zh-Hant";
    public const string CultureName_English = "en";
    public const string CultureName_Korean = "ko";
    public const string CultureName_Japanese = "ja";
    public const string CultureName_Russian = "ru";
    public const string CultureName_Spanish = "es";
    public const string CultureName_Italian = "it";

    public const bool Debuggable =
#if DEBUG
true
#else
false
#endif
        ;

#if !APP_HOST

    public const string APPLICATION_ID = "net.networkboosttool.app";

    /// <inheritdoc cref="dotnetCampus.Ipc.CompilerServices.Attributes.IpcPublicAttribute.Timeout"/>
    public const int IpcTimeout =
#if DEBUG
        8000000;
#else
        8000;
#endif

    public const int CertificateTrustIpcTimeout = 150_000;
    public const int CertificateSetupIpcTimeout = CertificateTrustIpcTimeout * 2 + 30_000;

#endif

#if !APP_HOST

    #region Modules/Plugins

    public const string Accelerator = "Accelerator";

    public const string Plugins = "Plugins";

    public const string AcceleratorId = "00000000-0000-0000-0000-000000000001";

    #endregion

#endif

    /// <summary>
    /// 验证程序集是否为合法程序集
    /// </summary>
    /// <param name="assemblyPath"></param>
    /// <returns></returns>
    public static bool ValidateAssembly(string assemblyPath)
    {
        var fvi = FileVersionInfo.GetVersionInfo(assemblyPath);
        if (fvi.Comments != Description)
        {
            return false;
        }
        else if (fvi.CompanyName != Company)
        {
            return false;
        }
        else if (fvi.LegalCopyright != Copyright)
        {
            return false;
        }
        else if (fvi.LegalTrademarks != Trademark)
        {
            return false;
        }
        else if (fvi.ProductName != Product && fvi.ProductName != Product_APP_REVERSE_PROXY)
        {
            return false;
        }

        // TODO: Digital signature verification
        return true;
    }

}
