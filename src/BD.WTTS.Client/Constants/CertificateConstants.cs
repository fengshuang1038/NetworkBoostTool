// ReSharper disable once CheckNamespace
namespace BD.WTTS;

public static class CertificateConstants
{
    public const int CertificateValidDays = 300;

    /// <summary>
    /// 证书名称，硬编码不可改动，确保兼容性
    /// </summary>
    public const string CertificateName = "Network Boost Tool";

    public const string RootCertificateName = $"{CertificateName} Certificate";

    /// <summary>
    /// 写入外部证书库（如 GOG cacert.pem）时用于定位本工具所写入的 PEM 段落的标记
    /// <para></para>
    /// 二改版使用独立标记，避免与官方 Watt Toolkit 互相覆盖同一段落
    /// </summary>
    public const string CertificateTag = "#Network Boost Tool";

    /// <summary>
    /// PFX 证书文件名
    /// </summary>
    public const string PfxFileName = $"{CertificateName}.Certificate{FileEx.PFX}";

    /// <summary>
    /// CER 证书文件名
    /// </summary>
    public const string CerFileName = $"{CertificateName}.Certificate{FileEx.CER}";

    /// <summary>
    /// CER 证书导出文件名
    /// </summary>
    public static string CerExportFileName
    {
        get
        {
            var now = DateTime.Now;
            const string f = $"{AssemblyInfo.Trademark}  Certificate {{0}}{FileEx.CER}";
            return string.Format(f, now.ToString(DateTimeFormat.File));
        }
    }

    static string? _AppDataDirectory;

    public static string AppDataDirectory
    {
        get => _AppDataDirectory ?? IOPath.AppDataDirectory;
        set => _AppDataDirectory = value;
    }

    /// <summary>
    /// 默认 PFX 证书文件路径
    /// </summary>
    public static string DefaultPfxFilePath => Path.Combine(AppDataDirectory, PfxFileName);

    /// <summary>
    /// 默认 CER 证书文件路径
    /// </summary>
    public static string DefaultCerFilePath => Path.Combine(AppDataDirectory, CerFileName);
}
