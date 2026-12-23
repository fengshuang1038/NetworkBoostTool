#if WINDOWS

// ReSharper disable once CheckNamespace
namespace BD.WTTS.Services.Implementation;

partial class WindowsPlatformServiceImpl
{
    // 二改版使用独立注册表键，避免读写官方 Watt Toolkit 的安装信息造成冲突
    const string InstallVersionRegistryKey = @"SOFTWARE\NetworkBoostTool";

    static readonly Lazy<bool> _CurrentAppIsInstallVersion = new(() =>
    {
        if (DesktopBridge.IsRunningAsUwp)
            return false;
        using var reg32 = RegistryKey.OpenBaseKey(RegistryHive.LocalMachine, RegistryView.Registry32);
        var value = reg32.Read(InstallVersionRegistryKey, "InstPath").TrimEnd(Path.DirectorySeparatorChar);
        if (string.IsNullOrWhiteSpace(value))
            return false;
        return string.Equals(IOPath.BaseDirectory.TrimEnd(Path.DirectorySeparatorChar), value, StringComparison.OrdinalIgnoreCase);
    });

    /// <inheritdoc cref="IPlatformService.CurrentAppIsInstallVersion"/>
    public static bool CurrentAppIsInstallVersion => _CurrentAppIsInstallVersion.Value;

    bool IPlatformService.CurrentAppIsInstallVersion => CurrentAppIsInstallVersion;
}
#endif